---
name: afk
description: Leave this repo's skill suite running unattended while you're away, parking what needs you, and come back to a brief.
disable-model-invocation: true
---

# AFK

The human is about to go AFK. You set up a **run**: an unattended loop that drives the repo's skill **suite** one **step** at a time, each step a subagent started with a fresh context window, inside a budget and a deadline. Whatever needs the human is **parked**: set aside with a question while the rest goes on. The human comes back to a **brief**: decision-ready, linking down to the work.

The suite owns what to build, how, its state, review and landing; the run owns pace, spend, checkpoints, parks and the brief. Where the suite has a mechanism, point at it. Kickoff is live: the human stays until the tracer run passes.

If `.afk/pid` in an `afk/*` worktree names a live process, a run is in flight: show the controls instead.

## Kickoff

1. **Suite.** Read the suite's entry skill (a router or bootstrap) and the skills it names, on disk. Record as pointers (a path and section): the next unit (the largest piece the suite runs in one session, such as a ticket or a whole plan), the step skill, the landing skill, the park channel with any marker it requires, and the done signal per unit and overall. A suite setup that never ran is the human's to run now; with no suite, stop. Done when every pointer has a path and every progress and done pointer reads durable evidence (commits, closed issues, the PR), never state the suite deletes when it finishes.
2. **Worktree and preflight.** Create branch `afk/<slug>` in its own worktree, copy in the gitignored files the suite needs, and add `.afk/` to `$(git rev-parse --git-common-dir)/info/exclude`; everything from here runs there. Check: the tree is clean; an empty commit made and read with `git log -1 --format='%an <%ae> %G? %GS'` shows the human's configured identity (one git guessed, such as a hostname email, fails), then is reset away; the suite's tracker CLI is authenticated; `git push -u origin afk/<slug>` works, or landing will stay local. Tell the human once that guardrails are their own settings and branch protection is the hard guarantee. Done when every check passes or the human accepts the failure.
3. **Front gate.** Run the suite's planning front with the human now, committing what it writes. Done when the next-unit pointer, completed with the paths the front gate wrote, finds approved work. Alternatively the human opts in to **self-answering**: write their goal, and the run takes the human's side of every ask the suite would put to them.
4. **Gate sweep.** Read the step and landing skills end to end, plus everything they tell the agent to run, and list every place the text asks, confirms, waits, offers a menu or needs an input. Give each the first disposition that fits: answered at the front gate (point at the artifact, such as a spec's confirmed decisions); a declared preference (the answer in the suite's own terms); the suite's own rule for deciding alone; self-answered, with the opt-in; or park. A menu's merge option is never the answer. A cleanup that deletes ignored files (such as `git clean -fdx`) is an ask too, disposed as "spare `.afk/`" (`-e .afk`). Where the suite uses "parked" for something of its own, name it, so passes keep the two apart. Missing inputs go into the dispatch prompt. Done when every ask has a disposition.
5. **Terms**, asked one at a time: the budget and the deadline (always asked, never defaulted); a ping command taking the message as `$1`, written to `.afk/ping` and run as `sh .afk/ping "<message>"` until the human confirms the text arrived; **checkpoints**, stops that always park; topics whose one-way doors park; landing, a PR into a named base left unmerged or the pushed branch. Write `.afk/run.md`: the goal, this skill's directory, the worktree's absolute path, the pointers, the dispositions, the terms, and empty `## Parked`, `## Steps` and `## Decisions`. Read it back, what will still park first. Done when the human confirms.
6. **Host.** Read `harnesses/<harness>.md` in this skill's directory if it exists; otherwise map each property from the harness's docs and `--help`, marking each mapping untested. The properties: a host that runs pass after pass with nobody typing, each pass reading `loop.md` afresh; fresh-context subagents; waits that hold a turn open until background work reports; a spend cap and a deadline watchdog outside the agent's judgement; blocked actions denied, never prompted; keep-awake; an exit ping that fires however the run ends, with its spend and the brief's path. End leaves `.afk/ended`: a host that reruns passes from outside stops when it exists. With no subagents, each step runs as a fresh process of the harness's CLI. Write each mechanism into `run.md`. Done when each property has a mechanism, or a gap the human accepts.
7. **Tracer run.** Launch the real host with a budget of a dollar or two and this prompt: "Tracer pass of an /afk run. Ping `afk tracer`. If `.afk/tracer` is absent, create it and schedule the next pass a minute ahead; otherwise end without scheduling." Delete `.afk/tracer` and `.afk/ended` after each try. Done when the human confirms two `afk tracer` pings and the exit ping arrived with their text; otherwise fix the host and repeat.
8. **Launch** the host with the run's budget and deadline and the loop prompt "One pass of an /afk run: read `<skill dir>/loop.md`, then `.afk/run.md`." Done when the start ping arrives. Give the controls, and say it is safe to leave.

## Controls

Paths are in the run's worktree.

- Status: `.afk/brief.md`, rewritten every pass.
- Answer a park where its ping says, with a reply starting `answer:`.
- Change a setting: edit `.afk/run.md`; every pass rereads it.
- Stop: `touch .afk/stop`; the step in flight settles, then the run writes the brief and ends. Hard stop: kill the process group in `.afk/pid`; the exit ping still fires.
- Resume after a stop, a crash or the cap: remove `.afk/stop` and `.afk/ended`, then launch again with the budget left: run.md's budget less the spend so far, read as the harness file says. The suite's state says where the work is.
