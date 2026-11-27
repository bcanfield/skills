# afk: the minimal decision (2026-11-27)

Lens: the smallest skill with which a real run succeeds on both Matt's skills and superpowers. Each line has to change behaviour against the default. Anything the suite, the harness or the human's settings already own becomes a pointer, or is left out. Sources: [concerns.md](concerns.md), [map-matt.md](map-matt.md), [map-superpowers.md](map-superpowers.md), [harness-research.md](harness-research.md), [design.md](design.md), the draft at `drafts/afk/` (`6fa07db`), variants A, B and C, and `writing-for-agents`.

**Result:** four files, about 85 lines in total: `SKILL.md` (kickoff, 34 lines), `loop.md` (the unattended pass, 22), `step.md` (rules for each step subagent, 11), and `harness/claude-code.md` (gotchas plus the launch line, 18). Nothing persists across runs. No per-suite notes ship.

## 1. Ownership table

The owner columns merge both maps. "afk line" is the whole of afk's guidance for that concern. "none" means afk says nothing, because the owner already covers it and saying it again would be a no-op or a stale cache.

| # | Concern | Owner (Matt / superpowers) | afk line (file) |
|---|---|---|---|
| 1 | Keep going unattended | Harness has the mechanism. Superpowers runs alone inside a plan. afk sets the policy. | "Every pass ends by scheduling the next pass or by ending the run on purpose: landed, stopped, or the deadline passed with only parks left." (loop) |
| 2 | Fresh context per step | Suite sets the boundaries (ask-matt `/clear` per ticket, SDD per task). Harness supplies the subagents. | "Dispatch the unit to one subagent started with a fresh context window, not a fork of this conversation." (loop). The fork env var goes in the harness file. |
| 3 | Next unit | Suite (wayfinder/implement-spec frontier, SDD `resuming.md`) | Kickoff records the suite's next-unit **pointer**, and the pass "skips parked units". Nothing more. |
| 4 | Progress and state | Suite: the tracker, or the ledger plus git | "Read progress and done from **durable evidence** (commits, closed issues, the PR), never from state the suite deletes when it finishes; before it deletes it, copy into the brief what the brief needs." (loop). `.afk/run.md` holds only settings, parked items and the steps log. |
| 5 | Done test | Suite per unit and per plan. afk for the whole run. | "The run is done when the suite's done signal holds, landing is evidenced, and every step is **settled**." (loop) |
| 6 | Front gate | Suite, with a live human (grilling, HARD-GATE, plan review) | "Run the suite's planning front with the human now." (SKILL). The rest of the gate stays the suite's. |
| 7 | Mid-run human gates | The suite names them and assumes the human is there | Generic rule, §2. (SKILL kickoff step, step.md) |
| 8 | Parking and answers | Matt: partly (the triage `needs-info` comment and the AI disclaimer). Superpowers: nobody. | "**Park**: ask on the suite's channel for human questions, or under `## Parked`; begin with `[afk]` after any marker the suite requires; only a reply starting `answer:` is the human's." (step, loop) |
| 9 | Checkpoints | Nobody owns them (Matt only has the word) | Kickoff asks for them. "A checkpoint always parks." (step) |
| 10 | Self-answering | Suite: Matt forbids it, superpowers allows "rulings" within limits | none. Self-answering is not offered as an option (see contestable call 2). |
| 11 | One-way doors | Suite names them (Matt `pr` Merge Danger, superpowers stops 1-3). Human and harness enforce them (deny-list, branch protection). | "A one-way door the suite doesn't stop for: decide it, and list it in your result." (step). Kickoff says once that branch protection is the hard guarantee. |
| 12 | Evidence | Suite produces it (Matt `pr` Evidence; superpowers test lines in the ledger) | "Link evidence so it opens off this machine (a URL pinned to a commit), never paste it." (loop, brief section) |
| 13 | Landing | Suite runs it up to ready-for-review. The human merges. | Pre-answered at kickoff: a PR left unmerged, or the branch. That covers the finishing menu (§2). The loop line: "landing is the last unit." |
| 14 | Isolation | Harness and human (worktrees). Suite inside the run. | "Make a worktree on `afk/<slug>`; everything after runs there. Where the suite would fall back to the current checkout, park instead." (SKILL) |
| 15 | Git identity | Human (identity is directory-scoped). Nobody checks it. | Preflight: a throwaway commit shows the configured identity, then is reset away. (SKILL) |
| 16 | Nothing left running | Nobody owns it | Part of **settled** (step): nothing you started is still alive, except one declared long job with its pid and its success check. |
| 17 | Waiting for background work | Harness has the mechanism (the 10-minute idle ceiling). Suite pushes work into the background. | Also part of **settled**: "wait for every subagent and build in the foreground, even where the suite asks for background agents." (step). The env vars go in the harness file. |
| 18 | Budget and deadline | Harness caps the budget. Nobody owns the deadline. | Kickoff asks both, with no defaults. The pass checks the deadline. The harness file holds `--max-budget-usd` and the fact that it is per process. |
| 19 | Notifying | Human (their notifier) and harness | Kickoff tests the ping until the human confirms. The pass pings on park and on end. A wrapper outside the session pings on exit (harness file). |
| 20 | The brief | afk, using loop-me's word. Superpowers drafts "Rulings I made". | The brief section in loop.md (6 lines). |
| 21 | Environment improvement | Matt: `retro`. Superpowers: none. | "Anything the suite would present to the human goes in the brief, applied nowhere." (step). If the suite has no retro, afk adds none. |
| 22 | Delegation discipline | Suite (context pointers, SDD briefs) | "These rules bind what you delegate: pass them on." (step). Nothing more. |
| 23 | Stuck detection | Suite per unit (fix-loop breaker, diagnosing-bugs). Nobody across the run. | "A unit chosen three times at the same HEAD parks as stuck." (loop) |
| 24 | Controls | afk, on top of the harness | Five lines at the end of SKILL.md: status, stop, answer, change a setting, resume. The concrete stop and resume commands go in the harness file. |

