#!/usr/bin/env bash
# afk.sh: the /afk loop, for Claude Code. A fixed file: never hand-edit it.
# Judgement lives in next.md and child.md. The run's fixed inputs live in
# <run dir>/fixed, outside .git: kickoff copies this file, next.md, child.md,
# limits.json and the profile (as profile.md) there and writes run.md and env.
# The loop makes fixed/ read-only, so no session's shell can change the run's
# rules; everything else in the run dir is the run's working state.
#   bash afk.sh --where                                print the run dir and exit
#   <keep-awake prefix> bash <run dir>/fixed/afk.sh    run the loop, from the repo
set -u
export LC_ALL=C

SKILL_DIR=$(cd "$(dirname "$0")" && pwd)
die()   { echo "afk: $*" >&2; exit 1; }
isnum() { case $1 in '' | *[!0-9.]* | *.*.*) return 1 ;; esac; }
calc()  { awk "BEGIN { printf \"%.4f\", $1 }"; }
lt()    { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a < b) }'; }
uuid()  { { uuidgen 2>/dev/null || cat /proc/sys/kernel/random/uuid; } | tr '[:upper:]' '[:lower:]'; }

# The run dir: <state>/afk/<main checkout's name>-<cksum of the git common dir>,
# the same from the main checkout and from any of its worktrees.
COMMON=$(git rev-parse --git-common-dir 2>/dev/null) && COMMON=$(cd "$COMMON" && pwd -P) || die "not in a git repo"
SUM=$(printf '%s' "$COMMON" | cksum | awk '{ print $1 }')
RUN="${XDG_STATE_HOME:-$HOME/.local/state}/afk/$(basename "$(dirname "$COMMON")")-$SUM"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/afk"
if [ "${1:-}" = --where ]; then echo "$RUN"; exit 0; fi

command -v jq >/dev/null || die "jq is required"
FIX="$RUN/fixed"
[ -f "$FIX/env" ] && [ -f "$FIX/limits.json" ] || die "no run set up in $RUN; start one with /afk"
# The machine's defaults, then this run's: the run wins.
# shellcheck source=/dev/null
[ ! -f "$CONF/env" ] || . "$CONF/env"
# shellcheck source=/dev/null
. "$FIX/env"
[ -d "${AFK_WORKTREE:-}" ] || die "AFK_WORKTREE is not a directory"
isnum "${AFK_BUDGET_USD:-}" || die "AFK_BUDGET_USD must be a number"
: "${AFK_SESSION_USD:=}" "${AFK_TIMEOUT_MIN:=180}"
[ -z "$AFK_SESSION_USD" ] || isnum "$AFK_SESSION_USD" || die "AFK_SESSION_USD must be a number"
case $AFK_TIMEOUT_MIN in '' | *[!0-9]*) die "AFK_TIMEOUT_MIN must be whole minutes" ;; esac

LOG="$RUN/log"
log()  { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >> "$LOG"; }
ping() { log "ping: $1"; [ -z "${AFK_PING:-}" ] || sh -c "$AFK_PING" afk "$1" >/dev/null 2>&1 || log "ping failed"; }
nap()  { local t=0; while [ "$t" -lt "$1" ] && [ ! -f "$RUN/stop" ]; do sleep 10; t=$((t + 10)); done; }

# One loop per repo. Each session gets its own process group (set -m), so a
# kill reaches the tools it started too; the traps kill it with the loop.
if [ -f "$RUN/pid" ] && kill -0 "$(cat "$RUN/pid")" 2>/dev/null; then die "already running (pid $(cat "$RUN/pid"))"; fi
echo $$ > "$RUN/pid"
CHILD=
cleanup() { [ -z "$CHILD" ] || kill -TERM -- "-$CHILD" 2>/dev/null; chmod -R a-w "$FIX" 2>/dev/null; rm -f "$RUN/pid"; }
trap cleanup EXIT
trap 'log "loop killed"; exit 130' INT TERM HUP
rm -f "$RUN/stop"
set -m

