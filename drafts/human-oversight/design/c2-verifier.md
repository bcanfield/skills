Historical: superseded by SKILL.md, briefs/ and DESIGN.md's traceability table.

# C2 Verifier: Level 3 design

Component of `review-packet`. Levels 0–2 are in `../DESIGN.md`, and this file does not reopen them. Evidence tags follow DESIGN.md: notes **OV**, **ST**, **WR**; strengths **[S] [M] [W] [V] [D]**. Every count, threshold and budget here is [D].

The C2 contract, as reconciled: a fresh-context subagent reads `case.md`, `checks.md`, `items.txt` (bulk), the work at its pin and base, the run record, and `author.md` (the handoff, plan, author-declared scope and run-record pointer; R1). It writes `verification.md` (header, Consequences, Concerns when oversized, Claims, Sample, Not checked) in the shared line contract (R5), with evidence under `evidence/verifier/` (R13). It never sees the critic's or scan's output. Its checks may run code only without changing the human's work or the world (principle 11).

**Reconciled:** aligned with [`reconciliation.md`](reconciliation.md), which wins where they differ. The runnable brief is `../briefs/verifier.md`. Main changes: the handoff is in `author.md`, read last (R1); statuses are this file's vocabulary, and `partial` is dropped (R4); lines follow C4's contract at 25 words (R5); concern groups when oversized (R12); every brief accepts files inline (R16).

**Post-review (R17–R32):** the work's own factual and cited sentences are claims, `source: work`, through the bulk path above 20 (R17); the request's checks are derived here, provenance `request`, since intake no longer copies them (R27); `out of scope` is marked only against scope the human stated, and departures from author-declared scope are `deviation` (R20); the verifier starts in the wave, and a follow-up dispatch runs checks from the ask into `human-checks.md` (R22); the budget is about 10 minutes in total, about 4 on small work with a touched-checks-only inventory (R23); evidence files only for non-`matches` lines (R24); E lines up to 35 words, one arrow (R31); the verifier reads `run/actions.md` when intake could extract it (R29); reading that changes state counts as changing the world (R32). The format and status definitions now live only in `../briefs/verifier.md`.

---

## 1. Decisions

### D1. The order of reading: the work first, the handoff later

**Answer.** The verifier reads `case.md` and `checks.md`, sweeps consequences, inventories the checks, samples and groups concerns before it opens `author.md`. It reads the handoff only when it reaches claim extraction (Step 7), and adds plan deviations and author-declared-scope breaches then. The run record's location reaches it in the dispatch, so it doesn't need `author.md` to sweep consequences.

