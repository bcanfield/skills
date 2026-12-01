Historical: superseded by SKILL.md, briefs/ and DESIGN.md's traceability table.

# C1 Intake: Level 3 design

Component of `review-packet` (see `../DESIGN.md`, Level 2, C1). **Reconciled:** this file has been aligned with [`reconciliation.md`](reconciliation.md), which wins where they differ. The runnable wording is in `../SKILL.md` §1. Main changes: the author's material is `author.md`, not `handoff.md` (R1); the critic never reads the run record, so the handoff boundary is gone (R3); parts carry IDs (R10); cases live under a reviews root (R11); prior reviews feed `checks.md` (R14).

**Post-review (R17–R44):** prior reviews are linked in `case.md`, and their Fix items are imported only when the human names the run as that rework (R36); `small` also needs at most 5 citations or links (R33); an `afk` run's terms count as stated scope (R44); an author-written `run/actions.md` is claims, not a record (R43). From R17–R32: the reviews root defaults to `~/.review-packet/` and `case.md` records a stable identity that the prior-review lookup matches (R28); intake copies the request verbatim and writes to `checks.md` only checks the human stated as checks, plus prior-review Fix items (R27); the ask no longer holds back the verifier (R22); a passage that could be work or account stays in `work/` (R18); the run record is copied into `run/`, with `actions.md` extracted where tool calls are separable (R29); pre-existing uncommitted changes go in `base/` (R20); secrets are redacted at copy time (R30); `preferences.md` and `outcomes.tsv` are gone (R25); a `small` flag joins the modes (R23). The `case.md` skeleton now lives in `../SKILL.md`.

Runs in the orchestrator, first. Its job is to fix what is under review and the yardstick to measure it against, and to write the case file every other component reads. Evidence tags follow DESIGN.md: [S]/[M]/[W]/[V]/[D], with OV/ST/WR section references.

One constraint shapes almost every decision below. The orchestrator may be the session that wrote the work (DESIGN, "The orchestrator writes no judgement-bearing text"). So C1 copies, locates, pins and counts. It never describes what the work does, whether it works, or how its parts relate. Anything C1 writes in its own words reaches C3, and if the author wrote those words, they carry the author's framing to C3.

---

## 1. Decisions

### D1. Pinning: a version is pinned when another context can open exactly it later, and nothing can change it underneath

**Answer.** C1 pins the work **before it does anything else**, by the first method on this list that fits:

1. **An identifier the work already has that names an immutable version**: a commit, a document revision ID, a dataset snapshot or checksum, a file or object version, a published URL with a revision. Record the identifier and how to open it. Nothing is copied.
2. **A copy in the case file** for work that is unsaved, saved but mutable, or exists only in the conversation: uncommitted edits, a file the human may keep editing, an answer given in chat, a run's output in a scratch location. Copy it into `work/` and record a content fingerprint (a hash for each file) next to the original location. Making the copy must not change the human's work: no committing, saving, stashing or formatting on their behalf (principle 11).
3. **A read-back with a timestamp** for state in an external system that keeps changing (tickets, records, messages, cloud resources). Read each touched object back with read-only access, save what was read to `work/` with the time, and record the identifiers so C2 can re-read the live state and report drift. The pinned version is "the state read at T". The skill cannot freeze an external system, so it doesn't pretend to.

C1 also pins the **base**, the version the work started from, by the same rules (a parent commit, the previous revision, the pre-change state from the run record). C2 needs it for before/after behaviour. Where no base can be recovered (an external record overwritten with no history), C1 writes `base: not recoverable` and why.

Work that was still changing when C1 pinned it (a live `afk` run, the human editing, a background job) is pinned anyway, with `still changing at pin time: yes` recorded. The packet is about the snapshot.

**Reasoning.** Objective 1 and principle 10 require every check to run "against the exact version handed back". A citation or a link that points at something mutable is the "facade of trustworthiness" Liu 2023 warns about [M] (ST §3.3). Copying is the only method that works for chat answers and unsaved edits. Read-back with a timestamp is the only honest option for external state, and it matches `afk`'s Evidence rule ("pinned to the exact version"). Pinning first matters because every other C1 step, and any wait on the human, gives the work time to change [D].

**Rejected.**
- *Commit or save the work on the human's behalf to get an identifier.* This changes their work and history, which principle 11 forbids, and it is git-specific.
- *Always copy.* This wastes time and space when an immutable identifier exists, and a copy of a huge repository loses its tooling context. Copy only what has no identifier.
- *Lock or pause the external system.* That is a write to the world, and usually impossible anyway.
- *Let C2 and C3 each pin for themselves.* They would review different versions, which defeats C1's purpose.

