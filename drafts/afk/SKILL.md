---
name: afk
description: Run this repo's skill suite unattended, from an hour-long feature to a weekend build, stopping only at checkpoints you declare.
disable-model-invocation: true
---

# AFK

The human is about to go **AFK**. You set up a **run**: a fixed loop that drives whatever skill suite the dev already has, one fresh headless **session** per step, until the work is done, everything left is **parked** waiting on the human, or the budget is spent. The human comes back to a **brief**, not a transcript.

Own as little as possible. The suite plans, asks, tracks, builds and reviews; the run only keeps it moving while nobody is at the keyboard, inside limits the human set. Where the suite has its own autonomy settings, switch them on rather than rebuilding them.

## The contract

First run on a machine goes to Setup, then find the suite below, then Kickoff.

A run needs five things from the suite: the **next step** to run, the **state** that survives between sessions, the **done test** that ends the run, which steps share a **session**, and a **park channel** (where a parked question is written and how the human's answer is recognised). A **suite profile** records them, plus the suite's **gates** that never self-answer, and the native autonomy settings to switch on. [profiles/matt.md](profiles/matt.md) is the worked example; the human's own profiles live in `~/.config/afk/profiles/`. Find what this repo runs on. A suite is **installed** when its plugin is enabled (`~/.claude/plugins/installed_plugins.json` plus `enabledPlugins` in settings, which also gives the version) or its skills are in a skills folder; user-invoked skills are missing from your skill list, so read the disk.

- A profile's **Detect** line matches → use it. If the installed suite's version differs from the profile's, re-read the suite and note it in the run file.
- A suite is installed with no profile → draft one now, with the human, from the suite's entry points, in the shape of `profiles/matt.md`.
- A suite is installed but its own setup never ran → ask the human to run the suite's setup themselves now, then commit what it writes. If they won't, stop kickoff or fall back to plain mode. A user-invoked setup is the human's to run.
- No suite → **plain mode**: the goal is the plan, each session is one attempt at it, the done test is the human's own, and `parked.md` in the run dir is the park channel.

## Policy

Three layers, the most specific winning: `~/.config/afk/env` (the machine), then the repo's `docs/agents/autonomy.md` (written only when something repo-specific is first decided; kickoff folds it into the run file), then the **run file**. **Limits** only add up: any layer adds one, and only the human lifts one, at kickoff, in the run file.

- **Answer mode**: `self` (default: every question is still asked, and the agent takes its own recommendation, tagged "(agent-decided)") or `live` (any question parks for the human).
- **Checkpoints**: plain-language stops the human declares ("after the plan", "before the PR"). A checkpoint always parks. A stop the done test already reaches is the done test, not a checkpoint; say so in the read-back.
- **One-way doors** (defined in child.md): decided and flagged in the brief; topics the human names park instead.
- **Landing**: how finished work reaches its **base** (the default branch, unless the human names another, such as a previous run's branch). No default: always ask. `pr` opens a PR into the base and leaves it for the human to merge; `merge` merges into the base as the work finishes, so kickoff lifts the merge and default-branch limits from the run's `limits.json`; `branch` leaves the work on its branch. The done test's last step follows it.
- **Environment**: what happens at the suite's retro step, if it has one. `off` skips it; `suggest` (default) runs it and lists its ideas in the brief; `apply` lets it make its changes, and lists them.

[child.md](child.md) carries these rules into every session.

## Setup

First run on a machine (`~/.config/afk/env` is missing): ask one at a time, leading with the default, then write the file as shell variables, named as in the run's `env`.

1. **Budget** for a run in USD. No default: always ask, even in a walk-away kickoff. Each session is capped at what's left of the budget less $1, held back so the brief can always be written (so a budget must be over $1); caps are soft by up to one turn.
2. **Ping**: a shell command that tells the human something, the message as `$1` (an ntfy `curl`, `osascript`, `mail`, anything). Send a test; done when the human confirms it arrived. With no ping, the run dir is the only signal.
3. **Keep-awake** (`AFK_KEEP_AWAKE`, read only by kickoff): a prefix for the launch line. Default to the platform's usual tool (`caffeinate -i` on macOS, `systemd-inhibit` on Linux), else none.
4. **Sessions**: permission mode (recommend the user's `auto`: any other mode denies headless Bash calls that aren't read-only, such as tests, commits and `gh`, so it needs an allow list in the run's settings), the MCP servers a session needs (default none, which keeps each session cheap), and a timeout in minutes (default 180).
5. **Harness.** [afk.sh](afk.sh) drives Claude Code and is the reference. On another harness, kickoff writes the equivalent launcher into the run dir in its place, with the same behaviour: a loop that runs `next.md`, then the step it returns (or, for a `wait`, sleeps and runs `next.md` again), each as a headless session with `child.md` as system-level instructions, and the same budget, timeout, stop file and pings.

## Kickoff

Kickoff is live: the human stays until the launch, and walk-away starts after it. If the run dir's `pid` names a live process, a run is in flight: show the controls instead.

1. **Worktree.** `git worktree add` a branch `afk/<slug>` where the harness keeps its own worktrees (Claude Code: `<repo>/.claude/worktrees/afk-<slug>`, listed in `.git/info/exclude` if git doesn't already ignore it); the run owns it, since every session works there. Then `git worktree remove` the previous run's worktree: its branch keeps the work. If git refuses because something there is uncommitted, show the human what and let them decide.
2. **Preflight** in the worktree, as shell lines: the tree is clean; an empty commit works, then `git log -1 --format='%an <%ae> %G? %GS'` shows who it was made as, then it is reset away (N is unsigned; U is normal without allowed_signers; an identity git guessed, an email at this machine's hostname, fails); the profile's auth check passes, if it has one; `jq` is installed; the done test is reachable here (for example, a remote exists if it needs a PR). Done when all pass; fix or stop on any failure. If the done test is unreachable, agree one with the human.
3. **Starting point.** In `live` mode the human drives the suite's planning first, in this session, working in the worktree and committing what it writes there, and the run picks up from the state that leaves. In `self` mode the run starts from the goal.
4. **Run file.** Find the run dir with `bash <this skill's dir>/afk.sh --where` (under `~/.local/state/afk/`), move any previous run's files into `archive/<its start time>/` there, its brief included (`chmod -R u+w` its `fixed/` first: the loop locks it), then write `fixed/run.md`: the goal; a pointer to the suite's charter (point at it, never edit it); the profile; the budget; answer mode; checkpoints; one-way-door topics; landing and its base; limits; the environment setting; the profile's gates that always park; where the human answers on each park channel; the identity preflight printed; the human's identity on the park channel, if it's shared with the agent; the launch line. Beside `fixed/`, write `parked.md` with empty `## Parked` and `## Answered` sections. Read it back, listing what will still park even in `self` mode; done when the human confirms it.
5. **Run settings.** Copy `afk.sh`, `next.md`, `child.md` and `limits.json` from this skill's dir into `fixed/`, and the chosen profile as `profile.md`: the run is pinned to that copy. Add the repo's own deploy and publish commands to its `limits.json` (for `merge` landing, delete its `<BRANCH>` push rules and its merge rules), and outside `auto` permission mode an `allow` list for the repo's test, build, git and tracker commands. Write `fixed/env`: `AFK_WORKTREE`, plus only what this run changes from the machine's `env` (`AFK_BUDGET_USD`, `AFK_PING`, `AFK_SESSION_USD`, `AFK_TIMEOUT_MIN`, `AFK_MODE`, `AFK_MCP_CONFIG`, `AFK_NEXT_MODEL`).
6. **Launch** `<keep-awake> bash <run dir>/fixed/afk.sh` from the repo, detached (`nohup`, tmux, whatever the machine has). Done when the start ping arrives. Then tell the human the controls, and that it's safe to leave.

## Limits

Every session runs with the run's `limits.json` (this skill ships it): Claude Code deny rules with a `<BRANCH>` placeholder that `afk.sh` fills in, adding to the user's own. In short: no pushing to the default branch, tags or releases; no merging PRs (both lifted when landing is `merge`); no publishing; no editing CI, `.env*`, `~/.claude` or `~/.config/afk`. Local `git merge` and pushes to other branches stay allowed. Deny rules match command patterns, not every variant: tell the human once that protecting the default branch on their remote is the hard guarantee.

## Controls

- The run dir: `bash <this skill's dir>/afk.sh --where`.
- Stop: `touch <run dir>/stop` (the session in flight finishes first).
- Status: `tail <run dir>/log`.
- Resume (after answering where the ping said, or anything else): run the launch line again.
- Change a setting: `chmod -R u+w <run dir>/fixed`, edit, then resume. The loop reads its rules into memory at launch and locks `fixed/` again, so a session's stray write fails instead of changing the run's rules.
