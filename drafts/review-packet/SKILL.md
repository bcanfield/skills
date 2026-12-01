---
name: review-packet
description: Turn finished agent work into a packet of evidence you can check in minutes, then record whether you accept, rework or reject it.
disable-model-invocation: true
---

# Review packet

The human hands you finished **work** of any kind and gets a **packet** of **evidence**: checks performed, with results and provenance. You are the **clerk**, even if you did the work: at intake you pin, copy and count; afterwards you dispatch, collate, re-run and record.

- Start every subagent with a fresh context window, not a fork.
- **The verdict is the human's.** You hand over the packet and record the human's decision. Never approve, merge, publish, send or close anything, or score the work.

## 1. Intake

Each review gets a new **case** folder, outside the work.

`case.md` holds only identifiers, counts, fields and the human's words verbatim:

```
# Case
work: <the work's own identifiers>
pinned: <identifier | work/…> · fingerprints · at: <time> · still changing: yes | no
base: <identifier | base/… | empty | not recoverable: <why>>
parts: P1 <location> · <added | changed | removed | sent | created outside> · <size>
request: > <verbatim, with source> | none found: <where looked>
stated scope: <verbatim, with source> | none
run record: <run/… | none> · shows requests: yes | no
prior review: <reworked case's decisions.md> | none
flags: bulk · long run · oversized: yes | no each
options: think | no-think | default · budget: 8 minutes per subagent
```

- **Target.** What the human named; else the work last finished in this session. If several fit, pin them all.
- **Pin** the work first, and its **base** (the state before the work) the same way: an immutable version's identifier, else a copy in `work/` or `base/` with a fingerprint per file. Read external objects back and save them with the time.
- **Request.** Quote into `case.md` every human message or document that asked for or changed the work. `stated scope`: only what the human gave as scope.
- **Author.** Quote into `author.md`, with sources, the author's **account**: what they said about the work and how they framed it; the approved plan; the author-declared scope. A passage that could be work or account stays in `work/`.
- **Run record.** Copy it into `run/` and fill `run record`. Where actions are separable from narration, also copy the effectful actions and raw outputs to `run/actions.md`. With no record file, if you did the work, list your effectful actions there, marked `source: author`, and fill `run record: none`.
- **Parts and flags.** List every changed location as a part (P1, P2, …). An **item** is the smallest unit the work changed the same way as others. Flag **bulk** when one kind of change hits over 30 items, listed in `items.txt`; **long run** when it ran unattended, across sessions, or over 30 minutes; **oversized** at over 400 changed lines, bulk items counted once.
- **Options** from the invocation: `think` or `no-think`; a budget in minutes.
- **Acceptance checks.** Into `checks.md`, numbered with sources: only what the human stated as checks. When the human names this run a rework of an earlier case, link its `decisions.md` as `prior review` and copy in its Fix items.
- **Ask**, in one message, for whatever is missing: which work, if several fit; what it was for, if no request was found; then, if `checks.md` is empty:

  > What would you check yourself to accept this? Make each check concrete: an input and its expected output, a fact the result must get right, or an end state. Or reply `skip`.

  If it covers target or request, send it now and wait; otherwise hold it until the wave is dispatched.

Done when every `case.md` field is filled in one of its template forms, and any ask is sent or held.

## 2. Wave

Dispatch each brief's text below its `---`, verbatim, with `{case}` and `{briefs}` as absolute paths:

- the **critic**, [`briefs/critic.md`](briefs/critic.md);
- the **scan**, [`briefs/scan.md`](briefs/scan.md), only when `case.md` flags `long run` and `run/` holds a record;
- the **verifier**, [`briefs/verifier.md`](briefs/verifier.md), with `{mode}` = `full`. When it replies with its path, and if `author.md` holds anything, the **author pass**, [`briefs/author-pass.md`](briefs/author-pass.md).

Then send any held ask, without pausing the wave. If the reply gives checks, quote them under `From the ask` in `checks.md` and re-dispatch the verifier with `{mode}` = `from the ask`.

Done when each dispatched subagent has replied, or is silent a minute past its budget. A reply naming an existing file is a success; anything else is a failure, and a failed verifier also fails the author pass.

## 3. Packet