### D2. Case file: one folder per review, outside the work, private, kept until the human removes it

**Answer.**
- **Location.** A new folder per invocation, `cases/<YYYYMMDD-HHMM>-<slug>/` inside the **reviews root**: a place outside any work, private to the human, that every fresh context in this environment can read and write, and that outlives the session. The reviews root is `~/.review-packet/` unless the human names another at invocation (R28; superseded: this file left the location to the environment, which made the prior-review lookup unfindable). The slug is taken from the work's identifier or location, never from its description. `case.md` records a stable **identity** (repository and branch, document ID, system and record IDs) that a later intake matches on (R28).
- **Layout.** Named files with one writer each (see §3). The material that needs isolation, `author.md` and `checks.md`, sits in separate files rather than headings in `case.md` (D6, D3).
- **Cleanup.** The skill never deletes a case on its own. The packet links into the folder, and the rework request in `decisions.md` points at evidence there, so deleting it would break both. C5 ends by telling the human where the folder is. It is deleted only when the human asks. A re-review after rework is a new case; its `checks.md` links the earlier `decisions.md` and takes its Fix items as checks, which the critic never reads (R14; edge case E15). Under R36 the earlier case is linked in `case.md`, and its Fix items are imported only when the human names the run as that rework.

**Reasoning.** "Outside the work" keeps the case from showing up in the work's own diff, from being reviewed as part of the work, and from being committed or published with it (DESIGN Level 2 shared interface; `afk` "state lives outside the work"). "Readable by fresh contexts" is required for the two subagents. "Private" matters because snapshots of chat answers and external records can hold sensitive data [D]. "Outlives the session" matters because adjudication and rework can happen after the session ends, and principle 10 requires evidence to be openable in one step [D].

**Rejected.**
- *A folder inside the work* (for example a dot-folder in the repository). It pollutes the diff, gets swept into commits, and may be published.
- *An ephemeral temp area by default.* Packet links would expire under the human. It is used only when nothing persistent exists, and then the packet says the links expire (request to C4).
- *Auto-delete after the decision.* The rework request needs the evidence, and a decision can be revisited.
- *One rolling case per work, updated on re-review.* The old findings would anchor the new critic (F5). R14 links the prior decisions through `checks.md` only, which the critic never reads, so this holds.

### D3. The acceptance-check ask: one message, asked last, after pinning; only C2 waits for it

**When to ask.** Ask whenever `checks.md` is empty and asking is allowed. Superseded by R27: this file asked only when the request held no checkable condition, and copied such conditions into `checks.md`. Deciding what in the request is checkable is interpretation, so intake now copies the request verbatim and the verifier derives the request's checks (provenance `request`). Don't ask when the human said not to at invocation, or when the invocation itself supplied checks.

**Wording** (contributed to SKILL.md verbatim):

> Before I build the packet: what would you check yourself to accept this? Give one to three things, each concrete: an input and what should come out, a fact the result must get right, or a state something should end up in. I'll run them against the exact version under review. Reply `skip` to go without.

If the request or target is also missing, the same message asks for those first, in one sentence each (D7, E1). It stays **one** ask (principle 8).

**Recording the answer.** The human's words go into `checks.md` verbatim, numbered, under `From the ask`, with source `human at intake` (R22). C1 does not rewrite them into tests and does not judge whether they are checkable; turning each one into a check is C2's job. A reply that gives no check ("fine, go") is recorded verbatim as a skip.

**Not stalling the subagents.** By the time C1 asks, it has already pinned the work and written the case, so the ask is the last thing C1 does. The whole wave is dispatched before it: the critic and scan never read `checks.md` (R2), and the verifier starts with the checks that exist. Checks the reply yields go to a short follow-up verifier dispatch that writes `human-checks.md` (R22; superseded: here only C2 waited). Only an ask for the target or the request holds the wave, since every subagent needs them.

