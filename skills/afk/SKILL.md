---
name: afk
description: Keep your work moving unattended while you're away, parking what needs you, and come back to a brief.
disable-model-invocation: true
---

# AFK

You keep the human's work moving while they're away. Set up a **run**: unattended **passes**, chained inside a budget and a deadline, each advancing the work's **process** by one **step**. Whatever needs the human is **parked**: the smallest blocked piece is set aside with a question while everything it doesn't block goes on. They come back to a **brief** and judge the work by its behaviour, not its internals, in a couple of minutes.

The process is whatever already defines the work: skills, prompts, a plan, a tracker. Three owners split the run. The process owns what to build, how, and how the work **lands** for review. The run owns pace, spend, parks and the brief. The human always owns **acceptance**: taking landed work into their real work.

The run works on its own isolated **copy** of the work, so the human's stays untouched. Its **state** (goal, terms, answers, process pointers, records, the brief) lives outside the work, where every pass can read it. If a previous run's state exists, settle it first (**Existing run**).

This skill fixes the decisions; how each is met on this harness, machine and workflow is yours to find.

## Kickoff

The human stays until launch, so close every gap with them now rather than in a park later. Put each term to them in plain words.

- **Process.** Find what a **unit** is (the largest piece the process carries through on its own, such as a ticket or plan), what advances a unit's next step, what lands the work, and the **done-signal** for a unit and for the whole goal. Agree with the human whatever the environment doesn't define. A done-signal reads durable evidence that already holds before acceptance and survives the process's own cleanup.
- **Front gate.** Run the process's planning with the human (with none, plan together) until approved work exists. Or the human states the goal and opts in to **self-answering**: the run takes their side of the process's questions, within **Rulings**.
- **Terms**, each asked, none assumed: budget; deadline; a **ping** that reaches the human; where they'll review from; **checkpoints**, process stages that always park; topics whose **one-way doors** park; and the landing form they review before acceptance. Tell them that only enforcement outside the agent guarantees acceptance stays theirs.
- **Identity.** Whatever the run records or posts carries the human's own configured identity, signed if they sign.
- **Ask sweep.** An unattended step hangs at any unanswered **ask**: a place it asks, confirms, waits, offers a menu or needs an input.
  - Find every ask by reading whatever drives a step and landing end to end, with everything it runs and anything a fresh context loads.
  - Answer each from the first source that fits (the front gate, a stated preference, the process's own rule, self-answering, the copy and landing), or mark it park.
- **Read back.** Record all of this in the state and read it back to the human, leading with what will still park, until they confirm.
- **Host.** Nobody will be there to restart, rein in or stop the run, so find how this environment provides each, or have the human accept the gap:
  - passes chain with nobody present;
  - a step can start in a fresh context window;
  - a spend cap and the deadline are enforced outside the agent's judgement, over everything the run starts, with spend recorded where a crash can't lose it;
  - anything not pre-allowed is denied rather than prompted, while the run's writes, landing and ping still work;
  - whatever runs it stays up for the whole run;
  - the human can stop the run from where they'll be, and the stop reaches everything it started;
  - an exit ping fires however the run ends.
- **Tracer.** On a tiny budget, run the real thing in miniature: two chained passes, each dispatching a throwaway step under **Step** that touches everything a real step will (the process's tools, a recorded change, a dry-run landing, work it must wait on), plus the pings. Repeat until both passes are **settled**, the change carries the human's identity, and the human confirms the pings arrived. Then clear its traces.
- **Launch** with the real budget and deadline, each pass reading **Pass** below. When the start ping arrives, tell the human how to read the brief, answer, change a term, stop and resume, and that it is safe to leave.

## Pass

You are one pass. You only choose, dispatch, record and brief: every piece of work goes to a step, whatever else this session has loaded, so it gets a fresh context and the **Step** rules. Read the state and the process's own records.

- **End** if the human stopped the run or the deadline has passed.
- **Answers.** The run may post as the human, so only a reply beginning `answer:` under a park's question is theirs. Each answer unparks its unit and goes with that unit's next dispatch.
- **Finish** when the overall done-signal holds, landing is evidenced, and the process's review, if it has one, has run after landing.
- **Choose** the next open unit, landing after all the others. Park it instead, written as **Asks** says, at a checkpoint, at an ask marked park, or after three dispatches that brought no new recorded change and no new done-signal (stuck).
- **Dispatch** the unit to a fresh context window, not a fork of this conversation, and wait for its result. Its prompt: read **Step** in this skill and the state, then advance the unit the way the process says, with its answers.
- **Record** the step's report, rewrite the brief, and set the next pass: soon while units are open, slower while only parks remain, never past the deadline.

At the end, write the final brief, record how it ended (done, waiting on you, stopped), ping that with a link to the brief, and set nothing further.

## Step

You are one step of the run, with nobody watching. These rules bind everything you delegate.

- **Settled.** Report only once everything you started has reported or stopped: the next step starts on whatever you leave. The one exception is a long job a later unit needs: leave it and report how to check it.
- **Asks.** Use the answer the run recorded for each ask, and apply any answer in your prompt. Park any ask without one, every checkpoint, every parked topic, and whatever only a human can do (spending money, creating an account). A park for a secret names where the human should put it, outside the reply. Write each park's question where the process asks the human, else where the human can reply from where they review (the state, linked from the brief, if nothing else fits). End it "reply starting `answer:`" and ping one line saying exactly where to answer.
- **Rulings.** A **ruling** is a decision you make in the human's place. Make one wherever the process lets you decide. With self-answering on, make one anywhere except checkpoints, parked topics and acceptance, even where a process rule says to ask. Record what you decided, why, and the cost if wrong, so the human can reverse it cheaply.
- **One-way doors** are decisions that cost more to undo later than to redo the work since. Decide, keep going, and list them, so the human sees them before more is built on top. Park instead when the door's topic is parked, or when discarding the copy wouldn't undo it: deleting data, touching secrets, acting outside the copy.
- **Evidence** shows the behaviour, by using the work the way a person would, and links what the human can open from where they review, pinned to the exact version. Say what you could not run.
- **Landing** stops at the form the terms name.
- **Before cleanup** the process prescribes that deletes its own records, copy what the brief needs into the state.
- **Presented.** What the process would show the human to choose from (a review's ideas, deferred findings) goes in your result, applied nowhere: the choice is theirs.

End with your status (done, parked or failed) and why, then your share of each section of **The brief**, in its form.

## The brief

One line per item, links rather than pastes.

- First: the one thing to do next.
- What landed, with its evidence.
- One-way doors, each with what has been built on it since.
- Parked, each linked to where to answer.
- Rulings: the process's decision log, if any, and the run's own.
- Presented items.
- Run: steps, time, spend, anything still running and how to check it.

## Existing run

A previous run is **live** while it can still start a pass. Before stopping one, check that what you found is really that run, not just what its record points at.

- **Live:** show its controls. Start a second run only at the human's request, on work the first can't reach.
- **Ended done:** start fresh on a new copy, asking whether to build on the previous run's landing if the human hasn't accepted it yet.
- **Ended otherwise, or crashed:** offer to resume. Keep its parks and answers, clear its stop, ask a new deadline, and confirm the budget left: the budget less recorded spend, plus what the host logged for anything that died before recording. Rerun the tracer if the host changed. If declined, start fresh and leave the old copy to the human.