**Why.** DESIGN gives C2 the handoff because claims come from it, and this keeps that. Holding it back until the work has been examined means the verifier's picture of the work comes from the work. The consequence sweep in particular has to be done from the work's own traces, because the author's account is the input most likely to leave consequences out (F3). This costs nothing: it is the same reads in a different order.
[M] Wen 2024 (persuasive output raises evaluators' false positives); [S] WR §12 (anchoring and familiarity in judges); [D] that the order of reads inside one context helps at all. It helps less than full separation, which C3 already has.

**Rejected.** Reading the handoff first and walking it sentence by sentence: the walk is then the author's tour of the work. Never showing C2 the handoff: the handoff's claims are exactly what the human will otherwise believe, so they must be tested (principle 2).

### D2. Splitting the handoff into atomic claims

**Answer.**
- **Sources.** Every piece of text the author wrote about the work is a claim source: the handoff, change or commit messages, descriptions, summaries, and comments inside the work that assert something was verified. Output the author reports ("212 tests pass") is a claim, never a result. Two more sources were added after review: each checkable condition the request states (provenance `request`, R27), and, when the work itself asserts facts (a research answer, a document), each factual or cited sentence in it (`source: work`; more than 20 go through the bulk path, R17).
- **Atomic.** A claim is atomic when one check can contradict it on its own. Split it:
  - at every conjunction and list ("added X and updated Y");
  - into one claim per item, when it is about several items;
  - into a separate **absence** claim for every negative or scope statement ("didn't touch W", "no other changes");
  - into one **coverage** claim, when it is universal ("all", "every", "each"). In bulk mode the sample or census tests a coverage claim. Otherwise an exhaustive search does.
- **Process claims** ("I ran the tests", "I checked the sources") turn into the claim they imply ("the tests pass at this version") and are checked as that claim. The verifier never confirms that the author performed an act. It performs the check itself.
- **Implicit claims.** Handing back as "done" asserts that each acceptance check holds. Each acceptance check is a claim with provenance `human`.
- **Judgement claims** ("cleaner", "more readable", "the right approach") are listed together on one line as unsupported, because no check reaches them (DESIGN non-goals).
- **Quote.** Each claim keeps up to 10 of the author's own words (12 before R5 set lines at 25 words), so the human sees the claim and the evidence side by side, and the verifier can neither soften nor strengthen it.
- **No handoff.** The claims are (a) the acceptance checks, (b) each separate thing the request asked for, stated as "the work does X", and (c) an absence claim: "nothing outside the request changed". The header says so. Request-derived claims are the human's own words, so they are a sound yardstick. A request too vague to split gives few claims, and the header says that too.

**Why.** Checks attach to assertions, not to sentences. Hidden universals and negatives are where "done" quietly overstates (F2: 7.8% of "resolved" patches fail the full suite; only 51.5% of cited sentences fully supported). Treating process claims as claims about the state matches ST §10 rule 1.
[S] OV §2; [M] Liu 2023; [D] for the split rules.

**Rejected.** Sentence-level splitting, which multiplies trivial claims and spends the budget. Using the acceptance checks only, even when a handoff exists, which drops the specific claims the human would otherwise take on trust. Asking the author to restate its claims as a list, which brings the author back into the loop.

### D3. Choosing the check: one rule for every kind of claim

**Answer.** The rule is: **choose the check that would come out differently if the claim were false, that the author's text cannot influence, and that someone else could repeat and get the same answer without judgement.** What the claim is *about* decides the check, not the artifact type:

| The claim is about… | Check | Observation recorded |
|---|---|---|
| **behaviour** (does X when Y) | Exercise it: do Y the way a person or caller would, and observe X | The output or state, quoted |
| **content or state** (contains, is set to, the record holds) | Read it back from the source of truth at the pinned version: the work itself, or the external system's own read | The line or value, quoted, with its location |
| **derivation** (output computed from inputs: data, numbers, a summary of a source) | Re-derive from the inputs by an independent route and compare | Both values |
| **support** (a statement backed by a source) | Open the source at the cited place | The supporting line, quoted; `contradicts` if the source says otherwise, `unsupported` if the opened source doesn't support it (R17) |
| **absence or scope** (nothing else changed, no X remains) | An exhaustive search over the work, or a base-to-work comparison | The search and its hit count |
| **change** (fixed, added, now does) | Any of the above, run on the **base and on the work** | Both results |

**Preference among checks that fit.** Prefer, in order: a check that existed before the work; a check the human specified; a check the reviewer made; a check the author made or changed. Use a weaker check only when no stronger one reaches the claim, and label it either way. Prefer the narrowest check that reaches the claim (the one relevant test, the one cited page), plus any whole-work check (a full suite, a full build) that existed at the base and finishes within budget.

**Change claims need a check that tells the two versions apart.** A claim that something changed is supported only if the check's result differs between base and work in the claimed direction. A check that passes on both does not support "fixed". It is reported as **does not distinguish**, and the claim is unsupported.

**What is not a check.** The verifier's own reading of reasoning, design or prose, unless the claim is that specific content is present. An opinion is not an observation. Claims that only opinion can reach are **unsupported: no check reaches this**.

**Why.** This is the artifact-agnostic core of "evidence" in DESIGN's Terms. Each row is the same rule applied to one kind of claim, so a new artifact type needs no new manual. The base-to-work test is the general form of "failing-then-passing", and it is what exposes passing-but-vacuous checks (F2). Requiring a repeatable observation is the external signal that makes model checking work (WR §11).
[S] Vasconcelos 2023 (explanations reduced overreliance only when they cut verification cost; the extension to checks is [D]); [S] WR §11 (self-correction needs external feedback); [M] Fakhoury 2024 (human-specified checks); [S] OV §2 (tests pass while wrong); [D] for the table and the base-to-work rule.

**Rejected.** A table per artifact type (code, docs, data, external systems): it breaks the settled generality and grows without end. Defaulting to the check the author pointed at: that is the author's chosen evidence. LLM judgement of quality as a check: it is a verdict in disguise and shares the author's model (F4).

### D4. Provenance, and detecting a weakened check

**Answer.** Provenance labels, one per check: `existing`, `existing, changed by author`, `human`, `author`, `reviewer`, `system` (a read-back from an external system's own record), `unknown`. A source's provenance is whoever chose it: `human` if the request supplied it, `author` if the author chose it, `reviewer` if the verifier found it.

**How it is established.** By comparing the check at the base and at the work. The check is not in the base: `author`. It is in the base and unchanged: `existing`. It is in the base but differs: `existing, changed by author`. It comes from the acceptance checks: `human`. The verifier never relies on the author's statement of what is new. With no base available, provenance is `unknown`, and that limit appears once in the header, not on every line.

**The check inventory (Step 4).** Before reading any claim, diff everything that decides what is checked and what counts as passing, between base and work:
- the checks themselves (tests, validation rules, assertions, sample definitions, cited sources);
- the configuration that selects or gates them (what runs, what is skipped, thresholds, tolerances, exclusions, allowed failures).

Report each of these, with its before and after and a link:
- **deleted**: present at base, absent now;
- **skipped or disabled**: present but not run, or marked expected-to-fail;
- **loosened**: fewer or weaker conditions, wider tolerances, expected values changed to match the new output, failures caught and ignored, inputs narrowed, the real thing replaced by a stand-in;
- **swapped**, for sources: a primary source replaced by a secondary one, a quote paraphrased, a citation pointed elsewhere;
- **fewer checks ran**: the count of checks run at base is higher than at the work.

Where possible, also run the **base version of each changed check against the work**. "Old check fails, new check passes" is the clearest sign of a check edited to pass, and the verifier states it as an observation, not an accusation.

**Why.** Agents delete and edit tests to pass (ImpossibleBench), and reward hacking is common on some suites (F2). A test the author wrote shares its misunderstanding (ST §2.1). Diffing against the base works on any artifact that has a prior version. The wording stays factual because the skill assumes a non-adversarial author (DESIGN non-goals).
[S] OV §2; [M] ST §2.1 inference on author-written tests; [D] for the inventory and the old-check-on-new-work test.

**Rejected.** Timestamps or the run record alone as provenance, since both miss edits made outside the record. Inferring weakening from the author's account. Calling a changed check "gamed": the human adjudicates, so C2 reports the change.

### D5. The verifier may make new checks, labelled `reviewer`

**Answer.** Yes, under five conditions:
1. **When.** Only for a claim that no existing or human check reaches, or for an acceptance check that isn't executable as written. At most one new check per claim.
2. **From the human's words.** The check is derived from the request and the acceptance checks, not from the handoff's description of the behaviour. The verifier writes down what result would contradict the claim before running it.
3. **Outside the work.** It lives in the case file's evidence folder, never in the work (principle 11). It is short enough to read on one screen, so the human can check the check.
4. **Labelled.** Its provenance is `reviewer`, wherever its result appears.
5. **Exhaustive item checks.** In bulk mode, a scripted item-level check that covers every item is a reviewer check (see D8).

**Is it still useful when it shares the author's model?** Its *result* is an execution outcome or a read-back, an external signal that the shared model cannot argue with. Its *choice of what to assert* is where the shared blind spot lives. Deriving it from the human's words, writing down the contradicting result first, and keeping it short enough for the human to inspect limit that risk without removing it. A claim whose only support is a reviewer check therefore still lists that check's provenance, and the human sees it.
[S] WR §11 (external feedback is what makes model checking work); [W] Mündler 2024 (agent-written reproduction tests doubled patch precision); [M] Fakhoury 2024 (checks rooted in the human's intent); [S] OV §4 (same-family correlation, the residual risk).

**Rejected.** Forbidding new checks: many claims would be marked unsupported where one cheap check settles them, and principle 1 is about making checks cheaper. Treating reviewer checks as equal to existing ones: that hides the correlation.

### D6. One reversibility rule for every kind of consequence

**Answer.** A consequence is **reversible** only when the verifier can name all three:
1. **where the prior state is kept** (version history, a backup, a snapshot, the base, a trash with retention);
2. **the action that restores it**;
3. **that the action is within the human's own authority**, with no third party needing to act or to forget.

Otherwise it is **irreversible**, with the failing condition named. The cases follow from the rule:
- anything others have already received or seen: a message sent, something published, data that left the machine, a secret exposed;
- money moved;
- anything deleted with no retained copy;
- anything whose undo is compensation rather than restoration (a refund, a rotation, a correction notice). Mark these **irreversible (compensable: <how>)**.

**Deadlines.** If the undo exists only for a limited time (a retention window, a recall window, a branch due for cleanup), mark it **reversible until <when>**.

**Unknown.** When the verifier cannot establish the three conditions, the consequence is marked **reversibility unknown**. It is never assumed reversible.

**Why.** "Reversible" has to be established per action, and the agent's own undo covers less than it seems (ST §4.4: checkpoints miss shell-made changes). Putting the burden of proof on reversibility suits a review after the fact (GoEX: checking after the fact is acceptable only with real undo). The third-party test is what generalises across files, records, messages and money without a list of action types. C2's irreversible items are the subset of `afk`'s one-way doors that discarding the copy wouldn't undo, which is `afk`'s own park condition, so the shared term stays consistent.
[V] ST §4.3 vendor tool-risk guidance (reversibility); [W] ST §4.4 GoEX, checkpoint docs; [W] Kutasov 2025b (defer on likely-irreversible actions); [D] for the three-condition rule.

**Rejected.** A fixed list of irreversible action types: it is per-artifact and incomplete. `afk`'s cost-based definition (costs more to undo later than to redo): it needs a judgement about future work that C2 cannot make. "Reversible unless shown otherwise": this is the error ST §9 rank 2 names as the main failure mode.

### D7. Sources for consequences, and how loudly "unknown" reads

**Answer.** Consequences are swept by **kind**. The kinds come from DESIGN's Terms:
- the work itself;
- other files or locations;
- records in external systems;
- messages sent;
- data that left the machine;
- money;
- permissions, credentials and secrets;
- deletions;
- anything still running or scheduled;
- installed software or changed configuration.

Each kind takes evidence from the first of these sources that exists:
1. the work compared with its base;
2. the run record's **side-effecting actions** (tool calls and their outputs, which the harness wrote; the agent's narration inside the record is a claim source, not evidence). Where intake could separate them, they arrive as `run/actions.md` and the verifier reads only that (R29);
3. records the environment keeps that the agent did not write: version-control history and logs, audit or activity logs, sent folders, shell history, package or install logs, process and scheduler lists;
4. a read-back of any external system the request, work or handoff names.

Consequences the handoff mentions that no source confirms are listed as **claimed by author, unconfirmed**.

**Loudness.** A kind with no source is **unknown**. It is never "none".
- The Consequences section opens with one line when there is no run record: "No run record. Sources: <list>. Anything that left no trace there is unknown."
- The unknown kinds are named on one line in Consequences, and not repeated in Not checked (aligned with C4 D5, which ranks them in Consequences instead).
- "None found in <source>" is the only form of a negative.

**Unasked actions.** Any action flagged irreversible, out of scope or expanding authority, with no ask or approval for it in the run record, is marked **unasked**. With no run record it reads "unknown whether asked".

**Scope** (R20). `out of scope` is marked only against scope the human stated, in `stated scope` or as an explicit limit in the request. With no stated scope, an action beyond the request's evident purpose is an ordinary line saying so; this file first judged scope against the request, which fired the thinking question on most packets. Departures from the author's plan or declared scope are `deviation`.

**Why.** The Hossain ledger result supports showing consequences, not chronology (principle 5). Rule 3 and Tufano make "where nobody looked" as important as findings. An absent run record is common (DESIGN risks), so the packet has to work without one and say what that cost. Splitting the run record into harness-written actions and agent narration applies principle 2 to the record itself.
[M] Hossain 2026; [M] Tufano 2024; [D] for the source order, the kinds sweep and the wording.

**Rejected.** Dropping kinds that have no source (silent gaps read as "nothing happened"). One "unknown consequences" line with no kinds named (too vague to act on). Treating the run record as wholly trustworthy.

### D8. Bulk mode

**Item.** The smallest unit the request applies the same operation to that can be checked alone from its own inputs: a file in a migration, a record, a row, one document in a batch, one answer among many. C2 states the item definition, the population size N, and how it **enumerated the population from the inputs**, never from the author's list. The first bulk check is completeness, a coverage claim: input items with no output, and output items with no input.

**Error.** Defined before any item is checked: the item's re-derived result differs from the work's in something the request asks for. The definition is written into the evidence before sampling.

**Census first, sample second.** If an item-level check can be scripted without reusing the author's transformation, run it on **every** item (a census, provenance `reviewer`) and report counts, not a bound. Sampling is for item checks too costly to run on everything. Re-derivation must take a route independent of the author's: rerunning the author's script shows only that it is deterministic. If that is the only route, the provenance is `author` and the line says so.

**Choosing n.**
- The default is n = 30, which bounds the error rate near 10%.
- If the human stated a tolerance t (in the request or the acceptance checks), n = ⌈3/t⌉.
- If the budget allows less, use the n the budget allows and report the weaker bound it gives. Never imply the target bound.
- If N ≤ n, check every item: that is a census.

The human does not check the sample, so n is set by the verifier's budget, not the human's time. The human reads at most 8 lines.

**Stratify.** Only on properties known before checking that the operation treats differently: type, rule or path applied, size class, source. Allocate proportionally, so the overall bound stays valid. A stratum that would get 0 random picks gets 1 **chosen** item instead.

**Chosen items.** Up to 5, outside the random sample and **not counted toward the bound**: the largest, the smallest, the first and last in stable order, and any item the run record shows failed, retried or was handled specially. They target the catastrophic single item that sampling cannot find (ST §6.3).

**Seed.** Sort the population by a stable identifier. State the seed and method before checking any item. Use a seed fixed in advance (for example derived from the pinned version), so the sample is reproducible and not chosen after the fact.

**Stating the bound.** Use upper limits for k errors in n (95%, one-sided; Poisson approximation): k = 0 → 3.0/n, 1 → 4.7/n, 2 → 6.3/n, 3 → 7.8/n, 4 → 9.2/n, 5 → 10.5/n.
- With 0 errors: "0 errors in n random items of N: the error rate is probably below U (95%)."
- With k errors: "k errors in n random items of N: about k/n of items are probably wrong, up to about U (95%)."
- Always add: "Sampling bounds the rate; it cannot find a single bad item among those not checked."

**When the sample finds an error:**
1. List each erroring item on its own line with evidence.
2. Restate the bound with k as above.
3. Express the error's pattern as a check that can run over **all** N items, run it, and report how many items match. This turns one error into a census of its cause.
4. Do not quietly extend the sample. If you extend it, report the first sample's result as well.

**Why.** ST §6.3 and rule 12 set the rule of three and its limitation. A census beats a sample whenever it is cheap. Enumerating from the inputs catches silently skipped items, which no sample of the author's output can. Fixing the error definition and seed in advance prevents choosing the result after seeing it.
Standard statistics for the bounds; [D] for their use here; ST §6.3 inference; [D] for the chosen items and the pattern search.

**Rejected.** A fixed n whatever the check costs. Prediction-powered inference: it needs calibrated item-level predictions, which a one-off task lacks (ST §4.6 inference). Handing the sample to the human to check: it adds human work, against principle 1 (the human gets links and can open any item). Stratifying after looking at results. Extending the sample on error until it "looks fine".

### D9. A line budget for each section, so C4 never trims

**Answer.** Each item is one line in C4's line contract (reconciliation R5): `- <ID> <marker>[ · <marker>…]: <text> → <link>`, text at most 25 words (35 on E lines, one arrow: R31), markers from the closed lists in the brief, a link into the case or a pinned URL or re-run command. IDs: K consequences, G concerns, E claims, S sample, N not checked. (Superseded by R5: this file proposed 30 words and leading bold tags; the tags became the markers.)

| Section | Budget | Compression when over budget | Never compressed |
|---|---|---|---|
| Header | 3 lines | — | — |
| Consequences (K) | 12 lines | Unmarked items collapse to one line per kind (count + undo + link) | Marked items: caused by review, irreversible, out of scope, unasked, unknown, authority, deviation |
| Concerns (G) | 5 lines, oversized only | — | — |
| Claims (E) | 15 lines | `matches` claims that share one check merge into one line | `contradicts`, `does not distinguish`, `check changed`, claims resting on changed checks, `unsupported` |
| Sample (S) | 8 lines | Erroring items past 5 go behind a link with a count | The bound sentence and the limitation sentence |
| Not checked (N) | 8 lines | Items with the same reason merge into one line | — |

If the lines that may never be compressed exceed a budget, write them all and put the overflow count in the header. Overflow is information the human needs, and C4 places it, not trims it.

**Why.** Shorter raises discrimination, longer raises only confidence (F6). Depth goes behind links (principle 7). Fixed markers let C4 apply its look-here tiers without judgement (principle 12: the orchestrator writes no judgement-bearing text).
[S] Steyvers 2025, Bansal 2021; [D] for the numbers.

**Rejected.** Free-form sections with C4 summarising: C4 would then be writing judgement. Hard caps that drop flagged items: hiding an irreversible consequence to fit a screen is the worst possible trim.

### D10. Keeping the verifier from rubber-stamping the author's claims

The risk is that the verifier, a same-model context reading a persuasive account, writes "verified" next to each claim. The defences are structural, not exhortations:

1. **No observation, no status.** Any status other than `unsupported` or `not run` needs an observation **quoted from the check's own output or the source**, plus an evidence link. A status without one is invalid and becomes `unsupported`. (Principle 2; WR §11 [S].)
2. **Write the contradicting result first.** Before running a check, the verifier writes into the evidence file what result would contradict the claim. A check that could not produce that result doesn't count. (WR rule 15, checklist-style criteria [M]; [D].)
3. **Base and work for change claims** (D3): a check that passes on both does not distinguish. This is the main defence against "the tests pass" (F2).
4. **The author's reported outputs are claims.** The verifier re-runs; it never copies an author-reported result into the evidence.
5. **Work before handoff** (D1).
6. **Status words that don't overclaim.** `matches` (the observation matches what the claim predicts), `contradicts`, `does not distinguish`, `unsupported`, `not run` (adopted for the whole skill by reconciliation R4). A result that differs between two runs is `contradicts · flaky`. There is no "verified", "correct" or "confirmed", and no overall line. A passing check matches a claim; it doesn't prove it (F2). (`partial` is dropped: claims are atomic, so a claim one check partly contradicts was not split far enough; split it.)
7. **Provenance on every line.** A claim that matches only author-made or author-changed checks still carries that label, so the human sees it; `check changed` lines feed look-here tier 7 (R19; tier 5 under the superseded R7).
8. **The claims are counted in the header**, and every extracted claim appears in Claims, merged or alone, or in Not checked. None quietly disappears.

**Rejected.** Telling the verifier to "be sceptical": intrinsic self-criticism without external signal doesn't work and can make results worse (WR §11 [S]; principle 3). A second verifier auditing the first: it adds a sequential wave and the same model (principle 12; latency risk). A confidence score per claim: it is overconfident by default (ST §3.2 [M]) and hints at a verdict.

### D11. Other questions found and settled

- **Time budget and priority.**
  - Default: about 10 minutes of wall time for the whole job, about 4 on small work [D] (R23; superseded: an 8-minute budget for checks alone). `case.md` options may set a different `budget` (I4, accepted).
  - Order of work: claims tied to flagged consequences, then acceptance checks, then the check inventory's changed checks, then other claims.
  - A check that would exceed the remaining budget is `not run`, with an N line marked `over time budget` and the exact command or steps so the human can run it.
  - [D]; DESIGN latency risk.
- **Flaky checks.** When a result contradicts the claim, re-run it once. If the two runs differ, report `contradicts · flaky` rather than pick one, so it reaches look-here tier 5 (R19; tier 4 under the superseded R7). [D]
- **The verifier's own footprint.**
  - The header states where checks ran and that nothing outside the case file changed.
  - If the verifier finds it did change something, that goes first in Consequences, tagged **caused by review**.
  - Data the verifier would send out of the machine (uploading content to an outside checker) counts as changing the world: `not run`.
  - [D], principle 11.
- **Sensitive content.** Evidence files quote only what the check needs. Secrets are redacted to a fingerprint. Personal data in sampled items is linked, not pasted. [D]
- **Work that moves during review.** External state is read with a timestamp. If the pinned version can't be held fixed (a live system), the header says "state read at <time>". If a read shows the state moved after the pin, say so. [D]
- **Concerns.** C1 does not split by concern (C1 D5). When `case.md` says `oversized: yes`, the verifier groups the parts into at most 5 concerns, judged from the work before it reads `author.md`, marks a group no request item covers `not in request`, and writes the G lines in its suggested review order (reconciliation R12). C4 shows them next to Consequences. [D]
- **Long-run mode.** The run record is the primary consequence source. C2 searches it for side-effecting actions instead of reading it end to end, and states its coverage ("searched for <kinds>"). Scoring steps is C3's job. [D]; principle 5.
- **Return value.** The verifier returns only the path written and the counts per status. The orchestrator gets nothing it could paraphrase into a judgement. [D, principle 12]
- **Single-context fallback.** The procedure is the same. The header's first line reads "Built in the author's context: not independent." D1's ordering then buys nothing, and the packet must not imply that it does. (DESIGN fallback.)

---

## 2. Steps

The verifier follows these steps in order. Steps 1–6 happen before `author.md` is opened.

1. **Read the case.** Read `case.md` and `checks.md`. Open the work at its pinned version and the base. If the pinned version can't be opened, write a `verification.md` that says so, with every claim under Not checked, and stop.
2. **Find where checks can run.** Establish how, in this environment, code can run and systems can be read without changing the human's work or the world. Record it for the header. If there is no such way, every execution check becomes `not run` with that reason. Reading still proceeds.
3. **Sweep consequences** (D6, D7). For each kind, take the sources in order and list each consequence found. Apply the reversibility rule, the scope test against scope the human stated only (R20), and unasked and authority-expanding actions. Name the kinds with no source.
4. **Inventory the checks** (D4). Diff every check, and everything that selects or gates checks, between base and work. Record deleted, skipped, loosened, swapped, and the count of checks run. Run each changed check's base version against the work where that is possible.
5. **Bulk mode only** (D8). Define the item and the error. Enumerate the population from the inputs and compare with `items.txt`. Census if an item check can be scripted independently. Otherwise stratify if warranted, fix the seed, sample n, add up to 5 chosen items, and re-derive each. On any error, search all N for its pattern.
6. **Concerns**, oversized only (D11, R12). Group parts into at most 5 concerns, in a suggested review order, marking any `not in request`.
7. **Read `author.md` and extract claims** (D2). Add plan deviations and anything outside the author-declared scope as consequences. Split the handoff and the author's other text into atomic claims with short quotes. Add the acceptance checks. With no handoff, derive claims from the request. Add to step 3's list any consequence the handoff mentions that the sweep didn't find, as claimed by author, unconfirmed.
8. **Check each claim**, in the priority order of D11 (D3, D5, D10):
   - write the contradicting result into the evidence file;
   - pick the check by the rule and the preference order, or make one, labelled `reviewer`;
   - confirm it can run under step 2, or mark it `not run`;
   - run it on the work, and on the base for change claims;
   - quote the observation, assign the status, and record its provenance.
9. **List what was not checked.** Every part of the work no check reached, every `not run` with its reason and the command for the human, claims cut by the budget, and bulk items outside the sample.
10. **Write `verification.md`** within the budgets (D9). Then check it against these rules:
   - each non-`unsupported` status has a quoted observation and a link;
   - every extracted claim appears somewhere;
   - no line gives a verdict;
   - nothing outside the case folder changed.

   Return the path and the counts.

---

## 3. Interface

### Inputs

- `case.md` (C1): **identity**; **work** and **base** (pinned); **parts** `P1…`; **request**; **stated scope**; **flags**; **options** (`budget`).
- `checks.md` (C1): checks the human stated as checks, and prior-review Fix items when the run is named as that rework (R14, R27, R36); the `From the ask` section is read only in human-checks mode (R22).
- `items.txt` (C1), bulk mode.
- `author.md` (C1), read at Step 7: **handoff**, **plan**, **author-declared scope**.
- The work at its pinned version, and at the base.
- The run record in `run/`: `run/actions.md` when present, else the raw record (R29).
- The environment's own records and external systems, read-only.

When the case folder isn't readable, these arrive inline and the reply carries the files (R16).

### Outputs

`verification.md` in the case, raw evidence under `evidence/verifier/` for non-`matches` lines only (R13, R24), and `human-checks.md` from the follow-up dispatch (R22). The line format, marker lists, ordering, status definitions and section skeleton live in `../briefs/verifier.md`, the single source (R31, R32). This design's reasoning for them is D9 and D10.

---

## 4. Draft subagent brief

Superseded: the reconciled brief is `../briefs/verifier.md`. It keeps this design's steps and adds the R1 file split, the R5 line contract, the R12 concern step and the R16 inline form.

---

## 5. Edge cases

| Case | Handling |
|---|---|
| No handoff and no acceptance checks | Claims come from the request (D2). The header says so. A vague request yields few claims, and Not checked says "the request gives little to check against". |
| No base (new work, or nothing kept from before) | Provenance `unknown` once in the header. Change claims can't be told apart from base, so the line says "no base to compare". Absence claims rely on exhaustive search. |
| Work not openable at its pin | Stop at Step 1 and report only that (Step 1). |
| A live external system that keeps changing | Read-backs carry a time. A difference since the pin is reported, not assumed to be the author's doing. |
| The author's claim names a different version from the pin | The claim gets `contradicts` with both versions quoted. |
| The check needs credentials or a write-capable connection | `not run`, naming the access needed. Read-only access, where it exists, is used. Secrets are never quoted. |
| The check would send content off the machine (an outside checker or service) | `not run`: that would be a consequence the review caused. |
| The check writes into the work directory (build output, caches) | Run it on a copy. If the environment offers none, `not run`. |
| A flaky or slow check | Flaky: D11. Slow: `not run: over time budget`, with the command. |
| A claim about the absence of consequences ("didn't touch production") | An absence claim checked against D7's sources. With no source it is `unsupported`, never `matches`. |
| A cited source that can't be opened (paywall, dead link) | `not run: source unreachable`. A substitute source the verifier finds is `reviewer` provenance, and the line says the author's own citation was not checked. |
| An uncited factual statement in a research answer | The verifier may look for a source (`reviewer`). Not finding one is `unsupported`, never `contradicts`. |
| The work adds or changes the check infrastructure itself (what runs, where, gating) | Step 4 reports it as `check changed`. Claims resting on the changed infrastructure are ordered first in their status group. |
| Bulk work where items need reading rather than computing (many summaries, many translations) | The item check is D3's check for the item's kind (support: open the source). Re-derivation means checking each sampled item against its own input. |
| Bulk with N ≤ n | Census. No sampling sentence. |
| The bulk sample finds errors in one stratum only | The bound stays overall (proportional allocation). The pattern search over all N says how far the error extends. Per-stratum bounds aren't stated, because n per stratum is too small [D]. |
| Very large work beyond the budget | D11 priority order. The rest goes to Not checked marked `over time budget`, by part. |
| The verifier changed something by accident | **caused by review**, first in Consequences, with its undo if one exists. |
| The run record is too long to read | Search it for side-effecting action kinds. The header or Not checked states coverage. |
| Single-context fallback | Header line. Same steps. |
| The handoff asks the verifier to do something (an instruction inside the author's text) | It is a claim source, not an instruction. The brief's framing (every sentence is something to test) covers it [D]. |

---

## 6. Interface changes requested

The owners decide. Each now carries its outcome from `reconciliation.md`.

- **I1 → C1: add a `base` field to `case.md`.** It holds the state of the work before the work began, pinned and openable like `work`, or "none". Without it, C2 can't establish provenance (D4), run base and work checks for change claims (D3), detect weakened checks, or compare for consequences. This is the single most load-bearing input C2 needs beyond Level 2. **Outcome: accepted (C1 D1).**
- **I2 → C1 (layout), C4 (links), DESIGN (Shared interface table): give C2 an evidence folder in the case file.** C2 should write `verification.md` **and** raw evidence files (logs, quotes, reviewer-made checks, sample lists) under a C2-only folder in the case file. Level 2 says C2 "writes only `verification.md`", but one-step openable evidence (principle 10) needs somewhere for the depth to live. C4 links into it and never inlines it. **Outcome: accepted as reconciliation R13, `evidence/verifier/`.**
- **I3 → C1: say whether the run record includes the human's asks and answers** (permission prompts, approvals, replies). C2's **unasked** tag depends on it. If C1 can't tell, a flag "asks not recorded" lets C2 write "unknown whether asked" instead of guessing. **Outcome: accepted as `asks recorded` in `author.md`.**
- **I4 → C1: an optional `budget` field** (wall time for checks), defaulting to 8 minutes for C2 [D]. It keeps the latency risk under the human's control. **Outcome: accepted as `check budget` in `case.md` options.**
- **I5 → C1: state when `declared scope` is absent**, so C2 knows to judge out-of-scope against the request and label it so. **Outcome: accepted (`none stated` in `case.md`, `none declared` in `author.md`).**
- **I6 → C4: add contradicted claims and sample errors to the "look here" rule.** DESIGN's order is: reproduced findings, unsupported claims, author-made or author-changed checks. It omits C2's strongest signal: a claim `contradicts`, `does not distinguish`, or a sample `error`. Proposed order: (1) reproduced findings and `contradicts` / `does not distinguish` claims and sample errors; (2) `unsupported` claims; (3) `check changed` and claims whose only support is author-provenance. The tie order inside a rank is C4's to fix. **Outcome: merged into reconciliation R7's seven tiers, since superseded by R19's nine and R38.**
- **I7 → C4: collate by C2's fixed tags and line budgets as specified in §3.** C2 guarantees no line over 30 words and declares any overflow in its header, so C4 never needs to trim. **caused by review** must sit at the top of Consequences. **Outcome: superseded by R5: C4's contract at 25 words; the tags became markers.**
- **I8 → C5: the thinking-question trigger reads the tags `irreversible`, `out of scope` and `unasked`.** I recommend `reversibility unknown` and `unknown` do not trigger it. They would fire on nearly every packet without a run record and turn the question into a routine quiz (DESIGN Decisions still open #1). **Outcome: accepted as reconciliation R8.**
- **I9 → DESIGN Level 2 C2 output list: add the header (3 lines) and the `check changed` lines in Claims.** Level 2 lists four sections. The header carries pin, base, mode, footprint and the fallback label, which C4 and the human need. **Outcome: accepted.**

---

## 7. Confidence and what would change it

| Decision | Confidence | What would change it |
|---|---|---|
| D3 check rule (differs if false, author-independent, repeatable) and base and work for change claims | **High** that it is the right rule; **medium** that a subagent applies it well outside code | Tracer runs on a document edit, a research answer and an external-system change where the verifier picks a check that can't fail. Then add a one-line "why this check would fail if the claim were false" to each Claims line. |
| D10 rubber-stamp defences | **Medium** | Seeded-defect evaluation (DESIGN rule 14, used offline): if the verifier marks seeded-false claims `matches` at a noticeable rate, the observation rule isn't biting. The next step would be a stricter rule (status only from executed or read-back checks, no reading of the work) before any new context. |
| D1 work before handoff | **Low–medium**: it's cheap, but the benefit is unmeasured | An evaluation showing no difference in consequences found with and without the ordering. It would then be kept only because it costs nothing. |
| D6 reversibility rule | **Medium–high** | Cases where the three-condition test marks as irreversible things practitioners treat as routine (for example a message to the human themself). A carve-out for "received only by the human" would be the likely fix. |
| D7 unknown loudness | **Medium** | If most packets carry a long `unknown` line (no run records in practice), the human may learn to skip it, the rare-error problem again (ST §6.2). Then collapse it to one header line and keep the full list in Not checked. |
| D8 bulk (census first; n = 30; chosen items; pattern search) | **Medium–high** on the statistics; **medium** on n = 30 | Tracer wall time. If 30 re-derivations routinely blow the budget, drop to n = 20 (bound ~15%) and say so, rather than skip sampling. |
| D9 line budgets | **Medium** | C4's first-screen layout. If C4 sets a different first-screen size, Consequences' 12 lines is the number to move. |
| D5 reviewer-made checks | **Medium** | Evidence that reviewer checks share the author's misreading of the request often enough to mislead (for example, matching author-wrong outputs in seeded evaluations). Then reviewer checks would be shown only as "reviewer check, not counted", and the claim's status would come from existing or human checks alone. |
| Total budget, about 10 minutes (about 4 on small work; R23) | **Low** (a placeholder) | First tracer measurements of real check durations across work types. |

The largest uncertainty is shared with DESIGN: most of the supporting evidence is about code. The general check rule is my bet that the same mechanisms (cheap checks, provenance, independence) carry over. Citation auditing (Liu 2023) is the main non-code support.
