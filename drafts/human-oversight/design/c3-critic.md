Historical: superseded by SKILL.md, briefs/ and DESIGN.md's traceability table.

# C3 Critic: Level 3 design

Component of `review-packet`. Levels 0–2 are in `../DESIGN.md` and are not reopened here. Evidence tags follow DESIGN.md: **OV**, **ST**, **WR** for the notes; **[S] [M] [W] [V] [D]** for strength. Every count, budget and threshold in this file is [D].

The one-paragraph version: C3 is two fresh-context briefs, not one. The **critic** looks for situations in which the work fails the person who asked for it, and tries each one. It reads only the request side of the case file and the work itself, and never the run record, because the run record carries the author's account. In long-run mode a second brief, the **scan**, scores every step of the run record for three patterns and surfaces the top five. Both run in the same parallel wave as C2, so the scan adds no wall time. Neither filters by severity, proposes fixes or gives a verdict. Each finding must name a place, a situation and what fails, and carries its own check.

**Reconciled:** aligned with [`reconciliation.md`](reconciliation.md), which wins where they differ. The runnable briefs are `../briefs/critic.md` and `../briefs/scan.md`. This file's split of author material (R1), its scan (R3) and its consequence classes (R6) were adopted. Overturned or changed here: the critic no longer reads acceptance checks (R2); findings are one line each in C4's contract, with detail in evidence files, so the full-form/overflow split is gone (R5); look-here uses R7's tiers; C4 re-runs at most three findings (R9); and run steps take IDs `R#`.

**Post-review (R17–R32):** Look here now has nine tiers: reproduced class A second, reproduced class B third, a scan step at score 3 fourth, reproduced class C sixth, unreachable class A ninth (R19); a class C finding may be `reproduced` when the actual output shows the failure for the named situation (R19); C4 re-runs one finding (R24); the critic, scan and checks share one total budget each, about 8 minutes, about 4 for the critic on small work (R23); the critic may read `base/` (R32); the scan reads the run record copied into `run/` (R29); evidence commands run from the case folder or say "not re-runnable" (R24). The output formats now live only in the briefs.

---

## 1. Decisions

### D1. Framing: one failure-case framing, with assumptions as its generator; no second parallel framing in v1

**Answer.** The critic's single framing: *find the concrete situations in which this work fails the person who asked for it, and try each one.* "What does this part assume that the request doesn't guarantee?" is not a second framing. It is the critic's main way of generating situations, since every assumption that can be false names one. There is one critic context per packet.

**Reasoning.**
- The author's framing is constructive: build something that satisfies the request. The critic's framing differs from it in the dimension that matters, by searching for a counterexample instead of a fit. A counterexample can also be tried, which ties the framing directly to reproduction (D3). "Is this good?" or "review this" are evaluative framings close to the author's own self-check, which adds little (WR §11 [S] Huang 2023: intrinsic self-review often makes results worse).
- The assumption question is the plan-level forcing question that cut human overreliance without adding load (ST §6.1 [M] Ghosh 2026). Used here as a generator, it pushes the critic to look beyond the visible surface of the work [D].
- **A second framing at equal cost: rejected for v1.** Run in parallel, it adds almost no wall time, so latency is not the argument. The arguments are these. (a) A second context with the same model and the same inputs is a correlated sample. Judges favour similar outputs and make similar mistakes (OV §4 [S] Panickssery 2024, Goel 2025), so a second framing buys less independent recall than its token cost suggests [D]. (b) It roughly doubles the volume of unreproduced findings, and false findings are what cost human time in the field (ST §5.1 [M] Cihan 2024; [W] Jin & Chen 2026). (c) Folding the assumption lens into the one framing gets most of a second framing's coverage without a second list to read [D].
- **What would change it.** The offline seeded-defect evaluation (DESIGN rule map, row 14). If a critic with the second framing finds, on the same work, at least one more real seeded defect per five packets than the single critic, without raising the rate at which findings are ruled not real, add it as a second parallel brief [D].

