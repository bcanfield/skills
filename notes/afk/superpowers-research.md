# Superpowers research (for the afk skill)

Source: `github.com/obra/superpowers`, shallow clone of main at commit `22f0b46` (2026-11-03), `.claude-plugin/plugin.json` version **7.0.2**. Read only; no scripts run. Not installed locally under `~/.claude/plugins` (only mattpocock-skills, rust-analyzer-lsp, codex). All paths below are relative to the repo root. Matt's suite read from `~/.claude/plugins/cache/claude-plugins-official/mattpocock-skills/1.3.1/skills/engineering/`.

## 1. Entry point / router

- There is no router skill and no menu. Routing is a hard-rule bootstrap plus per-skill `description` triggers.
- `hooks/hooks.json`: a `SessionStart` hook, matcher `startup|clear|compact`, runs `hooks/session-start`. That script reads `skills/using-superpowers/SKILL.md` and injects it whole as `additionalContext` wrapped in `<EXTREMELY_IMPORTANT>You have superpowers...`. It re-fires on `clear` and `compact`, so the rule survives context loss.
- `skills/using-superpowers/SKILL.md` is the router. Rule: if there is even a 1% chance a skill applies, invoke it BEFORE any response, including clarifying questions. Announce "Using [skill] to [purpose]", and make a todo per checklist item. Priority is process skills first (brainstorming, systematic-debugging), then implementation skills. It has a `<SUBAGENT-STOP>` line so dispatched subagents ignore it. Hard-wired mappings: "Let's build X" goes to `brainstorming`; "Fix this bug" goes to `systematic-debugging`; entering plan mode requires brainstorming first.
- Beyond that, selection is the model matching the situation against each skill's `description` frontmatter ("Use when ..."). All skills are model-invoked (no `disable-model-invocation`).
- Per-harness tool notes in `skills/using-superpowers/references/*-tools.md`. The Claude Code one (`claude-code-tools.md`) describes an opt-in "one orchestrator subagent runs the whole SDD loop" mode.
- Skills hand off by name in prose ("REQUIRED SUB-SKILL: Use superpowers:X"), plus Graphviz `digraph` blocks in the executor skills.

## 2. Main flow, idea to merged code

```
brainstorming -> writing-plans -> (choose executor) -> subagent-driven-development | executing-plans
                                                              |
        using-git-worktrees (setup)  ... test-driven-development, systematic-debugging, verification-before-completion (inside tasks)
                                                              |
                         requesting-code-review (final whole-branch reviewer) -> finishing-a-development-branch
```

1. `skills/brainstorming/SKILL.md`: conversation to find what the human wants. Order is fixed: lay out approaches (own message), human picks, write design doc, human approves doc, then invoke `writing-plans` "and no other skill". Doc goes to `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`, committed. A "builder check" fresh subagent (`brainstorming/builder-check-prompt.md`) reads a full design before the human sees it; a small change gets a short design. Escape hatches: quick clear tasks are just done; a human can "opt out of the questions"; a throwaway spike is allowed.
2. `skills/writing-plans/SKILL.md`: plan to `docs/superpowers/plans/YYYY-MM-DD-<feature>.md`. Mandated header (Goal, Architecture, Tech Stack, **Spec:** path, Global Constraints, Review Focus), then `### Task N:` blocks with Files, Interfaces (Consumes/Produces), and `- [ ]` TDD steps each with an `Expected:` line. Self-review (inline, no subagent). Ends with an execution handoff asking the human to review the plan and pick Subagent-driven or Native (executing-plans), with a recommendation.
3. `skills/subagent-driven-development/SKILL.md` (SDD) or `skills/executing-plans/SKILL.md` (inline): run all tasks. Both call `using-git-worktrees`, then `finishing-a-development-branch` at the end.
4. Inside tasks: `test-driven-development` (required for the inline executor), `systematic-debugging` when a step's output does not match, `verification-before-completion` governing any "done" claim.
5. `requesting-code-review` + `code-reviewer.md`: the final whole-branch reviewer. `receiving-code-review` is for handling review feedback from a human or external reviewer.
6. Not in the main flow: `dispatching-parallel-agents`, `writing-skills`, `diagnosing-superpowers` (analyses session transcripts).

## 3. State between sessions

