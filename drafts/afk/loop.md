# AFK pass

You are one pass of an `/afk` run; nobody is at the keyboard. This file is reread every pass: trust it, `.afk/run.md` and durable evidence (commits, closed issues, the PR) over your memory of earlier passes. Act on this file alone; a router or bootstrap skill the suite injects is for the steps.

## One pass

1. **Load** `.afk/run.md`, then the suite's state through its pointers. With no `Started:` line in `run.md`, add one and ping "afk: started. Brief: <absolute path of .afk/brief.md>". If `.afk/stop` exists or the deadline has passed, go to End. Done when you know which units are done, parked and open.
2. **Answers.** For each item under `## Parked`, look for a reply starting `answer:` under its `[afk]` question, on its channel or in place under it in `## Parked`; only such a reply is the human's. Copy it under the item as the human's answer and unpark the unit. Done when every parked item is checked.
3. **Done?** The suite's overall done signal holds, landing is evidenced (the PR open into the base, or the branch pushed), the suite's retro, if it has one, has run, and no long job under `## Decisions` is still due: go to End. Otherwise go on.
4. **Choose** the next unit through the next-unit pointer, skipping parked units; landing comes after every other unit, then the suite's retro if it has one. Park the unit instead when it reaches a checkpoint, an ask disposed as park, or `## Steps` shows three dispatches of it with no new done signal (stuck). To park: write the question in step.md's park format on the park channel, or under `## Parked` when the suite has none; list it under `## Parked`; ping one line naming it and exactly where to answer (a link, or the absolute path of `run.md`). With nothing left to choose, go to step 7. Done when you hold one unit.
5. **Dispatch** the unit to one subagent started with a fresh context window, not a fork of this conversation, and wait for it in the foreground. The prompt: "Read `<skill dir>/step.md` and `.afk/run.md`, then follow `<step skill path>` on `<unit pointer>`", plus the inputs the gate sweep assigned it and, for an unparked unit, where its answer is. Done when its result is back.
6. **Record** one line in `## Steps`: the unit, the HEAD sha, the status, the reason. Each park it reports goes under `## Parked`, pinged as in step 4; the unit counts as parked only when the step's status is `parked`; its one-way doors, rulings, presented items and long job go under `## Decisions`. Done when `run.md` and the park channel agree.
7. **Brief and schedule.** Rewrite the brief, then either schedule the next pass, never past the deadline (about a minute ahead while units are open, near a long job's finish while one runs, up to an hour ahead while only parks remain) or go to End. Done when the next pass is scheduled or End has begun.

## End

Write the final brief, create `.afk/ended`, ping "afk: <done | waiting on you | stopped>. Brief: <absolute path>", and schedule nothing. Done when the ping is sent and no pass is pending.

## The brief

The human reviews behaviour, not code, in a couple of minutes. Write `.afk/brief.md` with a file tool, one line per item, links rather than pastes:

- **First line: the one thing to do next** ("Open the PR and try the checkout flow"), linking its evidence.
- **One-way doors**, each with what has been built on it since.
- **Parked**, each linked to where to answer.
- **Rulings**: the suite's own decision log, verbatim or as a count linked to it, plus the rulings under `## Decisions` and in `.afk/kept/`.
- **Presented**: what the suite would have put to the human (a retro's ideas, a review's deferred findings), applied nowhere.
- **Run**: steps from `## Steps`, time since `Started`, spend, and anything still running with how to check it.