Dropped from the draft because they are no-ops or are owned elsewhere: the step-result field list (the pass reads the result, and three fields carry everything: `status`, `parked`, `running`), `## Pieces` (folded into "goes in the brief"), the `apply` retro setting, the self-answering opt-in, the `jq` preflight check (the harness file's wrapper says what it needs), and the "suite setup never ran" branch (the suite's own skills already say this).

## 2. Suite conflicts: one generic rule, discovered at kickoff, no per-suite notes

**The rule (SKILL kickoff, one step):** "Read the step skill and every skill it names, and list each place it would ask, confirm or wait for the human. Pre-answer each one the human can settle now, and record where the answer came from. A confirmation already given in an approved artifact counts as given. Every other one parks."

How each mapped conflict falls out:

- **Matt `tdd` confirmed seams** (`tdd/SKILL.md:22`). Kickoff finds it nested under `implement`/`implement-spec`. The confirmed-artifact clause settles it: the seams are the spec's Testing Decisions, which the human confirmed at `to-spec`. A seam the spec doesn't cover parks.
- **User-invoked flow skills** (`implement`, `implement-spec`, `wayfinder`). One step line: "If the harness refuses the step skill as user-invoked, read its `SKILL.md` from disk and follow it." The harness file records why: a scheduled fire passes them through as plain text.
- **Superpowers finishing menu** (`FIN:78-82`). This is an "ask", so it gets pre-answered: the landing setting, a PR left unmerged, never option 1 or discard. "Rulings I made" and the deferred findings meant for that menu reach the brief through the durable-evidence line (concern 4).
- **HARD-GATE and the `using-superpowers` router.** Kickoff runs the front gate live. The dispatch prompt names the step skill and the unit outright, so the router has no vague "let's build X" to send to brainstorming. A step that still reaches the gate parks.
- **Consent and preference questions** (worktree consent, execution method, base branch, failing baseline). These are "asks" with a declared-preference path (`WT:45`), so they get pre-answered.
- **Missing-input asks** (Matt `implement`, `code-review` fixed point, spec path). These are "asks" too: kickoff hands over the input.
- **The suite deletes its state** (the SDD workspace) and `git clean -fdx`. The durable-evidence line covers this.
- **Isolation fallback works in place** (`WT:100`). The concern-14 line covers it.
- **Suite background agents against a headless wait.** **Settled** plus the harness env vars cover it.
- **`retro` or chief-of-staff "present to the user".** The concern-21 line covers it.
- **git-guardrails blocks push.** Preflight: "if landing is a PR, a push works".

