# afk: design decisions (2026-11-27)

Decided by the agent on the human's delegation ("do 1-3 autonomously"); each is open to the human's veto. Sources: [harness-research.md](harness-research.md), [superpowers-research.md](superpowers-research.md), the audit of `drafts/afk` at `6fa07db`, Matt's `chief-of-staff`, `loop-me`, `claude-handoff`, `writing-for-agents`, `SCOPE.md`.

## What afk is

The **chief of staff** for a run nobody is watching. It owns only what no suite owns: keeping the suite moving while the human is away, inside a budget, stopping at the human's checkpoints, and handing back a **brief**. Everything else (what to build next, how, where state lives, review, landing mechanics) belongs to the **suite**, read at runtime from the suite's own files.

## Decisions

1. **Host: one orchestrator session, not a shell loop.** Launch `claude -p "/loop <orchestrator prompt>" --max-budget-usd <budget> --permission-mode auto` under nohup + keep-awake. `-p` stays alive across self-paced `/loop` wakeups and `--max-budget-usd` caps the whole run, subagents included (harness-research, Verdict). `claude --bg` is rejected: no budget cap, and auto mode falls back to prompting. Each step runs in a fresh subagent, which gives the fresh context the shell loop existed for. `afk.sh` is deleted (git history keeps it as the fallback if the trial fails).
   - Accepted losses: per-step wall-clock timeout, crash recovery (relaunching resumes from the suite's state, because state lives in the work), deterministic pacing (the orchestrator must reschedule; it ends the loop on done or all-parked).
   - Long steps: set `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0` on the launch line so waits on background subagents don't cut off at 10 minutes.
   - Nested subagents: also set `CLAUDE_CODE_FORK_SUBAGENT=0`, so `-p` subagents get fresh contexts and wait for their own subagents (changelog); step subagents still run theirs in the foreground, since a `-p` subagent waits only for foreground nested ones.
   - Launch wrapper: a `sh -c` around `claude -p --output-format json` records its pid, appends exit status and `total_cost_usd` to `.afk/exits`, and pings, so a dead session still reports. A relaunch gets a fresh `--max-budget-usd`, set to what's left.
   - Deadline: kickoff asks a wall-clock deadline beside the budget. Parks don't end the run: the orchestrator rechecks for answers up to hourly and ends when only parks remain and the deadline has passed (or on `.afk/stop`).
   - Unproven until a trial run: that `/loop` expands in `-p` with this prompt, that `--worktree`/`-w` works with `-p`. The trial is step 4 of the plan, not part of this rewrite.
2. **No limits file.** Guardrails are the human's own settings and the harness's (auto mode), and branch protection on the remote is the hard guarantee: kickoff tells the human once. Landing is a `run.md` setting, `pr` (a PR into the base, unmerged) or `branch`, run as the last unit through the suite's landing pointer; it is an instruction, not a deny list. Same reasoning as Matt's `.out-of-scope/subagent-recursion.md`: a limit in one skill's prose covers only that skill; the harness and the user's settings cover everything.
3. **State lives in the work; no private run dir, no locking.** The suite's own state (tracker, ledger, plan files, git) is the source of truth for progress. afk keeps one plain file, `.afk/run.md` in the run's worktree, excluded through `.git/info/exclude`: the run's settings (written at kickoff), a `## Parked` list, and the decisions log. The brief is `.afk/brief.md` beside it. No `fixed/`, no `chmod`, no Edit deny rules, no `--add-dir`, no `handoff` field (a finished piece with no home goes in the brief). Parked questions go on the suite's own park channel where it has one (a tracker comment), else under `## Parked` in `run.md`.
4. **No shipped suite profiles.** The seam to a suite is five questions, answered at kickoff by reading the suite's entry skills on disk (router or bootstrap skill, then what it names), and recorded in `run.md` as **pointers**, never copies:
   - **next unit**: how to find the next piece of work from the state (Matt: first open, unblocked, unclaimed ticket / the `ask-matt` flow; superpowers: first plan task with no `complete` ledger line);
   - **step**: the skill to run on it;
   - **human gates**: which steps need a human (Matt: HITL tickets, `/prototype` reactions, credentials; superpowers: its `HARD-GATE`, four named stops, the finishing menu);
   - **done signal**: per unit and overall;
   - **landing**: the suite's final review and finishing step.
   Two adapters (Matt, superpowers) make this a real seam. `profiles/matt.md` is deleted; the worked examples above live in this design note, not in the skill.
5. **The human's front gate is done live, at kickoff.** Both suites gate design approval on a live human (Matt's HITL grilling, superpowers' `HARD-GATE`). The human is present at kickoff, so kickoff runs the suite's planning front (grilling, brainstorming, spec, plan) with them, and the unattended run starts from approved state. Mid-run human gates **park**: skip that unit, keep working the rest, ping. Where the suite honours a declared preference (superpowers' execution method, worktree consent, Matt's landing), kickoff pre-answers it in `run.md` instead of parking. **Self-answering** a human gate is an explicit opt-in at kickoff (the human may want a goal-to-PR run with no planning session); then every self-answer is tagged "(agent-decided)" where the suite records answers.
6. **Dropped branches.** Plain mode (no suite), the other-harness launcher, and the machine-level `~/.config/afk/env` file. Budget and ping are asked at each kickoff and written into `run.md`. First-time setup no longer exists as a phase.
7. **Kept, because no suite owns them:** checkpoints (always park), one-way doors (decided, listed in the brief), behaviour evidence linked where the human will open it, the `[afk]` mark on anything written to a park channel, nothing left running after a step, the identity preflight (a real failure in an earlier run), the brief's shape (first line is the one thing to do next).
8. **Environment changes** follow chief-of-staff's strategic track: the orchestrator may run the suite's retro step and lists suggestions in the brief; it applies them only if kickoff said so.

## File layout after the rewrite

Split by sequence, each across a real context boundary (`writing-for-agents`, "When to split"):

- `SKILL.md`: kickoff, live with the human. Ends at the launch line and the controls.
- `orchestrator.md`: the `/loop` prompt for the unattended session: one pass = read `run.md` and the suite's state, collect answers to parked items, check done, choose the next unit, dispatch it to a subagent pointed at `step.md`, record the result, then reschedule or end with the brief.
- `step.md`: what every step subagent reads first (nobody at the keyboard, gates park or follow `run.md`, evidence, `[afk]`, one-way doors, nothing left running, the result shape).

## Glossary

- **Run**: one unattended pursuit of a goal, from launch to brief.
- **Suite**: the skill set the run drives (Matt's, superpowers).
- **Orchestrator**: the single long-lived session; decides, never builds.
- **Step**: one unit of the suite's work, run by one subagent with a fresh context.
- **Park**: set a unit aside for the human and keep going on the rest. Matt's HITL is the suite-side name for the same thing.
- **Checkpoint**: a stop the human declares at kickoff; always parks.
- **Brief**: what the human reads on return; decision-ready, links not pastes (`loop-me`).
