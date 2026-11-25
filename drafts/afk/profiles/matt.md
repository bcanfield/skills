# Suite profile: Matt Pocock's skills

Drafted from mattpocock-skills 1.3.1. This is the worked example: copy its shape when drafting a profile for another suite.

**Detect**: the skills are installed (`/mattpocock-skills:ask-matt` as a plugin, or `/ask-matt` via `npx skills`) and `docs/agents/issue-tracker.md` exists. Installed without that file means `/setup-matt-pocock-skills` hasn't run in this repo: that's kickoff work, done with the human.

Use slash names exactly as this machine lists them (plugin installs prefix them with `mattpocock-skills:`).

## Next step

Read `ask-matt`'s SKILL.md as the route map; it is the router, so the flow is its call, not yours. The common phases, read from the tracker rather than trusted from the phase marker:

| State | Next |
|---|---|
| no plan yet, effort fits one session | `NEXT: /grill-with-docs <goal>` |
| no plan yet, effort is foggy and multi-session | `NEXT: /wayfinder <goal>` (charts the map) |
| a map with open, unblocked tickets | `NEXT: /wayfinder <map>` (resolves one ticket) |
| grilling just finished in the last session | `CONTINUE: /to-spec`, then `CONTINUE: /to-tickets` |
| a map with no open tickets | `NEXT: /to-spec <map>`, then `CONTINUE: /to-tickets` |
| open implementation tickets | `NEXT: /implement-spec <spec>`, or `NEXT: /implement <ticket>` one per session |
| all tickets closed, no review yet | `NEXT: /code-review <integration branch>` |

**Phases**: grill, `/to-spec` and `/to-tickets` share one context window (Matt's context hygiene), hence `CONTINUE`. Everything else gets a fresh session: each wayfinder ticket (it resolves one per session), each `/implement` ticket. `/implement-spec` is one long session that runs its own worktrees and subagents; give it the run's longest timeout.

## State

The tracker named in `docs/agents/issue-tracker.md`, through that file's operations (GitHub, GitLab or local `.scratch/`). Auth check: `gh auth status` or `glab auth status`; nothing for local.

- **Charter**: the `wayfinder:map` issue, else the spec `/to-spec` published, else (small work) a ticket for the goal.
- **Answers are logged in**: a wayfinder ticket's resolution comment and the map's Decisions so far; the spec's Implementation Decisions; ADRs and `GLOSSARY.md`.

**Done test**: every ticket under the charter is closed, the full test suite passes on the integration branch, `/code-review` ran with its findings fixed, and a PR is open with a `/pr` body, unmerged.

## Gates

**proxyable**: in `self` mode, answer with your recommendation, tagged "(agent-decided)"; in `live` mode, park. **checkpoint**: always park. Unlisted "ask the user" lines are proxyable.

| Where | Gate | Tag |
|---|---|---|
| `/grilling` (inside `/grill-with-docs`, `/wayfinder`, `/triage`) | each round's answers; "do not act until the user confirms" | proxyable |
| `/domain-modeling` | term conflicts; whether to write an ADR | proxyable. A decision worth an ADR is a one-way door: flag it |
| `/to-spec` | "check with the user that these seams match" | proxyable |
| `/to-tickets` | granularity and edges; "iterate until the user approves" | proxyable |
| `/tdd` | "confirm the seams with the user" | proxyable: reuse the spec's seams |
| `/implement`, `/code-review` | ambiguous reference; which fixed point, which spec | proxyable: the charter, and the integration branch's merge-base |
| `/prototype`, `wayfinder:prototype` tickets | the human reacting to the prototype | checkpoint. Building it is AFK; the skill's own "user isn't reachable" default picks what to build |
| `wayfinder:task` tickets, `/wizard` | sign-ups, credentials, access, money, dashboards | checkpoint, unless the agent can do it alone with nothing irreversible |
| `/wayfinder` charting | "no fog: stop and ask the user how to proceed" | proxyable: merge onto the main flow |
| `/wayfinder` | ruling a ticket out of scope | proxyable. List scope cuts in the brief |
| `/triage` | "wait for direction"; a `ready-for-human` outcome | proxyable; `ready-for-human` is a checkpoint |
| `/retro` | "present candidates to the user" | per the run's environment setting |

`/pr`'s one-way or two-way door call isn't a gate: copy it into the brief.

**Conflict.** Wayfinder says an agent answering its own grilling "has broken this". The `/afk` preamble overrides it in `self` mode: the human delegated their side for this run, and every answer carries the tag so it can be reopened.

## Limits

Add to the run's limits: merging the integration branch or PR (`/implement-spec` stops at "mark it ready for review"; keep it there). Pushing `research/<name>` and `prototype/<name>` branches is fine: they are never merged.

## Native autonomy switch

None. The preamble is the switch.
