# Making this repo discoverable and installable through skill marketplaces

Researched 2026-12-02 against primary sources. Source code was read at `vercel-labs/skills@e097e34892e30a76539f93a228a84a321321c2f7` (main, pushed 2026-12-02) and `agentskills/agentskills@83021e2be457a9b6679148719c1f6074f0ad975e`. Repo state checked: branch `creativity`, working tree of `/Users/bcanfield/Documents/Git/personal/skills`.

## Short answer

**`npx skills add bcanfield/skills` already works with no further setup, and drafts will not be installed.** skills.sh has no submission step: a repo is listed once somebody installs it through the CLI with telemetry on. The remaining work is optional, except one item that depends on whether you want a Claude Code marketplace.

Required for the thing you already advertise (`npx skills add`): nothing.

Required only if you want `/plugin marketplace add bcanfield/skills` to work:
1. Add `.claude-plugin/marketplace.json` (example below). Nothing else is needed; `plugin.json` is optional.

Worth doing (nice to have, ordered by value):
1. Install it yourself once from a clean directory with telemetry on, so skills.sh creates the repo page (the listing trigger).
2. Add a `LICENSE` file (none exists) and a `license:` line in each SKILL.md. Third parties installing a public repo need to know the terms.
3. Fix the README: it has a stray empty bullet (`- `) at the end of the skill list, and the install line has no description of what `npx skills` is.
4. Decide about `disable-model-invocation: true`. It is Claude Code specific, not Agent Skills spec; the spec's reference validator rejects it. Harmless to the `skills` CLI and to Claude Code. See gaps.
5. Optionally add `skills.sh.json` (only groups skills on the skills.sh repo page; pointless with two skills).
6. Optionally add the skills.sh badge to the README.

Not needed: `package.json`, `skills.sh.json` `paths`, any submission form, `metadata.internal` on drafts (see below).

## skills.sh and the `skills` CLI

### How listing works (confirmed, primary)

