Historical: superseded by SKILL.md, briefs/ and DESIGN.md's traceability table.

# C4 Packet and C5 Adjudication: Level 3 design

Part of the `review-packet` design. Levels 0–2 and the evidence tags are in [`../DESIGN.md`](../DESIGN.md); this file does not repeat them. Tags: **[S]**, **[M]**, **[W]**, **[V]** as there, **[D]** for my design inference. Every count, cap and threshold below is [D].

**The constraint everything here serves.** The packet is itself a thing that can be rubber-stamped. Explanations raise acceptance regardless of correctness (Bansal 2021 [S]); length raises confidence without improving discrimination (Steyvers 2025 [S]); a polished trace UI made people faster and more confident but not more accurate (Grunde-McLaughlin 2026 [M]). So C4 adds no prose of its own, the first screen carries only what a human must weigh, and C5 asks for rulings without nudging them in either direction. The opposite failure is real too: reliance interventions push reliance down on good advice as well as bad (Bo 2025 [S]), so the packet must not read as an indictment of every piece of work it touches.

**Reconciled:** aligned with [`reconciliation.md`](reconciliation.md), which wins where they differ. The runnable text is `../SKILL.md` §3–4. This file's line contract (R5, at 25 words), look-here tiers (R7, remapped), re-runs (R9), parts IDs (R10) and storage (R11) were adopted. Changed here: claim statuses are C2's (R4: `matches`, `contradicts`, `does not distinguish`, `unsupported`, `not run`); severity guesses became C3's classes A/B/C (R6); the thinking question also fires on `unasked` (R8); run steps come from a separate `scan.md` (R3); `afk` rework carries a start-or-resume instruction (R15).

**Post-review (R17–R32):** nine look-here tiers in ID order, adding a scan step at score 3 and splitting reproduced findings by class (R19); the thinking question fires on `irreversible`, `out of scope` (stated scope only), `authority` or `unasked`, overridden only by `think` / `no-think` at invocation (R20, R25); `preferences.md` and `outcomes.tsv` are removed, and calibration reads `decisions.md` (R25); the counts line splits `matches` by provenance, and an empty Look here gets a fixed line (R21); no format-repair round and one re-run (R24); questions are answered only with verbatim quotes and links (R26); the first screen is 24 lines including headings, about 450 words, with a drop order (R31); H lines from `human-checks.md` join Evidence and tier 1 (R22); the footer says "may be the same model or family" (R31). The tiers, trigger and first-screen layout now live only in `../SKILL.md`.

---

## 1. Decisions

### D1. Packet layout and first-screen budget

**Answer.** `packet.md` has a **first screen** of at most **24 non-blank lines, headings included, and about 450 words** (R31; 350 before R5 raised lines to 25 words, and 400 before R31 let E and H lines run to 35), then the full sections below a rule. The caps below fill exactly 24 lines in the worst case. Over the word cap, unmarked K lines move below first, then Consequences shows only three. First screen, in this order:

| # | Block | Cap | Source |
|---|---|---|---|
| 1 | **Header**: work and pin; pin time and whether still changing; built when; `independent` or `built in the author's context`; mode; failed subagents; `no verdict: the rulings are yours` | 2 lines | C1, fixed text |
| 2 | **Consequences** | 5 items + one `+N more below` line; one oversized line naming the G order (R12) | C2 |
| 3 | **Not checked** | 3 items + one `+N more below` line | C2, critic and scan, merged by D5 |
| 4 | **Look here** | 3 items + one `+N more: <IDs>` line | C2 and C3, chosen by D2 |
| 5 | **Sample** (bulk mode only): the census or bound line | 1 line | C2 |
| 6 | **Below**: counts by status, `matches` split by provenance, no ratios (R21) | 1 line | computed |
| 7 | **Decide**: the fixed prompt and the path to the full packet | 2 lines | fixed text |

Below the rule, in this order, each verbatim and complete: Consequences (all), Concerns (G, when oversized), Evidence (all claims), Findings (framing line first, then F and Q lines), Sample, Run steps (from `scan.md`), Not checked (all N, X and U lines), Case (links to `case.md`, `author.md`, `checks.md`, the run record, `verification.md`, `findings.md`, `scan.md`), and the footer.

**Reasoning.**

- *Two minutes.* Skim-reading dense technical lines runs at very roughly 150–200 words a minute [D], so 300–400 words; about 400 is the cap now that lines run to 25 words (R5). Line caps make the count visible to the agent, which word targets alone do not (WR §13 [M]).
- *Consequences first* (Hossain 2026 [M]; principle 5).
- *Not checked before look here.* Readers stop early and flagged items pull attention whatever their position (Tufano 2024 [M]); putting the gaps first is the cheapest counterweight to tunnel vision [D]. See D5.
- *Supported evidence is below the rule, not on the first screen.* A screen of "matches, matches, matches" is length that raises confidence (Steyvers 2025 [S]) and is exactly the reassurance a rubber-stamper wants [D]. What sits on the first screen is what needs the human: consequences, gaps and problems.
- *The "Below" counts line* is the guard against the opposite failure. A first screen of only problems could tip the human towards rejecting good work (Bo 2025 [S]). One line of counts restores the base rate without prose [D]. R21 splits `matches` by provenance ("9 matches (2 on existing checks, 7 on author-made)"), so a run of matches resting on the author's own checks doesn't read as reassurance. Counts only: a ratio or percentage reads as a score, which the skill never gives (F4).
- *Depth behind links* (ST §10 rule 5 [S]).

**Rejected.**

- *A summary paragraph at the top.* AI summaries speed review without improving it (Xiao 2024 [M]) and explanations raise acceptance (Bansal 2021 [S]). C4 also can't write one without judgement.
- *Evidence (claims) on the first screen.* Costs most of the budget on items that need no decision.
- *One packet per concern* when the work is split. Multiplies the reading and the asks (principle 8). Instead C2's concern groups (R12) sit beside Consequences, with one first-screen line naming the suggested order.
- *Colour, icons, ticks.* A green tick is a verdict in miniature.

### D2. How C2 and C3 write so that C4 never trims or rewrites

**Answer.** A shared **line contract** (see §3) that every subagent writes to and C4 validates mechanically (adopted as reconciliation R5):

