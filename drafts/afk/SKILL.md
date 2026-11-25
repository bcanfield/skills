---
name: afk
description: Run this repo's skill suite unattended, from an hour-long feature to a weekend build, stopping only at checkpoints you declare.
disable-model-invocation: true
---

# AFK

The human is about to go **AFK**. You set up a **run**: a fixed loop that drives whatever skill suite the dev already has, one fresh headless **session** per step, until the work is done, everything left is **parked** waiting on the human, or the budget is spent. The human comes back to a **brief**, not a transcript.

Own as little as possible. The suite plans, asks, tracks, builds and reviews; the run only keeps it moving while nobody is at the keyboard, inside limits the human set. Where the suite has its own autonomy settings, switch them on rather than rebuilding them.

## The contract

A run needs five things from the suite: the **next step** to run, the **state** that survives between sessions, the **done test** that ends the run, which steps share a **session**, and a **park channel** (where a parked question is written and how the human's answer is recognised). A **suite profile** records them, plus the suite's **gates** that never self-answer, and the native autonomy settings to switch on. [profiles/matt.md](profiles/matt.md) is the worked example; the human's own profiles live in `~/.config/afk/profiles/`. Find what this repo runs on:

- A profile's **Detect** line matches → use it. If the installed suite's version differs from the profile's, re-read the suite and say so in the brief.
- A suite is installed with no profile → draft one now, with the human, from the suite's entry points, in the shape of `profiles/matt.md`.
- A suite is installed but its own setup never ran → run that setup now, while the human is here (in a walk-away kickoff, take the suite's own default and note it).
- No suite → **plain mode**: the goal is the plan, each session is one attempt at it, the done test is the human's own, and the run file is the park channel.

## Policy

Three layers, the most specific winning: `~/.config/afk/config.md` (the machine), then the repo's `docs/agents/autonomy.md` (written only when something repo-specific is first decided), then the **run file**. **Limits** only add up: any layer adds one, and only the human lifts one, at kickoff, in the run file.

- **Answer mode**: `self` (default: every question is still asked, and the agent takes its own recommendation, tagged "(agent-decided)") or `live` (any question parks for the human).
- **Checkpoints**: plain-language stops the human declares ("after the plan", "before the PR"). A checkpoint always parks.
- **One-way doors**: decisions where undoing later costs more than redoing the work since. Decided and flagged in the brief; topics the human names park instead.
- **Environment**: what happens at the suite's retro step, if it has one. `off` skips it; `suggest` (default) runs it and lists its ideas in the brief; `apply` lets it make its changes, and lists them.

[child.md](child.md) carries these rules into every session.

## Setup

First run on a machine (`~/.config/afk/config.md` is missing): ask one at a time, leading with the default, then write the file.

1. **Budget** for a run in USD. A single session is capped at a quarter of it unless the human says otherwise; caps are soft by up to one turn.
2. **Ping**: a shell command that tells the human something, the message as `$1` (an ntfy `curl`, `osascript`, `mail`, anything). Send a test; done when the human confirms it arrived. With no ping, the run file is the only signal.
3. **Keep-awake**: whatever the dev already uses to stop the machine sleeping, as a prefix for the launch line, or none.
4. **Sessions**: permission mode (default: the user's own), the MCP servers a session needs (default none, which keeps each session cheap), and a timeout in minutes (default 180).
5. **Harness.** [afk.sh](afk.sh) drives Claude Code and is the reference. On another harness, write the equivalent launcher beside the config, with the same behaviour: a loop that runs `next.md`, then the step it returns, each as a headless session with `child.md` as system-level instructions, and the same budget, timeout, stop file and pings.

## Kickoff

1. **Preflight**, as shell lines: the tree is clean; an empty commit works and is reset away (identity and signing); the profile's auth check passes, if it has one; `jq` is installed. Done when all pass; fix or stop on any failure.
2. **Starting point.** In `live` mode the human drives the suite's planning first, in this session, and the run picks up from the state that leaves. In `self` mode the run starts from the goal.
3. **Run file.** Clear any previous run's files from the run dir (`<git rev-parse --git-common-dir>/afk/`), then write `run.md` there: the goal; a pointer to the suite's charter (point at it, never edit it); the profile; answer mode; checkpoints; one-way-door topics; limits; the environment setting; the human's identity on the park channel, if it's shared with the agent; empty `## Parked` and `## Answered` sections. Read it back; done when the human confirms it.
4. **Worktree.** `git worktree add` a branch `afk/<slug>` beside the repo, where its git identity still resolves.
5. **Run settings.** Write `env` in the run dir: `AFK_WORKTREE`, `AFK_BUDGET_USD`, `AFK_PING`, and any of `AFK_SESSION_USD`, `AFK_TIMEOUT_MIN`, `AFK_MODE`, `AFK_MCP_CONFIG`, `AFK_NEXT_MODEL` that differ from the defaults. Write `limits.json` as a settings file of deny rules (below).
6. **Launch** `<keep-awake> bash <this skill's dir>/afk.sh` from the repo, detached (`nohup`, tmux, whatever the machine has). Done when the start ping arrives. Then tell the human the controls, and that it's safe to leave.

## Limits

Every session runs with `limits.json`, whose deny rules add to the user's own. Default limits: push to the default branch, merge a PR, tag or release, deploy or publish (add the repo's own deploy and publish commands); edit CI config, secrets or `.env*`; edit `~/.claude/**` or `~/.config/afk/**`. The loop adds a rule keeping steps out of the run dir itself. Deny rules match command patterns, not every variant: tell the human once that protecting the default branch on their remote is the hard guarantee.

## Controls

- Stop: `touch <run dir>/stop` (the session in flight finishes first).
- Status: `tail <run dir>/log`.
- Resume (after answering under `## Parked` in `run.md`, or anything else): run the launch line again.
