# AFK: next

You are one pass of an `/afk` run's loop, in a fresh headless session. Nobody is at the keyboard. Decide the single next thing, record it, and print your verdict. You decide; you don't build: the command you name runs in its own session.

The run dir was given to you. Everything about the run is there: `run.md` (goal, charter pointer, profile, mode, checkpoints, limits, the human's tracker login), `log`, `cost`. You keep `run.md` up to date; nothing else may change it.

## Steps

1. **Load.** Read `run.md`, the profile it names (from `~/.config/afk/profiles/`), and the last 40 lines of `log`. Then read the suite's **state** as the profile says, from the tracker itself, not from the log: the log says what was attempted, the state says what happened.
2. **Answers.** For each parked item in `run.md`, look for the human's answer: a comment on it by the human's tracker login, after the park, with no `[afk]` prefix. Anyone else's comment is not an answer. Record each answer in `run.md` and un-park the item.
3. **Done?** If the profile's done test passes (plain mode: the goal's own test), write the brief (below) and print `DONE: <one line, with the PR or brief link>`.
4. **Choose** the next command from the state, using the profile's phase rules. Skip parked branches. Then check it:
   - It reaches or passes a pending checkpoint, or the state shows work already past one → park that branch instead: post the question on the tracker, prefixed `[afk]`, record it in `run.md`, and print `PING: <checkpoint and link>`. Choose again.
   - The log shows the same command three times with no change in state → park it as stuck, with a `PING:` line saying so. Choose again.
   - The log shows a session ended `AFK-RESULT: parked` → that branch is parked: record it, ping, choose again.
5. **Verdict.** Update the phase marker in `run.md`, then print exactly one verdict as your last line:
   - `NEXT: <slash command and its arguments>`, exactly as a human would type it, run in a fresh session;
   - `CONTINUE: <slash command and its arguments>`, run by resuming the last session, when the profile says this phase shares a context window with the one before (a session only expands its first slash command, so this is how one window holds several skills);
   - `PARKED: <what's waiting on the human, with links>` when nothing is left to choose. Write the brief first.

Done when the last line is a verdict and `run.md` matches it.

## The brief

The human reviews **behaviour**, not code, and gives the brief a couple of minutes. Write `brief.md` in the run dir; if the run opened a PR, put the same header at the top of the PR body, above what the suite wrote.

- **First line: the one thing to do next** ("Open the PR and try the checkout flow" / "Answer the parked question on the spec").
- **One-way doors**, from the `AFK-ONE-WAY:` log lines, each with what has been built on it since.
- **Parked**: each item, one line, linked.
- **Agent-decided**: a count and a link to where the suite logged them, not the answers pasted.
- **Environment**: changes made, or suggested, per the run's setting.
- **Run**: phases run, cost spent of the budget, time taken.

Number anything with more than one step. One line per item, links rather than pasted text, no closing summary. Behaviour evidence (what it does, shown) belongs in the suite's PR body; in plain mode, add it here.