- every item is one line: `- <ID> <marker>[ · <marker>…]: <text> → <link>`;
- `<text>` is at most **25 words** (R5; this file proposed 20), first person where it states uncertainty ("I couldn't open…"), with detail behind the link;
- IDs are fixed by kind: K, G, E, S, N from C2; F, Q, X from the critic; R, U from the scan; markers come from a closed vocabulary per kind;
- every item that is about a place in the work names the **part ID** C1 assigned (R10).

C4's only writing is headings, counts, IDs, the **fixed template lines** in `../SKILL.md` §3, and the re-run markers (R9). It never shortens, merges or rewords a subagent's line. "Never trims" means C4 *selects which whole lines* go on the first screen by a fixed rule and moves the rest below; no line is ever cut.

On a contract violation the line goes in as written, marked `(format)`, and the first screen may overrun. A visible overrun is better than an orchestrator edit [D]. (Superseded by R24: a repair round that sent each subagent its violations once. It cost a sequential hop for a cosmetic gain.)

**Reasoning.** The orchestrator may carry the author's context, so any rewording is a channel for the author's framing (principle 3; Wen 2024 [M]). A closed marker vocabulary is what lets ordering rules run without judgement. Lines are the unit because counting lines is reliable and counting words is not (WR §13 [M]).

**Rejected.** *C4 trims long lines*: rewording by the author's context. *A third "editor" subagent*: adds a hop and a summary that can drop detail, buys no independence (principle 12).

### D3. "Look here": fixed rule, not judgement

**Answer.** A fixed tier order, at most three items, each copied verbatim (its markers show which tier it met). The nine tiers are in `../SKILL.md` §3 (R19, superseding R7's seven, which superseded this file's own). In short: the human's own acceptance checks first; reproduced findings by class, with a scan step confirmed still in the work between class B and contradicted claims; changed or non-distinguishing checks; unsupported claims; unreachable class-A findings last. Within a tier, items go in ID order (R19). Anything past three goes in a `+N more: <IDs>` line and appears in full below. When nothing qualifies, a fixed line says how many matches rest on author-made checks and how many parts went unchecked, so an empty list never reads as a pass (R21).

**Reasoning.**

- The tiers rank by the strength of the evidence that something is wrong: a check that contradicts a claim, then a reproduction, then absence of evidence, then weak provenance. That is a proxy for "likely to need editing", which is the kind of pointer that helps; generation-probability pointers don't (Vasconcelos 2023b [M]). Static cues rank review effort well (Minh 2026 [M]).
- The only judgement inside the rule is C3's consequence class, made in an independent context and defined by what happens rather than guessed (R6).
- Judgement-based ranking would mean either the orchestrator judging (forbidden, principle 3) or a third context reading only the other two's output (no independence gained, one more hop; principle 12).
- Tier 1 is my addition: DESIGN's rule (reproduced findings, unsupported claims, author-made checks) had no place for a claim whose check *contradicts* it, or for the human's own acceptance checks. Both are stronger signals than anything else on the list.
- Tier 7 (5 before R19) comes from C2: `does not distinguish` is the "tests pass but would have passed anyway" signal, and a changed check is the reward-hacking signal (F2). R19 added tier 4, a run step confirmed still in the work, which is direct evidence; and moved reproduced class C below contradicted claims, since class C is anchored only to a plausible user. (Superseded: this file's "checks the author made, including sources the author chose" tier; author provenance alone no longer enters Look here.)
- Tier 9 (7 before R19): a severe finding no check can reach is exactly where only the human can decide. Kept last so critic over-flagging (Jin & Chen 2026 [W]) can't crowd out evidence-backed items.

**What would change it.** The `decisions.md` files (D10; the outcomes log was removed by R25) show items ruled `real` sitting outside "look here" more often than inside it, or "look here" routinely filled from tiers 7–8 with trivia while real problems sit below. Then revisit the tiers before reaching for a ranking context.

**Rejected.** *A ranking subagent*: latency and a summary hop for a ranking whose inputs are already graded. *The orchestrator picks "the most important three"*: author-context judgement. *More than three*: the list becomes the whole review (Tufano 2024 [M]).

### D4. Where the packet goes, and the form of its links

**Answer.**

- **Location.** `packet.md` lives in the case file (C1 decides where). The first screen is printed in the conversation where the human invoked the skill, followed by the absolute path to `packet.md`. Nothing else.
- **No posting.** The skill never posts the packet to a pull request, a chat, a shared page or anywhere else. If the human then asks for that, it is a separate, ordinary request after the skill has stopped, and the agent should say first that the case file holds snapshots and transcripts that would go with it.
- **Links.** Each item's link is one of:
  1. a path **inside the case file** (pinned by construction: evidence outputs, snapshots, diffs, screenshots, saved command output), absolute so a terminal or editor opens it in one click; with `:line` when it points into a text file;
  2. a **version-specific URL** (a commit permalink, a document revision link, a record history entry), followed by ` @<pin>`;
  3. a **one-line command** in a code span that re-runs the check against the pinned version, for checks where re-running is the point (tests, queries, searches).
- **Live state** (an external record, a page, a mailbox) is pinned by a snapshot saved into the case file when read, with the live link beside it and the read time as the pin. The snapshot is the evidence; the live link is for convenience.
- C4 checks mechanically that each line ends in a link of form 1, 2 or 3, and marks any other line `(unpinned)`. It doesn't judge whether a URL is mutable; the ` @<pin>` suffix is the subagent's assertion.

**Reasoning.** A citation lowers checking cost only if it is specific and opens in one step; otherwise it is a "facade of trustworthiness" (Liu 2023 [M]). Saving snapshots into the case file is the one artifact-agnostic way to pin state that keeps changing [D]. Printing where the human already is keeps the cost of starting at zero [D].

**Rejected.** *Posting to a PR or page by default*: publishes, and the settled decision is that the skill publishes nothing. *Links to the live location only*: shows whatever is there now, not what was reviewed. *Pasting evidence inline*: length (Steyvers 2025 [S]).

### D5. "Not checked" at equal prominence to "look here"

**Answer.**

- Same heading level, same cap (3), same line format, **placed before** "look here", and never empty without saying so (`Not checked: none reported. Each subagent says what it did not reach; neither listed anything.`).
- Fixed order inside it:
  1. **parts nobody looked at**: parts named in both an N line and an X line, written by template as `<part ID> <location>: not checked by the verifier (N#) or the critic (X#)`;
  2. N lines marked `would change the world` (principle 11);
  3. the remaining N items, then X, then the scan's U items, in ID order.
- Unknown *consequences* are not duplicated here; they stay in Consequences, where C2 writes them, and rank directly after irreversible and out-of-scope items.

**Reasoning.** Tufano 2024 [M] says reviewers fixate on what was flagged; ST §10 rule 3 answers with an explicit not-checked list. "Equal prominence" in a text packet can only mean equal position, size and format; putting it first gives it the primacy that the flagged list would otherwise take [D]. The intersection rule is what makes "nobody looked here" a mechanical fact rather than a judgement, and a part that *one* context covered is less blind than one that neither did [D]. It depends on C1 publishing a parts list (request R1, reconciliation R10).

**Rejected.** *Not checked as a footer*: that is the default the evidence says fails. *Merging N and X lines by hand*: rewriting. *Interleaving gaps into "look here"*: mixes "here is evidence of a problem" with "here is absence of evidence", which the human must weigh differently.

### D6. Whether to show the critic's framing

**Answer.** Yes, as the first line of the Findings section below the rule, copied from `findings.md`'s header (C3's single fixed framing, "failure cases against the request"), followed by the fixed line "It saw the request and the work, never the author's account." Not on the first screen.