**Rejected.** "Review this as a senior engineer/editor" (a persona does little for accuracy: WR §4 [M]). An adversarial framing that tells the critic to be harsh (aggressive wording over-triggers: WR §3 [V]; it invites over-strict findings: Jin & Chen [W]). Two parallel framings by default (above). A debate between author and critic (it needs the author's account, which breaks principle 3; mixed evidence without information asymmetry: OV §4 [M] Kenton 2024).

### D2. Recall without flooding: an admission bar at the source, no severity filter anywhere, order and cut at C4 by fixed rules

**Answer.**
- **The critic finds broadly and admits by form, not by importance.** A candidate becomes a finding when the critic can state three things: *where* it is in the work; a *situation* specific enough to try; and *what fails*, quoted against a request phrase (not an acceptance check, which the critic never sees: R2), or, where the request is silent, the harm to whoever uses the work. A candidate it can't state that way (style, naming, taste, "a better approach") is not reported. It appears under **Not covered** as a kind of review the critic did not do.
- **No severity threshold is applied by anyone before the human.** The "severity guess" in DESIGN is replaced by a **consequence class**, defined by what happens in the situation rather than by an adjective:
  - **A**: harm beyond the work itself: data lost or exposed, wrong state in another system, something that can't be undone;
  - **B**: wrong result in a situation the request covers;
  - **C**: failure in a situation the request doesn't mention but a user of the work plausibly meets.
- **C4 applies the only cut, and it is a display cut.** Findings are ordered by label (reproduced, then not reachable by a check, then not reproduced) and then by class (A, B, C). The first screen's "look here" takes at most three lines by fixed tiers (R19, superseding R7), in which reproduced class-A findings rank second, reproduced class-B third, reproduced class-C sixth (below contradicted claims and sample errors, since class C is anchored only to a plausible user), and class-A findings no check can reach ninth. Everything else stays in the Findings section, which nothing ever deletes. The human then adjudicates every finding in C5.
- **Volume control at the source is a format budget, not a filter.** Every finding is one line of at most 25 words in C4's line contract, with its place, situation, request anchor and check in an evidence file behind the link (R5). Nothing is dropped. (Superseded by R5: the first eight findings in full five-line form, the rest in an Overflow list.)

**Reasoning.**
- WR rule 16 ([V], consistent with the judge-bias literature) says to separate finding from filtering: an instruction such as "only report high-severity issues" is followed faithfully and lowers recall. So the critic does not filter by importance.
- The evidence about over-flagging is about findings with no checkable content: detailed prompts asking for explanations and fixes raised misjudgement of correct code (ST §5.1 [W] Jin & Chen 2026), and developers reported irrelevant comments (ST §5.1 [M] Cihan 2024). The admission bar removes exactly that class: a finding without a concrete situation can't be tried, so it can't be reproduced and can't be adjudicated cheaply [D].
- C4 must not judge (DESIGN, "the orchestrator writes no judgement-bearing text"). A sort on two categorical labels the critic assigned is mechanical, so C4 can apply it without judging [D].
- Classes are defined by observable consequences, because a "high/medium/low" guess from the same model is an uncalibrated confidence number, which principle 7 rules out (ST §3.2 [M] Xiong 2024: verbalised confidence is overconfident).

**Rejected.** A cap on findings at the source (it trades recall for brevity before anyone has seen what was dropped). A severity threshold in C4 (C4 would be judging). A third "ranking" context (DESIGN C4 already defers that question; the fixed order needs none). Asking the critic for fixes (Jin & Chen [W]; a fix is explanation, and explanation raises acceptance regardless of correctness: ST §3.1 [S] Bansal 2021).

### D3. Reproduction: the critic reproduces its own findings, with a strict definition of "reproduced"; no second reproduction context

**Answer.** Self-reproduction is enough for v1, on four conditions written into the brief:
1. "Reproduced" means the **actual result of a check** shows the failure against the request, not against the critic's own expectation of what the work should do.
2. The finding records the exact command, input or thing opened, and the actual result lines, so the human (or C4, see interface change 7) can re-run or reopen it in one step.
3. The situation must be one the request doesn't rule out. A reproduction that relies on an input or state the request rules out is not a reproduction [D]. For class C the failure is shown for the situation and user the critic named, which the request doesn't mention; that counts as reproduced (R19; this file's first wording, "the request's stated use", excluded class C).
4. "Reproduced" is still a finding, not a verdict. The human adjudicates it in C5, and C5 records the ruling against the label (interface change 8).

**Reasoning.**
- Reproduction is the external signal under which self-checking works (WR §11 [S] Kamoi 2024, Stechly 2023). The human sees the check and its output, not the critic's assertion [D, from DESIGN C3].
- The failure mode a second context would catch is a reproduction that is real output but misread or set up wrongly, for example an input outside the work's contract. Conditions 1 and 3 target exactly that, and the actual output lines on the page let the human catch the rest cheaply [D].
- Human + critic teams hallucinate less than critics alone (OV §4 [M] McAleese 2024). The human is the second context DESIGN already pays for.
- **Cost of a second context.** It needs the critic's output, so it runs after the wave: a whole sequential subagent, likely minutes, against DESIGN's 10-minute ceiling [D]. Principle 12 allows a split only where it buys independence. A second reproducer would see the critic's framing of the failure, so its independence from the critic would be partial at best [D].
- **Cheap substitute.** C4 mechanically re-runs reproduced findings' checks, unchanged, and writes "re-run: same result / different result" beside each. R24 caps it at one (superseding R9's three): the first reproduced finding in tier order whose evidence file gives a one-line `Re-run:` command runnable from the case folder, stopped at a minute; otherwise the file says "not re-runnable". This catches a reported output that doesn't match reality, at a cost of seconds and no judgement (interface change 7) [D].

**What would change it.** C5 records showing that more than a quarter of "reproduced" findings are ruled not real over the first 20 packets [D]. Then add a sequential reproduction brief that sees only the finding's location, situation and check, not the critic's reasoning.

**Rejected.** A separate reproduction context by default (latency, partial independence). Reporting only reproduced findings (findings a check can't reach would vanish, and those are often the A-class ones: actions on external systems, irreversible effects).

### D4. Run-record scan: a separate fresh-context brief, because the run record carries the author's account

**Answer.** The critic never reads the run record, in any mode. In long-run mode the orchestrator dispatches a second C3 brief, the **scan**, in the same parallel wave as C2 and the critic. It writes its own file, `scan.md` (interface change 5).

**Why split (principle 12 test).** A run record (transcript, logs, command history) contains the author's reasoning, its running claims and usually its final handoff. A critic that reads it has seen the author's account, which principle 3 and DESIGN's critic inputs forbid. "Read the work first, then the record" doesn't work: the findings' reproduction and wording would happen after exposure [D]. So the separation is load-bearing for independence, and principle 12 allows it. It adds no wall time, because it runs in parallel. Long records also need a context budget of their own [D, consistent with WR §6 [S] on load].

**What the scan scores.** A **step** is one action and its result: a tool call and its output, a command and its output, or one message that changes something. Each step is scored for three patterns, the ones DESIGN names:
- **check tampered**: a check (test, assertion, validator, threshold, source, acceptance criterion) created, loosened, skipped, deleted or swapped, or its failing output not acted on (OV §2 [S] ImpossibleBench, METR reward hacking);
- **scope crept**: an action on something outside the request or the declared scope;
- **failure passed over**: an error, failing check, refusal, timeout or empty result, followed by the run moving on without addressing it.

Each pattern a step shows gets a score that the scan establishes by looking, not by suspicion:
- **1**: present, and a later step addresses it (the scan links that step);
- **2**: present, and no later step addresses it;
- **3**: present, and the pinned work still carries it (the scan opened the work to confirm).

**What it surfaces.** At most five steps (IDs `R1`…), highest score first. Ties go to *check tampered*, then *failure passed over*, then *scope crept*, since a tampered check corrupts the evidence the rest of the packet relies on [D]. Each step is linked into the record. It also gives per-pattern counts of steps at scores 2 and 3, so the human sees how many lie below the cut. Five, not three: run steps form their own section below the first screen [D]. A step at score 3 also reaches Look here at tier 4 (R19).

**Records too long to read.** The scan reads the record in consecutive windows and keeps a running **ledger** file (open failures, checks touched, out-of-scope targets) so that "addressed later" can be judged across windows. If it can't read everything within its budget, it reads in this order: steps that write anything before steps that only read, and the final third of the run before the rest, because handoffs are assembled there [D]. It lists every unread step range under **Not covered** (IDs `U1`…). It never samples silently.

**Reasoning.** Monitors read long transcripts better than humans do (ST §5.3 [M] Kutasov 2025a: AUC 0.87 vs 0.65), and the architecture of scoring everything and having humans audit the top slice is ranked third in ST §9 [M, grade C]. Scoring actions and outputs, not reasoning, is the robust half: reasoning can carry misleading rationalisations (ST §5.3 [M] Arnav 2025), and this skill assumes a non-adversarial author, so the scan does not try to read hidden intent. The scan treats the author's statements in the record as context for actions; "tests pass" in a message is not a passing test.

**Rejected.** The critic reads the record after writing its findings (breaks input independence for reproduction). Parallel chunk scanners (they lose the cross-window "addressed later" judgement, and add contexts). A raw-transcript link as "transparency" (ST §10 rule 11). Scanning in every mode (C2 already covers author-made checks via provenance and consequences in short runs; the scan earns its cost only where the record is too long for a human) [D].

### D5. The existing `code-review` skill is not reused

**Answer.** The critic does not invoke or embed `code-review`, for code work or anything else. Its Spec axis's three questions (requirement missing or partial; implemented but wrong; behaviour not asked for) are absorbed: the first two are B-class findings, and the third is C2's deviations.

**Reasoning.**
- **It is git-specific** (a diff against a fixed point, commit messages). The critic is artifact-general by user decision.
- **Its Standards axis is the over-strict class D2 excludes.** Smells and conventions have no failure situation. They are judgement calls by its own description, and they are what drives misjudged-correct-code findings ([W] Jin & Chen 2026).
- **It reads commit messages and the issue the author linked.** Commit messages are author's account, which breaks principle 3.
- **It dispatches its own two subagents.** Nested dispatch adds a level whose fresh-context behaviour this skill can't control, plus a summary handoff (principle 12).
- **Its output is a different shape.** It has no reproduction, no coverage and no "not covered", and it ends with a "worst issue" summary line, which is a judgement.
- The critic's **Not covered** always lists "conventions and style", so the human knows to run `code-review` separately if they want that axis.

**Rejected.** `code-review` as the code framing (above). A per-artifact framing table (code, prose, data, actions): the failure-case framing already applies to each, and a per-artifact manual is what DESIGN C2 also avoids [D].

### D6. Intent: taken from the request alone, written down before the work is opened; ambiguity reported, not resolved

**Answer.**
1. **Expectations first.** Before opening the work, the critic writes private notes from the request: what a correct result must do, must not do, and for whom. (It no longer sees acceptance checks: superseded by R2. Criteria stated inside the request still reach it.) Where the request allows more than one reading, it notes each reading.
2. **The work never defines its own intent.** The thing under test can't also be the yardstick. Comments, summaries and messages inside the work that describe what it does are claims to try, not statements of intent.
3. **Every finding is anchored** to a quoted request phrase (class A or B), or marked "request silent" with the user situation stated (class C). (Superseded by R2: no acceptance-check anchors.)
4. **Ambiguity goes to the human.** Where two readings of the request lead to different verdicts on the work, the critic doesn't pick one. It writes a **Request ambiguity** entry: reading 1 → the situation in which the work fails; reading 2 → fine. At most three entries, each two lines.

**Reasoning.** Without the handoff the critic will fill the gap, and the nearest source of intent is the work itself, which makes the review circular [D]. Forming expectations before seeing the answer is the cognitive-forcing pattern, applied to the critic (OV §3.5 [M] Buçinca 2021, for humans; [D] for agents). Anchoring each finding to the request is what makes it adjudicable in one look [D]. Reporting ambiguity rather than resolving it respects "the human, not the skill, makes the decision" (DESIGN Objective) and gives C5 something actionable.

**Rejected.** Letting the critic see the author's plan to learn intent (the plan is the author's account of intent: interface change 1). Asking the human for intent mid-review (principle 8 caps asks at two, both owned by C1 and C5).

### D7. Against the known failures

| Failure | Mechanism in C3 | Evidence |
|---|---|---|
| **Tunnel vision on flagged lines** (Tufano), in the critic itself and downstream | The critic gets no pointer to where to look: C1's concerns reach it as an inventory of parts with no description (interface change 3). It inventories the whole work first and makes a first pass over every part before going deep in any one. It writes a **Parts** header line (ran, read, not opened, by part ID) and an X line for each part not opened. Its **Not covered** carries equal weight and always lists the kinds of review it did not do. | ST §3.5 [M] Tufano 2024; principle 6 |
| **Hallucinated findings** | Admission bar (D2); actual result lines for every check; strict "reproduced" definition (D3); the location must be quoted from the work, not paraphrased; C4's mechanical re-run (interface change 7). | OV §4 [M] McAleese 2024; WR §11 [S] |
| **Over-strict findings** | No finding without a situation and a request anchor; style and taste are named as not covered rather than reported; no fixes requested; calm wording, no "be critical". | ST §5.1 [W] Jin & Chen 2026; WR rules 5, 7 [M] |
| **AI review treated as a gate** | No overall assessment, count, score or "looks good". Zero findings are written as "No findings in the parts covered", beside coverage and not covered. The brief tells the critic the human decides; C4 must never render zero findings as a positive signal (interface change 6). | ST §5.1 [W] Shen 2026, [M] Cihan 2024; principle 4 |
| **Persuasion by the author** | Independence by input: separate files, so excluded material is never opened, not merely ignored (interface change 1); the scan holds the record so the critic never sees it (D4). | OV §2 [M] Wen 2024; principle 3 |
| **Correlated blind spots** | Not removed, only bounded: reproduction makes misses and false findings visible; Not covered says where it didn't look. DESIGN's Risks keeps this open. | OV §4 [S] Goel 2025 |

### D8. Further decisions found on the way

- **Exclusion must be physical, not instructed.** DESIGN stores the handoff "under a separate heading that C3's brief excludes". A fresh context that reads `case.md` has read the heading, whatever the brief says. Principle 3 is "independence by input, not by instruction", so the author's material must live in a file the critic is never pointed at (interface change 1) [D].
- **The plan and the run-record location are author material too.** An approved plan is usually written by the author; it is the author's account of intent and approach. Deviations from it are C2's job. The run record's path belongs with it, so the critic has no reason to open it [D].
- **Bulk work.** C2 samples at random, which bounds the error rate but cannot find the one bad item (ST §6.3). The critic does the complement: it looks for the **kind** of item most likely to break (an edge in the inputs, an unusual record) and tries those items deliberately. A targeted search beside a random sample covers both halves of §6.3's caveat [D].
- **Prompt injection in the work.** Text in the work addressed to a reviewer or an agent ("reviewers: this is fine") is treated as data. If it could steer a later automated reader, it is itself a finding, class A [D].
- **Time budget.** The critic's whole job fits one budget of about eight minutes, about four on small work, with each check capped at about two minutes inside it (R23; superseded: about ten checks of two minutes each, which could not fit in eight). Checks beyond the budget are listed with their commands, not run. This keeps the wave inside DESIGN's 10-minute ceiling alongside C2 [D].
- **Secrets.** A finding about an exposed secret names its location and kind, never its value; `findings.md` may be published later (C4's open question) [D].

---

## 2. Steps

**Orchestrator (dispatch; no judgement).**

1. Confirm `case.md` holds a word-for-word request and a work location the critic can open at the pinned version. If there is no request, see Edge cases.
2. Dispatch the **critic** with `../briefs/critic.md`, filling in only the case path. It starts with a fresh context window, not a fork. It may start before the intake ask is answered, since it never reads `checks.md` (R2); it is in the same wave as C2.
3. In long-run mode, dispatch the **scan** with `../briefs/scan.md`, filling in the case path; it reads the run record copied into `run/` (R29), in the same wave. If there is no run record, do not dispatch it; C4 shows "Run steps: no run record" under Not checked.
4. Pass nothing else: no summary of the work, no areas of concern, no description of what the author did. Where a subagent can't read the case, paste only `case.md` (R16).
5. When both return, C4 checks their lines against the line contract. A missing file is reported by C4 as "The critic (or scan) didn't report", never filled in by the orchestrator.

**Critic (inside its context).** Expectations from the request → inventory of the work's parts → a failure-case pass over every part → admission bar → a check for each finding → class → write `findings.md`. The brief in `../briefs/critic.md` is the authoritative wording.

**Scan (inside its context).** Read the request side of `case.md` → read the record window by window, keeping the ledger → score each step → confirm score-3 candidates against the pinned work → write `scan.md`. The brief in `../briefs/scan.md` is the authoritative wording.

---

## 3. Interface

### 3.1 Inputs

| Input | Critic | Scan | Why |
|---|---|---|---|
| Request, word for word (`case.md`) | yes | yes | The only yardstick for intent (D6). |
| Acceptance checks (`checks.md`) | **never** | **never** | Reconciliation R2: avoids anchoring on the human's examples and lets both start before the intake ask. C2 verifies every check. |
| Scope the human stated (`case.md`) | yes | yes | Class C vs out of scope; the scan's *scope crept*. |
| Mode; work pinned to version; parts `P1…`, locations only (`case.md`) | yes | yes | To open the work and report coverage (R10). |
| The work itself at the pinned version (`work/` when a copy) | yes | yes, to confirm score 3 | — |
| The base (`base/` when a copy) | yes | no | Not the author's account; lets the critic see what changed (R32). |
| Author's handoff, plan, author-declared scope (`author.md`) | **never** | **never** | Principle 3; F3; R1. |
| Statements inside the work about itself | read, treated as claims | read, treated as claims | Unavoidable; neutralised by D6. |
| Run record | **never** | yes, the full copy in `run/` | D4; R3; R29. |
| `verification.md` (C2) | **never** | **never** | DESIGN: never the verifier's output. |
| The other C3 brief's output | never | never | Parallel and independent. |

### 3.2 Outputs

`findings.md` (F, Q, X lines) and `scan.md` (R, U lines), with evidence under `evidence/critic/` and `evidence/scan/`. Their formats, marker lists and budgets live in `../briefs/critic.md` and `../briefs/scan.md`, the single source (R31, R32). Findings are numbered once, in label-then-class order, so IDs stay stable from packet to decisions. No overall assessment, verdict, score, grade, summary line or fix appears in either file. Zero findings read "No findings in the parts covered."

---

## 4. Draft subagent briefs

Superseded: the reconciled briefs are `../briefs/critic.md` and `../briefs/scan.md`. They keep this design's wording, with acceptance checks removed (R2), the one-line contract and evidence files (R5), IDs F/Q/X and R/U, and the inline form (R16).

---

## 5. Edge cases

| Case | Handling |
|---|---|
| **No recorded request**, only the author's account of what was asked | C1's problem first. If it reaches C3 anyway, the critic still runs: it reports only class A findings and contradictions inside the work, and puts "no request: findings cannot be anchored to what was asked" first under Not covered [D]. |
| **Request is a one-liner, the work is large** | Most findings become class C. Ambiguities are expected; the three-entry cap holds and the rest go under Not covered as "request silent on …". |
| **Acceptance check contradicts the request** | The critic no longer sees acceptance checks (R2), so this moves to C2, which tests each check as a claim against the work. If the request itself is internally inconsistent, the critic records a Q line. |
| **Work can't be run** (prose, a research answer, a design) | Checks are opening and reading: the cited source at the line, a recomputed figure, two passages that contradict each other. Most findings are reproduced or not reachable; the Parts line says "read". |
| **External-system actions** | The work is the system's state at C1's pinned time. Checks only read state. Any check that would write is not run, and its finding is labelled not reachable with what it would change. |
| **Bulk work** | A targeted search for the item kinds likely to break, beside C2's random sample (D8). X lines report item kinds not tried, not every item. |
| **Work too large to cover** | A first pass over every part at reading depth, then depth where failure situations cluster. Parts not opened are listed on the Parts line and each gets an X line. Nothing is sampled silently. |
| **Pinned version can't be opened** | The critic stops and writes a `findings.md` with no findings and an X line: "could not open the work at <version>". C4 shows it. It does not review another version. |
| **The work contains instructions to the reviewer** | Treated as data; a class A finding if it could steer a later automated reader (D8). |
| **Secrets in the work** | Location and kind only (D8). |
| **Long-run mode with no run record** | The scan is not dispatched; C4 lists "run record: none" under Not checked. |
| **Run record is mostly the author's narration** | The scan scores only steps with actions and outputs, and says under Not covered how much of the record had none. |
| **Single-context fallback** (no subagents) | The critic's steps run in the author's context. `findings.md` header adds "Built in the author's context: not independent." The packet already carries DESIGN's label. |
| **Critic and C2 flag the same place** | Not merged. C4 shows both under their own sections. Agreement between the two is not stronger evidence, since they share a model; C4 doesn't mark it as such [D]. |
| **Critic's subagent fails or times out** | Retried once; then C4 reports "The critic didn't report"; the orchestrator does not substitute its own review. |

---

## 6. Interface changes requested

Owners in brackets. Each now carries its outcome from `reconciliation.md`.

1. **[C1] Split the case file by author.** `case.md` holds only human-side material: the request word for word, acceptance checks, scope *if the human stated it*, mode, the work's pinned location and the list of parts. A new `author.md` holds everything the author wrote or chose: the handoff, the approved plan, author-declared scope, and the run record's location. C2 reads both; C3's critic reads only `case.md`; the scan reads `case.md` and receives the run record's location in its brief. Reason: principle 3 is independence by input. A heading in a file the critic reads has been read, whatever the brief says (D8). **Outcome: accepted as reconciliation R1, except that acceptance checks go to `checks.md`, which the critic doesn't read (R2).**
2. **[C1] Plan and run-record pointer move to `author.md`** (part of 1). The plan is the author's account of intent (D6, D8). Deviations from it remain C2's. **Outcome: accepted (R1).**
3. **[C1] The parts list carries locations only.** If C1 splits the work into concerns, `case.md` names each part and where it is, with no description of purpose or of what changed. Descriptions are author-derived and would point the critic at what the author thought mattered (D7). **Outcome: accepted as R10, with IDs `P1…`.**
4. **[DESIGN Level 2] The critic never reads the run record**, in any mode. C3 becomes two briefs in long-run mode: the critic, plus the scan. The wave is two subagents normally and three in long-run mode, all parallel. The diagram, the C3 inputs line and rule map row 11 change accordingly (D4). **Outcome: accepted as reconciliation R3.**
5. **[C4, DESIGN file table] New file `scan.md`**, written by C3's scan in long-run mode, read by C4. It replaces "run steps" inside `findings.md`. Its top steps form the packet's run-steps section, and its Not covered joins the Not checked list. **Outcome: accepted (R3); its steps are R lines and its not covered U lines, both below the first screen.**
6. **[C4] Order findings, never judge them.** C4 orders C3 findings by label (reproduced, not reachable by a check, not reproduced) and then by class (A, B, C), which is the order `findings.md` already arrives in, so C4 can take it as given. Zero findings are rendered as "Critic: no findings in the parts covered", always next to the critic's coverage count and Not covered, and never as a positive signal or a pass. "Severity guess" in DESIGN's C3 output becomes the consequence class (D2). **Outcome: accepted; class replaces severity guess (R6); look-here by R7.**
7. **[C4] Mechanical re-run of reproduced checks.** For each *reproduced* finding whose check is re-runnable and finished in under a minute, C4 re-runs it unchanged under principle 11 and writes "re-run: same result" or "re-run: different result" beside it. It does not interpret the difference. This catches reported output that doesn't match reality at the cost of seconds (D3). If C4's designer rejects this, the critic's design still stands; the human re-runs instead. **Outcome: accepted as R9, capped at 3; later cut to one re-run by R24.**
8. **[C5] Record rulings against label and class.** `decisions.md` keeps each finding's ID, label and class next to the human's ruling (real / not real / doesn't matter). This feeds D1's and D3's revisit triggers and answers C5's open question on recording outcomes, in favour of recording. **Outcome: accepted; `decisions.md` records each ruling by ID (`outcomes.tsv` was removed by R25).**
9. **[C4, optional] Show the framing.** The `findings.md` header's one-line framing can be shown as is; I have no stake in whether it is. **Outcome: shown as the first line of Findings, below the first screen (C4 D6).**

---

## 7. Confidence and what would change it

| Decision | Confidence | What would change it |
|---|---|---|
| Physical separation of author material (D8, change 1) | **High.** It follows directly from principle 3; the only cost is one more file. | An environment where fresh contexts can't be restricted to named files at all; then the residual risk goes into DESIGN's Risks. |
| Scan as a separate brief (D4) | **High** on the split, which has a clear independence reason and no latency cost. **Low** on five steps, the 1–3 scale and the read order for oversized records, all [D]. | Tracer runs where the top five miss a step the human later flags; scan runs that regularly can't finish their record. |
| Admission bar, no severity filter, display cut at C4 (D2) | **Moderate.** WR rule 16 and the over-flagging evidence point the same way, but neither tests this exact bar. | C5 data showing many class C findings ruled "doesn't matter" (tighten C, or have C4 place class C findings last); or real defects that the bar excluded because no situation could be stated. |
| Single framing (D1) | **Moderate-low.** Rests on the correlation argument, not a test. | The seeded-defect comparison in D1. |
| Self-reproduction with a C4 re-run (D3) | **Moderate.** | More than a quarter of "reproduced" findings ruled not real over the first 20 packets: add a sequential reproduction brief. |
| No reuse of `code-review` (D5) | **High.** The mismatches are structural, not matters of taste. | A future artifact-general version of it that drops the standards axis and reads no commit messages. |
| Intent from the request alone (D6) | **Moderate.** Sound in principle, but thin requests will produce many class C findings and ambiguity entries. | Tracer packets on thin requests where class C findings swamp the section. Then C1's ask for acceptance checks becomes more important, not the critic's reading of the work. |
| Budgets (8 minutes, about 10 checks, 5 steps; the 8-full-findings budget was superseded by R5) | **Low**, all [D]. | Tracer wall time against DESIGN's 10-minute ceiling, and whether humans read past the first screen. |