**Reasoning.**
- Human-specified checks doubled correct evaluation of AI code, 0.40 → 0.84 (Fakhoury 2024 [M], ST §2.1). Explanations reduced overreliance only when they cut the cost of verifying (Vasconcelos 2023 [S]); that the human's own checks cut it most is [D], and Fakhoury's checks came before the code, not after it.
- Asking for *checks, not plan sign-off* is ST §10 rule 9. Plan approval lowered later scrutiny (Chen 2026 [M], OV §3.3), so the wording never shows the plan or asks "does this look right?"
- The wording names three *kinds* of check rather than giving one worked example. An example would be copied: the human would answer in its shape (WR §8 is about models; that humans anchor the same way is [D]). Naming three kinds also keeps the ask artifact-neutral.
- "One to three" keeps the burden small and matches DESIGN's Level-2 ask [D].
- "I'll run them against the exact version" tells the human why the answer is worth giving, without persuasion (WR rule 6, vendor-only).
- *C3 doesn't need the checks.* C2 runs them; the critic's job is the failure nobody named. A critic handed the human's three cases risks focusing on them, as reviewers given an LLM review focused on the flagged lines (Tufano 2024 [M], F5; applying it to a critic is [D]). And a separate file gives C3 the same input on every run, whether or not it was dispatched before the reply, which keeps C3 testable [D].

**Rejected.**
- *Asking before pinning.* The work can change while the human answers.
- *Asking for plan approval, or showing a plan summary to react to.* That is rule 9's opposite.
- *Dispatching C2 at once and adding the checks mid-run.* This needs mid-run messaging that not every environment has, and gives C2 inputs that change partway through.
- *A separate small C2b just for the checks.* That adds a third context with no gain in independence (principle 12).
- *Always asking.* This adds a rubber-stamp step when the request already holds checks (principle 1; F1).

### D4. Modes are flags, set by artifact-neutral counts

**Answer.** Mode is a set: `bulk`, `long-run`, both, or neither (`single`). All thresholds are [D].

- **Item.** The smallest part of the work that can be checked on its own and that the work changed in the same way as the others: a file, a record, a row, a message sent, a document section.
- **Bulk** when one change, or one kind of change, is applied to **more than 20 items**. C1 writes those items' identifiers, one per line, to `items.txt`, the sampling frame. At 20 items or fewer, C2 checks every item and the mode is not bulk.
- **Long run** when any of these hold: the work came from an unattended run (`afk` or similar); it spans more than one session or pass; or its record shows **more than 30 minutes of agent working time or more than 50 actions** with effects (tool calls that wrote, ran or sent something).
- **Size** is counted in changed units: lines for text and code, records for data, actions for external systems. Bulk items covered by the sample are counted as one unit.
- **Oversized** when the size, excluding bulk items, is **more than 400 changed lines or more than 20 changed records or external actions**: more than a person could read closely in one sitting. This flag never stops the packet. C4 shows it.

**Reasoning.**
- Below about 20 items, sampling buys little: a clean sample of 20 rules out only about a 15% error rate (3/n, ST §6.3, a calculation), so checking everything is better.
- The long-run triggers come from three places. Bainbridge's "about half an hour" of effective monitoring is the classic limit (OV §3.1). Monitors beat humans at reading long transcripts (ST §5.3 [M]), which is why the scan (C3) scores long records (§10 rule 11). Unattended runs have no human who saw the steps (OV §2).
- Size predicts review effort (Minh 2026 [M], AUC 0.96), and findings rise steeply with size (Anthropic Code Review [V]; Newman 2026 [M] on PR volume and size).
- The 400-line figure is a conventional code-review ceiling, not from the notes, so [D]. The tracer should calibrate it.

**Rejected.**
- *One exclusive mode.* An unattended run that did a bulk migration is both. One value would force C2 or C3 to drop half the job.
- *Type-specific rules* ("more than N files changed"). These break on documents, records and actions.
- *Letting C2 decide the mode.* C3 needs the long-run flag at dispatch, and the counts are mechanical.

### D5. Splitting by concern is not mechanical; C1 maps locations, C2 groups concerns

**Answer.** C1 writes only a **map**: every changed location (file, section, record, external object, action) as a **part** with a stable ID `P1`…, its change type (added, changed, removed, sent or created outside), and its size. Rows are grouped by location (directory, document part, system), never by purpose, and each row is labelled with its identifier, never with the author's or C1's description. C2's not-checked lines, the critic's not-covered lines and every finding cite part IDs (R10). C1 sets the size and oversized flags (D4).

Deciding which changes belong together, which are unrelated to each other or to the request, and in what order to review them is **C2's** job, and only when `oversized` is set: up to 5 concern groups by part ID, with any group the request doesn't cover flagged, in a suggested review order (R12).

**Reasoning.**
- Grouping changes by concern is judgement: "these two edits are the same fix" is a claim about the work. Principle 3 and the orchestrator rule forbid C1 from making it. If the orchestrator is the author, its grouping would reproduce the author's framing, and could file a stray change inside a benign group where nobody looks (F3, F5) [D].
- C2 already compares the work against the declared scope and plan. Unrelated changes are the same analysis at a finer grain [D].
- C3 doesn't need the grouping: an unrelated change surfaces naturally as a finding.
- The map stays mechanical and is useful to both subagents as an index [D].

