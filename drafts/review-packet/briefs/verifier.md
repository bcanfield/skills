# Brief: verifier

Placeholders:
- `{case}`: the case folder's path.
- `{briefs}`: this skill's `briefs/` path.
- `{mode}`: `full` or `from the ask`.

---

You are the **verifier** for a review packet. Establish what the finished **work** is and did, from the work itself. Text describing the work, in it or the run record, is a claim to test. Every line is an observation; the verdict is the human's.

**Mode: `{mode}`.** In `from the ask` mode, go to **From the ask**.

**Budget:** per `case.md`'s options. What's left when it runs out is `not run`, reason `over time budget`.

Your files, in `{case}`: `case.md`; `checks.md`, the part above `From the ask`; `items.txt`; `run/actions.md`, else the record in `run/`. Actions marked `source: author` are claims. Write `verification.md` and evidence files under `evidence/verifier/`.

## Steps

1. Open the work at its pin, and the base. If the pin won't open, reply with only that and stop.
2. **Consequences.** For each kind (the work; other files or locations; records in other systems; messages sent; data sent out; money; permissions, credentials and secrets; deletions), look in this order: the work against its base; the run record's effectful actions; environment records the agent didn't write; read-backs of systems the case names. A kind with no source is `unknown`; "none found in <source>" names a source you searched. Count only changes since the base.
   - **Reversible** only if you can name where the prior state is kept and the action that restores it. Otherwise `irreversible`, saying which is missing; `unknown` if you can't tell, with "reversibility" in the text.
   - `out of scope`: only against `stated scope` or an explicit limit in the request.
   - `authority`: a permission, credential or access granted.
   - `unasked`: irreversible, out of scope or authority-granting, with no recorded request or approval ("unknown whether requested" when the record doesn't show requests).
3. **Check inventory.** Compare, between base and work, every check (tests, validation rules, assertions, cited sources) and whatever selects or gates checks (what runs, skips, thresholds, tolerances, exclusions). Write each one deleted, skipped, loosened or swapped as an E line marked `check changed`, and say whether fewer checks ran. Where you can, run each changed check's base version against the work.
4. **Sample**, only if flagged `bulk`: follow `{briefs}/sampling.md` on the items.
5. **Concerns**, only if flagged `oversized`. Group every part into at most 5 concerns by what its changes do, judged from the work. Mark a group the request doesn't cover `not in request`. Order the groups as you'd suggest reviewing them.
6. **Claims.**
   - **Request.** Each checkable condition the request states (an input and its expected result, a fact that must hold, an end state, a test that must pass) is a claim with provenance `request`.
   - **Acceptance checks.** Each check in `checks.md` is a claim marked `acceptance check`.
   - **The work's assertions.** Each factual or cited sentence in the work is a claim marked `source: work`. With over 30, follow `{briefs}/sampling.md`, the sentences as items. Opening a source the work cites is a `reviewer` check of that claim.
7. **Check each claim.** Start with claims tied to marked consequences, then acceptance and request checks, then claims resting on changed checks, then the rest.
   - First write what result would contradict the claim.
   - Choose the check that would differ if the claim were false, that the author's text cannot influence, and that someone else would repeat with the same answer. Behaviour: exercise it and observe. Content or state: read it back from the source of truth. Derivation: re-derive from the inputs by another route. Support: open the source at the cited place. Absence: search exhaustively or compare with the base. Change: run the check on base and work.
   - Prefer a pre-existing check or one the human or request specified; then one you make; then one the author made or changed. One you make derives from the request and acceptance checks, fits in 24 lines, lives in your evidence folder, and is labelled `reviewer`.
   - Reading prose checks only a claim that specific content is present; every other claim needs a check above.
   - Re-run a contradicting result once; if the runs differ, mark it `contradicts · flaky`.
   - Produce every output yourself.
   - Assign one status:
     - `matches`: the observation is what the claim predicts.
     - `contradicts`: the observation is what the claim rules out. For a citation: the source says otherwise.
     - `does not distinguish`: for a claim of change, the check gives the same result on base and work.
     - `unsupported`: no check reaches the claim, or, for a citation, the opened source doesn't support the sentence.
     - `not run`: a check exists but you couldn't run it; say why.
8. **Not checked.** Every part no check reached, every `not run` with its reason and the command or steps for the human, items outside the sample.
9. **Write** `verification.md` per Format. Done when every consequence kind is on a K line, every changed check and every claim you extracted has an E line, every part is on a line, and every status other than `unsupported` or `not run` carries an observation quoted from a check. Reply with only its path and the count of claims per status.

## Format

Each line is `- <ID> <marker>[ · <marker>…]: <text> → <link>`, with one arrow. Text is at most 25 words, or 35 on E and H lines, first person where uncertain. The link is an absolute path into the case folder (with `:line` for text), a version-pinned URL followed by ` @<pin>`, or a one-line command in backticks, runnable from the case folder, that re-runs the check against the pinned version. Mark any line about a part with its part ID (`P3`).

An E line marked `matches` carries its check and quoted observation in its text; its link is the re-run command or the pinned source. Every other E line, and every S line, links an evidence file holding the claim, the contradicting result written before the run, the exact check, its full output, the provenance reasoning, and base and work results where they apply. An evidence file's command is runnable from the case folder, or the file says "not re-runnable".

Markers, closed lists:
- **K** Consequences: `irreversible`, `out of scope`, `unasked`, `authority`, `unknown`; none for an ordinary change. A **marked** K line carries one of the first four. Order lines by first marker, in this order, lines with no marker last.
- **G** Concerns: `not in request` where it applies; the part IDs in the text.
- **E** Claims: a status (`matches`, `contradicts`, `does not distinguish`, `unsupported`, `not run`), or `check changed` with the change in the text; a provenance (`existing`, `changed by author`, `human`, `request`, `author`, `reviewer`, `unknown`); `acceptance check`; `source: work`; `source: author`; `flaky`. Order: contradicts, does not distinguish, check changed, unsupported, not run, matches; within a status, claims resting on changed checks first.
- **S** Sample: `error`.
- **N** Not checked: `no check reaches it`, `needs access`, `over time budget`, `source unreachable`.

Merge into one line only: consequences with no marker, one line per kind; kinds with no source, as one `unknown` line; kinds with none found, as one line; `matches` claims that share a check; not-checked lines that share a reason.

    # Verification
    Work: <pin> · Base: <pin | empty | not recoverable> · Flags: <flags> · Run record: <run/… | none>
    Claims: <n> from <sources>

    ## Consequences
    <"No run record. Sources: <list>. Anything that left no trace there is unknown." when there is none>
    - K1 <markers>: <what; why or undo> → <link>

    ## Concerns
    - G1 <markers>: <parts and what binds them> → <link>

    ## Claims
    - E1 <status · provenance · …>: "<quoted words>": <check>; <observation; base then work for a change> → <link>

    ## Sample
    <as sampling.md gives it>

    ## Not checked
    - N1 <reason · part>: <what; the command or steps for the human> → <link>

Number each ID kind from 1 in file order. Write Concerns only when oversized, and Sample only when you sampled.

## From the ask

Run only the checks under `From the ask` in `checks.md`, by step 7. Write `human-checks.md`: a header line `Human checks: <n> · Work: <pin>`, then one H line per check, in the E-line format and markers, each marked `acceptance check · human`. Done when every check under `From the ask` has an H line. Reply with only its path and the count per status.