| What | Where | Committed? |
|---|---|---|
| Design/spec | `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md` | yes |
| Plan | `docs/superpowers/plans/YYYY-MM-DD-<feature>.md`, steps are `- [ ]` checkboxes | yes |
| Progress ledger | `<repo-root>/.superpowers/sdd/<plan-basename>/progress.md` (`scripts/sdd-workspace PLAN_FILE` prints the dir; self-ignoring `.gitignore` inside) | no, git-ignored scratch |
| Briefs, reports, review packages, task test logs | same workspace dir (`task-N-brief.md`, `task-N-report.md`, `task-N-tests.log`) | no |
| Code | git commits on a feature branch in a worktree (`.worktrees/` or `worktrees/`, or harness-native) | yes |
| Live view | harness todos (per task) | no, explicitly "a live view, the ledger is the record" |

Resume protocol (`subagent-driven-development/references/resuming.md`, `executing-plans/SKILL.md` Setup): read `progress.md`. If line 1 is `# SDD ledger — plan: <plan file path>` and names this plan, then every `Task <N>: complete (commits <base7>..<head7>, tests: <cmd> → <result>)` line means DONE; resume at the first task without one. A task whose last line is `fix round R/5` resumes mid-loop. A ledger naming a different plan is left alone. After compaction: "trust the ledger and `git log` over your own recollection." If the workspace is destroyed (`git clean -fdx`), recover from `git log`. The two executors share workspace and ledger format, so executors can be swapped mid-plan.

Other ledger line types: `Ruling: <decision> — <why> — <cost if wrong>`, `Task N: minor (deferred): ...`, `Task N: parked — <finding> — Ruling: ...`, `Final: ...`, `Pre-flight: ...`. Helper scripts: `task-brief`, `review-package`, `task-start`, `task-done` (task-done runs the test command and appends the completion line only on pass).