**Rejected.**
- *C1 splits by concern* (DESIGN's Level-2 placement). See the reasoning above.
- *C2 and C3 each split.* Two groupings that disagree, with C4 forbidden to reconcile them.
- *C1 splits by the request's own items.* Matching locations to request items still means understanding what each change does.

### D6. Author isolation: separate file, verbatim, and no C1 prose that could carry it

**Answer.**
1. **Separate file.** The author's material goes into `author.md`, not under a heading in `case.md`: the handoff, the approved plan, the author-declared scope and the run-record pointer (R1; the plan and declared scope are the author's account too). The critic's dispatch names exactly the files it reads (`case.md` and the pinned work). It names neither `author.md` nor `checks.md`, and it says the folder's other files belong to other components. The scan's dispatch adds the run record's location. C2's dispatch names `author.md`.
2. **What counts as handoff.** Every statement the author made *about* the work: the closing message of the session, PR or merge descriptions, commit messages, `afk` step reports and brief lines, summary or status files written as a report, and the framing around a chat answer ("I verified…", "this handles…"). It is copied verbatim, each part with its source. The deliverable itself stays in `work/`. When a passage could be either, it stays in `work/` (R18; superseded: this file sent it to `author.md`). The verifier tests the work's own assertions as claims (R17), so keeping a doubtful passage with the deliverable no longer lets it pass untested, and hiding it hid part of what the critic should review.
3. **No carrier prose.** `case.md` holds identifiers, counts, verbatim quotes of the human, and fixed field values. It holds no sentence by C1 about what the work does, why it was done, or whether it works. The `kind` field takes a noun phrase ("code change", "research answer"), nothing more.
4. ~~**Handoff boundary in the run record.**~~ Superseded by reconciliation R3: the critic never reads the run record, so no boundary marker is needed. The scan reads the whole record and scores only actions and outputs; the mid-run narration it still sees is recorded under DESIGN's Risks. (Originally: C1 recorded `handoff begins at` and C3 read the record only up to it, leaving mid-run narration visible to C3.)
5. **Messages that are part of the work.** Commit messages and PR bodies live in the same system as the work. They are copied to `author.md`, and the critic's brief treats any text in the work that describes the work, messages included, as a claim to test, never a fact (aligned with C3's brief). This relies on instruction-following. The author is assumed non-adversarial (DESIGN non-goals), and the author isn't the one reading the brief anyway.

**Reasoning.** Principle 3 is "independence by input, not by instruction". A separate file that C3's brief never names is input-level isolation. "Skip this heading" is instruction-level, because the text would sit inside a file C3 is told to read [D]. Withholding the author's account is the design's defence against persuasion (Wen 2024 [M], F3). Self-preference and similarity bias (Panickssery 2024; Goel 2025; WR §12 [S]) are why the critic should see as little of the author's text as possible. The carrier-prose rule closes the quieter channel: an orchestrator summarising "the work" would paraphrase the handoff [D].