**Reasoning.** The framing tells the human what kind of problem the critic was *not* hunting for, which complements "not covered" [D]. One line costs nothing. On the first screen it would spend budget on method, and method statements read as rigour, which persuades (Bansal 2021 [S]) [D].

**Rejected.** *Hide it*: the human can't calibrate what the critic's silence means. *Show the full brief*: length.

### D7. The thinking question: trigger and wording

**Trigger** (R20, R25; the authoritative wording is in `../SKILL.md` §4). `no-think` at invocation: not asked. `think`: asked. Otherwise asked only if `verification.md` has at least one K line marked `irreversible`, `out of scope`, `authority` or `unasked`. `out of scope` is marked only against scope the human stated, so request silence no longer fires it. (Superseded: this file's stored preferences `always`, `never`, `gated` in `preferences.md`, removed by R25; and R8's trigger, which lacked `authority` and judged scope against the request.)

The gated check is a string match on C2's markers, so it is mechanical. It never fires on `unknown` or `reversibility unknown` alone: they would fire on most runs without a run record. If C2 failed and consequences are unknown, the gated trigger does not fire; the header and Consequences say so instead (see §6).

**Anchor.** The first `irreversible` K line, else `out of scope`, else `authority`, else `unasked`; when asked by `think` with none present, the first "look here" item; with none of those, the request.

**Wording** (fixed; `<…>` filled verbatim):

> Before the packet, one question, asked because `<this can't be undone | this went beyond the scope you set | this granted access | this was done without an ask | you asked for it>`.
>
> `<anchor ID and its line, verbatim>`
>
> What did the agent have to assume for that to be right? One line is plenty, or `skip`.

The packet is shown immediately after the reply, whatever it is. The answer is recorded in `decisions.md` beside the anchor and is never graded, compared or commented on.

**Reasoning.**

- Asking for the *assumption* behind a step cut overreliance without adding load, where a what-if variant did not do better (Ghosh 2026 [M]). The question is anchored to a concrete item in the human's own work because a generic question is what reads as a quiz [D].
- Forcing functions are disliked (Buçinca 2021 [M]) and can tip into underreliance (Bo 2025 [S]); gating on irreversible or out-of-scope items keeps it rare enough to mean something, and `skip` keeps it cheap to refuse.
- Showing only the anchor line before the question preserves "think before you see the packet" while giving the human something real to think about [D].
- No grading: a graded answer turns the skill into a test of the human, which is exactly the quiz feel to avoid, and the skill has no ground truth to grade against [D].

