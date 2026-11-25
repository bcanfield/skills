#!/usr/bin/env bash
# afk.sh: the /afk loop. A fixed file: never hand-edit it. Judgement lives in
# next.md; run settings live in .git/afk/. Run it from the repo:
#   <keep-awake prefix> bash <skill-dir>/afk.sh
set -u

SKILL_DIR=$(cd "$(dirname "$0")" && pwd)
RUN="$(cd "$(git rev-parse --git-common-dir)" && pwd)/afk"
[ -f "$RUN/env" ] || { echo "afk: no run set up in $RUN; start one with /afk" >&2; exit 1; }
# shellcheck source=/dev/null
. "$RUN/env"
: "${AFK_WORKTREE:?}" "${AFK_BUDGET_USD:?}" "${AFK_TIMEOUT_MIN:=180}"

LOG="$RUN/log"
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >> "$LOG"; }
ping() {
  log "ping: $1"
  if [ -n "${AFK_PING:-}" ]; then sh -c "$AFK_PING" afk "$1" >/dev/null 2>&1 || log "ping failed"; fi
}

# One loop per repo.
if [ -f "$RUN/pid" ] && kill -0 "$(cat "$RUN/pid")" 2>/dev/null; then
  echo "afk: already running (pid $(cat "$RUN/pid"))" >&2; exit 1
fi
echo $$ > "$RUN/pid"
trap 'rm -f "$RUN/pid"' EXIT
rm -f "$RUN/stop"

MCP=(--strict-mcp-config)
[ -n "${AFK_MCP_CONFIG:-}" ] && MCP+=(--mcp-config "$AFK_MCP_CONFIG")
MODE=()
[ -n "${AFK_MODE:-}" ] && MODE=(--permission-mode "$AFK_MODE")

spent()     { awk '{ s += $1 } END { printf "%.2f", s + 0 }' "$RUN/cost" 2>/dev/null || echo 0; }
remaining() { awk -v b="$AFK_BUDGET_USD" -v s="$(spent)" 'BEGIN { printf "%.2f", b - s }'; }

# claude_p <settings-file> <prompt> [args...]: one headless session with a
# timeout and a budget cap. Prints its result text; adds its cost to the tally.
# Returns 124 on timeout (state on disk decides what happened, not this exit).
claude_p() {
  local settings=$1 prompt=$2 out pid waited=0 rc
  shift 2
  out=$(mktemp)
  claude -p "$prompt" --output-format json --settings "$settings" "${MCP[@]}" ${MODE[@]+"${MODE[@]}"} \
    --max-budget-usd "$(remaining)" "$@" > "$out" 2>> "$RUN/stderr" &
  pid=$!
  while kill -0 "$pid" 2>/dev/null; do
    sleep 10; waited=$((waited + 10))
    if [ "$waited" -ge $((AFK_TIMEOUT_MIN * 60)) ]; then
      kill "$pid" 2>/dev/null; log "session timed out after ${AFK_TIMEOUT_MIN}m"
      wait "$pid" 2>/dev/null; rm -f "$out"; return 124
    fi
  done
  wait "$pid"; rc=$?
  jq -r '.total_cost_usd // 0' "$out" >> "$RUN/cost" 2>/dev/null
  jq -r '.session_id // empty' "$out" > "$RUN/session.new" 2>/dev/null
  jq -r '.result // ""' "$out" 2>/dev/null
  rm -f "$out"
  return "$rc"
}

preamble() {
  cat <<EOF

---
AFK RUN. Nobody is at the keyboard. Read $RUN/run.md first: it holds this run's mode, checkpoints and limits.
This session is one phase: the command above. Finish that command's own completion criterion, then stop. The next phase belongs to a fresh session.
At a human gate: in self mode, take your own recommended answer, record it where the suite records answers, tagged "(agent-decided)". The human delegated their side of every gate for this run, grilling included. In live mode, or at a checkpoint topic, a prototype reaction, or a step only a human can take, park: post the question where the suite tracks this work, prefixed "[afk]", and stop.
A one-way door (undoing it later costs more than redoing the work since) is decided and flagged: print a line "AFK-ONE-WAY: <decision>".
End with exactly one last line: AFK-RESULT: done|parked|failed <reason>
EOF
}

delay=60 strikes=0
log "loop started"
while :; do
  if [ -f "$RUN/stop" ]; then log "stopped by stop file"; exit 0; fi
  if awk -v r="$(remaining)" 'BEGIN { exit !(r <= 0) }'; then
    ping "afk: budget spent (\$$(spent)). Log: $LOG"; exit 0
  fi

  decision=$(claude_p "$RUN/next-settings.json" \
    "Read $SKILL_DIR/next.md and follow it. Run dir: $RUN" --model "${AFK_NEXT_MODEL:-sonnet}")
  rc=$?
  while IFS= read -r msg; do ping "$msg"; done < <(printf '%s\n' "$decision" | sed -n 's/^PING: //p')
  verdict=$(printf '%s\n' "$decision" | grep -E '^(NEXT|CONTINUE|DONE|PARKED):' | tail -n 1)

  case "$verdict" in
    NEXT:* | CONTINUE:*)
      # CONTINUE resumes the last child's session, for phases the suite wants
      # in one context window (a resumed session still expands a slash command).
      resume=()
      if [ "${verdict%%:*}" = CONTINUE ] && [ -s "$RUN/session" ]; then resume=(--resume "$(cat "$RUN/session")"); fi
      cmd=${verdict#*: }
      log "$(printf '%s' "${verdict%%:*}" | tr '[:upper:]' '[:lower:]'): $cmd"
      rm -f "$RUN/session.new"
      result=$(cd "$AFK_WORKTREE" && claude_p "$RUN/child-settings.json" "$cmd$(preamble)" ${resume[@]+"${resume[@]}"})
      rc=$?
      [ -s "$RUN/session.new" ] && mv "$RUN/session.new" "$RUN/session"
      while IFS= read -r line; do log "child: $line"; done < <(printf '%s\n' "$result" | grep '^AFK-')
      [ "$rc" -eq 124 ] && rc=0 ;;
    DONE:*)   log "done"; ping "afk: done. ${verdict#DONE: }"; exit 0 ;;
    PARKED:*) log "all parked"; ping "afk: waiting on you. ${verdict#PARKED: }"; exit 0 ;;
    *)        [ "$rc" -eq 124 ] || rc=1; log "next gave no verdict" ;;
  esac

  if [ "$rc" -eq 0 ]; then delay=60 strikes=0; continue; fi
  log "failure (exit $rc); retrying in ${delay}s"
  [ "$delay" -ge 3600 ] && strikes=$((strikes + 1))
  if [ "$strikes" -ge 3 ]; then ping "afk: failing repeatedly, stopped. Log: $LOG"; exit 1; fi
  sleep "$delay"
  delay=$((delay * 2)); [ "$delay" -gt 3600 ] && delay=3600
done
