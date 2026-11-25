---
name: afk
description: Run this repo's skill suite unattended, from an hour-long feature to a weekend build, stopping only at checkpoints you declare.
disable-model-invocation: true
---

# AFK

The human is about to go **AFK**. You set up a **run**: a fixed loop, [afk.sh](afk.sh), that drives whatever skill suite the dev already has, one fresh headless session per **phase**, until the work is done, every branch is **parked** at a checkpoint, or the budget is spent. You come back to a **brief**, not a transcript.

Own as little as possible. The suite does the routing, planning, grilling, tracking, building, reviewing and PR writing; `/afk` only keeps it moving while nobody is at the keyboard, inside limits the human set. Where the suite has its own autonomy (GSD's `/gsd:autonomous`), dispatch that rather than rebuilding it.

## The contract

A run needs four things from the suite: the **next step** to run, the **state** that survives between sessions, the **done test** that ends the run, and the **phase** boundaries (what one session holds). A **suite profile** records them, plus every **gate** where the suite expects a human; [profiles/matt.md](profiles/matt.md) is the worked example. Profiles live in `~/.config/afk/profiles/`. Find what this repo runs on:

- A profile's **Detect** line matches → use it. If the installed suite version differs from the profile's, re-derive the gates and say so in the brief.
- A suite is installed with no profile → draft one now, with the human, from the suite's own SKILL.md files, in the shape of `profiles/matt.md`.
- A suite is installed but its setup never ran → run that setup now, while the human is here (in a walk-away kickoff, take the suite's own default and note it).
- No suite → **plain mode**: the goal is the plan, each phase is one attempt at it, and the done test is the human's own words for done.

## Policy

Four layers, the most specific winning: the defaults in this file → `~/.config/afk/config.md` (the machine) → `docs/agents/autonomy.md` (the repo, written only when something repo-specific is first decided) → `.git/afk/run.md` (this run). **Limits** only add up: any layer adds one, and only the human lifts one, at kickoff, recorded in `run.md`.

- **Grilling mode**: `live` (the human answers; any later gate parks) or `self` (every question is still asked; the agent takes its own recommendation and tags it "(agent-decided)").
- **Checkpoints**: plain-language stops the human declares ("after the spec", "before the PR"). A declared checkpoint is always parked, never self-answered.
- **One-way doors**: a decision where undoing it later costs more than redoing the work since. Decide it, flag it, keep going; topics the human names park instead.
- **Prototype reactions** and steps only a human can take (`/wizard`, sign-ups, credentials, money) always park.
- **Environment changes** (lint rules, coding standards, steering files): `off`, `suggest` (default: listed in the brief) or `apply` (made, and listed in the brief).

## Setup

First run on a machine, so `~/.config/afk/config.md` is missing: ask, one at a time, leading with the default, then write it.

1. **Budget** for a run, in USD. Per-child caps are soft, overshooting by up to a turn.
2. **Ping**: a shell command that tells the human something, with the message as `$1` (an ntfy `curl`, `osascript`, `mail`, anything). Send a test ping; done when the human confirms it arrived. No ping: park comments on the tracker are the fallback.
3. **Keep-awake**: whatever the dev already uses to stop the machine sleeping, as a prefix for the launch line, or none.
4. **Children**: permission mode (default: the user's own), the MCP servers a child needs (default none, which saves ~250k tokens a session), and a per-session timeout in minutes (default 180).

## Kickoff

1. **Preflight**, as shell lines: the tree is clean; an empty commit works and is reset away (identity and signing); the tracker's auth check from the profile passes; `jq` is installed. Fix or stop on any failure: done when all four pass.
2. **Starting point.** In `live` mode the human charts the work with the suite first, in this session, and the run picks up from the state that leaves. In `self` mode the run starts from the goal. Either way the run starts from whatever state exists.
3. **Run file.** Write `.git/afk/run.md` (`git rev-parse --git-common-dir` finds `.git` from a worktree): the goal, a pointer to the suite's **charter** (its map, spec or ticket: point at it, never edit it), the profile, the mode, checkpoints, named one-way-door topics, limits, the environment setting, and the human's tracker login. Read it back to the human; done when they confirm it.
4. **Worktree.** `git worktree add` a branch `afk/<slug>` beside the repo, where its git identity still resolves.
5. **Run dir.** Write `.git/afk/env` (`AFK_WORKTREE`, `AFK_BUDGET_USD`, `AFK_PING`, `AFK_TIMEOUT_MIN`, optional `AFK_MODE`, `AFK_MCP_CONFIG`, `AFK_NEXT_MODEL`), and the two settings files of [Limits](#limits).
6. **Launch** `<keep-awake> bash <this skill's dir>/afk.sh` from the repo, detached (`nohup`, tmux, whatever the machine has). Done when the log's first `next:` line appears. Then tell the human the three controls below and that it's safe to leave.

## Limits

Children run with `--settings .git/afk/child-settings.json`, whose deny rules add to the user's own (verified: they merge, never replace). Default limits:

- push to the default branch, merge a PR, tag or release, deploy or publish (add the repo's own deploy and publish commands);
- edit CI config, secrets or `.env*`;
- edit `~/.claude/**` or `~/.config/afk/**`.

`child-settings.json` also denies `.git/afk/**`, so no child rewrites its own checkpoints; `next-settings.json` is the same without that rule, since `next` keeps the run file. Deny rules match command patterns, not every variant: tell the human once that protecting the default branch on their remote is the hard guarantee.

## Controls

- Stop: `touch .git/afk/stop` (the session in flight finishes first).
- Status: `tail .git/afk/log`.
- Resume (after answering a parked checkpoint, or anything else): run the launch line again. The loop reads state fresh, so resuming costs nothing.

Each pass of the loop runs [next.md](next.md) to decide what happens next, and writes the brief when the run ends.