**Why generic, not a disclosed per-suite note.** Kickoff already has to read the suite to get its pointers, so reading for asks costs nothing extra, and kickoff is live, so the human resolves the asks on the spot. A per-suite note caches facts that change with every suite release (superpowers is at v7 and Matt's `in-progress` bucket moves weekly), and it does nothing for a third suite. Both maps show every conflict is the same shape: a place where the suite waits on a human. One rule that names the shape covers them all. Leading with "ask, confirm or wait" uses the suites' own verbs (`tdd` "confirm them with the user", `FIN` "Wait for their answer", `SDD` "stop and ask"), so the agent recognises them when it reads. The risk is a nested ask that kickoff misses. The step's park rule catches it at run time: the run doesn't break, it parks one unit.

## 3. Where adaptation and harness facts live

- **Per repo: nowhere durable.** Each kickoff rediscovers the suite. The per-run adaptation (pointers, pre-answers, settings) lives in `.afk/run.md` in the run's worktree, hidden through `info/exclude`, and dies with the worktree. Variant C's reusable run spec is rejected. It caches a lookup that takes a minute while the human is present anyway, and its standing half (harness mechanics, suite pointers) goes stale silently between runs.
- **Harness facts: a disclosed `harness/<harness>.md`, one per harness, Claude Code only for now.** These are the facts the agent can't find by looking, each paid for by a failed or researched run: the `-p` idle ceiling drops results, `--bg` has no budget cap, a fork-by-default subagent, user-invoked skills under a scheduled fire, the per-process budget, a killed run's cost in its transcript, and the launch wrapper. SKILL.md reaches the file through one pointer: "Read `harness/<your harness>.md` if it exists. Otherwise build the same mechanisms from your harness's docs and say which ones you didn't test." That pointer keeps SKILL.md, loop.md and step.md harness-neutral.

## 4. Layout and outlines

```
afk/
  SKILL.md                 kickoff, live (34)
  loop.md                  the unattended pass + brief (22)
  step.md                  every step subagent reads it first (11)
  harness/claude-code.md   gotchas + launch line (18)
```

The split is by sequence across real context boundaries. The human-facing kickoff never sits in the loop's context. The step subagent never sees the pass that follows its result, which would invite premature completion. The harness file is split by branch, since only one harness is ever reached.

### SKILL.md (34 lines including 4 of frontmatter)

- **Frontmatter**: `disable-model-invocation: true` (a run spends money and leaves the human away). Description: "Leave this repo's skill suite running unattended while you're AFK, parking what needs you, and come back to a brief."
- **Intro (3 lines)**
  - Defines **run**, **suite**, **step**, **park** and **brief** in one sentence, so the leading words are anchored.
  - Draws the ownership line: "The suite owns the work, its state, review and landing. The run owns pace, spend, checkpoints and the brief." This line is what keeps the agent from rebuilding suite machinery.
  - "If `.afk/run.md` exists in an `afk/*` worktree with a live run, show the controls." This gives the in-flight branch.
- **Kickoff (6 numbered steps, each ending on a done-when)**
  1. **Suite**: read the entry skill and what it names on disk, and record pointers (next unit, step skill, done signal, park channel, landing). Done when each has a path. With no suite, stop.
  2. **Asks**: the generic rule from §2. Done when every ask is pre-answered or marked to park.
  3. **Worktree and preflight**: make the worktree on `afk/<slug>`, copy in what's gitignored, exclude `.afk/`, make the identity test commit, check tracker auth, check a push works if landing is a PR. Then say once: "guardrails are your own settings, and branch protection is the hard guarantee." Done when every check passes.
  4. **Front gate**: run the suite's planning front with the human now. Done when the next-unit pointer finds approved work.
  5. **Terms**, asked one at a time: budget and deadline (always asked, no defaults), the ping (tested until it arrives), checkpoints, and landing (a PR left unmerged, or the branch). Write `.afk/run.md` with the goal, pointers, pre-answers, terms, and empty `## Parked` and `## Steps`. Read it back, listing what will still park. Done when the human confirms.
  6. **Launch**: the harness pointer line (§3), then launch with the budget enforced outside the agent, the machine kept awake, and an exit ping. Done when the start ping arrives.
- **Controls (5 lines)**: status (`.afk/brief.md`), stop (`touch .afk/stop`, the step in flight settles), answer (reply `answer:` where the ping says), change a setting (edit `run.md`, reread every pass), resume (relaunch with the remaining budget; the suite's state says where the work is).

### loop.md (22 lines)

- **Opening (2 lines)**: "One pass of an `/afk` run; nobody is at the keyboard. You decide, a step subagent builds." Then the durable-evidence line from concern 4. A rule kept at the top survives compaction, because the file is reread every pass.
- **Pass (7 numbered lines)**
  1. Load `run.md` and the suite's state. On the first pass, record the start time and ping. If stopped or past the deadline, go to End.
  2. Answers: move each `answer:` reply into the log, and unpark its unit.
  3. Done: the concern-5 line.
  4. Choose: the next unit through the pointer, skipping parked units, with landing last. Park instead at a checkpoint, an ask with no pre-answer, or when stuck (the concern-23 line). Each park gets a one-line ping naming where to answer.
  5. Dispatch: the concern-2 line, with the prompt "Read `<dir>/step.md` and `.afk/run.md`, then run `<step skill>` on `<unit>`."
  6. Record: one line in `## Steps` (unit, HEAD, status). Copy its park and its long job. Rewrite the brief.
  7. Schedule: the concern-1 line, paced about a minute ahead while units are open, near a long job's finish while one runs, and up to an hour ahead while only parks remain.
- **End (1 line)**: write the final brief, ping "done | waiting on you | stopped" with the brief's path, and schedule nothing more.
- **Brief (6 lines)**: the first line is the one thing to do next, linking its evidence. Then parked items, each linked to where to answer. Then one-way doors and what has been built on them since. Then the suite's own decision log, verbatim (for example "Rulings I made"), or a link to it. Then anything the suite would have presented. Then the run itself: steps, time, spend, and anything still running. Links, not pastes; one line per item.

### step.md (11 lines)

- **Opening (2 lines)**: "You are one step of an `/afk` run; nobody is at the keyboard. Read `.afk/run.md` first. These rules bind what you delegate: pass them on."
- **Rules (6 lines)**
  - User-invoked skills: read the `SKILL.md` from disk.
  - **Settled**: the concern-16 and concern-17 lines. Done when the step skill's own criterion holds and the step is settled.
  - Asks: take the pre-answer. Otherwise **park** and end the step, always at a checkpoint and at anything only a human can do (a secret, money, reacting to a prototype). A park that needs a secret says where to put it.
  - The `[afk]` mark and the `answer:` convention (concern 8).
  - One-way doors (concern 11).
  - What the suite would present to the human goes in your result (concern 21).
- **Result (1 line)**: end with `status` (done, parked or failed), `parked` (the question and where it was written), `running` (the long job, or none), plus any one-way doors.

### harness/claude-code.md (18 lines)

- **Header (1 line)**: "Verified on Claude Code 2.1.332. Recheck a line your `--help` contradicts."
- **Host (3 lines)**: `claude -p "/loop …"` under `nohup` and keep-awake, with stdin from `/dev/null` and the prompt read from a file. Not `--bg`: it has no budget cap and falls back to prompting. Not `/schedule`: it runs on a cloud clone. Use `--permission-mode auto`.
- **Env (3 lines)**: `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0`, because otherwise a wait is cut off at 10 minutes and its results are dropped. `CLAUDE_CODE_FORK_SUBAGENT=0`, for fresh subagent contexts. Detached background shell jobs, because `-p` stops background commands at 10 minutes.
- **Budget (2 lines)**: `--max-budget-usd` is per process and is not carried across a resume, so a relaunch gets what's left. A killed run's spend is the last `cost-state` `totalCostUSD` in its transcript.
- **Skills (1 line)**: a scheduled fire passes user-invoked skills through as plain text.
- **Launch line (6 lines)**: the draft's `sh -c` wrapper. It writes the pid, records the exit status and the cost, and pings on any exit.
- **Unproven (2 lines)**: `/loop` expanding in `-p`, and `-w` combined with `-p`. Read these back first.

## 5. Leading words

Reused from the suites where they exist, and never coined where a word is already there:

- **AFK**: Matt's HITL/AFK split (`wayfinder:75`). It recruits "work that needs no human".
- **park**: afk's own word, and the one action it owns. Matt's `needs-info` and HITL are the suite-side forms.
- **checkpoint**, **brief**: loop-me's definitions (`loop-me:21,23`), used as is.
- **ask, confirm, wait**: the suites' own gate verbs (`tdd`, `FIN`, `SDD`). The conflict rule keys on them.
- **pointer** (context pointer): `writing-for-agents`, chief-of-staff.
- **one-way door**: Matt `pr`.
- **durable evidence**: retires "commits, closed tickets, the PR, never a ledger the suite deletes", which appears at three sites in the draft.
- **settled**: retires the draft's three-clause "reported back, nothing running, except a long job". It has strong priors (a settled account, a settled dispute: nothing outstanding).
- **fresh context**: both suites' own phrase (`SDD:10` "never inherit your session's context").
- **Rulings I made**: superpowers' term. The brief names it once as the example of "the suite's own decision log".

## Most contestable calls

1. **No per-suite notes and no reusable run spec.** The only thing that adapts afk to a suite is one generic "ask, confirm, wait" rule applied at each kickoff. This bets that kickoff will find nested asks such as `tdd`'s seam rule. A miss costs a parked unit, not a failed run, but it could park every build step on Matt's suite until the human answers.
2. **Self-answering is cut, and so is decision 5's opt-in.** A goal-to-PR run with no planning session is no longer offered. Both suites forbid self-answering at their front gate, so afk would have to override them, and that override costs lines in every step. The human who wants it runs a short front gate instead.
