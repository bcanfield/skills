# afk: the robustness decision (2026-11-27)

Lens: an 8-hour run on Matt's suite and on superpowers, first on Claude Code, then on a harness with no afk notes at all, on a machine where afk has never run. The question for each line was what afk must say so the run neither **stalls**, **ends early**, **overspends**, **merges without authority**, **loses the human's answers**, nor **leaves them with no brief**, and still names no suite. Inputs: [concerns.md](concerns.md), [map-matt.md](map-matt.md), [map-superpowers.md](map-superpowers.md), [harness-research.md](harness-research.md), [design.md](design.md), `drafts/afk/` at `6fa07db`, and variants A, B and C. The judging standard is `writing-for-agents`.

## The simulation, briefly

Each row is a failure that a variant, or the draft, lets through, and the line that stops it.

| Failure on paper | Seen in | What stops it | Lives in |
|---|---|---|---|
| Matt `implement-spec` runs its implementers in the background, the step's final message ends the turn, and the results are dropped | draft, A, C (CC fixed only in B's harness file) | **settled** is the step's done test, plus the wait env var | step.md, harness file |
| Matt `tdd` stops at its first test because the seam is unconfirmed, so every build step parks | all (none sweeps the step skill's text) | kickoff's **gate sweep** points that ask at the spec's Testing Decisions, which the human confirmed at `to-spec` | SKILL.md step 2 |
| Superpowers `finishing-a-development-branch` presents its menu and waits, the `-p` turn ends, and the run dies at the last unit | draft (only "pre-answer preference questions") | the gate sweep covers the landing skill too, and menus with it, giving the pre-answered option; the merge option is never one | SKILL.md step 2, step.md |
| Superpowers deletes `.superpowers/sdd/<plan>/` with the ledger, "Rulings I made" and the test logs, before the brief is written | A, B, C (they say "never read deleted state" but not "copy it first") | **Record** copies what the brief links before the suite's own cleanup runs | loop.md |
| Superpowers' SessionStart hook injects `using-superpowers` into the orchestrator, and a vague dispatch gets routed to brainstorming, which hits the HARD-GATE | partly in the draft | the dispatch prompt names the step skill's path and the unit outright, and the injected router is for steps | loop.md |
| The orchestrator compacts over 8 hours and loses its rules | A, C (rules sit in SKILL.md only) | the loop prompt is a pointer ("read `loop.md`, do one pass"), so every wakeup reloads the rules | SKILL.md launch, loop.md |
| A turn forgets to reschedule, and the run ends silently at hour 2 | all can; only the draft and B catch it at exit | every pass ends in exactly one of *schedule* or *End*, and the **dead man's switch** pings on any exit | loop.md, SKILL.md host |
| The harness cannot keep a session alive (an unknown CLI), and the run never reaches pass 2 | all: none proves the host before the human leaves | the **tracer run**: two trivial passes plus the exit ping, before the real launch | SKILL.md step 8 |
| One step runs for 5 hours past the deadline; the deadline is checked only between passes | all | a **watchdog** outside the agent kills at deadline plus grace; the brief is at most a pass old | SKILL.md host, harness file |
| The human edits `run.md` to answer while the orchestrator rewrites it, and the answer is lost | draft, B, C | an **inbox** the human writes and the run only reads | SKILL.md, loop.md |
| The agent posts as the human's `gh` identity, so its own comment reads as an answer | handled in all via `[afk]` and `answer:` | kept | step.md |
| A relaunch after the cap gets the full budget again, so the run spends twice its budget | the draft handles this; A is vague | resume uses the budget left, as recorded by the exit log | SKILL.md controls, harness file |
| `git-guardrails` (or the human's own hook) blocks `git push`, and landing as a PR fails at hour 8 | none | preflight proves the landing path, and falls back to landing as a branch, agreed with the human | SKILL.md step 6 |
| A unit fails, retries and fails again, and the budget is burned on it | the draft and B (3 times at the same sha) | **stuck**: three attempts with no new commit parks it | loop.md |
| Superpowers' `systematic-debugging` says "discuss with your human partner", and the step blocks on a question | none decided which rule wins | the gate sweep's precedence: the suite's own ruling rule first, then park | SKILL.md step 2, step.md |

## 1. Ownership

The owner is given per suite where the two differ (M = Matt, S = superpowers). H = harness, W = the human's workflow. afk's line is the guidance in the skill, in words that name no suite. "none" means the owner covers the concern.

| # | Concern | Owner | afk's one line |
|---|---|---|---|
| 1 | Keep going unattended | H for the mechanism, afk for the policy (S keeps itself going inside one plan) | Every pass ends by scheduling the next pass or by End, never by just stopping; the host is proven by a tracer run before the human leaves. |
| 2 | Fresh context per step | M and S say where the boundaries go; H supplies subagents | Each step is one subagent started with a fresh context window, never a fork of the orchestrator. |
| 3 | Next unit | M (frontier) and S (ledger) within a flow; afk across flows | Read the next unit through the suite's own pointer, skipping parked units; landing comes last. |
| 4 | Progress and state | M (tracker) and S (ledger, deleted at the end); afk owns only run state | Point at the suite's state and never copy it, except what the brief links, which is copied before the suite deletes it. |
| 5 | Done test | The suite per unit; afk for the run | The run is done when the suite's overall done signal holds, landing is evidenced and nothing the run started is still running. |
| 6 | Front gate | The suite, with a live human (M grilling/to-spec, S HARD-GATE) | Run the suite's planning front live at kickoff; the unattended run starts from approved work. |
| 7 | Mid-run human gates | The suite names them and assumes the human is present | Every ask in the step and landing skills gets a disposition at kickoff; whatever is left over parks. |
| 8 | Parking and answers | afk (M has `needs-info` and a disclaimer, S has nothing) | Park on the suite's channel or, failing that, in the inbox; only a reply starting `answer:` under an `[afk]` question counts. |
| 9 | Checkpoints | afk | The human declares checkpoints at kickoff; reaching one always parks. |
| 10 | Self-answering | The suite (M forbids it, S allows rulings) | The suite's own rule stands unless the human opted in; every self-answer is a ruling: what, why, cost if wrong. |
| 11 | One-way doors | The suite names them; H and W enforce | Decide, keep going and list it; park it when its topic is parked or it deletes data, touches secrets or acts outside the branch. |
| 12 | Evidence | The suite produces it | Link it so it opens where the human reads it (a URL pinned to a commit), and say what could not be run. |
| 13 | Landing | The suite up to the PR; W owns the merge | Landing ends at an unmerged PR or a pushed branch; the merge is the human's. |
| 14 | Isolation | H (worktrees); S also asks for consent | The run works on its own branch and worktree, and answers the suite's isolation questions with that worktree. |
| 15 | Git identity | W | A throwaway commit in the worktree shows the human's configured identity before launch. |
| 16 | Nothing left running | afk | A step is **settled** before it reports; a long job a later unit needs is declared and checked on later passes. |
| 17 | Waiting on background work | H for the mechanism (S already waits in bounded stretches) | A step waits on everything it started in a way that holds its turn open; the host's idle ceiling is lifted. |
| 18 | Budget and deadline | H for dollars; afk for the deadline | Both caps are enforced outside the agent's judgement where anything can enforce them; a resume gets only what is left. |
| 19 | Notifying | W and H; afk wires them | A tested ping goes out on start, on each park, at the end, and from the dead man's switch on any exit. |
| 20 | The brief | afk, in loop-me's sense; S drafts "Rulings I made" | Rewrite it every pass; its first line is the one thing to do next; S's rulings list is kept verbatim. |
| 21 | Environment improvement | M (retro, chief-of-staff); nobody in S | Run the suite's retro after landing if it has one; `suggest` (the default) puts its ideas in the brief. |
| 22 | Delegation discipline | The suite | The dispatch prompt is context pointers, plus every input the gate sweep found; steps pass step.md's rules to their own subagents. |
| 23 | Stuck detection | The suite per task; afk across the run | Three attempts at a unit with no new commit park it as stuck, with what was tried. |
| 24 | Controls | afk on top of H | Status, stop, hard stop, answer, change a setting and resume are each one exact action, read back at kickoff. |

## 2. Suite conflicts: one generic rule, discovered at kickoff

**Decision: no per-suite file. Every conflict is a case of one generic rule, the gate sweep, applied at kickoff with the human present. Worked examples stay in these notes.**

The rule: kickoff reads the **step skill and the landing skill end to end**, plus anything they tell the agent to run, and lists every place the text asks, waits, confirms, offers a menu or needs an input. Each one gets a disposition, in this order:

1. **Answered at the front gate**: point at the artifact that holds the answer.
2. **A declared preference**: write the answer into the run record in the suite's own terms.
3. **The suite's own ruling rule**: where the suite lets the agent decide.
4. **Self-answered**: only if the human opted in.
5. **Park**: everything else.

Missing inputs go into the dispatch prompt. A skill that only the human can invoke is read from disk. A skill that exists only as live dialogue parks. The human confirms the list at read-back.

How each known conflict falls out:

- **Matt `tdd`'s confirmed-seam rule.** Disposition 1. The seams were confirmed live at `to-spec` and written as the spec's Testing Decisions, so the pre-answer is "the confirmed seams are the spec's Testing Decisions; a seam outside them parks". No Matt knowledge is in the skill. The sweep finds the ask in the text, and the front gate supplies the answer.
- **Matt's user-invoked flow skills** (`implement`, `implement-spec`, `triage`). The sweep records the step skill as a path, and step.md says a skill the harness refuses is followed by reading its `SKILL.md`. A user-invoked *setup* skill is the human's to run at kickoff.
- **Superpowers' finishing menu.** It is a menu in the landing skill, so it gets disposition 2, set from the landing term (PR or branch). The landing line in step.md ("ends at an unmerged PR or a pushed branch; the merge is the human's") rules out the merge option whatever the suite offers. The menu's residual findings reach the brief through the copy-before-cleanup line.
- **Superpowers' HARD-GATE.** The front gate is live, and the dispatch names the step skill outright, so the router cannot route a step into brainstorming. If a step still reaches it, it is an ask with no disposition, and it parks.
- **Superpowers' four stops, and the escalations in `systematic-debugging` and `receiving-code-review`.** Disposition 3 where the suite says "rulings, not stalls", otherwise park. The precedence is generic: the suite's rule on who decides comes first.
- **Superpowers' consent questions** (worktree, base branch, failing baseline). Disposition 2. The worktree answer is "already isolated; if isolation fails, park". A failing baseline parks.
- **Missing inputs** (Matt `code-review`'s fixed point, `implement`'s ambiguous reference). These go in the dispatch prompt.
- **Matt `chief-of-staff`'s live dialogue, and interactive-only skills.** These are live dialogue, so they park, or the human runs them at kickoff.
- **A push blocked by `git-guardrails` or another hook.** This is not a gate. Preflight proves the landing path instead.

**Why not per-suite notes.**

- **Robustness.** The failure that matters is the *unknown* suite, or a suite that changed. A per-suite note is a cache that goes stale with each suite release, and its existence suggests that a suite without one is unsupported.
- **Cost.** The sweep is a one-time read of two or three files with the human present. It meets the `writing-for-agents` test for a cheap lookup that should stay in the environment.
- **Fallback.** The one fact the sweep could miss (an ask hidden in a file the skill links) degrades to a park, which costs one unit, not the run.

**Why not leave it entirely to kickoff without naming the sweep.** Every variant "pre-answers preference questions", and every one of them misses `tdd`'s seam rule, because that rule is not phrased as a preference. Demand in the completion criterion ("every ask in the text has a disposition") is what forces the legwork.

## 3. Persistence

- **Per repo: nothing persists beyond the run.**
  - The suite's own setup (Matt's `docs/agents/`, superpowers' `docs/superpowers/`) is the per-repo adaptation, and the suite owns it.
  - Pointers and the gate sweep are rediscovered at each kickoff. They are cheap, and a stale copy is the worse failure.
  - Run state is `.afk/` in the run's worktree, hidden through `$(git rev-parse --git-common-dir)/info/exclude`. It holds `run.md` (the run record, written only by the run), `inbox.md` (written only by the human), `brief.md`, `exits` (the dead man's switch log) and `pid`.
  - C's reusable run spec is rejected. It caches harness and suite facts per repo, where they go stale silently.
- **Harness facts: a disclosed file per harness inside the skill**, `harnesses/<harness>.md` (B's shape).
  - They are the expensive lookups: `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`, the `-p` subagent wait, cost from a killed transcript. Each one cost a failed run to learn, and the docs do not make them findable.
  - SKILL.md's host step lists the **properties** the host must have, which is the part that works on any harness. The file only maps those properties onto commands, and marks each row proven or *unproven*.
  - On a harness with no file, kickoff works from the harness's docs and `--help`, marks every mechanism assumed, and the tracer run proves the ones that can be proved.
  - After a real run on a new harness, the brief's Environment section proposes the new `harnesses/<name>.md`, so the learning flows back as a suggestion and never as a silent edit.

## 4. File layout

```
afk/
  SKILL.md                 kickoff, live with the human; ends at launch and controls   ~60
  loop.md                  one pass of the unattended orchestrator, End, the brief      ~38
  step.md                  what every step subagent reads first; the result shape       ~24
  harnesses/claude-code.md the host properties mapped to Claude Code commands           ~32
```

That is about 154 lines in all. The split is by sequence, across real context boundaries: the human-present kickoff, then the loop's reread prompt, then a fresh subagent. The harness file is disclosed reference, reached only on its harness.

### SKILL.md (~60)

- **Frontmatter (4).**
  - `name: afk`.
  - `description: Leave this repo's skill suite running unattended for hours while you're away, and come back to a brief.`
  - `disable-model-invocation: true`. Only a human can hand the run their budget and authority.
- **Opening (4).**
  - Line 1 defines **run**, **suite**, **step**, **park** and **brief** in one sentence.
  - Line 2 sets the split: the suite owns what to build, how, its state, review and landing, and the run owns pace, spend, checkpoints and the brief. You are the chief of staff for a run nobody is watching.
  - Line 3 says kickoff is live and the human stays until the tracer run passes.
  - Line 4 says that if `.afk/pid` in an `afk/*` worktree names a live process, you show the controls instead.
- **## Kickoff (about 42 lines in 9 numbered steps, each ending on "Done when").**
  1. **Suite (4).** Find the suite, then read its entry skill (a router or bootstrap) and what it names, on disk. Answer as pointers (a path and section): next unit, step skill, landing, park channel and its marker, and the done signal per unit and overall, all read from **durable evidence**. A suite setup that never ran is the human's to run now. With no suite, stop. *Done when every answer is a pointer.*
  2. **Gate sweep (6).**
     - Read the step and landing skills end to end, and what they tell the agent to run.
     - List every place they ask, wait, confirm, offer a menu or need an input.
     - Give each the first disposition that fits, in order: answered at the front gate (point at the artifact), a **declared preference**, the suite's own ruling rule, self-answered (opt-in), or park.
     - Inputs go in the dispatch prompt.
     - A skill the human must invoke is read from disk, and a skill that is only live dialogue parks.
     - *Done when every ask has a disposition.* (This is the one line that resolves every suite conflict.)
  3. **Front gate (3).** Run the suite's planning front with the human now, and commit what it writes. Or the human opts into self-answering from a written goal. *Done when the next-unit pointer finds approved work.*
  4. **Terms (5).** Ask one at a time:
     - the budget and the deadline (always asked, never defaulted);
     - a ping, tested until the human confirms it arrived;
     - **checkpoints**;
     - topics whose **one-way doors** park;
     - landing (an unmerged PR into a named base, or a branch);
     - retro (`suggest` by default, or `apply`);
     - self-answering.
     *Done when each has an answer.*
  5. **Host (8).** For each property, name the mechanism in this harness. Read `harnesses/<harness>.md` if it exists; otherwise use the harness's docs and `--help`, and mark each mechanism assumed. The properties:
     - (a) a session that outlives its turns, or the shell as the loop, one headless call per pass;
     - (b) a fresh context per step;
     - (c) waits that hold the turn open;
     - (d) a spend cap the agent cannot talk past;
     - (e) a deadline **watchdog** outside the agent;
     - (f) blocked actions that are denied rather than prompted;
     - (g) keep-awake;
     - (h) a **dead man's switch** that pings with how the run ended, its spend and the brief's path.
     *Done when each property has a mechanism, or a gap the human accepted.*
  6. **Workspace and preflight (5).**
     - Create the branch `afk/<slug>` in its own worktree, copying in the gitignored files the suite needs, and hide `.afk/`.
     - Check that the tree is clean.
     - A throwaway commit shows the configured identity, then is reset away.
     - The tracker CLI is authenticated.
     - The landing path works (the push is allowed, or landing becomes a branch, agreed with the human).
     - Tell the human once that guardrails are their settings and branch protection is the hard guarantee.
     *Done when every check passes.*
  7. **Run record (4).** Write `.afk/run.md`: the goal, the pointers, the terms, the gate sweep's dispositions, the host mechanisms, and empty Parked, Steps and Decisions sections. Create `.afk/inbox.md` with a header saying it is the human's. Read it all back, assumed mechanisms and what will still park first. *Done when the human confirms.*
  8. **Tracer run (4).** Launch the real host with a small budget and `tracer: on` in the record. Pass 1 pings and schedules a wakeup a minute ahead, and pass 2 pings and ends. *Done when both pings and the switch's exit ping arrive.* Otherwise fix the host, or fall back to the shell loop.
  9. **Launch (3).** Set `tracer: off`. The loop prompt is a pointer: "One pass of an /afk run: read `<skill dir>/loop.md` and `.afk/run.md`." *Done when the start ping arrives.* Then give the controls and say it is safe to leave.
- **## Controls (7).**
  - Status is `brief.md`.
  - Stop is a `stop` line in the inbox: the step in flight finishes, the brief is written and the run ends.
  - Hard stop kills the pid; the switch still pings.
  - Answer where the ping says, starting `answer:`.
  - Change a setting with a `set:` line in the inbox.
  - Resume by relaunching with the budget left (the record's budget less `exits`); the suite's state says where the work is.

### loop.md (~38)

- **Opening (4).**
  - You are one pass of the unattended orchestrator, and nobody is at the keyboard. You decide, you never build.
  - This file is reread every pass, so trust it and the files over your memory of earlier passes.
  - A router or bootstrap that the suite injects into this session is for the steps.
  - `.afk/run.md` is yours to write, and `.afk/inbox.md` is the human's to write and yours only to read.
- **## One pass (24), 7 steps, each ending on "Done when".**
  1. **Load.** Read the record, the inbox and the suite's state through the pointers. On the first pass, record the start time and ping it, with the brief's path. With `tracer: on`, follow step 8 of kickoff and nothing else. A stop, a passed deadline or a spent budget goes to End.
  2. **Answers.** Count only an `answer:` reply under an `[afk]` question on its channel, or an inbox entry. Quote each one into Decisions as the human's before acting on it; an entry already quoted is done. Apply `set:` lines to the record.
  3. **Done?** The overall done signal holds, landing is evidenced, and no declared long job is still due. Then go to End.
  4. **Choose.** Take the next unit through the pointer, skipping parked units; landing comes last. Park it instead at an unanswered checkpoint, at a gate disposed as park, or when it is **stuck** (three attempts and no new commit). To park, write the question on the channel, add it under Parked and ping exactly where to answer.
  5. **Dispatch.** Give the unit to one subagent with a fresh context, in the foreground. The prompt is "Read `<skill dir>/step.md` and `.afk/run.md`, then follow `<step skill path>` on `<unit pointer>`, with the inputs from the gate sweep." *Done when its result is back.*
  6. **Record.** Add one Steps line: the unit, the HEAD sha, the status and the reason. Its park goes under Parked, with a ping. One-way doors, rulings, environment ideas and long jobs go under Decisions. Before the suite deletes state the brief links (a ledger, its rulings, test logs), copy what the brief needs into the record.
  7. **Brief and schedule.** Rewrite `brief.md`. Then do exactly one of two things: schedule the next pass (a minute ahead while units are open, near a long job's finish, up to an hour ahead while only parks remain), or go to End.
- **## End (2).** Write the final brief, ping "afk: done | waiting on you | stopped" with its path, and schedule nothing. *Done when no pass is pending.*
- **## The brief (8).**
  - The human reviews **behaviour**, not code, in two minutes. Write it with a file tool.
  - The first line is the one thing to do next, linking its evidence.
  - Then, one line each: one-way doors, with what was built on them since; parked items, each linked to where to answer; rulings, the suite's verbatim list or a count linked to where they are recorded; environment ideas; and the run itself (steps, time, spend, anything still running and how to check it).
  - Use links, not pastes. Add no closing summary.

### step.md (~24)

- **Opening (3).** Nobody is at the keyboard. You are one step: your prompt is the whole job. Read `.afk/run.md` first. These rules bind everything you delegate, so pass them on.
- **Rules (17), one bullet per leading word.**
  - **Settled.**
    - Follow the step skill, reading its `SKILL.md` from disk if the harness refuses it.
    - Your result goes back only once every subagent, build and process you started has reported and stopped. A suite that asks for background agents gets them waited on in a way that holds your turn open.
    - The one exception is a declared long job: report where it is, when it should finish and how to tell it succeeded.
    - *Done when the step skill's own criterion is met and you are settled.*
  - **Gates.** Use the record's disposition for each ask. Anything with no disposition, any checkpoint, any parked topic, and anything only a human can do (react to a prototype, supply a secret, sign up, spend money) **parks**. A secret's park says where to put it, and the channel holds only the instruction.
  - **Ruling.** Where the suite or the opt-in lets you decide, record what, why and cost if wrong, where the suite records answers.
  - **Mark.** Everything written to the park channel begins `[afk]` (after any marker the suite requires) and ends "Reply starting `answer:`". Commits, titles and PR bodies stay unmarked.
  - **Evidence.** Run what a person uses the way they would, and link the evidence where it is read with a link that resolves off this machine. Say what you could not run.
  - **One-way door.** Decide it, keep going and list it. Park it when its topic is parked, or when it deletes data, touches secrets or acts outside the worktree and its branch.
  - **Landing.** Landing ends at an unmerged PR or a pushed branch, as the record says. From a suite's menu, take the pre-answered option; the merge is the human's.
  - **Environment.** Ideas follow the retro term.
- **## Result (3).** End with `status` (done, parked or failed), `reason`, `parked`, `one_way`, `rulings`, `environment` and `running`, each on one line or "none".

### harnesses/claude-code.md (~32)

The opening (2 lines) says it is verified on 2.1.332, that *unproven* rows are listed first at read-back, and that rows are keyed to SKILL.md's host properties (a) to (h). The rows:

- **(a) Host.**
  - Run `claude -p "/loop <pointer prompt>"` under `nohup` and keep-awake, with stdin from `/dev/null`.
  - Read the prompt from a file inside `sh -c`, so `$` and backticks are not expanded.
  - `--bg` and `/schedule` are wrong hosts: `--bg` has no cap and drops back to prompting, and `/schedule` cannot see the worktree.
  - *Unproven:* that `/loop` expands in `-p`. The tracer run settles it.
- **(b) Fresh context.**
  - Set `CLAUDE_CODE_FORK_SUBAGENT=0`.
  - A user-invoked skill arrives as plain text under a `/loop` fire, so the step reads it from disk.
  - A skill that declares `allowed-tools` or hooks needs `Skill(<name>)` in `permissions.allow`.
- **(c) Waits.**
  - Set `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0`.
  - A `-p` subagent waits only for its foreground nested subagents, so step subagents run theirs in the foreground, several in one message.
  - Background shell commands stop at 10 minutes (`BASH_MAX_TIMEOUT_MS`). A long job is `nohup`'d and checked by pid.
- **(d) Spend.**
  - `--max-budget-usd` covers subagents too. It is per process and an estimate.
  - A killed run's spend is the last `cost-state` `totalCostUSD` in its transcript under `~/.claude/projects/`.
- **(e) Watchdog.**
  - macOS has no `timeout`. The wrapper starts `(sleep <seconds to deadline + grace>; kill <pid>) &` beside `claude`.
- **(f) Blocked actions.**
  - `--permission-mode auto`. In `-p`, a blocked action is skipped and work continues.
- **(g) Keep-awake.**
  - `caffeinate -i` on macOS, `systemd-inhibit` on Linux.
- **(h) Switch.**
  - The `sh -c` wrapper writes the pid, then runs `claude -p ... --output-format json > .afk/last.json`.
  - It appends the exit status and `jq -r .total_cost_usd` to `.afk/exits`.
  - It then runs the ping with how the run ended and the brief's path.
  - The launch line is given in full here once.
- **Workspace.**
  - `<repo>/.claude/worktrees/afk-<slug>`.
  - The identity check is `git log -1 --format='%an <%ae> %G? %GS'`; `N` and `U` are fine, and a hostname email fails.
  - *Unproven:* `-w` with `-p`, so launch from inside the worktree.
- **Ping.**
  - `PushNotification` to a phone is unproven in `-p`, so use the human's tested shell ping.
- **Compaction.**
  - Skill bodies come back capped, which is why the loop prompt is a pointer reread every pass.

## 5. Leading words

These reuse the suites' own words where they exist. Each is defined once and then used as a token.

| Word | Source | Anchors |
|---|---|---|
| **run**, **step**, **pass** | design.md glossary | the unit of the whole thing, of work, and of the orchestrator's turn |
| **suite** | design.md | the thing driven, never named in the skill |
| **park** | design.md; Matt's HITL is the same act | set one unit aside and keep going |
| **brief** | Matt `loop-me` | "decision-ready, links down to the asset, never the raw output" |
| **checkpoint** | Matt `loop-me` | a stop declared in advance |
| **front gate** | concerns.md, after superpowers' HARD-GATE | approval by a live human, before launch |
| **declared preference** | superpowers `using-git-worktrees` and `finishing-a-development-branch` ("Honor any existing declared preference") | the pre-answer in the suite's own terms |
| **ruling** (what, why, cost if wrong) | superpowers SDD ("Rulings, not stalls") | every self-answer, whichever suite; replaces the draft's "(agent-decided)" tag |
| **one-way door** | Matt `pr` | a decision that costs more to undo than to redo |
| **context pointer** | Matt `writing-for-agents`, `chief-of-staff` | the dispatch prompt's shape |
| **durable evidence** | variant A | commits, tickets, the PR: where progress is read |
| **settled** | variant A | a step's done test for processes and children |
| **stuck** | concerns.md | three attempts, no new commit |
| **gate sweep** | new (a sweep, in the sense of a methodical pass) | the kickoff read that resolves every suite conflict |
| **tracer run** | after *tracer bullets* (`writing-for-agents`' own example) | prove the host end to end before the human leaves |
| **dead man's switch** | variant A; a pretrained idiom | the exit ping that fires however the run dies |
| **watchdog** | a pretrained idiom | the deadline kill outside the agent |
| **inbox** | new, and plain | the one file the human writes and the run only reads |

Words retired:

- "(agent-decided)", replaced by **ruling**.
- The `## Pieces` section. A homeless piece goes in the brief under the run's links, and it was a sixth brief section, which was sprawl.
- "push right". It is an accurate word, but a no-op once checkpoints park.
- "frontier" and "ledger". They are suite words, so the skill says "next unit" and lets the pointer carry the suite's term.