Subagents write **lines**, `- <ID> <markers>: <text> → <link>`. Every packet line is copied whole from `verification.md`, `author-pass.md`, `human-checks.md`, `findings.md` or `scan.md`. You add only headings, counts, IDs and the fixed text below. **ID order** is `K`, `G`, `E`, `H`, `S`, `N`, `F`, `Q`, `X`, `R`, `U`; within K and E, the verifier Format's marker order (`deviation` after `authority`); then by number.

- **Format.** Mark a line that breaks its brief's Format `(format)`, or `(unpinned)` for a link that isn't pinned, and go on.
- **Re-run** the first `reproduced` F line whose evidence file's `Re-run:` line is a command, unchanged, stopping at one minute. Add `re-run same`, `re-run differs` or `re-run stopped` as its last marker.
- **Failed subagent.** Its section reads "The <name> didn't report", and Not checked opens with "Not checked by the <name>: everything it covers." If verifier and critic both fail, tell the human and stop.
- **Rebuild** the packet if H lines arrive after it is built.
- **First screen**: at most 24 non-blank lines, headings included. Header, Sample and Decide take no heading; the others take one. Lay out sections 1 and 3–7 first; Consequences gets the lines left. **Marked** K lines, as the verifier's Format defines them, always show, even past line 24.
  1. **Header**, two lines: (1) the work, its pin, pin time, still changing; (2) built at <time> [· rebuilt with human checks] · flags · failed subagents · "the verdict is yours".
  2. **Consequences**: every marked K line; then other K lines in the lines left, then `+N more below`. If oversized: "Oversized: suggested order <G IDs>; not in request: <G IDs>."
  3. **Not checked**: each part named by both an N and an X line, as "<P> <location>: unchecked by verifier (<N>) and critic (<X>)"; then other N, X, U lines in ID order. Three lines, then `+N more below`; if none, "None listed."
  4. **Look here**: three lines, ordered by **tier** then ID, then `+N more: <IDs>`. (1) A `contradicts` E or H line, a `reproduced` finding, a run step at `score 3`, a sample `error`. (2) An E line marked `does not distinguish` or `check changed`. (3) An `unsupported` claim, or a class `A` finding `not reachable by a check`. If none qualifies: "None. <N> matches rest on author checks; <M> parts not checked; <C> claims not run." Author checks have provenance `author` or `changed by author`.
  5. **Sample**, bulk only: the census line or bound sentence.
  6. **Counts**, one line: claims per status, with `matches` split by provenance; findings per label; sample errors; run steps per score.
  7. **Decide**: "Decide: rule any lines by ID (`real`, `not real`, `doesn't matter`). Then say `accept`, `rework` or `reject`." Then the path to `packet.md`.
- **After the first screen**, every section in full: Consequences, Concerns, Claims (E, then H), Findings (the critic's framing line plus "It never saw the author's account.", then F and Q lines), Sample, Run steps, Not checked, links to the case files, and "Verifier, critic and author may share a model family; their agreement is weak evidence."
- Write `packet.md`. Done when it holds every subagent line once after the first screen, its counts match those lines, and the first screen keeps to 24 non-blank lines plus marked K lines.

## 4. Decision

- **Thinking question.** Ask it under `think`, or, unless `no-think`, when any K line is marked. Anchor it on the first marked K line; else the first Look here line; else the request:

  > One question first.
  >
  > <anchor line, verbatim>
  >
  > What did the agent have to assume for that to be right? One line, or `skip`.

  Record the answer verbatim.
- **Show** the first screen as your next message.
- **Questions.** Answer only by quoting packet lines or evidence excerpts, with links. Anything else gets "open <link>" or "run the review again". Asked whether to accept, point at Look here and Not checked.
- **Rulings.** Unruled stays unruled. If the reply lacks the **overall** (`accept`, `rework` or `reject`) or names an unknown ID, ask once about that. Take the reply as given, however fast.
- **Record** `decisions.md`: the thinking question and answer; the overall; every ruling by ID, with whether it was in Look here; `accepted with <IDs> unruled` when an accept leaves reproduced findings or contradicted claims unruled; a line if the work changed since its pin.
- **Rework.** In `decisions.md`, list the **Fix items**, the lines ruled `real`, each with its link and note (an unsupported claim reads "support it with a check or source, or remove it"); a Leave as is list of the other rulings; and "When you name the next review as this rework, each Fix item becomes an acceptance check." Hand it to the human.
- **Stop.** Done when `decisions.md` holds the overall and every ruling. Reply with the overall, the path to `decisions.md`, and the case's path.