- skills.sh ranks by anonymous install telemetry from the CLI: "The skills leaderboard ranks skills based on anonymous telemetry data collected from the `skills` CLI." https://skills.sh/docs
- "Skills appear on the leaderboard automatically through anonymous telemetry when users run npx skills add <owner/repo>. Once your skill is installed by users, it will be tracked and appear in the rankings based on its installation count." https://skills.sh/docs/faq
- No submission form or crawl is documented on skills.sh/docs or /docs/faq. I found no primary source describing one. Not confirmed absent, only undocumented.
- The CLI sends GitHub repo and skill identifiers only for repos GitHub confirms public; `DISABLE_TELEMETRY=1` or `DO_NOT_TRACK=1` disables it. https://github.com/vercel-labs/skills/blob/e097e34892e30a76539f93a228a84a321321c2f7/docs/troubleshooting.md (Telemetry section). Consequence: your own installs only count if telemetry is on and the repo is public (it is).
- A repo page "lists every skill we have seen from a GitHub repo"; the badge is `[![skills.sh](https://skills.sh/b/owner/repo)](https://skills.sh/owner/repo)`. https://skills.sh/docs and https://skills.sh/docs/customize
- skills.sh also runs "routine security audits" of listed skills (https://skills.sh/docs); details of the audit are not documented there.
- Ranking threshold, delay between first install and appearance, and any minimum install count: not documented (unverified).

### How the CLI discovers skills in a repo (confirmed from source)

Docs: https://github.com/vercel-labs/skills/blob/e097e34892e30a76539f93a228a84a321321c2f7/docs/creating-skills.md. Code: `src/skills/discovery.ts` (`discoverSkills`) at the same commit.

- Search locations, in priority order: repo root (if it has `SKILL.md`), `skills/`, `skills/.curated/`, `.experimental/`, `.system/`, then each supported agent's project dir (`.claude/skills/`, `.agents/skills/`, ...), plus any `paths` in `skills.sh.json`, plus paths declared in `.claude-plugin/marketplace.json` / `plugin.json`. Each container is walked up to 3 levels deep, and the walk stops below a directory that has a `SKILL.md`.
- **`drafts/` is not a search location**, so `drafts/review-packet` is not found by a normal `npx skills add bcanfield/skills`.
- Two ways drafts could still be found (both in `discoverSkills`):
  1. `--full-depth` flag: also runs the recursive `findSkillDirs` over the whole repo.
  2. Fallback: "If no skills are found in standard locations, a recursive search is performed" (`if (skills.length === 0 || options?.fullDepth)`). Only triggers if `skills/` were ever empty. Moving the last skill out of `skills/` while a draft exists would silently publish drafts.
  The recursive search skips only `node_modules`, `.git`, `dist`, `build`, `__pycache__` (`SKIP_DIRS`); it would also reach `.claude/worktrees/*` if a user cloned a repo that tracked them, but those are gitignored globally and are not tracked.
- Required frontmatter: `name` and `description`, both non-empty strings; otherwise the skill is skipped with a warning (`parseSkillMd`). The CLI does not enforce the spec's length or name format, and does not require name == folder name. Extra fields such as `disable-model-invocation` are ignored.
- Optional `metadata.internal: true` hides a skill unless `INSTALL_INTERNAL_SKILLS=1` (docs link above). That would be a belt-and-braces way to hide a draft even if the fallback fires. Per the source comment, the string forms `"true"`/`"1"` are accepted because the spec types metadata values as strings.
- Duplicate names: first found wins (`seenNames`).
- Install command forms and flags (`--skill`, `-a`, `--list`): https://github.com/vercel-labs/skills/blob/e097e34892e30a76539f93a228a84a321321c2f7/docs/commands.md (not re-read in full here).
- `.claude-plugin/marketplace.json` is read by the CLI only for local string `source` values starting with `./` and for its `skills` arrays; it always also adds `<pluginBase>/skills` (`src/skills/plugin-manifest.ts`, `getPluginSkillPaths`). So adding a marketplace.json cannot change what the CLI finds in this repo, because `skills/` is already searched.
- A tool-independent test I did not run: `npx skills add bcanfield/skills --list`. I did not execute the CLI (untrusted code, and it would send telemetry); the above is from reading source. Run it yourself to confirm only `afk` and `fresh-ideas` appear.

### `skills.sh.json` (optional)

Root of the default branch; controls only the skills.sh repo page grouping ("It does not change how the `skills` CLI installs skills"). Only `groupings` is required; max 50 groups. It is picked up "after the repository is installed with the `skills` CLI with telemetry enabled". https://skills.sh/docs/customize. Separately, a `paths` field in the same file adds discovery containers to the CLI (`src/sources/skills-sh.ts`, `parseSkillsShPaths`; documented in creating-skills.md). Not needed here.

## Agent Skills spec

https://agentskills.io/specification (and reference validator `skills-ref`, `agentskills/agentskills` `skills-ref/src/skills_ref/validator.py` at the commit above).

- Skill = directory containing `SKILL.md` with YAML frontmatter.
- `name` required: 1-64 chars, lowercase letters/digits/hyphens, no leading/trailing hyphen, no `--`, **must match the parent directory name**.
- `description` required: 1-1024 chars, should say what it does and when to use it.
- Optional: `license`, `compatibility` (max 500), `metadata` (string-to-string map), `allowed-tools` (experimental).
- Spec says keep `SKILL.md` under 500 lines and the body under ~5000 tokens (recommendation).
- **`disable-model-invocation` is not in the spec.** It is a Claude Code field: https://code.claude.com/docs/en/skills (Frontmatter reference: "Set to `true` to prevent Claude from automatically loading this skill"). The same page says claude.ai uploads and the Skills API accept only `name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`. The reference validator has `ALLOWED_FIELDS = {name, description, license, allowed-tools, metadata, compatibility}` and errors with "Unexpected fields in frontmatter" on anything else, so `skills-ref validate` would fail both existing skills. I did not run it. Whether other agents (Codex, Cursor) honor or ignore the field is unverified; Codex has its own equivalent in `agents/openai.yaml` (`policy.allow_implicit_invocation: false`), https://developers.openai.com/codex/skills.

## Claude Code plugin marketplace

Docs: https://code.claude.com/docs/en/plugins/create-marketplace, https://code.claude.com/docs/en/plugins/marketplace-reference, https://code.claude.com/docs/en/plugins/manifest-reference.

- A marketplace is a repo with `.claude-plugin/marketplace.json`. Required top-level: `name`, `owner` (with `name`), `plugins`. Each plugin entry requires `name` and `source`. `description` is warned about if missing.
- Users run `claude plugin marketplace add <owner>/<repo>` (or `/plugin marketplace add owner/repo` in a session), then `claude plugin install <plugin>@<marketplace>`. Docs: create-marketplace page, "Host your marketplace".
- The marketplace `name` must be unique per user and must not be a reserved name (`agent-skills`, `anthropic-agent-skills`, `claude-*` variants, etc.; list in marketplace-reference "Reserved names"). `bcanfield-skills` is fine. Also: "Names starting with `claudeai-`" are reserved, and `<owner>-<repo>` (`bcanfield-skills`) is the download folder name, so reusing it as the marketplace name is fine because it equals the folder name; a different marketplace using that name would be refused.
- A relative `source` resolves from the marketplace root and must start with `./`; `"."` alone means the root. A plugin with no `.claude-plugin/plugin.json` takes its manifest from the entry. Default component location for skills is `skills/<name>/SKILL.md`. (marketplace-reference "Relative path plugin source", manifest-reference "Standard layout".)
- Plugin `plugin.json` is optional ("Manifest ... Optional"). Plugin `name` must not start with `claude-`, `anthropic-`, etc.
- Skills from a plugin are namespaced: `/plugin-name:skill-name` (https://code.claude.com/docs/en/skills, command name table). With the plugin named `skills`, the commands become `/skills:afk` and `/skills:fresh-ideas`. Pick the plugin name for that reason; a name like `bcanfield` gives `/bcanfield:afk`.
- Drafts: the default scan is `skills/` only, plus anything in an explicit `skills` key. `drafts/` is not scanned. Unverified: a root-level plugin (`source: "./"`) is copied whole into the plugin cache, so `drafts/` and `docs/` files would be on the user's disk though not loaded as skills. If that matters, move the plugin into a subdirectory (not compatible with the current layout without moving `skills/`).
- I validated a scratch copy with Claude Code 2.1.334: marketplace.json with one plugin `{ "name": "skills", "source": "./" }` and no `plugin.json` gives `Validation passed`; `source: "."` also passes; adding explicit `"skills": ["./skills/afk","./skills/fresh-ideas"]` plus a `plugin.json` passes with one warning (missing plugin icon, only relevant to Anthropic's directory). I did not run `marketplace add` / `install` (would change user settings), so actual install is unverified.
- Anthropic's own directory is a separate submission through a developer portal (https://code.claude.com/docs/en/plugins/publish, "Submit to Anthropic's directory"); I did not read the submission requirements. Not needed for `/plugin marketplace add`.

Minimal file that works for this repo (validated by `claude plugin validate`):

```json
{
  "name": "bcanfield-skills",
  "description": "Agent skills by bcanfield",
  "owner": { "name": "Brandin Canfield" },
  "plugins": [
    {
      "name": "skills",
      "source": "./",
      "description": "Personal agent skills: afk, fresh-ideas"
    }
  ]
}
```

Whether to expose personal git name in `owner` is your call; `owner.name` is the only required field.

## Other directories (brief)

- OpenAI Codex: builds on the Agent Skills spec; scans `.agents/skills` from the cwd up to the repo root, `$HOME/.agents/skills`, `/etc/codex/skills`; the in-product `$skill-installer` can fetch from other repos; for distribution OpenAI says to "prefer plugins" via its plugin directory. https://developers.openai.com/codex/skills. Plugin packaging format and submission were not read (https://developers.openai.com/plugins/build/plugins and /plugins/deploy/submission are the entry points). The `skills` CLI already installs into Codex (it supports 80+ agents, https://github.com/vercel-labs/skills/blob/e097e34892e30a76539f93a228a84a321321c2f7/docs/agents.md, unread in detail), so `npx skills add` covers Codex users with no repo changes.
- No other GitHub-ingesting skill directory was checked against a primary source. Do not assume others exist.

## Gap analysis for this repo

Checked files: `skills/afk/SKILL.md`, `skills/fresh-ideas/SKILL.md`, `drafts/review-packet/SKILL.md`, `.gitignore`, `README.md`, `git ls-files`.

| Check | Result |
|---|---|
| `name` == folder (spec) | afk/afk, fresh-ideas/fresh-ideas: pass. Draft review-packet: pass |
| `name` format (spec) | all lowercase-hyphen: pass |
| `description` 1-1024 chars (spec) | afk 101, fresh-ideas 170, review-packet 129: pass |
| Required fields for the CLI | `name`, `description` present in both: pass |
| Other frontmatter | only `disable-model-invocation: true`, non-spec (spec validator would reject; CLI and Claude Code accept) |
| SKILL.md length (spec recommends < 500 lines) | 84 and 113 lines: pass |
| `drafts/` published by `npx skills add` | No, unless `skills/` is empty (fallback recursive search) or user passes `--full-depth` |
| Nested SKILL.md inside a ready skill | `skills/fresh-ideas/` has `briefs/`, `fields.txt`, `scale.md`, no inner SKILL.md: pass (and walk stops below a skill anyway) |
| Worktree copies (`.claude/worktrees/*/SKILL.md`) | on disk locally but gitignored globally per your CLAUDE.md; not in `git ls-files`, so not on GitHub |
| `.claude-plugin/` | absent (verified) |
| `package.json` | absent (verified); not required by the CLI. (The `skills sync` command reads a `skills` field in npm packages, README "Sync Skills From npm Packages"; not relevant to GitHub installs.) |
| `LICENSE` | absent (verified: `ls LICENSE*` found nothing) |
| README | install line present; skill list has trailing empty bullet `- `; no badge |
| Stray tracked file `mod.md` at repo root | tracked; contents not reviewed; has no effect on discovery (not a SKILL.md) |

Uncommitted state: `skills/fresh-ideas/SKILL.md` is staged-modified and `skills/fresh-ideas/scale.md` is staged-new on branch `creativity`. The GitHub default branch (`main`) is what the CLI and skills.sh use ("on its default branch"), so nothing is installable from these changes until merged. I did not check what is on `main` in the remote.

### Required changes

- For `npx skills add` / skills.sh: none. (Ensure the skills you want listed are merged to `main`.)
- For `/plugin marketplace add bcanfield/skills`: add `.claude-plugin/marketplace.json` as above.

### Nice to have

1. Run `npx skills add bcanfield/skills --list` once, then an actual install, to confirm the listing and trigger the skills.sh page.
2. `LICENSE` file plus `license: MIT` (or your choice) in each SKILL.md.
3. README: fix trailing `- `; add `/plugin marketplace add bcanfield/skills` next to `npx skills add`; optionally the badge `[![skills.sh](https://skills.sh/b/bcanfield/skills)](https://skills.sh/bcanfield/skills)`.
4. Guard against drafts being published by the fallback: add `metadata:\n  internal: true` to draft SKILL.md files (CLI hides them unless `INSTALL_INTERNAL_SKILLS=1`), and remove it when promoting. Trade-off: it adds a non-spec-conventional key (though under `metadata`, which the spec allows) and a promotion step. Alternative: keep an eye on the rule "never leave `skills/` empty".
5. Spec-clean frontmatter: either accept the non-spec `disable-model-invocation` (it is what the repo's CLAUDE.md prescribes for user-invoked skills), or nothing else; there is no spec-compliant way to express "user-invoked only" except Codex's `agents/openai.yaml` for Codex.
6. `skills.sh.json` groupings, only once there are enough skills to need them.

## Open questions and unverified points

- Whether skills.sh has any minimum-install threshold or delay before a repo appears, and what its security audit flags. Not documented in pages read.
- Whether skills.sh page creation requires telemetry from a non-owner install. Docs say any install with telemetry on.
- Whether other agents beyond Claude Code ignore or honor `disable-model-invocation`.
- Real `claude plugin marketplace add` / `install` of a root-level (`source: "./"`) plugin, and whether the plugin cache then copies `drafts/` and `docs/`. Only `claude plugin validate` was run.
- `skills-ref validate` was not run; the rejection of `disable-model-invocation` is from reading the validator source.
- Details of Codex plugin packaging and Anthropic's directory submission requirements were not read.
- The CLI was not executed; discovery behavior is from source at the commit above.
