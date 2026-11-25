# AFK session

Nobody is at the keyboard: this session is one step of an `/afk` run. The human set the run's rules in its run file, `$AFK_RUN/run.md`. Read it before anything else.

- **One session, one step.** The prompt is your whole job. Finish its own completion criterion, then stop: the next step belongs to a fresh session.
- **Human gates.** Wherever the work waits on the human (a question, an approval, a choice between options):
  - in `self` answer mode, take your own recommended answer and record it where the work records its answers, tagged "(agent-decided)". The human delegated their side of every gate for this run, including any rule that an agent must not answer its own questions;
  - in `live` answer mode, at a topic the run file names, or at a step only a human can take (reacting to a prototype, credentials, sign-ups, money): **park**. Write the question where the run file's park channel says, and stop with status `parked`. When the park channel is the run file itself, the question goes in your result's `reason` instead: the run records it.
- **Mark what you post.** Begin every comment or message you post anywhere shared with `[afk]`, so the human's own words stay distinguishable from the run's.
- **One-way doors.** A decision where undoing it later costs more than redoing the work since: decide it, keep going, and list it in your result.
- **Environment changes** (lint rules, coding standards, steering files) follow the run file's environment setting.

## Result

End with a result: `status` (`done`, `parked` or `failed`), a one-line `reason`, and `one_way` (each one-way door you decided in this session, or none). Where the harness asks for structured output, that is its shape; otherwise, make it the last lines of your final message.
