# Suite profile: Matt Pocock's skills

Drafted from mattpocock-skills 1.3.1.

**Detect**: the suite is on disk (a `mattpocock-skills` plugin, or an `ask-matt/SKILL.md` in a skills folder) and `docs/agents/issue-tracker.md` exists. On disk without that file means `/setup-matt-pocock-skills` hasn't run in this repo.

## Next step

`ask-matt`'s SKILL.md is the route map: read it and follow its flow from the state. A goal with no plan yet starts at `/grill-with-docs <goal>`, or `/wayfinder <goal>` when the effort is foggy and too big for one session; a map with open tickets continues with `/wayfinder <map>`, which resolves one ticket per session.

**Sessions.** Grilling, `/to-spec` and `/to-tickets` share one session, because Matt keeps them in one unbroken context window and `/to-spec` writes from the conversation: `continue` from the grilling session into each, one prompt per skill. Everything else gets a fresh session, each wayfinder ticket and each `/implement` ticket included. `/implement-spec` is one long session that runs its own worktrees and subagents, and resolves the tickets, unless it opened a PR that closes them on merge. `/implement` ends at its commit and leaves its ticket open, so its prompt also asks the session to close the ticket through the tracker doc once the commit lands.

## State

The tracker named in `docs/agents/issue-tracker.md`, through that file's operations (GitHub, GitLab or local `.scratch/`). Auth check: `gh auth status` or `glab auth status`; none for local.

- **Charter**: the `wayfinder:map` issue, else the spec `/to-spec` published, else a ticket for the goal.
- **Answers are recorded in**: wayfinder resolution comments and the map's Decisions so far; the spec's Implementation Decisions; ADRs and `GLOSSARY.md`.

**Done test**: every ticket under the charter is closed (or closed by the run's open PR when it merges), the full test suite passes on the integration branch, `/code-review` ran with its findings fixed, and the work has landed: `pr`, a PR into the base with a `/pr` body, unmerged; `merge`, the integration branch merged into the base; `branch` or no remote, the branch is ready and the brief carries the `/pr` body.

**Park channel**: a comment on the tracker item the question is about. The answer is a later comment on it by the human's login without the `[afk]` prefix. On the local tracker, text the human adds under the question in the file.

## Gates that always park

Every "ask the user" in the suite self-answers in `self` mode except these:

- the human reacting to a `/prototype` or a `wayfinder:prototype` ticket parks. Building it doesn't: the skill's own "user isn't reachable" default picks what to build;
- `wayfinder:task` tickets and `/wizard` park when they need sign-ups, credentials, access or money;
- a `/triage` outcome of `ready-for-human` parks;
- `/retro` follows the run's environment setting.

A decision `/domain-modeling` would record as an ADR is a one-way door. Scope cuts wayfinder makes go in the brief. `/pr`'s one-way or two-way door call is copied into the brief.

## Limits

Unless landing is `merge`, add: merging the integration branch or PR (`/implement-spec` stops at "mark it ready for review"). Pushing `research/<name>` and `prototype/<name>` branches is fine: they are never merged.

## Native autonomy settings

None.
