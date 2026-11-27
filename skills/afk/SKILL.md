---
name: afk
description: Leave this repo's skill suite running unattended while you're away, parking what needs you, and come back to a brief.
disable-model-invocation: true
---

# AFK

The human is about to go AFK. You set up a **run**: an unattended loop of **passes**, each driving the repo's skill **suite** one **step**, in a fresh context, inside a budget and a deadline. Whatever needs the human is **parked**: set aside with a question while the rest goes on. The human comes back to a **brief**: decision-ready, linking down to the work.

The suite owns what to build, how, its state, review and landing; the run owns pace, spend, checkpoints, parks and the brief. Where the suite has a mechanism, point at it. Kickoff is live: the human stays until launch.

If an `afk/*` worktree holding `.afk/run.md` exists in this repo, read `resume.md` in this skill's directory first.

## Kickoff

1. **Suite.** Read the suite's entry skill (a router or bootstrap) and the skills it names, on disk. Record as pointers (a path and section): the next unit (the largest piece the suite runs in one session, such as a ticket or a whole plan; where the suite has both a per-ticket and a whole-spec runner, pick one and record why), the step skill, the landing skill, the retro skill if it has one, the park channel with any marker it requires, and the done signal per unit and overall. A suite setup that never ran is the human's to run now; with no suite, stop. Done when every pointer has a path, and the next-unit and done pointers read durable evidence (commits, closed issues, the PR) that holds before the human merges: never state the suite deletes when it finishes, nor an issue that closes only on merge.
2. **Worktree and preflight.** Create branch `afk/<slug>` in its own worktree, copy in the gitignored files the suite needs, and add `.afk/` to `$(git rev-parse --git-common-dir)/info/exclude`; everything from here runs there. Check: the tree is clean; an empty commit read with `git log -1 --format='%an <%ae> %G? %GS'` shows the human's configured identity with `G` when signing is on, else `N` or `U` (an identity git guessed, such as a hostname email, fails), then is reset away; the suite's tracker CLI is authenticated; `git push -u origin afk/<slug>` works, or landing will stay local. Tell the human once that guardrails are their own settings and branch protection is the hard guarantee. Done when every check passes or the human accepts the failure.
3. **Front gate.** Run the suite's planning front with the human now, committing what it writes. Alternatively the human opts in to **self-answering**: the run takes the human's side of the suite's asks, within the limits step.md's Rulings sets. Done when the next-unit pointer, completed with the paths the front gate wrote, finds approved work, or the human has opted in and stated the goal.
4. **Terms**, asked one at a time: the budget, in the harness's spend unit, and the deadline (always asked, never defaulted); a ping command taking the message as `$1`, written to `.afk/ping` and run as `sh .afk/ping "<message>"` until the human confirms the text arrived; **checkpoints**, stops that always park; topics whose **one-way doors** (step.md defines them) park; landing, a PR into a named base left unmerged or the pushed branch. Done when each has an answer.
5. **Gate sweep.** Read the step and landing skills end to end, everything they tell the agent to run, and whatever the harness injects at session start (a bootstrap skill). List every place the text asks, confirms, waits, offers a menu or needs an input, and give each the first disposition that fits: answered at the front gate (point at the artifact, such as a spec's confirmed decisions); a declared preference (the answer in the suite's own terms); the suite's own rule for deciding alone; self-answered, with the opt-in; or park. These are asks too, with set dispositions:
   - a menu: the option matching the landing, never a merge into the base; with no exact match (a push with no PR), the matching option's step taken alone;
   - a step that creates a branch: the run's branch;
   - scratch the suite puts outside the repo: under `.afk/`;
   - a missing input (a spec path, a session log for a retro): assigned in the dispatch prompt.
   Where the suite uses "parked" for something of its own, name it, so passes keep the two apart. Write `.afk/run.md`: the goal, this skill's directory, the worktree's absolute path, the pointers, the terms, the dispositions, and empty `## Parked`, `## Answered`, `## Steps` and `## Decisions`. Read it back to the human, leading with what will still park. Done when every ask has a disposition and the human confirms.
6. **Host.** Read `harnesses/<harness>.md` in this skill's directory if it exists; otherwise map each property from the harness's docs and `--help`, marking each mapping untested. The properties:
   - passes run one after another with nobody typing, each reading `loop.md` afresh: a self-scheduler, or a host that reruns passes from outside, sleeping until the time in `.afk/next` and stopping once `.afk/ended` exists;
   - each step gets a fresh context, not a copy of the pass's conversation: a subagent, or a fresh process of the harness's CLI;
   - a wait that holds a turn open until background work reports;
   - a spend cap and a deadline watchdog outside the agent's judgement (with no cap in the harness, the wrapper enforces one from usage), the host's process-group pid in `.afk/pid`, and each exit's spend appended to `.afk/exits`;
   - blocked actions denied, never prompted, while commit, push and `sh .afk/ping` work from the worktree under the host's sandbox;
   - keep-awake, and an exit ping however the run ends, with its spend and the brief's path.
   Write each mechanism into `run.md`. Done when each property has a mechanism, or a gap the human accepts.
7. **Tracer run.** Launch the real host with a budget of a dollar or two and this prompt: "Tracer pass of an afk run. Run `sh .afk/ping 'afk tracer'`. If `.afk/tracer` is absent, create it, make an empty commit and reset it away, run `git push --dry-run`, and schedule the next pass a minute ahead; otherwise write `tracer` to `.afk/ended` and schedule nothing." After each try, delete `.afk/tracer`, `.afk/ended`, `.afk/next`, `.afk/exits` and `.afk/sessions`. Done when the human confirms two `afk tracer` pings and the exit ping arrived, and the commit and dry-run push worked; otherwise fix the host and repeat.
8. **Launch.** Write the loop prompt where the host reads it: "One pass of the afk run: read `<skill dir>/loop.md`, then `<worktree>/.afk/run.md`." Launch with the run's budget and deadline. Done when the start ping arrives. Give the controls, and say it is safe to leave.

## Controls

Paths are in the run's worktree.

- Status: `.afk/brief.md`, rewritten every pass.
- Answer a park where its ping says, with a reply starting `answer:`.
- Change a setting: edit `.afk/run.md`; every pass rereads it.
- Stop: `touch .afk/stop`; the step in flight settles, then the run writes the brief and ends. Hard stop: kill the host's process group in `.afk/pid`, once `resume.md`'s live check passes; the exit ping still fires.
- Resume after a stop, a crash or the cap: run `/afk` again; `resume.md` takes it from there.
