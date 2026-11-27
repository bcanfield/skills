#!/usr/bin/env bash
# afk.sh: the /afk loop, for Claude Code. A fixed file: never hand-edit it.
# Judgement lives in next.md and child.md. The run's fixed inputs live in
# <run dir>/fixed, outside .git: kickoff copies this file, next.md, child.md,
# limits.json and the profile (as profile.md) there and writes run.md and env.
# The loop reads its rules (this script, next.md, child.md, the limits) into
# memory at launch, so a write to fixed/ mid-run changes nothing until a
# relaunch; fixed/ is also kept read-only, so a stray write fails.
#   bash afk.sh --where                                print the run dir and exit
#   <keep-awake prefix> bash <run dir>/fixed/afk.sh    run the loop, from the repo
set -u

main() {
# The loop's own awk and sort run in the C locale; sessions keep the human's.
HUMAN_LC_ALL=${LC_ALL-} HUMAN_LC_SET=${LC_ALL+1}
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
[ -z "$AFK_SESSION_USD" ] || { isnum "$AFK_SESSION_USD" && ! lt "$AFK_SESSION_USD" 0.01; } || die "AFK_SESSION_USD must be a number of at least 0.01"
case $AFK_TIMEOUT_MIN in '' | *[!0-9]* | 0) die "AFK_TIMEOUT_MIN must be whole minutes, at least 1" ;; esac

LOG="$RUN/log"
log()  { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >> "$LOG"; }
ping() { log "ping: $1"; [ -z "${AFK_PING:-}" ] || sh -c "$AFK_PING" afk "$1" >/dev/null 2>&1 || log "ping failed"; }
# Sleeps run in the background and are waited on, so Ctrl-C reaches the traps.
nap()  { local t=0; while [ "$t" -lt "$1" ] && [ ! -f "$RUN/stop" ]; do sleep 10 & wait $!; t=$((t + 10)); done; }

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

