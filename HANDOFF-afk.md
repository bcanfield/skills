# Handoff: a live trial of `/afk` on pixel-adventure

You're continuing work on the `afk` skill (`drafts/afk/` in this repo). The human will paste the goal for the next run. Your job: kick off that run with the skill exactly as written, watch it, review the results, and fix any root causes in the skill's wording. Delete this file once you've read it; it is not part of the repo.

## Where things stand

- **The skill:** `drafts/afk/` at `9135dc1`, pushed to the private repo `github.com/bcanfield/skills`.
  - Commit to `main`, matching the repo's history, and end commits with the attribution lines the harness gives.
  - `git log -5` and `git show 9135dc1` show what changed most recently.
  - Nothing in `9135dc1` has been through a real run yet, which is the point of this trial.
- **The test repo:** `~/Documents/Git/personal/pixel-adventure`, a 2D pixel sandbox game.
  - `main` is at `8b50c0e` and holds all nine overnight chunks: playable core, then survival and crafting, exploration, settlements, dungeons, polish, farming, quests and weather.
  - 1,810 tests pass. It uses `pnpm` and `mise`.
  - The tracker is local `.scratch/`, per `docs/agents/issue-tracker.md`.
  - The remote is the private repo `bcanfield/pixel-adventure`, and `gh` is authenticated.
  - PRs #1–#4 are stacked (`afk/polish` → `afk/dungeons` and so on), still open, and now redundant because `main` contains them. Closing them is the human's call.
- **Machine setup is done.** `~/.config/afk/env` holds the budget, ping, keep-awake and timeout settings, so the next run goes straight to Kickoff.
- **The run dir:** `/Users/bcanfield/.local/state/afk/pixel-adventure-2569381969`. It holds only `archive/`, one folder per earlier run, each with that run's `fixed/`, `log`, `brief.md` and `cost`.
- **Old layout leftovers in pixel-adventure:**
  - Nine sibling worktrees `pixel-adventure-afk-<slug>`. All their branches are pushed.
  - Seven stale `.claude/worktrees/agent-*` directories, holding only `.vite`.
  - Kickoff now removes only the previous run's worktree, which is `pixel-adventure-afk-weather`.

## How to run the trial

1. **Make `/afk` invocable.** It's user-invoked and not installed. Ask the human to run `! ln -s ~/Documents/Git/personal/skills/drafts/afk ~/.claude/skills/afk`; edits under `~/.claude` are theirs to make. Earlier trials were kicked off by hand, which tested less.
2. **Kick off by following `drafts/afk/SKILL.md` exactly.** The questions it asks, the read-back and the launch line are all part of the test. Ask every kickoff question, including the new **Landing** question with its base; the base is probably `main` now. Don't fill in answers from earlier runs.
3. **Watch** with `tail <run dir>/log`, using a background wait on `<run dir>/pid`, not polling.
4. **Review** each finished run against the checks below, then fix the skill, then commit and push.

## Checks: the new behaviour that is still unproven

- **Worktree:**
  - The run's worktree lands in `pixel-adventure/.claude/worktrees/afk-<slug>`; it's already gitignored there.
  - Kickoff removes `pixel-adventure-afk-weather`.
- **Landing is honoured:**
  - For `pr`: one PR into the base, with the `/pr` body as written. That means no afk header, and no `[afk]` in the title or body.
  - For `merge`: kickoff deleted the merge and default-branch rules from `fixed/limits.json`.
- **`[afk]` appears only on the park channel.** It should not show up in committed files or the PR.
- **Evidence is linked so it opens where it's read.** The PR's Evidence section uses URLs pinned to a commit, not local paths.
- **Nothing is left running after each session.** Run `ps -axo pid,ppid,command | rg -i 'vite|agent-browser|chrome-for-testing'`.
  - `afk.sh` now kills the session's process group. Processes that escaped it (ppid 1) mean the `child.md` line isn't enough.
  - Last night's leftovers were dev servers in `.claude/worktrees/agent-*` and `agent-browser` daemons.
- **`implement-spec`'s implementer subagents run in the background,** which Matt's skill asks for, and the session still collects every result before it ends.
  - Background agents ending a headless turn early was the run-3 failure.
  - `child.md` no longer says "foreground"; if this regresses, that change is the suspect.
- **The brief:**
  - Its first line links the evidence.
  - The `Run` line counts steps from the log's `result:` lines.
  - `decided:` lines are few, and are answers only, not notes.
  - Every end except a stop or kill leaves a brief.
- **The run's rules are held in memory.** `afk.sh` loads `next.md`, `child.md` and the limits at launch; `fixed/` stays `dr-x`.
- **After a park or a relaunch, a `continue` resumes the logged session.** The log shows `session: <id> <total>` lines.
- **Budget:** every step's `--max-budget-usd` is at most what's left less $1. `stderr` should show no budget errors.

## How to change the skill

- **Fix root causes in the wording, not patch after patch.** The human said: "Be conscious when modifying the skill. We don't want to keep tacking on every time we run across the issue." Prefer changing a line to adding one.
- **Where Matt's suite already covers something, it wins.** Check `~/.claude/plugins/cache/claude-plugins-official/mattpocock-skills/1.3.1/` before adding guidance. Matt's own `writing-for-agents` skill is the writing standard.
- **Use more than one judge.** For anything non-trivial, have two independent auditors read the files cold, without being handed your conclusions. Act on what they agree on, or on what you confirm in the text yourself.
- **Test `afk.sh` against a stub `claude` before committing.** A stub harness from last time is in the previous session's scratchpad; rebuild it if it's gone.

## Gotchas on this machine

- `ls` is aliased to eza, so use `command ls`. `grep` is ugrep, which rejects some regexes; `rg` or Python are safer.
- zsh expands `$1`-style text inside unquoted heredocs, so quote the delimiter (`<<'EOF'`).
- The auto-mode safety check blocks `kill` on processes the session didn't start. Ask the human to run it with `!`.
- Git identity resolves only under `~/Documents/Git/personal/`. Commits are signed, and the preflight should show `G`.
- Bash commands time out at 120 s; run long waits in the background.

## Deferred decisions: raise these, don't act on them

1. **Where profiles live.** Matt's pattern would keep a profile in the repo's `docs/agents/` rather than `~/.config/afk/profiles/`.
2. **First-time setup.** Matt would move it out of `SKILL.md` into its own file or skill, since it's needed only once per machine.
3. **Cleanup in pixel-adventure:** the nine old sibling worktrees and PRs #1–#4.