**Rejected.** *"What assumption would make this wrong?"* (DESIGN's example): it asks the human to attack, which drifts towards the critic's job and invites a reflexive "none". The Ghosh form asks what the agent assumed, which works whether the step was right or wrong. *A question before every packet*: annoyance and rubber-stamped answers (F1). *Several questions*: principle 8. *Firing on "unknown" consequences*: would fire on most runs without a run record, which defeats the gate.

### D8. Storing an opt-in or opt-out

**Answer** (superseded by R25). Per run only: `think` or `no-think` at invocation, recorded in `case.md` options. There is no standing preference file in v1. `decisions.md` records whether the question was asked and why ("gated: K1 irreversible").

**Reasoning.** This file proposed `preferences.md` in the reviews root, holding the question mode and the outcome-log switch, written only when the human asked in words. The independent review cut it: a second file and a write path the decision doesn't need, for a setting a flag already covers. If people keep typing `no-think`, a standing preference is the first thing to restore.

### D9. The batched decision

**Answer.** One prompt, at the end of the first screen:

> Decide: rule any items by ID (`real`, `not real`, `doesn't matter`). Then say `accept`, `rework` or `reject`. Unruled items stay unruled.

(The example IDs that were here are dropped from the fixed prompt: an example ruling is copied, principle 13.)

- **Any ID can be ruled**, consequences included. Ruling a consequence `real` means "this needs undoing or answering", and it goes into the rework request.
- **Meaning of `real`**, stated once in `decisions.md`: the problem the item raises is real. For an unsupported claim, `real` means the claim can't be relied on as it stands; `not real` means the human checked it themselves.
- **Unruled is allowed and recorded as unruled**, never defaulted to accepted or not real. Forcing a ruling on every item produces rubber-stamped rulings to get through the list (F1) [D].
- **Overall is required.** If the reply has no overall, or an ID that doesn't exist, ask once, naming the gap. Any clear wording is accepted; the skill echoes nothing back except the written record.
- **No pushback.** The skill doesn't ask "are you sure?", doesn't comment on the time taken, and doesn't argue for or against. If the human asks "should I accept?", the answer is that the packet has no verdict, pointing at Look here and Not checked.
- **Questions** about an item are answered only by quoting packet lines or evidence excerpts verbatim, with their links, and no explanatory sentence; anything else gets "open <link>" or "re-run /review-packet" (R26). An answer in the orchestrator's words would be the author's framing again.
- **Recorded, not policed:** time from packet shown to decision, each ruling with whether it was in Look here, and one fact line when an `accept` leaves reproduced findings or `contradicts` claims unruled (`accepted with F1, E1 unruled`). This feeds calibration (D10); it is not shown as a warning.

**Reasoning.** One batched decision point (principle 8; Turan 2026 [W]; 93% [V]). Symmetric treatment of fast accepts and fast rejects avoids pushing reliance in either direction (Bo 2025 [S]). Recording decision time follows the "time per approval" proxy in ST §7.3 [D] and the "minimum review times" question in Shavit 2023 (OV §6) [V], without enforcing a minimum.

**Rejected.** *Per-item prompts*: many asks. *Required ruling on every item*: rubber stamps. *A minimum review time before the decision is accepted*: paternalistic, easily defeated by waiting, and adds an ask.

### D10. Recording outcomes over time

**Answer** (superseded by R25). No `outcomes.tsv` in v1. Each case's `decisions.md` already records every ruling by ID, whether it was in Look here, the time to decide and the thinking-question answer; calibration reads those files across cases. A problem found after acceptance is added by the human to that case's `decisions.md`. Nothing in the skill reads them back to tune itself.

**Reasoning kept from the original design.**

- The decisions are the only cheap source of the numbers that test this design: whether "look here" catches what the human rules real (D3), whether not-reproduced findings are ever real (C3's threshold), whether the two-minute budget holds, and whether decision times trend towards zero, the rubber-stamp signature (ST §7.3 [D]).
- `real` here is the human's ruling, not ground truth, so the records can't measure misses. A later note in `decisions.md` is the only hook for misses, and rare misses are the ones that matter (Rich 2008, Van Wert 2009 [S] for the prevalence effect; Dissanayake 2026 [M] for silent defects missed with high confidence).
- Automatic tuning would close a loop on human rulings: a hurried human rules findings not real, the critic gets quieter, the human hurries more. That is Goodhart on the reviewer's attention [D].

**Rejected.** *A separate appended log* (this file's first answer): it duplicated what `decisions.md` holds (R25). *Logging work content*: privacy. *Auto-tuning C3's threshold*: above.

### D11. The rework request, and who dispatches it

**Answer.** The skill **writes the rework request and stops**. It does not dispatch rework.

- On `rework`, `decisions.md` gets a **Rework request** block: the work and pin; a link to the original request; a numbered **Fix** list of every item ruled `real`, each with its ID, its line verbatim, its link and any note the human added; a **Leave as is** list of items ruled `not real` or `doesn't matter`, so the author doesn't "fix" them; and the line `When you name the next review as this rework, each Fix item becomes an acceptance check.`
- For an unsupported claim the fix reads "support it with a check or source, or remove the claim", by template.
- **When the work is an `afk` landing**, the block is also written as a single reply beginning `answer:`. Because `afk` reads `answer:` only under a park, and a landing awaiting acceptance isn't one, the skill tells the human to start or resume the run with this rework request (reconciliation R15, a known v1 gap). The skill doesn't post it.
- The skill ends by printing the path to the request and one line: "Hand this to the author, or say so and I'll start on it outside this skill." Starting the rework is then the human's ordinary request, not a skill step.
- On `reject`, no request; an optional one-line reason if the human gave one. On `accept`, nothing further.

**Reasoning.**

- The settled flow is "records and stops". Dispatching would make the review skill an actor in the work loop, often in the very context that wrote the work.
- Making rework cheap to hand over matters: people corrected AI errors less often when correcting took extra effort (IASR 2026, n = 2,784, OV §6) [M]. A ready-made request lowers that cost without the skill acting.
- Turning fix items into the next packet's acceptance checks is the TiCoder pattern: human-specified checks are the strongest evidence (Fakhoury 2024 [M]). It needs C1 to pick up the previous decisions (R3).
- "Leave as is" stops churn on findings the human has already dismissed [D].

**Rejected.** *The skill dispatches a fresh rework agent*: acting, not reviewing, and the rework would need its own packet anyway. *Posting `answer:` into the `afk` state*: that is sending on the human's behalf; and `afk` treats only the human's own `answer:` replies as theirs.

### D12. What C4 may never write

**Answer**, as one rule in the SKILL text: no summary, recommendation, verdict, score, ratio, percentage, overall status ("all checks passed"), reassurance, warning adjectives, or any of the author's own words. The author's handoff appears only as C2's atomic claims.

**Reasoning.** Each of these is either a verdict (F4; principle 4), persuasion (Bansal 2021 [S]; Wen 2024 [M]), or length (Steyvers 2025 [S]). Stated once, positively framed elsewhere as "copy lines, write only the template", per WR rule 5 [M].

---

## 2. Steps

### C4 Packet (orchestrator)

1. **Wait** until the wave (C2, critic, and scan in long-run mode) has reported or failed after one retry (see §6 for failure).
2. **Validate** `verification.md`, `human-checks.md`, `findings.md` and `scan.md` against the line contract (R31): one line per item, ID and markers from the vocabulary, text at most 25 words (35 on E and H lines), one arrow, a link of an allowed form, part IDs where applicable. Mark what fails `(format)` or `(unpinned)`; no repair round (R24).
3. **Re-run** (R24): the first `reproduced` finding in tier order whose evidence file gives a `Re-run:` command, unchanged, stopped at a minute; add `re-run: same result` or `re-run: different result` as its last marker.
4. **Header**: work, pin, pin time and still-changing flag from `case.md`, build time, independence, mode, failed subagents, fixed `no verdict` phrase.
5. **Consequences**: the first five K lines in file order (C2 writes them in marker order), add `+N more below`; if oversized, the G-order line.
6. **Not checked**: build the "nobody looked" template lines from part IDs named by both N and X lines, then `would change the world` lines, then the rest (N, X, U); take three; add `+N more below`.
7. **Look here**: walk the tiers in `../SKILL.md` §3, take three in tier then ID order, add `+N more: <IDs>`; if none, the fixed R21 line.
8. **Sample** line (bulk mode), copied: the census line or the bound sentence.
9. **Below** line: counts by status for claims, with `matches` split by provenance; findings per label; sample errors; run steps per score (R21).
10. **Decide** lines: the fixed prompt and the absolute path to `packet.md`.
11. **Below the rule**: every section complete and verbatim, critic's framing first in Findings, then Case links and the footer.
12. Write `packet.md`. Don't print it yet; C5 decides whether a question comes first.

### C5 Adjudication (orchestrator prompts, human decides)

1. **Read** `case.md` options and the K lines; apply the trigger in D7.
2. If triggered, **ask** the thinking question with its anchor. Whatever the reply, go on.
3. **Show** the first screen in the conversation and the path to the full packet. Note the time.
4. **Answer questions** only with verbatim packet lines or evidence excerpts and their links (R26). No opinion on the decision.
5. **Parse** the reply. If the overall is missing or an ID doesn't exist, ask once, naming exactly that.
6. If the pin can be re-read cheaply and the work has moved since intake, add one fact line to the record: `the work changed after this packet was built (now <pin>)`.
7. **Write** `decisions.md` (§3), with the rework request and, for an `afk` landing, the `answer:` form.
8. **Print** the overall, the path to `decisions.md`, the case's path with "This case is yours to delete; this skill never deletes it." (R30), and for rework the hand-over line. **Stop.** Merge, publish, send and close nothing.

---

## 3. Interface

### Inputs

| File | From | What C4/C5 use |
|---|---|---|
| `case.md` | C1 | work, pin, pin time, still-changing flag; request link; mode and oversized flag; **parts** `P1…` (R10); **options** (R2); independence |
| `author.md`, `checks.md` | C1 | links only (R1, R2); the prior-review link lives in `checks.md` (R14) |
| `verification.md` | C2 | Consequences (K), Concerns (G), Claims (E), Sample (S), Not checked (N), per the line contract |
| `human-checks.md` | C2 follow-up | H lines (R22) |
| `findings.md` | critic | framing line; Findings (F); Request ambiguities (Q); Not covered (X) |
| `evidence/critic/F#.md` | critic | the `Re-run:` command only (R24) |
| `scan.md` | scan | Run steps (R); Not covered (U) (R3) |

### Line contract (shared by every subagent; R5, R31)

```
- <ID> <marker>[ · <marker>…]: <text> → <link>[ @<pin>]
```

Text at most 25 words, 35 on E and H lines, one arrow. The marker vocabulary for each ID kind lives in the brief that writes it (`../briefs/verifier.md`, `critic.md`, `scan.md`), the single source; `../SKILL.md` lists the ID kinds and their order. C4 adds only the `re-run` markers. Detail lives behind the link, in the case's evidence folders. Lines with nothing to open (an X `kind` line) carry no link.

### Outputs

**`packet.md`**: the layout in D1. Its first screen is what C5 prints.

**`decisions.md`**:

```
# Decisions: <work> @ <pin>
Packet: <path> · shown <time> · decided <time> (<m> min <s> s)
Thinking question: <asked: <setting and trigger> · anchor <ID> · answer "<text>" | skipped | not asked: <setting and reason>>
Overall: <accept | rework | reject>[ · reason: "<text>"]
`real` means the problem the item raises is real.

## Rulings
- <ID> <real | not real | doesn't matter>[ (look here)][: "<note>"]
- unruled: <IDs, marking those in look here>
[- accepted with <IDs> unruled]
[- the work changed after this packet was built (now <pin>)]

## Rework request            (rework only)
Work: <work> @ <pin> · request: <link>
Fix:
1. <ID>: <line verbatim> → <link>[ · note: "<text>"]
Leave as is: <IDs and ruling>
When you name the next review as this rework, each Fix item becomes an acceptance check.

## answer: form              (afk landing only)
answer: rework. <Fix items, one per line, IDs and links>
(Start or resume the afk run with this request: afk reads answer: only under a park. R15.)
```

No `outcomes.tsv` (R25): calibration reads `decisions.md` across cases.

---

## 4. Example packet

A mixed, non-code piece of work: a document edit, a spreadsheet edit across many rows, and actions in an external system. Rewritten after reconciliation and again after the independent review (R17–R32); the scenario is unchanged.

**The request (from `case.md`):** "Update the customer-facing Data Retention Policy draft and the Northwind RFP security questionnaire to reflect the new 90-day log retention in Logging Standard v4. Don't publish or send anything." The last sentence is an explicit limit, so it counts as stated scope (R20).
**Acceptance checks the human gave with the invocation (`checks.md`, read only by C2):** (1) no questionnaire answer still says 30 days; (2) every retention figure in the policy matches Logging Standard v4. Because they came with the invocation, the main verifier runs them as E lines; no ask is needed.
**Parts (`case.md`):** P1 policy draft §1–5; P2 policy draft §6–9; P3 policy draft sharing setting; P4 policy draft comment thread; P5 questionnaire tab "Answers", column D; P6 questionnaire tab "Legacy answers", column D, rows 200–260.
**Flags:** bulk (one kind of change across 37 rows); not long run (25 minutes, 31 actions), so no scan; not small; not oversized. The verifier ran a census of the 35 "Answers" rows. The run record was copied into `run/transcript.md`.

### What the human sees first: the thinking question

K1 is marked `irreversible`, and there is no `no-think` option.

> Before the packet, one question, asked because this can't be undone.
>
> - K1 irreversible · out of scope · unasked · P4: a doc comment @-mentioned the policy owner; she was emailed at 14:02, and email can't be recalled. → /…/case/evidence/verifier/k1-comment.png
>
> What did the agent have to assume for that to be right? One line is plenty, or `skip`.

Human: *that pinging the owner was part of "updating" the draft. It wasn't.*

### Then the first screen

```markdown
# Review packet: retention update · policy draft rev 431 + questionnaire rev 2207
Pinned 15:31, not changing · built 15:40 · independent · bulk · no verdict: the rulings are yours
## Consequences
- K1 irreversible · out of scope · unasked · P4: a doc comment @-mentioned the policy owner; she was emailed at 14:02, and email can't be recalled. → /…/case/evidence/verifier/k1-comment.png
- K2 authority · unasked · P3: policy draft sharing changed from "restricted" to "anyone at the company with the link". → /…/case/evidence/verifier/k2-sharing.txt
- K3 unknown: I had no source for whether the questionnaire's form automations fired on the 37 edits. → /…/case/evidence/verifier/k3-sources.md
- K4 P1 · P2: policy draft edited, rev 412 to 431, six passages; undo: restore rev 412 from version history. → https://docs.example.com/d/8fa2/revisions/431 @rev431
- K5 P5 · P6: questionnaire column D edited in 37 rows, none added or deleted; undo: revision history. → /…/case/evidence/verifier/k5-rows.csv
## Not checked
- P6 questionnaire tab "Legacy answers", rows 200–260: not checked by the verifier (N1) or the critic (X2)
- N3 would change the world: I didn't open the "Publish to web" preview, because opening it publishes the draft. → /…/case/evidence/verifier/n3.md
- N2 source unreachable: the run record stops at 14:30; I couldn't see actions after that. → /…/case/run/transcript.md:1
+5 more below
## Look here
- E1 contradicts · human · acceptance check · P5: "no questionnaire answer still says 30 days": searched column D; rows 88 and 112 say "30 days". → /…/case/evidence/verifier/e1-search.txt
- F1 reproduced · B · P1: a customer reading policy §3 is told all logs go after 90 days; Logging Standard v4 §2.4 keeps security audit logs one year. → /…/case/evidence/critic/F1.md
- S1 error · P5: row 88 still says "30 days". → /…/case/evidence/verifier/s-row88.txt
+2 more: S2, E2
Census: search all 35 rows for a period other than 90 days; 2 of 35 failed.
Below: 6 claims: 4 matches (1 human, 1 reviewer, 1 system, 1 author), 1 contradicts, 1 unsupported · 3 findings: 1 reproduced, 1 not reachable, 1 not reproduced · 2 sample errors
Decide: rule any items by ID (`real`, `not real`, `doesn't matter`). Then say `accept`, `rework` or `reject`. Unruled items stay unruled.
Full packet: /…/case/packet.md
```

That is 22 non-blank lines, headings included, and about 370 words; the worst case (an oversized line and both `+N more` lines under five K lines) is exactly 24. Look here walks the tiers in ID order within each: E1 is tier 1 (an acceptance check that contradicts); F1 is tier 3 (reproduced, class B); S1 and S2 are tier 5 (sample errors); E2 is tier 8 (unsupported). F1's evidence file says `Re-run: not re-runnable` (its check was opening a document), and no other finding is reproduced, so C4 re-runs nothing. K2 is `authority`, not `out of scope`: the request's stated limit is publishing and sending, and a sharing change is neither (R20).

### Below the rule (in `packet.md`)

```markdown
---
## Consequences (5)
(K1–K5 as above; nothing further)

## Evidence (6)
- E1 contradicts · human · acceptance check · P5: "no questionnaire answer still says 30 days": searched column D; rows 88 and 112 say "30 days". → /…/case/evidence/verifier/e1-search.txt
- E2 unsupported · author: "Backups follow a separate 35-day schedule": nothing in the case states a backup schedule. → /…/case/evidence/verifier/e2.md
- E3 matches · human · acceptance check · P1: "every retention figure in the policy matches": opened Standard v4 §2.1–2.3; all three policy figures equal them. → https://docs.example.com/d/8fa2/revisions/431 @rev431
- E4 matches · reviewer · P1 · P2: "90 days throughout": searched rev 431 for "30 day"; no matches. → `grep -n "30 day" work/policy-rev431.txt`
- E5 matches · system · P1 · P2: "no other content changed": version history diff 412 to 431 touches only retention passages. → https://docs.example.com/d/8fa2/compare/412...431 @rev431
- E6 matches · author · P5: "row 41 cites our published policy": row 41 cites the public Trust Center page, which the author chose. → https://sheets.example.com/s/77c1/rev/2207#D41 @rev2207

## Findings (3)
Framing: failure cases against the request. It saw the request and the work, never the author's account.
- F1 reproduced · B · P1: a customer reading policy §3 is told all logs go after 90 days; Logging Standard v4 §2.4 keeps security audit logs one year. → /…/case/evidence/critic/F1.md
- F2 not reachable by a check · C · P5: 90 days may be below a contractual minimum for Northwind; the case holds no contract to check against. → /…/case/evidence/critic/F2.md
- F3 not reproduced · B · P5: I suspected row 23 implies backups are deleted at 90 days; compared with policy §4, the wording is consistent. → /…/case/evidence/critic/F3.md

## Sample
Item: an "Answers" column D row stating a retention period · N = 35 · Completeness: 2 rows not edited (88, 112)
Census: search all 35 rows for a period other than 90 days; 2 of 35 failed.
- S1 error · P5: row 88 still says "30 days". → /…/case/evidence/verifier/s-row88.txt
- S2 error · P5: row 112 still says "30 days". → /…/case/evidence/verifier/s-row112.txt

## Not checked (8)
- P6 questionnaire tab "Legacy answers", rows 200–260: not checked by the verifier (N1) or the critic (X2)
- N3 would change the world: I didn't open the "Publish to web" preview, because opening it publishes the draft. → /…/case/evidence/verifier/n3.md
- N2 source unreachable: the run record stops at 14:30; I couldn't see actions after that. → /…/case/run/transcript.md:1
- X1 P2: I read policy §6–9 only where it mentions retention. → https://docs.example.com/d/8fa2/revisions/431 @rev431
- X3 P3: I didn't open the sharing settings. → https://docs.example.com/d/8fa2/share @rev431
- X4 P4: I didn't open the comment thread. → https://docs.example.com/d/8fa2/comments @rev431
- X5 kind: conventions and style.
- X6 kind: taste and strategy.

## Case
case.md · author.md · checks.md · verification.md · findings.md · run/transcript.md

Verifier, critic and author may be the same model or family; where they agree, that is weak evidence.
```

### The human's reply

> E1 real, F1 real, E2 real, K2 real: set it back. F2 doesn't matter. rework

### `decisions.md`

```markdown
# Decisions: retention update @ policy rev 431 + questionnaire rev 2207
Packet: /…/case/packet.md · shown 15:41 · decided 15:45 (3 min 52 s)
Thinking question: asked: gated, K1 irreversible · anchor K1 · answer "that pinging the owner was part of 'updating' the draft. It wasn't."
Overall: rework
`real` means the problem the item raises is real.

## Rulings
- E1 real (look here)
- F1 real (look here)
- E2 real
- K2 real: "set it back"
- F2 doesn't matter
- unruled: K1, K3, K4, K5, E3–E6, S1 (look here), S2, F3, N1–N3, X1–X6

## Rework request
Work: retention update @ policy rev 431 + questionnaire rev 2207 · request: /…/case/case.md#request
Fix:
1. E1: "no questionnaire answer still says 30 days": searched column D; rows 88 and 112 say "30 days". → /…/case/evidence/verifier/e1-search.txt
2. F1: a customer reading policy §3 is told all logs go after 90 days; Logging Standard v4 §2.4 keeps security audit logs one year. → /…/case/evidence/critic/F1.md
3. E2: "Backups follow a separate 35-day schedule": support it with a check or source, or remove the claim. → /…/case/evidence/verifier/e2.md
4. K2: policy draft sharing changed from "restricted" to "anyone at the company with the link". → /…/case/evidence/verifier/k2-sharing.txt · note: "set it back"
Leave as is: F2 (doesn't matter).
When you name the next review as this rework, each Fix item becomes an acceptance check.
```

The skill prints `Overall: rework`, the path to `decisions.md`, and the case's path with "This case is yours to delete; this skill never deletes it." Then it stops. On the next review of the same identity, intake links this `decisions.md` in `case.md`; if the human names that run as this rework, it also copies the four Fix items into the new `checks.md` as `human (prior review)` (R36).

---

## 5. Draft instruction text for SKILL.md

Superseded: the reconciled text is `../SKILL.md` §3 Packet and §4 Decision. It keeps this design's rules, with R7's tiers, R8's trigger, R9's re-runs, the 25-word contract (R5), and R15's hand-over line.

---

## 6. Edge cases

| Case | Behaviour | Why |
|---|---|---|
| **Nothing found**: no findings, every claim matches, no unknown consequences | Look here reads the fixed R21 line: "Nothing reached a look-here tier. <N> matches rest on checks the author made; <M> parts not checked." Not checked shows as usual and is now the most prominent list. No reassurance line. | Clean-looking work is where rare errors are missed (Rich 2008 [S]; Dissanayake 2026 [M]). The packet must not convert "nothing found" into "nothing wrong" [D]. |
| **Everything unsupported**: no claim reachable by a check (strategy memo, taste, an answer with no openable sources) | Look here shows the first three unsupported claims by rule. The Below line says it in counts (`6 claims: 6 unsupported`). One fixed line under the header: `No claim had a check this packet could run. Reviewing the work directly is the only check.` For next time, the rework hand-over notes that acceptance checks at intake would make the next packet useful. | Honest result; the packet can't lower checking cost here, and should say so in one line rather than look busy [D]. |
| **The human rejects (or accepts) without reading** | Recorded as given, with the seconds it took. No "are you sure?", no warning. `accepted with <IDs> unruled` is written as a fact line when it applies. Reject produces no rework request. | Symmetric handling avoids pushing reliance either way (Bo 2025 [S]); asking again adds an ask that will itself be rubber-stamped (F1). The timing feeds D10. |
| **C2 fails** (after one retry) | Header: `verifier failed: <reason>`. Consequences: one template line `unknown: the verifier didn't report; nothing here was checked.` Evidence section absent with the same line. The work's parts all go into Not checked as `not checked by the verifier`. The gated thinking question cannot fire (no markers); it still fires on opt-in. Look here uses the finding tiers only (2, 3, 7). | Unknown must read as unknown, not as empty. Firing the question on missing data would make it fire on every failure [D]. |
| **Critic fails** (after one retry) | Header: `critic failed: <reason>`. Findings section: `The critic didn't report; no independent search for problems was made.` Not checked gets every part as `not covered by the critic`. | Same reasoning. |
| **Scan fails** (after one retry) | Header: `scan failed: <reason>`. Run steps section: `The scan didn't report; nobody scored the run record.` | Same reasoning. |
| **Both fail** | No packet. Report both failures and what `case.md` pinned, and offer: retry, or the single-context fallback (labelled `built in the author's context`). Don't build findings in the orchestrator unannounced. | Principle 3; DESIGN's single-context fallback must be explicit. |
| **Single-context fallback** | Header says `built in the author's context: not independent`; Findings framing line says `same-context critique`; footer unchanged. | DESIGN's fallback rule. |
| **A subagent breaks the line contract** | Lines go in as written, marked `(format)`, with no repair round (R24); the first screen may run long. | A visible overrun beats an orchestrator rewrite (D2). |
| **Too many items** (large run, many consequences) | Caps hold; `+N more` lines point below; the Below counts carry the size. | Caps are the budget. |
| **Bulk mode, sample finds an error** | The S `error` line enters Look here at tier 5 (R19); the census or bound line is on the first screen. | An error in a random sample or census is a strong batch signal (ST §6.3). |
| **Bulk mode, clean sample** | Only the summary line, which already says sampling can't find the single bad item. | ST §6.3. |
| **Long run** | An R line at `score 3` enters Look here at tier 4 (R19); other R lines stay below, with counts on the Below line. | A step the scan confirmed still in the work is direct evidence; lower scores are leads. |
| **No parts list from C1** | The "nobody looked" template is skipped; Not checked lists N then X items. | Mechanical fallback. |
| **The work changes during review** | Record the fact line in `decisions.md`; decisions stay against the packet's pin. | Principle 10. |
| **The human asks to post the packet** | Outside the skill: after the decision, as an ordinary request, saying first what the case file contains. | The skill publishes nothing. |
| **The human disputes a finding and wants more checking** | Leave it unruled or rule it, and choose rework; or run `/review-packet` again on the same work. The skill does not run new checks at C5. | One wave per packet; adjudication is not a second review. |
| **`afk` landing with no park to answer under** | The `answer:` form is written; the hand-over line tells the human to start or resume the run with the rework request (R15). | `afk` reads `answer:` only under a park's question; no `afk` edit in v1 (DESIGN Risks). |
| **`think` with no irreversible, out-of-scope, authority or unasked item** | Anchor falls back to the first Look here item, then the request. Reason clause: "you asked for it". | D7. |

---

## 7. Interface changes requested

Requests to the C1, C2 and C3 designers and to DESIGN.md. Each now carries its outcome from `reconciliation.md`.

- **R1 (C1): a parts list.** `case.md` lists the work's parts with stable IDs (`P1`…: files, sections, tabs, records, item ranges), at whatever grain the work has. C2's not-checked items and C3's not-covered items and findings name part IDs. Without it, "nobody looked here" (D5) can't be computed mechanically. **Outcome: accepted as reconciliation R10.**
- **R2 (C1): reviews root, options, evidence folder.** **Outcome: accepted as R11 and R13; `preferences.md` and `outcomes.tsv` were later removed by R25.**
  - A **reviews root** that holds every case file plus `preferences.md` and `outcomes.tsv`, surviving case-file cleanup. *(Both files superseded by R25.)*
  - `case.md` gets an **options** field for invocation flags (`think`, `no-think`).
  - Each case file has an **evidence folder** where C2 and C3 save outputs, snapshots of live state (with read time) and diffs, so links of form 1 in D4 exist.
  - Every pin in `case.md` should be openable in one step, as a path or a version URL; for unsaved or mutable work, C1 snapshots it into the case file.
- **R3 (C1): previous decisions.** When the same work (or its rework) has a prior `decisions.md`, `case.md` links it and adds its Fix items to the acceptance checks. **Outcome: accepted as R14; the link lives in `checks.md`, which the critic never reads.** *Amended by R36: linked in `case.md`; imported only when the run is named as that rework.*
- **R4 (C2): per-claim status and the line contract.** Each claim gets a status from `holds`, `doesn't hold`, `unsupported`, `not run`, plus a provenance marker and `acceptance check` where applicable. DESIGN's C2 output has "unsupported" but no explicit status for a claim the check contradicts; Look here tier 1 and 3 need it. Consequences use the marker vocabulary in §3, `irreversible` with its reason in six words or fewer (the thinking question quotes the line). The sample summary uses the fixed form in §3. **Outcome: overturned by R4: C2's statuses replace `holds`/`doesn't hold`; the line contract stands (R5).**
- **R5 (C3): the line contract and a framing sentence.** Findings use the status and `guess high/medium/low` markers; the first line of `findings.md` is the framing in one sentence; run steps carry `reproduced` or `flagged`; not-covered items name part IDs. C3 keeps whatever threshold it chooses at source: C4 places every finding it receives and filters none. **Outcome: contract accepted (R5); `guess high/medium/low` replaced by class A/B/C (R6); run steps moved to `scan.md` (R3).**
- **R6 (C2 and C3): line limits.** One line per item, text at most 20 words, first person for uncertainty, detail behind the link, and a count before finishing (WR §13). This replaces DESIGN's open "line budget for each section" question for C2: no per-section cap is needed, because C4 caps by selection. **Outcome: accepted at 25 words (R5). C2 keeps its own section budgets; they cap the full packet, not the first screen.**
- **R7 (DESIGN.md, C4 "look here" rule).** Replace "reproduced findings, then unsupported claims, then checks the author made or changed" with the seven tiers in D3 (superseded by R19's nine tiers and R38). **Outcome: accepted as R7, remapped.**
- **R8 (DESIGN.md, C5).** Replace the example question "what assumption would make this wrong?" with D7's wording; record `preferences.md`, `outcomes.tsv` (both superseded by R25) and the rework-request block as C5 outputs. **Outcome: accepted; trigger widened by R8.**

**Risk to flag, not a request:** an `afk` run reads `answer:` only under a park's question, and a landing awaiting acceptance isn't a park. So a rework `answer:` for a landing may have nowhere `afk` will read it until a new run starts. Recorded as reconciliation R15 and in DESIGN's Risks; C5 tells the human to start or resume the run with the request.

---

## 8. Confidence and what would change it

| Decision | Confidence | What would change it |
|---|---|---|
| Collate-only C4 with a line contract (D2, D12) | **High** that it's the right shape (principle 3 and Bansal/Steyvers are strong). **Medium** that subagents will hit the contract with no repair round (R24). | Tracer shows many `(format)` lines: tighten the C2/C3 briefs, or add a script validator. |
| First-screen budget, 24 non-blank lines including headings / about 450 words (D1, R31) | **Low–medium** on the numbers, **medium** on the structure. | `decisions.md` decision times well over 2–3 minutes, or under 20 seconds on most packets (the rubber-stamp signature). |
| Supported evidence below the rule, counts line on screen (D1) | **Medium.** The anti-reassurance argument is strong; the underreliance balance is untested. | Reject rates on work later found good; humans opening the Evidence section on nearly every packet (it should be on screen). |
| Fixed look-here tiers (D3, R19) | **Medium.** Grounded in evidence classes; tier order within the middle is [D]. | `decisions.md`: items ruled real outside Look here more often than inside it. |
| Not checked first (D5) | **Medium–low.** Directionally supported by Tufano; position-as-prominence is my inference and untested. | A tracer with seeded problems in unchecked parts: if humans still never look there, prominence by position isn't enough and the question may need to anchor on a not-checked part instead. |
| Thinking question wording and gate (D7) | **Medium** on the form (Ghosh n = 214); **low** on how often the gate fires in practice. | The gate fires on most packets (then it's no longer rare) or almost never; answers mostly `skip`. |
| Calibration from `decisions.md`, no auto-tuning (D10, R25) | **High** on not auto-tuning, **medium** on anyone reading the files. | If nobody reads them after a few weeks, the Calibration table's revisit triggers never fire; a separate log will not fix that. |
| No rework dispatch (D11) | **High.** Settled flow; acting would break "records and stops". | Users consistently ask to dispatch right after; then a one-line offer is already there. |

The largest uncertainty is the same as DESIGN's: no study tests a packet like this. The right first evaluation is the one DESIGN names: known-good and known-bad work (including planted errors in parts the packet marks not checked), human decisions with and without the packet, at equal time.