# Limits: limits.json with <BRANCH> set to the default branch, held in memory.
# Steps may not edit the run dir; the next session may (--allowedTools below).
BRANCH=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null) && BRANCH=${BRANCH#origin/}
[ -n "$BRANCH" ] || BRANCH=$(git ls-remote --symref origin HEAD 2>/dev/null | awk '/^ref:/ { sub("refs/heads/", "", $2); print $2; exit }')
[ -n "$BRANCH" ] || ! git remote get-url origin >/dev/null 2>&1 || die "cannot tell origin's default branch; run: git remote set-head origin --auto"
[ -n "$BRANCH" ] || BRANCH=$(git config init.defaultBranch) || BRANCH=main
[ -n "$BRANCH" ] || BRANCH=main
# The config dir is protected wherever XDG_CONFIG_HOME puts it.
NEXT_SETTINGS=$(jq -c --arg b "$BRANCH" --arg c "$CONF" '.permissions.deny = [(.permissions.deny // [])[] | gsub("<BRANCH>"; $b)] + ["Edit(/\($c)/**)"]' \
  "$FIX/limits.json") || die "limits.json is not valid JSON"
STEP_SETTINGS=$(printf '%s' "$NEXT_SETTINGS" | jq -c --arg d "$RUN" '.permissions.deny += ["Edit(/\($d)/**)"]') || die "could not build the step settings"
NEXT_MD=$(cat "$SKILL_DIR/next.md") && CHILD_MD=$(cat "$SKILL_DIR/child.md") || die "next.md and child.md must sit beside afk.sh"
chmod -R a-w "$FIX" || die "cannot lock $FIX"

# Every session may read the run dir and the machine config (profiles).
DIRS=(--add-dir "$RUN")
[ ! -d "$CONF" ] || DIRS+=(--add-dir "$CONF")
MCP=(--strict-mcp-config)
[ -z "${AFK_MCP_CONFIG:-}" ] || MCP+=(--mcp-config "$AFK_MCP_CONFIG")
MODE=()
[ -z "${AFK_MODE:-}" ] || MODE=(--permission-mode "$AFK_MODE")

NEXT_SCHEMA='{"type":"object","required":["verdict"],"properties":{"verdict":{"enum":["next","continue","wait","done","parked"]},"prompt":{"type":"string"},"minutes":{"type":"integer"},"pings":{"type":"array","items":{"type":"string"}},"note":{"type":"string"}}}'
STEP_SCHEMA='{"type":"object","required":["status"],"properties":{"status":{"enum":["done","parked","failed"]},"reason":{"type":"string"},"one_way":{"type":"array","items":{"type":"string"}},"decided":{"type":"array","items":{"type":"string"}},"handoff":{"type":"string"}}}'

# Spend: `cost` holds each session's latest total (the last line per session
# wins). A resumed session reports its whole conversation's total, so only the
# rise counts. A session is charged its cap when it starts, and its real total
# when it ends, so a loop killed mid-session resumes without forgetting it.
SPENT=0
[ -f "$RUN/cost" ] && SPENT=$(awk '{ t[$1] = $2 } END { for (s in t) n += t[s]; printf "%.4f", n + 0 }' "$RUN/cost")
# The step session to `continue`, kept in the log so it survives a relaunch.
LAST_SID= LAST_TOTAL=0
[ ! -f "$LOG" ] || read -r LAST_SID LAST_TOTAL < <(awk '$2 == "session:" { s = $3; t = $4 } END { print (s == "" ? "none" : s), t + 0 }' "$LOG")
[ "$LAST_SID" != none ] || LAST_SID= LAST_TOTAL=0
# Held back from every step, so the brief can always be written.
RESERVE=1

# The prompt a timed-out session is resumed with, once, to end its step.
WRAP_UP="Your time is up: the loop stopped your last turn. Start no new work. Stop anything you started that is still running, except a job your rules let outlive the session (your earlier shells are gone, so find it by process id or port), make sure what you finished is saved where the work keeps it, and return your result now. For a step, that is status failed unless its completion criterion is met or it left such a job running, with a reason saying what is done and what is left, so the next session can pick it up; if you were choosing the next step, return your choice."

# claude_run <seconds> <claude args...>: one headless claude, its output in
# out.json. Sets RC, 124 when it runs past <seconds> and is killed.
claude_run() {
  local limit=$1 waited=0
  shift
  rm -f "$RUN/out.json"
  (cd "$AFK_WORKTREE" && if [ -n "$HUMAN_LC_SET" ]; then export LC_ALL=$HUMAN_LC_ALL; else unset LC_ALL; fi &&
    AFK_RUN=$RUN CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 exec claude "$@" < /dev/null > "$RUN/out.json" 2>> "$RUN/stderr") &
  CHILD=$!
  while kill -0 "$CHILD" 2>/dev/null; do
    sleep 10 & wait $!; waited=$((waited + 10))
    if [ "$waited" -ge "$limit" ]; then
      kill -TERM -- "-$CHILD" 2>/dev/null; sleep 30 & wait $!; kill -KILL -- "-$CHILD" 2>/dev/null
      wait "$CHILD" 2>/dev/null; CHILD=
      RC=124; return
    fi
  done
  # Whatever the session left running in its process group goes with it.
  wait "$CHILD"; RC=$?; kill -TERM -- "-$CHILD" 2>/dev/null; CHILD=
}

# session <id> <resume 0|1> <cap> <settings> <schema> <prompt> [claude args...]
# One headless session with a timeout, a budget cap and structured output. A
# session that times out is resumed once to wrap up. Sets RC (124 if it timed
# out unwrapped), OUT (the structured result as JSON) and TOTAL.
session() {
  local sid=$1 resume=$2 cap=$3 settings=$4 schema=$5 prompt=$6 prev=0 id
  shift 6
  if [ "$resume" = 1 ]; then id=(--resume "$sid"); prev=$LAST_TOTAL; else id=(--session-id "$sid"); fi
  echo "$sid $(calc "$prev + $cap")" >> "$RUN/cost"
  local args=(--output-format json --json-schema "$schema" --settings "$settings" "${DIRS[@]}" "${MCP[@]}" ${MODE[@]+"${MODE[@]}"}
    --max-budget-usd "$cap")
  claude_run $((AFK_TIMEOUT_MIN * 60)) -p "$prompt" "${args[@]}" "${id[@]}" "$@"
  if [ "$RC" -eq 124 ]; then
    log "session timed out after ${AFK_TIMEOUT_MIN}m; resuming it to wrap up"
    claude_run 900 -p "$WRAP_UP" "${args[@]}" --resume "$sid" "$@"
    [ "$RC" -ne 124 ] || log "wrap-up timed out after 15m"
  fi
  TOTAL=$(jq -r '.total_cost_usd // empty' "$RUN/out.json" 2>/dev/null | tr -d '\r')
  # No result: Claude Code also keeps the session's running total in its
  # transcript, even when killed. The cap is the fallback if that's missing.
  if ! isnum "$TOTAL"; then
    [ "$RC" -ne 0 ] || RC=1
    TOTAL=$(find "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects" -maxdepth 2 -name "$sid.jsonl" \
      -exec jq -r 'select(.type == "cost-state") | .totalCostUSD' {} + 2>/dev/null | tail -n 1 | tr -d '\r')
    ! isnum "$TOTAL" || log "no result; session cost \$$TOTAL, from its transcript"
  fi
  if isnum "$TOTAL"; then
    SPENT=$(calc "$SPENT + $TOTAL - $prev")
  else
    log "session cost unknown; charged its cap \$$cap, an upper bound"
    TOTAL=$(calc "$prev + $cap"); SPENT=$(calc "$SPENT + $cap")
  fi
  echo "$sid $TOTAL" >> "$RUN/cost"
  OUT=$(jq -c '.structured_output // {}' "$RUN/out.json" 2>/dev/null | tr -d '\r')
  [ -n "$OUT" ] && [ "$RC" -ne 124 ] || OUT='{}'
}
field() { printf '%s' "$OUT" | jq -r "$1" | tr -d '\r'; }
left()  { calc "$AFK_BUDGET_USD - $SPENT"; }
# A step's cap: what is left after the reserve, and at most AFK_SESSION_USD.
stepcap() { awk -v r="$(calc "$(left) - $RESERVE")" -v s="${AFK_SESSION_USD:-}" 'BEGIN { printf "%.2f", (s == "" || r < s ? r : s) }'; }

next_pass() {
  session "$(uuid)" 0 "$1" "$NEXT_SETTINGS" "$NEXT_SCHEMA" \
    "$NEXT_MD

Run dir: $RUN. Spent \$$SPENT of the \$$AFK_BUDGET_USD budget. Sessions time out after ${AFK_TIMEOUT_MIN}m.$2" --allowedTools "Edit(/$RUN/**)" \
    ${AFK_NEXT_MODEL:+--model "$AFK_NEXT_MODEL"}
}

# Ending on budget or stuck, one last next pass writes the brief from the reserve.
# (A stop or a kill ends without one: the human chose to end it.)
finish() {
  local cap; cap=$(awk -v l="$(left)" 'BEGIN { printf "%.2f", l }')
  if lt 0.009 "$cap"; then
    next_pass "$cap" " The run is ending: $1. Write the brief, and return parked."
    while IFS= read -r m; do [ -z "$m" ] || ping "$m"; done < <(field '.pings[]?')
  else
    log "no budget left to write the brief"
  fi
  ping "afk: $1. Brief: $RUN/brief.md. Log: $LOG"; exit "$2"
}

delay=60 warned= same=0 last=
ping "afk: started. Status: tail $LOG"
while :; do
  if [ -f "$RUN/stop" ]; then log "stopped by stop file"; exit 0; fi
  if lt "$(stepcap)" 0.01; then finish "budget spent (\$$SPENT of \$$AFK_BUDGET_USD)" 0; fi

  # The next pass may not touch the reserve either.
  next_pass "$(awk -v l="$(left)" -v r="$RESERVE" 'BEGIN { printf "%.2f", l - r }')" ""
  verdict=$(field '.verdict // ""') prompt=$(field '.prompt // ""') note=$(field '.note // ""')
  while IFS= read -r m; do [ -z "$m" ] || ping "$m"; done < <(field '.pings[]?')

  case $verdict in
    done)   log "done"; ping "afk: done. $note"; exit 0 ;;
    parked) log "all parked"; ping "afk: waiting on you. $note"; exit 0 ;;
    # Waiting on a job the run started: sleep, then look again (1 to 240 minutes).
    wait)
      m=$(field '.minutes // 60'); case $m in '' | *[!0-9]*) m=60 ;; ????*) m=240 ;; esac
      [ "$m" -ge 1 ] || m=1; [ "$m" -le 240 ] || m=240
      log "wait ${m}m: $note"; nap $((m * 60)) ;;
    next | continue)
      # The same step failing again and again means the run is stuck.
      if [ "$prompt" = "$last" ]; then same=$((same + 1)); else same=1 last=$prompt; fi
      if [ "$same" -ge 3 ]; then finish "stuck: this step came back a third time after failing: $prompt" 1; fi
      if [ -f "$RUN/stop" ]; then log "stopped by stop file"; exit 0; fi
      cap=$(stepcap)
      if lt "$cap" 0.01; then finish "budget spent (\$$SPENT of \$$AFK_BUDGET_USD)" 0; fi
      if [ "$verdict" = continue ] && [ -n "$LAST_SID" ]; then
        sid=$LAST_SID resume=1
      else
        [ "$verdict" = next ] || log "nothing to continue; starting a fresh session"
        sid=$(uuid) resume=0
      fi
      log "$verdict: $prompt"
      session "$sid" "$resume" "$cap" "$STEP_SETTINGS" "$STEP_SCHEMA" "$prompt" \
        --append-system-prompt "$CHILD_MD"
      if [ "$RC" -eq 124 ]; then LAST_SID= LAST_TOTAL=0; log "session: none"; else LAST_SID=$sid LAST_TOTAL=$TOTAL; log "session: $sid $TOTAL"; fi
      status=$(field '.status // "none"')
      log "result: $status $(field '.reason // ""')"
      while IFS= read -r d; do [ -z "$d" ] || log "one-way: $d"; done < <(field '.one_way[]?')
      while IFS= read -r d; do [ -z "$d" ] || log "decided: $d"; done < <(field '.decided[]?')
      # A handoff has nowhere in the work to live: keep it for the brief.
      if [ -n "$(field '.handoff // ""')" ]; then
        h="$RUN/handoff/$(date -u +%Y%m%dT%H%M%SZ).md"; mkdir -p "$RUN/handoff"
        field '.handoff' > "$h"; log "handoff: $h"
      fi
      # Only failure counts toward stuck: a parked step moves the work on too.
      case $status in failed | none) ;; *) same=0 last= ;; esac ;;
    *) [ "$RC" -ne 0 ] || RC=1; log "next gave no verdict (exit $RC)" ;;
  esac

  if [ "$RC" -eq 0 ]; then delay=60 warned=; continue; fi
  log "failure (exit $RC); retrying in ${delay}s"
  if [ "$delay" -ge 3600 ] && [ -z "$warned" ]; then warned=1; ping "afk: failing repeatedly; retrying hourly. Log: $LOG"; fi
  nap "$delay"
  delay=$((delay * 2)); [ "$delay" -le 3600 ] || delay=3600
done
}
main "$@"; exit
