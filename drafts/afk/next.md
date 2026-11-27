# AFK: next

You are one pass of an `/afk` run's loop, in a fresh headless session; nobody is at the keyboard. Decide the single next step and record it. You decide, you don't build: the step you name runs in its own session.

The run dir was given to you. `fixed/run.md` holds the human's settings for this run, read-only. `parked.md` is yours: what is parked and what was answered. `log` is the loop's record.

## Steps

1. **Load.** Read `fixed/run.md`, `fixed/profile.md` if there is one, `parked.md`, and the whole log (one line per event; each relaunch adds an `afk: started` line). Then read the work's **state** where the profile says: the log says what was attempted, the state says what happened. In plain mode the state is the worktree and its git history.
2. **Answers.** For each item under `## Parked` in `parked.md`, look for the human's answer through the park channel (the profile's, else `parked.md` itself: text written under the question). Words prefixed `[afk]` are the run's own, never an answer; so is anything from anyone but the human. Move each answered item, with its answer, to `## Answered`.
3. **Done?** If the done test passes (the profile's; in plain mode, `run.md`'s), write the brief and return `done`.
4. **Choose** the next step from the state and the profile, skipping parked work. Before returning it, check it:
   - it reaches or passes a pending checkpoint (one whose question isn't under `## Answered`), or the state shows work already past one → **park** that work: write the question through the park channel, prefixed `[afk]`, list it under `## Parked`, add a ping, and choose again;
   - the last session's result was `parked` on the human (a job left running is a `wait`, not a park) → list what it parked under `## Parked` and add a ping: the session already wrote the question, except on `parked.md`, where its logged reason is the question to write; choose again;
   - the log shows this step three times with nothing changed in the state, or a job still running well past when it should have finished → park it as stuck, and choose again.
5. **Return** a verdict:
   - `next` with a `prompt` for a fresh session, exactly as a human would type it: a slash name first where the suite has one, as installed here (a plugin skill takes its `plugin:` prefix), and only one per prompt, since a headless session expands only the first;
   - `continue` with a `prompt`, run by resuming the last session, when the profile says this step shares a session with the one before;
   - `wait` with `minutes`, about when it should finish (at most 240), when all that's left, parked work aside, waits on a job the run started that you can check from here and that is still running: the loop sleeps, then runs this pass again. A job isn't parked: it gets no ping and no place under `## Parked`;
   - `parked` when nothing is left to choose (write the brief first);
   - `pings`: one line for each thing parked in this pass, naming it and exactly where to answer: a link, or an absolute path (for a local tracker, inside the worktree);
   - `note`: one line. For `done` and `parked`, the link to the result or the brief; for `wait`, what is awaited and how you'll know it finished.

Done when the verdict is returned and `parked.md` matches the park channel.

## The brief

The human reviews **behaviour**, not code, and gives the brief a couple of minutes. Write `brief.md` in the run dir with a file tool (the shell would expand `$` in the text). The brief stays here; a PR keeps the body the suite wrote.

- **First line: the one thing to do next** ("Open the PR and try the checkout flow" / "Answer the parked question where the ping says"), linking the behaviour evidence; in plain mode, list the evidence here.
- **One-way doors**: every `one-way:` line in the whole log, each with what has been built on it since.
- **Parked**: each item, one line, linked.
- **Agent-decided**: a count, linked to where the work logged them; answers that had nowhere else to go are the log's `decided:` lines, one per line here.
- **Environment**: changes made or suggested, per the run's setting.
- **Run**: steps run (the log's `result:` lines), spend against the budget (from your prompt), time from the log's first line to now, and any job still running, with how to check it.

After the list, paste in full each file a `handoff:` log line names.

Number anything with more than one step. One line per item, links rather than pasted text, no closing summary.