A fresh session therefore tells "what's done" from the ledger plus `git log` (and the plan's checkboxes are not the authority); "what's next" is the first plan task with no `complete` line. There is no cross-session index of plans, so the session must be told, or find, the plan path.

## 4. Human gates

Marked must-not-skip, explicit:
- `brainstorming/SKILL.md` `<HARD-GATE>`: nothing is built (code, scaffolding, installs) until the human approves the design doc. Exceptions: the human opted out of questions, or an agreed throwaway spike. Approval of the doc is the gate; "sounds good to the idea" does not count (Red Flags table).
- `using-superpowers`: "YOU MUST invoke" skills is the only other absolute (not a human gate).

Soft or structural gates (each is a point where an unattended run would stall):
- brainstorming: the approach pick (before the doc is written); answers to "theirs" questions from the builder check; a visual-companion accept/decline offer.
- writing-plans Execution Handoff: human reviews the plan and chooses Subagent-driven vs Native. Skipped if the human already supplied an execution method (then it only asks them to confirm the plan).
- using-git-worktrees Step 0: asks consent before creating a worktree unless a preference is already stated. Never start implementation on main/master without explicit consent.
- finishing-a-development-branch: confirm the base branch if not known (Step 3); the 3-option menu (merge locally, push + PR, keep as-is) and "the integration decision is theirs: wait for their answer"; discard needs the typed word `discard`; a refused worktree removal asks before touching uncommitted files; never force-push.
- systematic-debugging line ~210: after repeated failed fixes, "discuss with your human partner before attempting more fixes". `receiving-code-review`: stop and discuss when feedback conflicts with the human's prior decisions or is architectural.
- The four named stops during execution (identical text in SDD and executing-plans): (1) an irreversible or destructive operation; (2) a security-sensitive action; (3) a side effect outside the worktree that norms say to ask about first (merge, push to a shared branch, publish); (4) a plan so broken every path forward is a guess. Everything else is a ruling, not a stall.

## 5. Native autonomy

Execution is unattended by design once the plan is approved. The README says it is "not uncommon for your agent to work autonomously for a couple hours at a time". Both executors say:
- **Continuous execution:** never pause between tasks to ask "should I continue?".
- **Rulings, not stalls:** conflicts, ambiguities, plan defects, a cap you would have exceeded are decided by the controller (spec is binding authority, plan is its argument), each recorded as a `Ruling:` ledger line. "A session parked on a question costs their whole day and buys nothing." All rulings are collected verbatim into the final message under "Rulings I made" (plus "Deferred minors"); this is the only channel by which decisions reach the human. This is the closest native analogue of a parked-question queue, but it is post-hoc reporting, not blocking.
- **Checkpoints:** (a) git commit per plan step; (b) ledger line per task (`task-done` writes it only if tests pass); (c) pre-flight conflict scan table before Task 1 (`references/preflight.md`); (d) in SDD, per-task review (spec + quality) with a fix loop capped at 5 rounds (rounds 1-3 resume the implementer, 4-5 fresh implementer on a stronger model), then an adjudication "breaker" that parks or rules (`references/fix-loop.md`); (e) final whole-branch review on the most capable model, at most one fix wave, no second wave (`references/final-review.md`).
- SDD implementer statuses: DONE, DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED (`references/handling-reports.md`). NEEDS_CONTEXT and BLOCKED are answered by the controller (more context, stronger model, split the task, or a ruling), not by the human.
- Optional: one orchestrator subagent on a mid-tier model runs the whole SDD loop (`using-superpowers/references/claude-code-tools.md`).
- The autonomous part starts at the execution handoff. Brainstorming and plan review before it are interactive and cannot be run unattended without a pre-approved spec/plan.

## 6. Subagents and ending work

- Subagents: SDD dispatches a fresh implementer per task (`implementer-prompt.md`), a task reviewer (`task-reviewer-prompt.md`), a scoped re-reviewer (`re-review-prompt.md`), and a whole-branch final reviewer (`requesting-code-review/code-reviewer.md`, most capable model, model specified explicitly). Subagents receive a brief file path, not session history. Model tiering by task complexity is in SDD "Model Selection". brainstorming dispatches a "builder check" subagent. `dispatching-parallel-agents` is for independent failures. Executing-plans dispatches only the final reviewer (self-review fallback if no subagent tool).
- Ending: after the final review is clean and fixes are committed, the controller emits "Rulings I made" and "Deferred minors", deletes the plan's workspace dir (git history is the record), then invokes `finishing-a-development-branch`.
- `finishing-a-development-branch/SKILL.md`: Step 1 run the full suite (failing means report and stop; the menu comes after green). Step 2 detect env (normal repo, named-branch worktree, detached HEAD). Step 3 confirm base branch. Step 4 present exactly 3 options (detached HEAD: 2, no local merge): 1 merge back to base locally, 2 push and create a PR (worktree kept), 3 keep as-is. Discard exists only on explicit human request with typed `discard`. Option 1 re-runs tests on the merged result, then removes the worktree (only if under `.worktrees/` or `worktrees/`) and deletes the branch. Option 2 uses the forge CLI or creation URL and reports the URL.

## 7. Done test

Layered, evidence-based:
- Per step: command output matches the plan's `Expected:` line.
- Per task ("completion contract", `executing-plans` section 3): every test the brief names ran and was read; the final test run passed and is recorded by `task-done`; every `Expected:` compared against real output; every deviation has a `Ruling:` line. Task done = a `Task <N>: complete (...)` ledger line. `verification-before-completion`: "NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE" (run the full command in this message, read output and exit code).
- Per plan: all tasks have `complete` lines AND final whole-branch review clean (Critical/Important fixed with RED to GREEN tests, minors ledgered) AND green full suite.
- Per work item overall: `finishing-a-development-branch` ran and the human chose an option. There is no single machine-readable "finished" marker; the ledger is deleted at the end, so after completion the only record is git history (and the final message).

## Common interface with Matt's suite

Matt's facts: router is `ask-matt` (user-invoked, `disable-model-invocation: true`, a read-me map, not an auto-router); flow is `/grill-with-docs` to `/to-spec` to `/to-tickets` to `/implement` per ticket or `/implement-spec` (task graph, frontier, integration branch, parallel implementer subagents each in a worktree) then `/code-review`, `/pr`, `/retro`; state is tickets on the issue tracker (or `.scratch/<feature>/issues/`) with blocking edges, plus `GLOSSARY.md`/ADRs and wayfinder map issues; HITL/AFK is a per-ticket type in wayfinder (HITL means a live human, never impersonated; AFK means agent alone).

| Facet | Same shape in both | Differs |
|---|---|---|
| **Router** | Both name a main idea-to-code flow, with side entries (bug: `diagnosing-bugs` vs `systematic-debugging`). Both are prose maps that point at skills by name; neither has machine-readable routing. | Superpowers auto-routes: a SessionStart hook injects `using-superpowers` and the model must invoke a skill on a 1% chance. Matt's `ask-matt` is human-invoked and advisory. So afk cannot rely on a router skill existing or being callable; it must carry its own flow map per suite. |
| **State** | Both persist the unit of work as durable artifacts that a fresh session can reread, and both say not to trust conversation memory. Both have a "task list with dependencies": SP plan tasks with Consumes/Produces; Matt tickets with blocking edges. Both use git branches/worktrees for code. | SP: files in repo (`docs/superpowers/{specs,plans}`) plus a git-ignored per-plan ledger `.superpowers/sdd/<plan>/progress.md` with a strict `Task N: complete` grammar; tasks are linear/ordered. Matt: the issue tracker is the system of record (labels, assignee = claim, native blocking, close = done), tasks form a graph with a frontier, possible parallelism and concurrent sessions. afk needs a "next unit of work" adapter: SP = first task without a `complete` line; Matt = first open, unblocked, unclaimed ticket. |
| **Human gates** | Both gate at the front: design/grill with the human before any build, and both mark the human's side as not impersonable (SP HARD-GATE on design approval; Matt HITL tickets "the agent never stands in for the human"). Both have a human-owned landing decision. | SP encodes the gate in the skill as a `<HARD-GATE>` plus soft gates; Matt marks it as data on each ticket (HITL vs AFK) and via `disable-model-invocation`. SP's gates are mostly before execution and at finish; once a plan is approved, execution is gate-free except 4 named stops. Matt's gates are per ticket and can occur mid-run. afk's "park a question" maps to: SP = a ledger `Ruling:` (decide and report) or the 4 stops; Matt = skip HITL tickets, work only AFK ones on the frontier. |
| **Done test** | Both define done by evidence: tests/review pass, then a review pass over the whole branch (SP final whole-branch review; Matt `/code-review` Standards + Spec). Both treat per-unit done as a recorded status (SP ledger line; Matt ticket closed). | SP's per-task done is a script-written line gated on a passing test command, with an explicit completion contract and `verification-before-completion`; Matt's is "closed the way the tracker closes work" plus `/tdd`. SP has no suite-level finished flag (ledger deleted at end); Matt's spec finishes when all tickets closed and the PR is ready for review. afk should define its own done as: no next unit of work AND the suite's final review ran AND tree is clean/green, read from the suite's own state rather than assuming a flag. |
| **Landing** | Both end on a branch that holds the work, with a draft/PR or local-merge decision, worktrees cleaned up afterwards, and the human owning merge. | SP `finishing-a-development-branch` is a 3-option menu that waits for the human (merge local / PR / keep), with typed `discard`. Matt `implement-spec` auto-opens a draft PR on an integration branch if the tracker closes via PRs and marks it ready for review; it does not wait for a menu answer. For afk, safe unattended landing is "push branch, open (draft) PR or leave the branch", never merge; this is compatible with SP option 2/3 and Matt step 8 but must be stated by afk because SP's skill would otherwise stop and ask.|

### Interface takeaways for afk

1. A suite needs to expose, in the shape afk can drive: (a) a next-work-unit locator, (b) a per-unit invocation (a skill name plus the unit pointer), (c) a gate classifier (which steps need a human), (d) a per-unit done signal, (e) a final review/landing step. Both suites have all five, but in different encodings (ledger lines vs tracker state).
2. Both suites already resolve most mid-run uncertainty without the human (SP "rulings", Matt AFK-only frontier). afk's parked-question queue is only needed for what each suite would otherwise stop on: SP's four stops, finishing menu, base-branch confirm, worktree consent; Matt's HITL tickets.
3. SP's unattended mode only starts after plan approval; afk should treat "approved spec + plan exist" (or "frontier has AFK tickets") as its entry precondition, and not try to run brainstorming/grilling unattended.
4. Pre-answering is possible: SP explicitly skips the execution-method question and the worktree consent question if the preference is already supplied ("honor any existing declared preference"), so afk can inject those answers up front instead of parking.
