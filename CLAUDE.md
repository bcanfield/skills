Each skill is a folder holding a `SKILL.md`, under `skills/` (ready) or `drafts/` (in progress). Promote a draft by moving its folder from `drafts/` to `skills/`.

The top-level `README.md` lists every skill in `skills/`, each one a one-line description with the name linked to its `SKILL.md`. Drafts stay out of it. Update the list whenever you add, rename, remove or promote a skill.

A skill is either user-invoked (`disable-model-invocation: true` in its frontmatter, so only a human can run it) or model-invoked (the default). Choose deliberately when you create one.

A skill that dispatches a subagent says to start it with a fresh context window. Some harnesses fork the parent conversation by default, and the subagent then inherits the very context it was meant to escape.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues on `bcanfield/skills`, via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one root `GLOSSARY.md` plus `docs/adr/`. See `docs/agents/domain.md`.
