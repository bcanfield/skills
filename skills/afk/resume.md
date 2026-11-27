# AFK: an existing run

An `afk/*` worktree holding `.afk/run.md` already exists. Settle each one before any kickoff.

- **Live check.** A run is live when the pid in `.afk/pid` is running and `ps -o command= -p <pid>` shows the run's host command; a pid alone may have been recycled after a reboot. Run this check before any hard stop too.
- **Live:** show SKILL.md's controls. Start a second run beside it only when the human asks, on a goal whose units the live run cannot reach.
- **Ended `done`** (`.afk/ended` says done): kick off a new run in a fresh worktree and slug, and ask whether to base it on the open afk PR's branch.
- **Ended otherwise, or crashed** (not live, and no `.afk/ended`): offer to resume. Keep `run.md` with its parks and answers. Ask a new deadline, and confirm the budget left: run.md's budget less the spend in `.afk/exits`, plus, for each session in `.afk/sessions` with no `exits` line, its spend read as the harness file says. Rerun the tracer only if the host changed. Remove `.afk/stop`, `.afk/ended`, `.afk/next` and the `Started:` line, then launch as SKILL.md's step 8. Done when the start ping arrives; the suite's state says where the work is. If declined, a new run takes a fresh worktree and slug, and the old worktree stays for the human to remove.
