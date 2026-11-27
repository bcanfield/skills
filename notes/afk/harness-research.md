# Can the harness run afk by itself? (Claude Code 2.1.332, researched 2026-11-27)

Sources: `claude --help` and subcommand help on this machine (v2.1.332), the local changelog at
`~/.claude/cache/changelog.md` (cited as `CL <version>`), and the official docs at
`https://code.claude.com/docs/en/<page>.md` (cited by page name and section). No sessions were started.

## Verdict

**Yes, partly. One long-lived orchestrator session can now replace the shell loop, but only as a
`claude -p` run, not as a `claude --bg` session, and it gives up some of the guarantees the loop has.**

- **The workable shape** is `claude -p "/loop <orchestrator prompt>" --max-budget-usd N --permission-mode auto`
  (or `/goal <done test>`), launched under `nohup`/`caffeinate`. A `-p` run stays alive while a
  self-paced `/loop` wakeup is pending, "even past the 10-minute cap", until the loop ends
  (headless, "Background tasks at exit"). `/goal` in `-p` "runs the loop to completion in a single
  invocation" (goal, "Run non-interactively"). `--max-budget-usd` counts subagent spend and stops
  running background subagents at the cap (cli-reference). In `-p`, auto mode's repeated-block
  fallback doesn't stall the run (permission-modes, "Repeated-block thresholds").
- **`claude --bg` is the wrong host for an unattended run.** It survives with no terminal and can be
  attached or resumed. But `--max-budget-usd` is "print mode only", so there is **no spend cap**. In
  auto mode, 3 blocks in a row or 20 in total switch it back to prompting, so it sits in "Needs
  input" until a human answers, unless `permissions.denyInsteadOfPrompting` is set. A self-paced
  loop also dies if its wakeup comes due while the process is down.
- **What a single session gives up compared with afk.sh:**
  1. A fresh context per step. One conversation grows and auto-compacts, and older detail survives
     only as a summary. Subagents get fresh contexts, which is the point of the chief-of-staff
     shape, but the orchestrator itself doesn't.
  2. A hard wall-clock timeout per step. There is no documented session timeout.
  3. The budget is per process. `--resume` doesn't carry totals into the cap.
  4. Robustness to a crash. When the shell loop's child dies, the loop starts the next step. When
     the orchestrator dies, the run is over.
  5. Deterministic control flow in bash. Waiting and pacing become the model's decision
     (ScheduleWakeup, 1 minute to 1 hour), and a turn that forgets to reschedule ends the loop.
  6. Long single steps. Background shell commands in `-p` stop after 10 minutes by default (2
     hours maximum, raisable with an environment variable), and an idle wait on background
     subagents stops after 10 minutes unless `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0` is set.

## 1. `claude --bg` (background sessions, `claude agents`)

- **What it is.** "Start the session in the background and return immediately. Prints the id that
  `claude attach`, `logs`, `stop` and `rm` take; `claude agents` lists them" (`claude --help`). Each
  background session is "a full Claude Code conversation that keeps running without a terminal
  attached" (agent-view, intro). A separate supervisor process hosts them, so "you can close agent
  view, close your shell" (agent-view, "Read session state"; "The supervisor process"). Agent view
  is a research preview (agent-view, note).