**Rejected.**
- *Heading inside `case.md`* (Level 2's wording). It depends on C3 obeying "skip this section" while reading the file.
- *Storing the handoff outside the case folder* to hide it. That is security through obscurity against a non-adversarial reader. It buys nothing and breaks the case-file contract.
- *Removing the handoff from the run record by editing a copy.* For long records this is slow and error-prone. The boundary marker is cheaper, and the leak is named.

### D7. No handoff, no request, no run record: record the gap, never fill it with C1's own words

**Answer.**
- **No handoff** (the human points at work with no account, or work not made by an agent): the Handoff section of `author.md` says `none found` and lists the places C1 looked. C2's claims are then the acceptance checks plus any claims the work makes about itself (a document's factual statements, a test name). C4 shows "no author account".
- **No request.** Look in the session, then in an issue or ticket the work links to, then in `afk` state, then in the PR. If none is found, the single intake ask also asks: "I couldn't find what this work was asked to do. In a sentence or two, what was it for?" Record the reply verbatim with source `human at intake (after the fact)`. If the human skips, `request: none found`. C2 then marks scope as `unknown — no request` instead of in or out of scope. The critic finds `none found` under Request in `case.md`, reports only class A findings and contradictions inside the work, and lists the missing request first under not covered (C3 edge cases). C4 shows the gap.
- **Run record handling** (R29). C1 copies whatever record the environment kept (a transcript file, shell or command history, an external system's activity or audit log) into `run/`, redacting secrets (R30). Where tool calls are separable from narration, it also writes only the effectful calls and their raw outputs to `run/actions.md`, labelled `kept by: environment`, and the verifier reads that instead of the raw record. Where they aren't separable, the verifier reads the raw record, and DESIGN's Risks says the author's account then reaches it early.
- **No run record reachable by a fresh context.** If none exists and the work was done in this session, C1 writes `run/actions.md`. This is a mechanical list of every action with effects from its own context (the tool call or command as issued, its target, and its raw result, copied without commentary), labelled `kept by: author's context`. C2 treats it as claims with author provenance, not evidence. If none exists and the work came from elsewhere, `run record: none`, and C2 reports consequences beyond the work itself as **unknown**.

**Reasoning.** Each gap is information the human needs (principle 6: what nobody checked is shown as plainly as what was). A gap that C1 quietly fills is a claim with no provenance (principle 2). A request reconstructed by the possible author would be the author grading its own scope [D]. The fallback `actions.md` is still worth writing: the author's own action list is weaker than an environment log, but it is better than "unknown" for the consequences section, provided it is labelled as author-kept (DESIGN Terms: provenance) [D].

**Rejected.**
- *Inferring the request from the work.* This is circular.
- *Asking the human for the request in a second message.* It breaks the one-ask budget (principle 8). It is folded into the same message instead.
- *Refusing to build a packet without a request.* Evidence about consequences and claims is still worth having.

### D8. The orchestrator's own invocation options go into `case.md`

**Answer.** C1 records invocation options under `options`: `think | no-think | default`, `ask: allowed | not allowed`, and `budget: <minutes> | default` (a total budget per subagent, R23). Checks given at invocation go to `checks.md`. C5 and the subagents read them from there. With `preferences.md` removed (R25), the invocation flag is the only override of the thinking-question gate. (`deliver to` is dropped: the packet is shown only where the skill was invoked and the skill never publishes, by settled user decision and C4 D4.)

**Reasoning.** This answers part of C5's "how is an opt-in stored and read" with a fixed place. It costs C1 one parse of the invocation [D].

---

## 2. Steps

C1 runs in the orchestrator, in this order:

1. **Independence check.** Find whether this environment can start a subagent with a fresh context window that can read and write files. If it can't, continue anyway and set `context: author's context (fallback)` in `case.md` (DESIGN single-context fallback).
2. **Resolve the target.** Use, in order: what the human named at invocation; an `afk` landing they pointed at; otherwise the work most recently finished in this session. If more than one candidate fits and the invocation doesn't pick one, hold the candidates for the ask in step 10, and pin them all in step 4 so none can change in the meantime.
3. **Create the case folder** (D2).
4. **Pin the work and its base** (D1). Write the pin, fingerprints, timestamp and `still changing` flag.
5. **Collect the request**: every human message or document that asked for or changed the work, verbatim, in order, each with its source, into `case.md`. Do not use the author's restatement of it. Add any scope the human stated, or `none stated`. The approved plan (verbatim or linked, with who approved it and when) and any author-declared scope go to `author.md` (R1), or `none`.
6. **Collect the handoff** into `author.md`, verbatim, each part with its source (D6). Then check that no sentence of C1's in `case.md` describes the work.
7. **Locate the run record** (D7). Record in `author.md` its location, who kept it, and whether it shows the human's asks (C2's I3). If needed, write `run/actions.md`.
8. **Map, count, set modes.** Write the parts map with IDs `P1`… (R10). Count the size. Set the `bulk`, `long-run`, `oversized` (D4) and `small` (not long run, at most about 50 changed lines or 5 changed objects; R23) flags. In bulk mode, write `items.txt`.
9. **Acceptance checks.** Copy to `checks.md`, verbatim with source, only checks the human stated as checks (at invocation or earlier) (R27). If an earlier case with the same identity has a `decisions.md`, link it in `case.md` as `prior review`; add its Fix items to `checks.md` with source `human (prior review)` only when the human names this run as that case's rework (R14, R28, R36). Record `options` (D8). Finish `case.md`.
10. **Ask, or skip it.** Build at most one message, holding in this order: which target (only if step 2 was ambiguous), what the work was for (only if no request was found), and the acceptance-check question (only if `checks.md` is still empty and asking is allowed). If no part is needed, don't ask.
    - If the ask covers the target or the request, send it and wait; write those answers to `case.md`.
    - Dispatch the wave (step 11), then send any remaining ask.
    - On the reply, write any checks verbatim under `From the ask` in `checks.md` and dispatch the follow-up verifier in human-checks mode (R22).
11. **Dispatch** the verifier, the critic, and in long-run mode with a run record the scan, each with a fresh context window, never a fork of this conversation. Each brief names the case folder and exactly the files that component reads (§3), or carries them inline (R16, R32).

C1 writes nothing after step 11 except the `From the ask` section of `checks.md`. It never edits `case.md` once a subagent has started.

---

## 3. Interface

### Inputs

| Input | Where C1 finds it |
|---|---|
| Target | Invocation argument; an `afk` landing; else the last finished work in this session |
| Request | The session's human messages; an issue or ticket linked from the work; `afk` state (goal, unit, terms); the PR; else the human at the ask |
| Declared scope, plan | The request; the approved plan and its approval; `afk` terms |
| Author's handoff | Closing message; PR/commit messages; `afk` step reports and brief lines; report-style summary files; the framing of a chat answer |
| Run record | Environment transcript or logs; command history; external activity or audit logs; `afk` records; else C1's own context |
| Options | Invocation arguments |

### Case folder layout

`~/.review-packet/cases/<YYYYMMDD-HHMM>-<slug>/` by default (R28). The authoritative table is in `../SKILL.md`; this one adds contents.

| Path | Writer | Readers | Contents |
|---|---|---|---|
| `case.md` | C1 | C2, critic, scan, C4, C5 | The shared yardstick: identity, pins, parts, request, human-stated scope, flags, options. No author material, no acceptance checks. Skeleton in `../SKILL.md`. |
| `author.md` | C1 | C2 only, last; C4 links it | The author's handoff verbatim, one block per source, or `none found` and the places searched; the approved plan; the author-declared scope (R1). |
| `checks.md` | C1 | C2 only; C4 links it | Checks the human stated as checks, numbered and verbatim with source, and prior-review Fix items when this run is named as that rework (R36); then a `From the ask` section (R14, R22, R27). |
| `work/`, `base/` | C1 | C2, critic, scan | Only when D1 method 2 or 3 applies: copies of the work and base, read-backs with timestamps, secrets redacted (R30). `base/` holds pre-existing uncommitted changes to touched files (R20). Read-only once written (R13). |
| `run/` | C1 | C2 (`actions.md` when present), scan (full record) | The copied run record, and `actions.md`: effectful calls and raw outputs where separable, or author-kept when no record exists (R29). |
| `items.txt` | C1 | C2 | Bulk mode only: the sampling frame, one item identifier per line, in a stable order. |
| `verification.md`, `evidence/verifier/` | C2 | C4, C5 | Per `c2-verifier.md`. |
| `human-checks.md` | C2 follow-up | C4, C5 | H lines for checks the intake ask yielded (R22). |
| `findings.md`, `evidence/critic/` | critic | C4 | Per `c3-critic.md`. |
| `scan.md`, `evidence/scan/` | scan | C4 | Long-run mode only (R3). |
| `packet.md` | C4 | C5, human | Per `c4-c5-packet-adjudication.md`. |
| `decisions.md` | C5 | human, author, a later C1 | Per `c4-c5-packet-adjudication.md`. |

Each file has exactly one writer. No component edits another's file.

### File formats

Superseded by R32: the `case.md` skeleton lives in `../SKILL.md` (Case), the single source. `author.md` holds Handoff, Plan and Declared scope headings, each verbatim with sources or `none`; `checks.md` holds numbered checks with sources, the prior-review link, and a `From the ask` section.

### Outputs to the human

At most one message (step 10). Nothing else until C4.

---

## 4. Draft instruction text

Superseded: the reconciled instruction text is `../SKILL.md` §1 Intake, which carries the ask's wording from D3 verbatim. The pre-reconciliation draft used `handoff.md` and a handoff boundary in the run record (R1, R3).

---

## 5. Edge cases

| # | Case | Handling |
|---|---|---|
| E1 | Target ambiguous (several pieces of work in the session, nothing named) | Pin all the candidates (step 2). The single ask leads with "Which of these should I review?", followed by the checks question. Delete the unchosen copies from `work/` after the reply. |
| E2 | Work still changing (live `afk` run, human editing, background job) | Pin the snapshot. `still changing at pin time: yes`. C4 shows the pinned time. Don't wait for it to settle. |
| E3 | Work is this session's own just-finished output | The normal case. The carrier-prose rule and the file split are what protect C3. |
| E4 | Chat-only research answer with citations | Copy the answer to `work/`. Put the framing around it in `author.md`. Don't snapshot the cited sources: C2 opens them live and records when. |
| E5 | External system C1 can't read | `pinned: identifiers only; state not readable (<why>)`. C2 then reports it as not checked. Never write to the system to make it readable. |
| E6 | External or chat content with secrets | Record identifiers, not secret values. The case folder must be private (D2). Any copy into `work/`, `base/` or `run/` redacts secrets to their kind and location (R30). |
| E7 | Very large work (thousands of files, huge dataset) | Prefer an identifier. If a copy is unavoidable, copy only the changed set plus a fingerprint of the rest. The map still lists every changed location. Long maps go in `work/map.txt`, with a count in `case.md`. |
| E8 | Binary or non-text work (images, spreadsheets, PDFs) | Copy and fingerprint. Size counts changed files or sheets as records. |
| E9 | Work deleted things | Map rows `removed`. The base pin is what lets C2 see what was lost. If the base is not recoverable, say so; C2 treats it as a candidate irreversible consequence. |
| E10 | Request sources conflict (issue says X, the session later says Y) | Copy all of them verbatim in time order. C1 doesn't reconcile them. C2 reports deviations against each. |
| E11 | Human answers the ask with plan feedback or vague approval ("looks right") | Record it verbatim in `checks.md` as given, under `not checkable as stated`. C2 tries to turn it into a check, else reports it as unsupported. No follow-up ask. |
| E12 | Human gives more than three checks | Record all of them. The limit in the wording guides the human; it is not a cap. |
| E13 | `afk` landing | Request = the `afk` goal plus the unit's process item. Handoff (in `author.md`) = the step report and brief lines. Run record = the `afk` state records. `long-run: yes (unattended)`. C5 writes rework in `answer:` form and tells the human to start or resume the run with it (R15). |
| E14 | Subagents can't read the case location (sandboxed or remote subagents) | Pass each subagent its permitted files inline in the dispatch prompt, under the same names. Have it return its output files as its reply, and the orchestrator writes that reply verbatim to its files. Isolation holds, because the orchestrator still never passes `author.md` or `checks.md` to the critic or scan. Accepted as R16; every brief takes this form. |
| E15 | Re-review after rework | A new case. Superseded in part by R14, R28 and R36: C1 finds the earlier `decisions.md` by matching identity and links it in `case.md`; its Fix items become checks in `checks.md`, source `human (prior review)`, only when the human names this run as that rework. The critic still never sees earlier findings (F5): it reads no `checks.md` and opens no other case. |
| E16 | Messages that live with the work (commit messages, PR body) | Copied to `author.md`. The critic treats them as claims to test if it meets them in the work (D6.5). |
| E17 | Work not made by an agent | Proceed. `handoff: none found`. Note the run record as `none` unless one exists. |
| E18 | No subagents at all | Fallback (step 1). Still write the separate files: the human can see the case, and C4 must label the packet "built in the author's context". |
| E19 | Human said not to ask, and no checks exist | `checks.md: none (ask not allowed)`. C4 shows "no acceptance checks" under not checked. |
| E20 | Run record too long to copy | Link it, don't copy it. The scan reads it in windows and lists unread ranges (C3 D4). (No boundary marker: superseded by R3.) |

---

## 6. Interface changes requested

For DESIGN.md and the other components' owners. Each now carries its outcome from `reconciliation.md`.

- **R1 (DESIGN Level 2, C1 outputs, C2/C3 inputs).** The author's handoff moves from a heading in `case.md` to a separate `handoff.md`, read only by C2 (and linked by C4). C3's brief names its readable files and names neither `handoff.md` nor `checks.md`. The Level-2 sentence "stored in `case.md` under a separate heading that C3's brief excludes" should be replaced. **Outcome: accepted as reconciliation R1, renamed `author.md` with C3's wider contents.**
- **R2 (C2, C3, C4, C5; DESIGN principle 8).** Acceptance checks move to `checks.md`. **C3 does not read them** (C3's Level-2 inputs list "acceptance checks", which should be removed); criteria inside the request itself still reach C3 through the request. C3 may be dispatched before the intake ask. Principle 8's "once at intake if no acceptance checks exist" should read "once at intake, in one message, for whichever of target, request and acceptance checks is missing". **Outcome: accepted as reconciliation R2; principle 8 reworded.**
- **R3 (C2, C4).** The concern split moves from C1 to **C2**. C2 groups the changes in `case.md`'s map into concerns, from the work rather than the handoff, marks groups no request item covers, and suggests a review order. C4 shows that grouping, and the oversized flag from `case.md`, near the consequences. C1 keeps only the location map and the size flags. **Outcome: accepted as reconciliation R12, only when `oversized`, at most 5 groups.**
- **R4 (C2, C3, C4).** `mode` is a set of flags (`bulk`, `long-run`), not one value. Both can be on. **Outcome: accepted.**
- **R5 (C2).** In bulk mode C2 samples from `items.txt`, C1's fixed frame, with its seed shown, and does not enumerate items itself. At 20 items or fewer C1 sets no bulk flag, and C2 checks every item. **Outcome: accepted.**
- **R6 (C2, C3, C4).** Reserve `evidence/verifier/` and `evidence/critic/` for each subagent's full check outputs, so `verification.md` and `findings.md` stay within their line budgets and C4 can link pinned evidence in one step. **Outcome: accepted as reconciliation R13 (`evidence/verifier/`, `evidence/critic/`, `evidence/scan/`).**
- **R7 (C2).** C1 pins a **base** version. C2 uses it for before/after behaviour, and treats `base: not recoverable` as a reason to mark deletions or overwrites as candidates for irreversible. **Outcome: accepted.**
- **R8 (C2).** `run/actions.md`, when it exists, is labelled `kept by: author's context`. C2 treats its entries as claims with author provenance, not as evidence of consequences, and cross-checks them against the work and any external read-back. **Outcome: accepted.**
- **R9 (C3; DESIGN Risks).** In long-run mode, C3 reads the run record only up to `handoff begins at`. Mid-run narration by the author still reaches C3. Add this to DESIGN's Risks as a known, accepted leak in long-run mode. **Outcome: superseded by reconciliation R3: the critic never reads the record. The scan's exposure to narration is in DESIGN's Risks.**
- **R10 (C4, C5).** `case.md` `## Options` holds `thinking question`, `ask`, `deliver to`. C5 reads the opt-in from there. C4 reads `deliver to`. C4 states the pinned version and `pinned at` in the packet header, and shows `still changing at pin time: yes` when it is set. **Outcome: accepted, without `deliver to` (the skill never publishes).**
- **R11 (C5).** C5 ends by giving the human the case folder's path and saying it is kept until they delete it. No component deletes a case. **Outcome: accepted.**
- **R12 (C4).** When the request, handoff or run record is `none found`, C4 shows it in "Not checked" with the places C1 searched. **Outcome: accepted.**
- **R13 (all subagent briefs; DESIGN single-context fallback).** When subagents can't read the case folder, the orchestrator passes the permitted files inline and writes their replies verbatim into their files (E14). Each brief should accept either form. **Outcome: accepted as reconciliation R16.**

---

## 7. Confidence and what would change it

| Decision | Confidence | What would change it |
|---|---|---|
| D1 Pinning by identifier → copy → timestamped read-back, base pinned too | High that it's needed; medium on effort | A tracer where copying unsaved work takes long enough to matter, or where C2 can't run checks against a copy (for example, a build that needs the original location). Then pin by a scratch copy C2 makes instead, with C1 recording only fingerprints. |
| D2 Persistent, private folder outside the work; never auto-deleted | Medium | Evidence that case folders pile up and the human never cleans them. Then add an age-based prune offered at the next invocation. |
| D3 Ask wording; C3 independent of checks; only C2 waits | Medium | A tracer showing humans answer with plan feedback rather than checks, which would mean rewording, perhaps with a single format skeleton. Or a test showing C3 finds more real issues *with* the human's checks; then give them to C3 and accept the wait. |
| D4 Thresholds (20 items, 30 min / 50 actions, 400 lines / 20 records) | Low on the numbers, medium on the shape | Tracer data on how long humans take per unit. These are calibration knobs, all [D]. |
| D5 Concern split moves to C2 | Medium-high | C2's owner finding it overloads C2's budget. The fallback is to leave the split out of v1 and show only the oversized flag. |
| D6 Separate-file isolation and the no-carrier-prose rule | High on the file split; the run-record leak is closed for the critic by R3 | A test showing the scan's scores shift when narration is stripped from the record. Then C1 would extract an action-only log for the scan. |
| D7 Gaps recorded, `actions.md` fallback | Medium | Evidence that author-kept action lists are often incomplete. Then drop the fallback and report "unknown" more often, which is the more honest result. |
| Overall: C1 can do all this in about two minutes of wall time | Medium | The tracer's measurement of C1's time (DESIGN asks for under 10 minutes for the whole packet). |
