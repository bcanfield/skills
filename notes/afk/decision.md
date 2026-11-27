# afk: the reconciled decision (2026-11-27)

Two independent decisions, [decision-minimal.md](decision-minimal.md) and [decision-robust.md](decision-robust.md), built on the ownership maps [map-matt.md](map-matt.md) and [map-superpowers.md](map-superpowers.md). They agree on the shape; this file settles where they differ. It supersedes [design.md](design.md) where the two conflict.

## Agreed by both

- Layout: `SKILL.md` (live kickoff and controls), `loop.md` (the unattended pass, End, the brief), `step.md` (rules every step subagent reads first), `harnesses/claude-code.md` (disclosed harness facts and the launch line, behind a pointer). No per-suite notes, no per-repo file that outlives the run; the run's settings live in `.afk/run.md` in its worktree.
- The **gate sweep** replaces per-suite adaptation: at kickoff, read the suite's step and landing skills and give every place it would ask, confirm or wait for the human a disposition (pre-answered, parked, or answered by an approval the human already gave in the planning front, such as a spec's confirmed decisions). This covers Matt's `tdd` confirmed-seam rule, user-invoked flow skills, superpowers' HARD-GATE, four named stops and finishing menu.
- The ownership table: either decision's §1 (they agree row for row on owners).

## Settled here

1. **Size: the minimal budget**, about 85–100 lines in all, harness file included.
2. **Taken from the robust decision:**
   - **Copy before cleanup**: before the suite deletes state the brief links (superpowers deletes its ledger, rulings and test logs), the pass copies what the brief needs.
   - **Tracer run**: before the human leaves, a couple of trivial passes and the exit ping prove the host on this harness. Short.
   - **Caps outside judgement**: budget and deadline are enforced by the harness or a watchdog wherever one exists; the harness file names Claude Code's.
   - **Landing**: ends at an unmerged PR or a pushed branch; the merge is the human's, whatever the suite's menu offers.
3. **Self-answering stays, as an opt-in** (the human has used it). The suite's own rule stands unless the human opted in at kickoff; each self-answer is recorded as a ruling (what, why, cost if wrong) where the suite records answers, else in the brief.
4. **Environment**: the suite's retro runs after landing if it has one; its ideas go in the brief, applied nowhere. No `apply` setting.
5. **Leading words**: the suites' own where they exist (HITL/AFK, brief, checkpoint from `loop-me`, ruling from superpowers, one-way door from `pr`, context pointer); afk coins only **run**, **park** and **gate sweep**.

## Changed after the cold audits

6. **Parks within a unit**: a unit can be a whole spec or plan, so a step parks the smallest blocked piece (a ticket or task) and keeps working everything unblocked; the unit counts as parked only when nothing unblocked is left.
7. **A generic host contract**: SKILL.md lists the host properties any harness must map, End leaves `.afk/ended` for a host that reruns passes from outside, a harness with no subagents runs each step as a fresh CLI process, and kickoff writes each chosen mechanism into `run.md`, so step.md points there, not at a harness file.