- **Many turns with no human present.** A background session is an *interactive* session with no
  terminal. A turn ends and the session then waits for input, like any interactive session. Nothing
  starts a new turn unless something wakes it:
  - Background subagent or command completions arrive as new turns (sub-agents, "Tools,
    permissions, and results of background subagents": results "reach Claude as a completion
    notification in a later turn").
  - `/loop` and CronCreate tasks fire "between your turns" (scheduled-tasks, "How session-scoped
    scheduled tasks run"). Backgrounding carries `/loop` tasks over (scheduled-tasks, Limitations).
  - `/goal` starts the next turn after each turn, and in an interactive session also runs idle
    check-ins, capped at three between prompts (goal, "Background work defers evaluation").
- **Process lifetime.** The process keeps running while it is working, paused on a prompt, or has a
  running subagent, workflow, monitor or pending `/loop` wakeup. When it is finished or waiting and
  unattached for about an hour, the supervisor stops it, and it resumes on the next attach or reply.
  `Ctrl+T` pins it (agent-view, "The supervisor process"). Sessions with a pending wakeup "are now
  left running through updates and low memory" (CL 2.1.290).
- **Ending.** States: Completed, Failed, Stopped, Idle, Needs input (agent-view, "Read session
  state"). `claude stop <id>` stops it and keeps the conversation. `claude rm <id>` removes it from
  the list and deletes its worktree (`claude stop --help`, `claude rm --help`). A machine shutdown
  stops sessions, and they come back as failed or stopped (agent-view, "Sessions show as failed or
  stopped after shutdown"). The docs give no maximum duration: **UNCONFIRMED** that any wall-clock
  cap exists.
- **Resume and attach.** `claude attach <id|name>`, `claude logs <id|name>`, `claude respawn <id>`
  (help output). `claude --resume <uuid> --bg "<prompt>"` continues a session in the background
  under the same ID (`claude --help`; agent-view, "Dispatch an agent from your shell").
- **Flags.** `--bg` takes the normal top-level flags. The docs list as carried through to the
  background session: `--mcp-config`, `--strict-mcp-config`, `--settings`, `--setting-sources`,
  `--add-dir`, `--plugin-dir`, `--fallback-model`, `--allow-dangerously-skip-permissions`
  (agent-view, "What carries over when you background"). `--agent`, `--name`, `--resume` and
  `--fork-session` are documented with `--bg` (agent-view). Permission mode, model and effort
  persist across supervisor restarts (agent-view, "What persists across restarts"). `claude agents`
  accepts `--permission-mode`, `--model`, `--effort`, `--agent`, `--add-dir`, `--settings`,
  `--mcp-config`, `--restricted` and `--dangerously-skip-permissions` as dispatch defaults
  (`claude agents --help`).
  - **Not accepted:** `-p`/`--print`, which is rejected up front (agent-view; CL 2.1.198).
    `--max-budget-usd`, `--max-turns` and `--permission-prompts` are "print mode only"
    (cli-reference; `claude --help`), so a `--bg` session has **no budget cap**.
  - **UNCONFIRMED:** that `--permission-mode` and `--model` passed directly with `claude --bg`
    (rather than via `claude agents`) apply. The `--dangerously-skip-permissions` row in
    cli-reference says the mode "persists" for `--bg` sessions, which implies they do.
- **Caveats that matter for afk:**
  - **macOS protected folders.** "Background sessions can't read Desktop, Documents, or Downloads on
    macOS" until the background host is granted access in Privacy & Security (agent-view,
    Troubleshooting). These repos live under `~/Documents/Git`.
  - **Workspace trust.** `--bg` from a script in an untrusted directory exits with
    `Workspace not trusted` (agent-view).
  - **Bypass mode.** Bypass is honoured only if `skipDangerousModePermissionPrompt` is in
    `~/.claude/settings.json` or managed settings (permission-modes, "Bypass permissions ignored in
    a background session").

## 2. `claude -p` (print/headless)

- **Not strictly one turn.** `-p` stays open after its final turn for background commands,
  subagents, workflows, Monitor watches and pending `/loop` wakeups, and takes more turns as their
  results arrive. "When background work starts another turn, the run prints each turn's result"
  (headless, "Background tasks at exit"). `/goal` in `-p` runs many turns in one invocation (goal).
  `--max-turns` limits agentic turns, with no limit by default (cli-reference).
- **`CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`.** "Ceiling in milliseconds on idle waiting for
  background work, such as subagents and workflows, after the final turn in non-interactive mode
  ... Idle waiting starts over each time Claude takes a turn to handle a background result. Default:
  600000 ... A running background command that the main conversation started holds the run open
  past it. Set to `0` to wait indefinitely" (env-vars). When the cap is hit, Claude Code "stops
  whatever is still running ... and drops its partial result" (headless).
- **Do background subagents and commands finish before exit?**
  - Subagents and workflows: they are waited for until each finishes or the ceiling ends the wait
    (headless).
  - The main conversation's background commands: they are waited for until exit or their time
    limit, and Claude then takes one more turn (headless; fixed in CL 2.1.292).
  - Monitor watches: they are waited for until the watch times out (5 minutes by default) or the
    ceiling ends the wait (headless).
  - Pending self-paced `/loop` wakeups: when the prompt is passed as text, "the run waits for each
    wakeup to fire and runs its iteration until the loop ends, even past the 10-minute cap"
    (headless).
  - Not waited for: MCP tasks, and MCP calls that were auto-backgrounded (headless).
  - Background command time limit in `-p`: 10 minutes by default, 2 hours maximum, raised with
    `BASH_DEFAULT_TIMEOUT_MS` and `BASH_MAX_TIMEOUT_MS` (tools-reference, "Time limit for background
    commands").
  - Background subagents are the default. "Claude can wait" in `-p` (sub-agents, "Which subagents
    run in the background"). With `CLAUDE_CODE_FORK_SUBAGENT=0`, a background subagent and the
    subagents it waits for share one 10-minute wait (CL 2.1.328).
- **Budget hit.** At the `--max-budget-usd` cap, Claude Code "stops the remaining background work
  instead of waiting" (headless).

## 3. `/loop` (dynamic, ScheduleWakeup), CronCreate, `/schedule`/RemoteTrigger

- **Self-paced `/loop`.** After each iteration Claude "picks a delay between one minute and one
  hour". It ends via `ScheduleWakeup stop: true`, or when an iteration ends without scheduling the
  next one (scheduled-tasks, "Let Claude choose the interval"; "Stop a loop"; tools-reference
  `ScheduleWakeup`). Before 2.1.319 a fallback wakeup was scheduled; `CLAUDE_CODE_LOOP_KEEPALIVE=1`
  restores one extra iteration in interactive sessions (CL 2.1.319; env-vars).
- **Maximum duration.** A loop and recurring tasks expire 30 days after they start; it was 7 days
  before v2.1.330 (scheduled-tasks, "Recurring task expiry"; CL 2.1.330). A session holds at most 50
  scheduled tasks. CronCreate takes 5-field cron at 1-minute granularity, with jitter of up to half
  the interval and at most 30 minutes (scheduled-tasks, "Jitter").
- **Does it need the terminal open?** It needs the *process* running and idle. "Closing the terminal
  or letting the session exit stops them firing", but a background session "keeps running without
  a terminal" (scheduled-tasks, Limitations). A `-p` process under `nohup` also qualifies
  (headless). There is no catch-up for missed fires. In a background session, a self-paced loop
  stops if its wakeup comes due while the process is down, for example after a crash (Limitations).
  A self-paced loop is not restored on `--resume`.
- **Skills under a scheduled fire.** A fire runs only model-invocable skills. Skills with
  `disable-model-invocation: true` arrive as plain text (scheduled-tasks). Scheduled tasks ask
  before running a skill that declares `allowed-tools` or hooks, unless `Skill(name)` is in
  `permissions.allow` (CL 2.1.325). This matters if the suite's steps are user-invoked
  skills.
- **`/schedule` and RemoteTrigger (cloud scheduled tasks).** These run in the cloud on a fresh clone,
  with no local files, a minimum interval of 1 hour, and auto mode by default (scheduled-tasks,
  "Compare scheduling options"; tools-reference `RemoteTrigger`). They don't fit a run in a local
  worktree. Desktop scheduled tasks are local but need the Desktop app (scheduled-tasks).

## 4. Budget and limits

- **`--max-budget-usd`.** "Stop the run once estimated spend on API calls reaches this amount
  (print mode only) ... Spend from subagents counts toward the cap. Spend can pass the cap ... When
  you return to a conversation with `--continue` or `--resume`, totals restored from earlier runs
  don't count toward it. Once spend reaches the cap, spawning another subagent fails with
  `Budget limit reached`, and Claude Code stops background subagents that are still running"
  (cli-reference; CL 2.1.217). The cap covers **one process invocation**, across all of its turns.
  It isn't per turn, and it doesn't carry across resumes. It is based on a client-side estimate.
  The docs list no equivalent for interactive or `--bg` sessions. Subscription spend limits on
  claude.ai are account-level (costs).
- **Session timeout.** No documented wall-clock timeout for `-p` or `--bg` sessions:
  **UNCONFIRMED**. The documented limits are the `-p` idle-wait ceiling, background command time
  limits, the 30-day loop expiry, the 20 concurrent subagents limit (configurable) and a subagent
  nesting depth of 3 (sub-agents, "Concurrent subagent limit"; "Let subagents spawn their own
  subagents").
- **Usage limits.** Interactive sessions on a claude.ai login wait for a usage limit to reset and
  then continue on their own (interactive-mode, "Wait for a usage limit to reset"). **UNCONFIRMED**
  whether `--bg` sessions or `-p` runs do the same.
- **Deny rules and subagents.**
  - Deny rules resolve first in the decision order for every action, auto mode included
    (permission-modes, "How the classifier evaluates actions").
  - Under auto mode the classifier checks a subagent at spawn, on each action "with the same block
    and allow rules", and on its final report. The subagent's `permissionMode` frontmatter is
    ignored (permission-modes, "How auto mode handles subagents"; sub-agents, "Permission modes").
  - Under bypass and acceptEdits the subagent inherits the parent's mode (sub-agents).
  - Background subagents surface their prompts in the main session (sub-agents).
  - **UNCONFIRMED:** an explicit statement that `--settings` deny rules apply inside subagents. It
    is implied by the single decision order.
- **Unattended prompting.** Auto mode pauses after 3 blocks in a row or 20 in total and resumes
  prompting. The thresholds aren't configurable. In `-p` without a prompt tool, "the action doesn't
  run and Claude keeps working" (permission-modes). For non-`-p` sessions,
  `permissions.denyInsteadOfPrompting: true` (user, managed or `--settings` scope, v2.1.319+)
  denies instead of prompting, and covers subagents. It also removes `AskUserQuestion` and the
  plan-mode tools (settings-reference). In `-p`, `--permission-prompts none` does the same for one
  run (headless; `claude --help`).

## 5. Notifications to an away human

- **PushNotification tool.** It sends a desktop notification from a local session, and a phone push
  only with Remote Control or in a cloud session (tools-reference). Mobile push needs Remote Control
  active and the `/config` push toggles (remote-control, "Mobile push notifications").
  **UNCONFIRMED** whether a `-p` or `--bg` session has Remote Control. One changelog fix mentions
  PushNotification in "a headless run, such as a scheduled one" (CL 2.1.331), so the
  tool is reachable there, but delivery is not confirmed.
- **Hooks.**
  - The `Notification` hook types include `permission_prompt`, `idle_prompt`, `agent_needs_input`
    and `agent_completed`. The `agent_*` types fire **only while agent view is open in a terminal**
    (hooks, Notification).
  - Stop and SubagentStop hooks fire at each turn end. Their input carries
    `last_assistant_message`, `background_tasks` and `session_crons`, to tell "done" from "paused
    waiting for background work" (hooks, "Stop input").
  - A Stop hook running the existing `AFK_PING` command is the dependable channel from either
    session type.
  - **UNCONFIRMED** whether `idle_prompt` and `permission_prompt` fire with no terminal attached.

## 6. Context growth over many hours

- **Auto-compaction.** The main conversation and subagents both auto-compact. The window is set
  with `--autocompact`, `autoCompactWindow`, `CLAUDE_CODE_AUTO_COMPACT_WINDOW` or the subagent
  `autoCompactWindow` frontmatter (model-config, "Context window and auto-compaction"; sub-agents,
  "Auto-compaction").
- **What survives compaction.**
  - Re-injected from disk: CLAUDE.md, auto memory and skill descriptions.
  - Invoked skill bodies come back capped at 5,000 tokens each and 25,000 in total, oldest dropped
    first.
  - Up to five recent files are re-read.
  - Background subagents and commands keep running.
  - SessionStart hooks with the `compact` source can re-inject state.
  (context-window, "What survives compaction".)
  - So an orchestrator skill must keep its key rules at the top of `SKILL.md` or in a
    `SessionStart(compact)` hook, and keep durable state in files.
- **Thrashing.** "Autocompact is thrashing" stops retries when a large tool output keeps refilling
  the context (troubleshooting). A context overflow that compaction can't clear also clears a
  `/goal` (goal).
- **Long runs.** Nothing in the docs addresses running one session for many hours beyond these
  mechanisms, the 30-day loop expiry, and the `/goal` check-in back-off (30, 60, then 120 minutes,
  set with `CLAUDE_CODE_GOAL_CHECKIN_MINUTES`). **UNCONFIRMED:** any documented guidance on
  reliability or limits for sessions lasting many hours.