# Limits: limits.json with <BRANCH> set to the default branch. Steps may not
# edit the run dir; the next session may (--allowedTools below). Absolute-path
# rules, written here, not by a model, into fixed/, which is then locked.
chmod -R u+w "$FIX" || die "cannot unlock $FIX"
BRANCH=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null) && BRANCH=${BRANCH#origin/}
[ -n "$BRANCH" ] || BRANCH=$(git config init.defaultBranch) || BRANCH=main
[ -n "$BRANCH" ] || BRANCH=main
# The config dir is protected wherever XDG_CONFIG_HOME puts it, not only at ~/.config/afk.
jq --arg b "$BRANCH" --arg c "$CONF" '.permissions.deny = [(.permissions.deny // [])[] | gsub("<BRANCH>"; $b)] + ["Edit(/\($c)/**)"]' \
  "$FIX/limits.json" > "$FIX/next-settings.json" || die "limits.json is not valid JSON"
jq --arg d "$RUN" '.permissions.deny += ["Edit(/\($d)/**)"]' \
  "$FIX/next-settings.json" > "$FIX/step-settings.json" || die "could not write step-settings.json"
chmod -R a-w "$FIX" || die "cannot lock $FIX"

# Every session may read the run dir and the machine config (profiles).
DIRS=(--add-dir "$RUN")
[ ! -d "$CONF" ] || DIRS+=(--add-dir "$CONF")
MCP=(--strict-mcp-config)
[ -z "${AFK_MCP_CONFIG:-}" ] || MCP+=(--mcp-config "$AFK_MCP_CONFIG")
MODE=()
[ -z "${AFK_MODE:-}" ] || MODE=(--permission-mode "$AFK_MODE")

NEXT_SCHEMA='{"type":"object","required":["verdict"],"properties":{"verdict":{"enum":["next","continue","done","parked"]},"prompt":{"type":"string"},"pings":{"type":"array","items":{"type":"string"}},"note":{"type":"string"}}}'
STEP_SCHEMA='{"type":"object","required":["status"],"properties":{"status":{"enum":["done","parked","failed"]},"reason":{"type":"string"},"one_way":{"type":"array","items":{"type":"string"}},"decided":{"type":"array","items":{"type":"string"}},"handoff":{"type":"string"}}}'

# Spend is kept in memory; `cost` holds each session's latest total, for resuming.
# A resumed session reports its whole conversation's total, so only the rise counts.
SPENT=0
[ -f "$RUN/cost" ] && SPENT=$(awk '{ t[$1] = $2 } END { for (s in t) n += t[s]; printf "%.4f", n + 0 }' "$RUN/cost")
LAST_SID= LAST_TOTAL=0

# session <id> <resume 0|1> <settings> <schema> <prompt> [claude args...]
# One headless session with a timeout, a budget cap and structured output.
# Sets RC (124 on timeout), OUT (the structured result as JSON) and TOTAL.
session() {
  local sid=$1 resume=$2 settings=$3 schema=$4 prompt=$5 cap waited=0 prev=0 id
  shift 5
  # Unset AFK_SESSION_USD: the session may spend what is left of the budget.
  cap=$(awk -v r="$(calc "$AFK_BUDGET_USD - $SPENT")" -v s="${AFK_SESSION_USD:-}" 'BEGIN { printf "%.2f", (s == "" || r < s ? r : s) }')
  if [ "$resume" = 1 ]; then id=(--resume "$sid"); prev=$LAST_TOTAL; else id=(--session-id "$sid"); fi
  rm -f "$RUN/out.json"
  (cd "$AFK_WORKTREE" && AFK_RUN=$RUN CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 exec claude -p "$prompt" \
    --output-format json --json-schema "$schema" --settings "$settings" "${DIRS[@]}" "${MCP[@]}" ${MODE[@]+"${MODE[@]}"} \
    --max-budget-usd "$cap" "${id[@]}" "$@" < /dev/null > "$RUN/out.json" 2>> "$RUN/stderr") &
  CHILD=$!
  while kill -0 "$CHILD" 2>/dev/null; do
    sleep 10; waited=$((waited + 10))
    if [ "$waited" -ge $((AFK_TIMEOUT_MIN * 60)) ]; then
      kill -TERM -- "-$CHILD" 2>/dev/null; sleep 30; kill -KILL -- "-$CHILD" 2>/dev/null
      wait "$CHILD" 2>/dev/null; CHILD=
      log "session timed out after ${AFK_TIMEOUT_MIN}m; charged its cap \$$cap"
      TOTAL=$(calc "$prev + $cap"); SPENT=$(calc "$SPENT + $cap"); echo "$sid $TOTAL" >> "$RUN/cost"
      RC=124 OUT='{}'; return
    fi
  done
  wait "$CHILD"; RC=$?; CHILD=
  TOTAL=$(jq -r '.total_cost_usd // empty' "$RUN/out.json" 2>/dev/null | tr -d '\r')
  if isnum "$TOTAL"; then
    SPENT=$(calc "$SPENT + $TOTAL - $prev")
  else
    log "session cost unknown; charged its cap \$$cap"
    TOTAL=$(calc "$prev + $cap"); SPENT=$(calc "$SPENT + $cap")
    [ "$RC" -ne 0 ] || RC=1
  fi
  echo "$sid $TOTAL" >> "$RUN/cost"
  OUT=$(jq -c '.structured_output // {}' "$RUN/out.json" 2>/dev/null | tr -d '\r')
  [ -n "$OUT" ] || OUT='{}'
}
field() { printf '%s' "$OUT" | jq -r "$1" | tr -d '\r'; }

delay=60 warned= same=0 last=
ping "afk: started. Status: tail $LOG"
while :; do
  if [ -f "$RUN/stop" ]; then log "stopped by stop file"; exit 0; fi
  if ! lt "$SPENT" "$AFK_BUDGET_USD"; then ping "afk: budget spent (\$$SPENT of \$$AFK_BUDGET_USD). Log: $LOG"; exit 0; fi

  session "$(uuid)" 0 "$FIX/next-settings.json" "$NEXT_SCHEMA" \
    "Read $SKILL_DIR/next.md and follow it. Run dir: $RUN. Spent \$$SPENT of the \$$AFK_BUDGET_USD budget." --allowedTools "Edit(/$RUN/**)" \
    ${AFK_NEXT_MODEL:+--model "$AFK_NEXT_MODEL"}
  verdict=$(field '.verdict // ""') prompt=$(field '.prompt // ""') note=$(field '.note // ""')
  while IFS= read -r m; do [ -z "$m" ] || ping "$m"; done < <(field '.pings[]?')

  case $verdict in
    done)   log "done"; ping "afk: done. $note"; exit 0 ;;
    parked) log "all parked"; ping "afk: waiting on you. $note"; exit 0 ;;
    next | continue)
      # The same step coming back without succeeding means the run is stuck.
      if [ "$prompt" = "$last" ]; then same=$((same + 1)); else same=1 last=$prompt; fi
      if [ "$same" -ge 3 ]; then ping "afk: stuck, this step came back 3 times: $prompt. Log: $LOG"; exit 1; fi
      if [ "$verdict" = continue ] && [ -n "$LAST_SID" ]; then
        sid=$LAST_SID resume=1
      else
        [ "$verdict" = next ] || log "nothing to continue; starting a fresh session"
        sid=$(uuid) resume=0
      fi
      log "$verdict: $prompt"
      session "$sid" "$resume" "$FIX/step-settings.json" "$STEP_SCHEMA" "$prompt" \
        --append-system-prompt-file "$SKILL_DIR/child.md"
      if [ "$RC" -eq 124 ]; then LAST_SID= LAST_TOTAL=0; else LAST_SID=$sid LAST_TOTAL=$TOTAL; fi
      status=$(field '.status // "none"')
      log "result: $status $(field '.reason // ""')"
      while IFS= read -r d; do [ -z "$d" ] || log "one-way: $d"; done < <(field '.one_way[]?')
      while IFS= read -r d; do [ -z "$d" ] || log "decided: $d"; done < <(field '.decided[]?')
      # A handoff has nowhere in the work to live: keep it for the brief.
      if [ -n "$(field '.handoff // ""')" ]; then
        h="$RUN/handoff/$(date -u +%Y%m%dT%H%M%SZ).md"; mkdir -p "$RUN/handoff"
        field '.handoff' > "$h"; log "handoff: $h"
      fi
      [ "$status" != done ] || same=0 last= ;;
    *) [ "$RC" -ne 0 ] || RC=1; log "next gave no verdict (exit $RC)" ;;
  esac

  if [ "$RC" -eq 0 ]; then delay=60 warned=; continue; fi
  log "failure (exit $RC); retrying in ${delay}s"
  if [ "$delay" -ge 3600 ] && [ -z "$warned" ]; then warned=1; ping "afk: failing repeatedly; retrying hourly. Log: $LOG"; fi
  nap "$delay"
  delay=$((delay * 2)); [ "$delay" -le 3600 ] || delay=3600
done
