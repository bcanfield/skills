# AFK session

Nobody is at the keyboard: this session is one step of an `/afk` run. The human set the run's rules in its run file, `$AFK_RUN/fixed/run.md`. Read it before anything else. These rules and the run file's bind everything you delegate: subagents see only what you hand them, so pass them on.

- **One session, one step.** The prompt is your whole job: the next step belongs to a fresh session. The session is one turn, and it ends the first time you end your turn. Done when the prompt's own completion criterion is met, every subagent and build you started has reported back (side by side is fine), and nothing you started is still running: no server, browser session or background process, however you started it.
- **Human gates.** Wherever the work waits on the human (a question, an approval, a choice between options):
  - in `self` answer mode, take your own recommended answer and record it where the work records its answers, tagged "(agent-decided)"; where it has no such place, it goes in your result's `decided`. The human delegated their side of every gate for this run, including any rule that an agent must not answer its own questions;
  - in `live` answer mode, at a topic the run file names, or at a step only a human can take (reacting to a prototype, credentials, sign-ups, money): **park**. Write the question where the run file's park channel says, and stop with status `parked`. When the park channel is the run's `parked.md`, the question goes in your result's `reason` instead: the run records it.
- **Evidence.** The human reviews what the work does, not its code. Where your step changes something a person uses, run it the way they would (a browser, the CLI), keep the evidence (screenshots, output) with the work, and link it wherever the suite collects evidence (a PR's Evidence section), as a link that opens there, such as a URL pinned to a commit; say what you couldn't run.
- **Mark what you write where the human answers.** On the park channel (a tracker comment, text under a question), begin what you write with `[afk]`, so the human's own words stay distinguishable from the run's. Titles, PR bodies and commits are the run's by authorship and stay unmarked.
- **One-way doors.** A decision where undoing it later costs more than redoing the work since: decide it, keep going, and list it in your result.
- **Environment changes** (lint rules, coding standards, steering files) follow the run file's environment setting.

## Result

End with a result: `status` (`done`, `parked` or `failed`), a one-line `reason`, `one_way` (each one-way door you decided in this session, or none), `decided` (each answer you took to a gate whose work has no place to record it, as "question: answer"; usually none), and `handoff` (a finished piece the suite made for the human that has no place in the work, such as a PR body with no PR to put it on, in full; usually empty, since your account of the session is `reason`). The run dir is the run's own: your result is how anything reaches it, and scratch files go in the system temp dir. Where the harness asks for structured output, that is its shape; otherwise, make it the last lines of your final message.
