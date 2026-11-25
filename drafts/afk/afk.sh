#!/usr/bin/env bash
# afk.sh: the /afk loop, for Claude Code. A fixed file: never hand-edit it.
# Judgement lives in next.md and child.md; this run's settings in <git-common-dir>/afk/.
# Run it from the repo:   <keep-awake prefix> bash <skill-dir>/afk.sh
set -u
export LC_ALL=C

SKILL_DIR=$(cd "$(dirname "$0")" && pwd)
RUN="$(cd "$(git rev-parse --git-common-dir)" && pwd)/afk"
die()   { echo "afk: $*" >&2; exit 1; }
isnum() { case $1 in '' | *[!0-9.]* | *.*.*) return 1 ;; esac; }
calc()  { awk "BEGIN { printf \"%.4f\", $1 }"; }
lt()    { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a < b) }'; }
uuid()  { { uuidgen 2>/dev/null || cat /proc/sys/kernel/random/uuid; } | tr '[:upper:]' '[:lower:]'; }

command -v jq >/dev/null || die "jq is required"
[ -f "$RUN/env" ] && [ -f "$RUN/limits.json" ] || die "no run set up in $RUN; start one with /afk"
# shellcheck source=/dev/null
. "$RUN/env"
[ -d "${AFK_WORKTREE:-}" ] || die "AFK_WORKTREE is not a directory"
isnum "${AFK_BUDGET_USD:-}" || die "AFK_BUDGET_USD must be a number"
: "${AFK_SESSION_USD:=$(calc "$AFK_BUDGET_USD / 4")}" "${AFK_TIMEOUT_MIN:=180}"
isnum "$AFK_SESSION_USD" || die "AFK_SESSION_USD must be a number"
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
cleanup() { [ -z "$CHILD" ] || kill -TERM -- "-$CHILD" 2>/dev/null; rm -f "$RUN/pid"; }
trap cleanup EXIT
trap 'log "loop killed"; exit 130' INT TERM HUP
rm -f "$RUN/stop"
set -m

# Steps may not touch the run dir: an absolute-path rule, written here, not by a model.
jq --arg d "$RUN" '.permissions.deny = ((.permissions.deny // []) + ["Edit(/\($d)/**)", "Write(/\($d)/**)"])' \
  "$RUN/limits.json" > "$RUN/step-settings.json" || die "limits.json is not valid JSON"

MCP=(--strict-mcp-config)
[ -z "${AFK_MCP_CONFIG:-}" ] || MCP+=(--mcp-config "$AFK_MCP_CONFIG")
MODE=()
[ -z "${AFK_MODE:-}" ] || MODE=(--permission-mode "$AFK_MODE")

NEXT_SCHEMA='{"type":"object","required":["verdict"],"properties":{"verdict":{"enum":["next","continue","done","parked"]},"prompt":{"type":"string"},"pings":{"type":"array","items":{"type":"string"}},"note":{"type":"string"}}}'
STEP_SCHEMA='{"type":"object","required":["status"],"properties":{"status":{"enum":["done","parked","failed"]},"reason":{"type":"string"},"one_way":{"type":"array","items":{"type":"string"}}}}'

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
  cap=$(awk -v r="$(calc "$AFK_BUDGET_USD - $SPENT")" -v s="$AFK_SESSION_USD" 'BEGIN { printf "%.2f", (r < s ? r : s) }')
  if [ "$resume" = 1 ]; then id=(--resume "$sid"); prev=$LAST_TOTAL; else id=(--session-id "$sid"); fi
  rm -f "$RUN/out.json"
  (cd "$AFK_WORKTREE" && CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 exec claude -p "$prompt" \
    --output-format json --json-schema "$schema" --settings "$settings" "${MCP[@]}" ${MODE[@]+"${MODE[@]}"} \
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

  session "$(uuid)" 0 "$RUN/limits.json" "$NEXT_SCHEMA" \
    "Read $SKILL_DIR/next.md and follow it. Run dir: $RUN" ${AFK_NEXT_MODEL:+--model "$AFK_NEXT_MODEL"}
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
      session "$sid" "$resume" "$RUN/step-settings.json" "$STEP_SCHEMA" "$prompt" \
        --append-system-prompt-file "$SKILL_DIR/child.md"
      if [ "$RC" -eq 124 ]; then LAST_SID= LAST_TOTAL=0; else LAST_SID=$sid LAST_TOTAL=$TOTAL; fi
      status=$(field '.status // "none"')
      log "result: $status $(field '.reason // ""')"
      while IFS= read -r d; do [ -z "$d" ] || log "one-way: $d"; done < <(field '.one_way[]?')
      [ "$status" != done ] || same=0 last= ;;
    *) [ "$RC" -ne 0 ] || RC=1; log "next gave no verdict (exit $RC)" ;;
  esac

  if [ "$RC" -eq 0 ]; then delay=60 warned=; continue; fi
  log "failure (exit $RC); retrying in ${delay}s"
  if [ "$delay" -ge 3600 ] && [ -z "$warned" ]; then warned=1; ping "afk: failing repeatedly; retrying hourly. Log: $LOG"; fi
  nap "$delay"
  delay=$((delay * 2)); [ "$delay" -le 3600 ] || delay=3600
done
