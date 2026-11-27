# Claude Code

Researched on Claude Code 2.1.332; recheck any line your `--help` contradicts. Read the *unproven* items back first: the tracer run settles them.

- **Host:** `claude -p "/loop <prompt>"`, launched from inside the worktree under `nohup` and keep-awake (`caffeinate -i` on macOS, `systemd-inhibit` on Linux). `--bg` has no budget cap and falls back to prompting after repeated blocks; `/schedule` runs on a cloud clone without the worktree. *Unproven:* that `/loop` expands in `-p`, and that `-w` works with `-p` (hence launching from inside).
- **Fresh context:** `CLAUDE_CODE_FORK_SUBAGENT=0`. A skill declaring `allowed-tools` or hooks needs `Skill(<name>)` in `permissions.allow` under a `/loop` fire.
- **Waits:** `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0`, or an idle wait on background work ends at 10 minutes and drops its results. A `-p` subagent waits only for its foreground subagents, so steps run theirs in the foreground, several in one message to run them side by side. Background shell commands stop at 10 minutes, so a long job is `nohup`'d and checked by pid.
- **Spend:** `--max-budget-usd` counts subagents, is a client-side estimate, and covers one process: a relaunch gets only what is left. Each turn prints a result, so a run's spend is its last `total_cost_usd`; a killed run's last result undercounts or is missing, so the wrapper reads its transcript's last `cost-state` record instead. On resume, a session in `.afk/sessions` with no `exits` line (the wrapper died too) is charged the same way, by the launch script's `t=` lookup with its id.
- **Deadline:** no session timeout exists, and macOS has no `timeout`; the wrapper's `sleep; kill` is the watchdog, killing the whole process group, once `ps` still shows this session's id in its command line, at the deadline plus 30 minutes' grace, so a pass in flight can finish its brief.
- **Blocked actions:** `--permission-mode auto`; in `-p` a blocked action is skipped and work continues.
- **Ping:** `PushNotification` delivery is unproven in `-p`; use `.afk/ping`.
- **Launch**, from the worktree, with the prompt in `.afk/prompt` (so the shell expands nothing in it), `jq` installed, and the arguments budget (USD) and seconds to the deadline plus grace. Hard stop: `kill -- -"$(cat .afk/pid)"`.

```sh
CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 CLAUDE_CODE_FORK_SUBAGENT=0 nohup <keep-awake> sh -c 'set -m; i=$(uuidgen | tr A-Z a-z); echo "$i" >> .afk/sessions
claude -p "/loop $(cat .afk/prompt)" --session-id "$i" --max-budget-usd "$1" --permission-mode auto --output-format json < /dev/null > .afk/last.json 2>> .afk/err.log & p=$!
echo $p > .afk/pid; (sleep "$2"; ps -o command= -p $p | grep -q -- "$i" && kill -- -$p) 2>/dev/null & w=$!
wait $p; s=$?; kill -- -$w 2>/dev/null
c=$(jq -rs "map(.total_cost_usd? // empty) | last // empty" .afk/last.json 2>/dev/null)
t=$(find "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects" -maxdepth 2 -name "$i.jsonl" -exec jq -r "select(.type == \"cost-state\") | .totalCostUSD" {} + 2>/dev/null | tail -n 1); [ "$s" -eq 0 ] && [ -n "$c" ] || c=${t:-$c}
echo "$(date) session $i exit $s cost $c" >> .afk/exits
sh .afk/ping "afk exited $s, cost $c USD. Brief: $PWD/.afk/brief.md"' afk "<budget>" "<seconds>" > /dev/null 2>&1 &
```
