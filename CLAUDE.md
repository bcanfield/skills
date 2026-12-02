Each skill is a folder holding a `SKILL.md`, under `skills/` (ready) or `drafts/` (in progress). Promote a draft by moving its folder from `drafts/` to `skills/`.

A skill folder holds only what the skill uses when it runs: `SKILL.md` and the files it links to, such as subagent briefs. Design notes, audit logs and other working files belong in `docs/<skill-name>/`.

`docs/<skill-name>/` is where a skill's docs live. Two kinds are committed:
- dated research docs, named `YYYY-MM-DD-<slug>.md`;
- one `DESIGN.md`, which explains how the skill is designed and why.

Other working docs, such as audit logs, can sit beside them locally, and `.gitignore` keeps them untracked.

The top-level `README.md` lists every skill in `skills/`, each one a one-line description with the name linked to its `SKILL.md`. Drafts stay out of it. Update the list whenever you add, rename, remove or promote a skill.

`.claude-plugin/plugin.json` lists every skill in `skills/` under `skills`, so the Claude Code plugin ships only those and never `drafts/` or `docs/`. Update that list alongside the README.

A skill is either user-invoked (`disable-model-invocation: true` in its frontmatter, so only a human can run it) or model-invoked (the default). Choose deliberately when you create one.

A skill that dispatches a subagent says to start it with a fresh context window. Some harnesses fork the parent conversation by default, and the subagent then inherits the very context it was meant to escape.
