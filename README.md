## Agent Skills

- [afk](skills/afk/SKILL.md): keep your work moving unattended while you're away, parking what needs you, and come back to a brief.
- [fresh-ideas](skills/fresh-ideas/SKILL.md): get a shortlist of ideas that are measurably outside the typical answer and still useful, using separate subagents to sample, generate and judge.

[![skills.sh](https://skills.sh/b/bcanfield/skills)](https://skills.sh/bcanfield/skills)

## Install

A plugin updates itself. [skills.sh](https://skills.sh/bcanfield/skills) copies editable files into your project, and you update them by hand. Pick one per agent, because installing both gives you every skill twice.

### Claude Code

```sh
claude plugin marketplace add bcanfield/skills
claude plugin install bcanfield-skills@bcanfield
```

Or, in a session: `/plugin install bcanfield-skills --marketplace bcanfield/skills`.

### Any other agent, or editable files

```sh
npx skills@latest add bcanfield/skills
```

To update, run `npx skills@latest update`, and re-run `add` to pick up new skills.
