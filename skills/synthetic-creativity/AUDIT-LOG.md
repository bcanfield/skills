# Audit log

See AUDIT.md for the process. Pre-audit line counts: SKILL.md 167, briefs 24/44/32/42, DESIGN.md 467.

## T1-Evidence

### Findings

Checked every cited claim in `DESIGN.md` against the four notes. All numbers quoted match the notes exactly (0.459 → 0.503 vs 0.738; 71–82%; 65%; 46.4% → 52.2%; 1.6–2.1×; about 5% of 4,000; 17 of 49; 35% vs 9%; about 15×). The defects were wrong section references, tags stronger than the note's own rating, and inferences presented as findings:

- **Inflated tags.** Principle 1 tagged caps/emphasis [M] (note: vendor-only); principle 2 tagged the Anthropic "forbidden default" guidance [M] (vendor-only); principle 6 tagged one-agent-first [M] (SUB rule 16: vendor-only for fit and cost) and the missing ablation was untagged (SUB rule 17: [W]); principle 7 lumped rules of differing strength as [M]/[V]; Level 0 row B tagged annotator typicality bias [S] (one group's preprint); debate rejection tagged conformity-collapses-the-pool [S] (SUB says inferred, no direct measurement); equal-length control tagged [S] (WR rule 14: mitigations are moderate); self-refinement rejection tagged [S] although WR §11 says Self-Refine gains on open-ended tasks with specific feedback.
- **Misquotes.** Principle 2 said naming a default shifts the model to an "adjacent" default; WR §1 says "a different fixed palette". Principle 3 said HC §4.4 "shows" blocking obvious answers helps; the note gives that as Beaty & Silvia's interpretation of a correlational result. Step 8 said "the human experts' top picks"; SUB §4.3 says one human reranking.
- **Wrong section references.** Verbosity and self-preference cited SUB §4.2 (they are in §4.1). Principle 1 cited LLM §1 (decoding/temperature), which does not support conditioning on inputs.
- **Inferences stated as findings, now [D].** Cross-model similarity → "reasonable proxy"; human serial-order effect → LLM lists; dual-pathway mapping; Doshi & Hauser → "a new typical" and the random-draw protection; gate premise (previously tagged both [M] and [D]).
- **Untagged claims, now sourced.** Dunbar ([W], from memory); soft criteria lowering recall (WR rule 16 [V]); judge panels, pairwise flips, self-preference, 1–10 ratings (SUB section refs added).
- **Path.** "All notes are in `docs/research/`" read as relative to the draft folder; the notes live at the repo root.

No research note was found to be wrong.

### Changes

- `DESIGN.md` Evidence/Notes: notes path clarified to the repo root; HC caveat made exact (8 references plus the Stein quotation and two details from memory).
- `DESIGN.md` Level 0 row A: tag split into [S] collapse / [M] input lever, SUB §1.3 added.
- `DESIGN.md` Level 0 row B: tag split per claim; "selection pulls toward the typical" marked [D].
- `DESIGN.md` Level 0 "why a process can work": tagged [M]; non-goals cite SUB rule 12.
- `DESIGN.md` Principle 1: LLM §1 removed; tags split per lever; caps [V].
- `DESIGN.md` Principle 2: "adjacent default" corrected to "different fixed default"; WR §5 priming added; tags corrected.
- `DESIGN.md` Principle 3: HC §4.4 restated as an interpretation; its use here [D].
- `DESIGN.md` Principles 4–7: section refs added and tags split by the note's own rating.
- `DESIGN.md` Level 2 dual pathway: [M] for the model, [D] for the mapping.
- `DESIGN.md` Step 1 evidence: Doshi & Hauser named, [S] for the finding, [D] for the gate premise.
- `DESIGN.md` Step 3′: proxy inference marked [D].
- `DESIGN.md` Step 3: verbalized sampling scoped to creative writing; Dunbar tagged [W] with HC §2.6.
- `DESIGN.md` Step 4: Si et al. plateau caveat added to "differ, don't imitate"; serial-order transfer to LLMs [D]; debate rejection split [S]/[M]; soft-criteria rejection sourced (WR rule 16 [V]).
- `DESIGN.md` Step 5: equal length tagged [S] bias / [M] fix.
- `DESIGN.md` Step 7: verbosity row SUB §4.2 → §4.1; Verga sourced to SUB §4.2, rule 9; rejected entries sourced; self-refinement rejection restated to what WR §11 and rule 13 support (entry kept).
- `DESIGN.md` Step 8: Si 17-of-49 restated as one human reranking.
- `DESIGN.md` writing-choices table: opening row [S]/[M]; WR rule 2 [S].
- `DESIGN.md` "What this cannot fix": Doshi & Hauser sourced; extension and random-draw protection [D].

### Left alone

- `SKILL.md` and briefs: no citations there, and checking their assertions against `DESIGN.md` is T2-Evidence's remit. For T2, these lean on claims this audit weakened: `SKILL.md` line 19 ("drifts toward nearby ones"; the vendor source says a different fixed default, Meincke says examples lower diversity); `briefs/generator.md` line 29 ("later ideas ... tend to be the more original", a human finding whose transfer is [D]); `SKILL.md` line 120 ("a pattern behind high-impact work", correlational [M]).
- Jansson & Smith kept at [M] although HC §8 lists "examples cause fixation" as well established: the specific "copied even when told not to" detail is one study, read at abstract level.
- Si 2025 kept at [M, one study]: the note gives no rating, and it is one large study.
- Level 2 agent count "about 11–12": the judge is dispatched twice (SKILL.md step 7), so dispatches are 12, 13 with the optional pass, more with a refill. Not an evidence claim; left for T2/T3.
- Rejected-alternatives entries and revision history: corrected citations only, nothing removed.

### Line counts after audit

`SKILL.md` 167; briefs: generator 44, judge 42, matcher 32, typical 24; `DESIGN.md` 467.

## T1-Trim

### Findings

- **Three-way duplication of the step mechanics.** Every Level 3 "Design" block in `DESIGN.md` restated its `SKILL.md` step (slots, list rules, grades, scoring, the six fields) and, for the subagent steps, the brief as well. The match grades were defined three times; the step 8 fields twice.
- **`SKILL.md` restated the briefs' placeholder lists.** Step 4 listed what each generator gets and does not get (both already in `briefs/generator.md`), then listed the omissions a third time as a "why" list. Steps 6 and 7 restated the matcher and judge inputs and the matcher's grade definitions and output fields.
- **Restatements within a file.** `SKILL.md` said the user picks in the intro and again at step 8; intro item 2 and the sealing rule both said the typical set filters only because it is independent. `DESIGN.md` principle 7 and the "How the skill text is written" table listed the same writing choices with overlapping tags; the Level 2 single-context paragraph restated `SKILL.md`'s "Without subagents" section. `briefs/typical.md` restated `SKILL.md` step 3's reason for five separate samplers.
- No sentence restated its step heading.

### Changes

- `SKILL.md` intro: item 2 cut to "samples the typical answers independently"; the filter reason stays with the sealing rule.
- `SKILL.md` step 3: dropped the restatement of the sampler's task (it is the brief's); kept the file name and the reason.
- `SKILL.md` step 4: "gets" and "does not get" lists replaced by a pointer to the brief; the "why" list now names each omitted item with its reason (one list instead of two).
- `SKILL.md` step 6: matcher inputs, grade-definition list and "records the closest" sentence replaced by one sentence; only "adjacent" keeps an inline definition because the orchestrator acts on it.
- `SKILL.md` step 7: input list collapsed into the dispatch sentence; labelling is left to the judge brief's placeholder.
- `SKILL.md` step 8: removed "The user makes the final pick" (the intro says it).
- `briefs/typical.md`: removed the header line restating why five samplers run.
- `DESIGN.md` Level 3, steps 1–8 and 3′: each "Design" block replaced by a pointer to its `SKILL.md` step (and brief), keeping only reasoning not stated there: gate mainly catches wrong-task invocations; at least 2 soft criteria so scores separate [D]; refill briefs list no clusters; the other-model judge is its own pass to avoid confounding model with order.
- `DESIGN.md` principle 7: reduced to a pointer to the writing-choices table; the table gained a "visible counts" row (WR rule 17 [M]) and the note that the done-when check comes from `writing-for-agents`, so no tag was lost.
- `DESIGN.md` Level 2: removed the single-context fallback paragraph (restates `SKILL.md`'s "Without subagents").

### Left alone

- `SKILL.md` "why" lines that also appear tagged in `DESIGN.md` (e.g. hiding the typical candidate, adjacent kept): the design deliberately keeps a *why* in the skill and the evidence in `DESIGN.md`; the `DESIGN.md` entries carry the tag, not a second copy of the instruction.
- `briefs/generator.md` and `judge.md`/`matcher.md` "Leave out" header lines: they are now the single source for brief contents; `SKILL.md` keeps only the reasons.
- "Mechanism" is defined in `SKILL.md` step 5, the generator brief and the matcher brief: each reader is a separate agent and needs it.
- `DESIGN.md` Level 0 row A and principle 1 both mention exhortation's small effect: different altitudes (problem vs principle) with different tags; T2 may merge.
- `SKILL.md` done-when lines that repeat a step's numbers (4–7 criteria, 80–120 words): they are the checkable criteria T1-Writing needs.
- Level 2 agent count "about 11–12" (flagged by T1-Evidence): a count error, not duplication; still for T2/T3.
- Rejected-alternatives entries and revision history: untouched.

### Line counts after audit

`SKILL.md` 145; briefs: generator 44, judge 42, matcher 32, typical 22; `DESIGN.md` 390.

## T1-Writing

### Findings

- **Placeholders.** Every brief placeholder had a source in prose, but none named the `SKILL.md` step that produces it. `{request}` had no filling instruction in `SKILL.md` at all. `{n}` in the generator brief was "1–4", which clashed with step 5's refill (two more generators writing `gen-<n>.md`). `{pass}` left the third (other-model) pass unnumbered.
- **Completion criteria.** Step 3's criterion did not check the slots or the random draws. Step 5's did not check the refill condition (at least 6 clusters, or the one refill run). Step 7's said "both orders" and ignored the optional third pass, and did not require a score or ruled-out mark per candidate.
- **Negations.** Most were already guardrails paired with a positive. Four led with the prohibition or stood alone: the intro's "not a single winning answer"; the sealing rule ("never goes into a generator's brief" with no positive destination); step 4's "what it must not"; step 8's floating "doesn't tell you how it will hold up". The brief headers led with "Leave out ..." lists and no positive. The typical brief's `{request}` had a triple negation ("No framing, no criteria, no conversation").
- **Frontmatter.** Correct for a user-invoked skill: `disable-model-invocation: true`, a human-facing one-line description with no trigger list, and a name that matches the folder. No change.

### Changes

- `SKILL.md` intro: the output line now says "a shortlist of several ideas, and the user makes the pick".
- `SKILL.md` sealing rule: it now names the positive destination (the matcher at step 6, which is also when you open it), followed by the guardrail.
- `SKILL.md` step 3: the typical samplers are now given "the user's request word for word", which fills `{request}`. The done-when now checks one direction per slot and the random draws for both fields.
- `SKILL.md` step 4: "what it must not" became "exactly what each generator gets".
- `SKILL.md` step 5: refill generators are numbered 5 and 6. The done-when adds "at least 6 clusters or the one refill has run".
- `SKILL.md` step 7: the done-when covers every pass run and requires a score or a ruled-out mark for each candidate.
- `SKILL.md` step 8: the floating negation became a "Why:" line tying novelty-versus-execution to the cheapest test.
- `briefs/generator.md`: placeholders cite their `frame.md` part and step; `{n}` is 1–4 or 5–6 in a refill. The header now says the brief carries these placeholders and nothing more, then lists what that leaves out.
- `briefs/judge.md`: placeholders cite steps 2, 5, 6 and 7; `{pass}` is defined as 1, 2 or 3. Same positive-first header.
- `briefs/matcher.md`: placeholders cite steps 3 and 5. Same positive-first header.
- `briefs/typical.md`: placeholders cite step 3; `{request}` is restated positively, with its reason.
- `DESIGN.md` writing-choices table: the briefs row says placeholders name their producing step. The positive-targets row records the "positive first, guardrail after" pattern.

### Left alone

- Definition contrasts ("a direction is ... not a finished idea", "mechanism ... not how it is worded", "unclear, not no", "not a rewording"): each is a guardrail directly after its positive target, against a likely default error.
- `briefs/judge.md` "Wording, polish and length are not evidence": a hard guardrail against verbosity bias, placed right after the positive "using only what its text says about how it works".
- The sealing rule still names the generator brief as a forbidden destination. This is the design's hardest guardrail, so it is kept, now after its positive.
- The "Without subagents" section has no done-when. It modifies steps 1–8, which carry their own criteria.
- `{folder}` in every brief: filled by the intro's "Create a working folder" instruction, which is not a numbered step.
- Generator brief line 29 ("later ideas ... more original") and other claims flagged for T2-Evidence: not in this audit's remit.
- Level 2 agent count: still for T2/T3.

### Line counts after audit

`SKILL.md` 145; briefs: generator 44, judge 42, matcher 32, typical 22; `DESIGN.md` 390.

## T2-Evidence

### Findings

Traced every assertion, *why* line and number in `SKILL.md` and the four briefs to `DESIGN.md`. Counts (4–7 criteria, 8 directions, 15 fields, 5 samplers, 12 ideas, 80–120 words, 3–5 shortlisted) are covered by `DESIGN.md`'s blanket "every count is [D]". Most *why* lines traced cleanly. Ten did not:

- **Stated beyond the evidence.**
  - `SKILL.md` sealing rule: "drifts toward nearby ones". The sources say example ideas lower diversity (Meincke, SUB §1.3 [M]) and that naming a forbidden item can prime it (WR §5 [M]).
  - Step 5: equal length "removes" the length preference; `DESIGN.md` tags length control as a moderate fix [M].
  - Step 6: "a pattern behind high-impact work" implies causation; Uzzi is correlational [M].
  - Step 3: "People apply a *distant* analogy mainly when told to"; Gick & Holyoak concerns an analogue just read, not distance.
- **[D] inferences stated as findings.**
  - Step 3: probabilities "expose the less obvious" directions (verbalized sampling on directions is [D]).
  - Step 4: the category noun "pulls ideas toward the typical example" (Ward is human [M]; the LLM transfer was untagged and is [D]).
  - Step 6: the matcher "gives a cleaner call" and the orchestrator "is anchored" ([D]).
  - Step 7: the hidden typical candidate "gives an honest bar" ([D]).
  - `briefs/generator.md`: "later ideas in a list like this tend to be the more original" (human [S]; LLM transfer [D], flagged by T1-Evidence); "12 is enough to get past the obvious ideas" (the cap is [D]).
- **Inaccurate.** Step 2: "Every later stage is judged against these criteria". Steps 3 and 6 do not use them.
- **Unsourced in `DESIGN.md`.** The fresh-context rule's "some harnesses fork by default" comes from the repo `CLAUDE.md`, and fork inheritance from SUB §6 [V]; neither was recorded.

No research note was found to be wrong.

### Changes

- `SKILL.md` sealing rule: the drift claim was replaced with the sourced pair: examples reduce variety, and an avoid list can prime what it names.
- `SKILL.md` step 2: the criteria are now said to be used by "generation and judging", not "every later stage".
- `SKILL.md` step 3 why: verbalized sampling on directions is now called a design bet; the analogy line is restated to match Gick & Holyoak.
- `SKILL.md` step 4 why: the category-noun effect is now attributed to people, with the generator transfer stated as an assumption; the soft-criteria reason now matches WR rule 16 (filtering lowers recall).
- `SKILL.md` step 5 why: "removes" became "reduces"; "keeps your rewrite out" was softened to "as far as possible", because the candidate may be trimmed or expanded.
- `SKILL.md` step 6: the Uzzi line is restated as a correlation; the matcher rationale is hedged ("likely anchored") and rests on what is true by construction.
- `SKILL.md` step 7: the hidden typical candidate is described by what it does (scored blind, as the bar) rather than "honest bar".
- `briefs/generator.md`: the serial-order reason is attributed to human brainstorming; the 12 cap is stated as a chosen cap.
- `DESIGN.md` Level 2: the agent count was corrected to 12 dispatches (13 with the other-model pass, +2 with a refill), which resolves the item T1 handed forward. A fresh-context rationale was added (SUB §6 [V]; fork-by-default marked as the repo convention).
- `DESIGN.md` step 2 table: Ward's transfer to LLM generators marked [D], with a pointer to validation condition 4.
- `DESIGN.md` step 6: the Uzzi entry is marked correlational.
- `DESIGN.md` step 7: the hidden-typical [D] entry now matches the new wording.
- `DESIGN.md` writing table: added rows for the copyable checklist (WR rule 3 [V]) and for the convention that *why* lines label human findings and design bets.

### Left alone

- The intro's "other models give nearly the same one" and "moves this only a little": these trace to Level 0 row A ([S] collapse, [M] exhortation).
- Step 7 judge-bias list: this traces to the step 7 evidence table ([S]; familiarity [M]). Folding [M] into one sentence with [S] claims is acceptable because the sentence only motivates debiasing.
- Step 8 "ideas judged more novel can lose that edge once carried out": already hedged ("can"), and it traces to Si 2025 [M].
- Step 1 gate examples (facts, conventions): instructions, not assertions; the gate premise is [D] in `DESIGN.md`.
- The judge and matcher briefs: definitions and instructions only, with no factual claims.
- **For T2-Trim/T3:** step 5 says to keep a cluster's original text, then "trimmed or expanded to 80–120 words". Expanding is a rewrite, which is in tension with keeping the orchestrator's wording out. The rationale is now worded to match, but the instruction itself may need a decision (for example, trim only, and allow under-length text).
- **For T2-Trim:** the new hedges add a few words to the sealing rule and to steps 3 and 4. Shorten them if the label survives; drop a *why* line entirely only if its instruction stands without it.

### Line counts after audit

`SKILL.md` 145; briefs: generator 44, judge 42, matcher 32, typical 22; `DESIGN.md` 392.

## T2-Trim

### Findings

- **Length.** Post-T1 baseline (`SKILL.md` 145 + briefs 140 = 285 lines; about 2,600 words). After this audit: 228 lines (−20%) and 2,105 words (about −19 to −20%). The cut came from no-op *why* lines, restated roles and merged short lines. No step or subagent was removed.
- **No-op sentences removed** (each restated something a step, done-when or brief already forces): the intro's three-item overview (the checklist and steps carry it); "Draw the criteria from the request…" (default behaviour); step 2's "an error here carries through the run" (the confirmation is already mandatory); step 3's "different inputs overlap little" and the Gick & Holyoak line (the done-when and the slot wording already force distinct directions and an explicit transfer); step 5's "most raw ideas are near-duplicates" (clustering is mandated); step 6's inline *adjacent* definition (the orchestrator does not grade; the matcher brief defines it); step 8's *why* for the cheapest test (the done-when requires the field); "some harnesses fork by default" (the rule itself now says "not a fork"; the reason stays in `DESIGN.md` Level 2); the generator's "You are exploring one region…" and "a cap chosen to…"; the judge's and matcher's role openers; the judge's separate "Answer every criterion…" line (merged into the instruction).
- **Fields.**
  - Matcher `Shared:` was used by nothing downstream; step 8's "Departs from" uses `Closest` and `Differs`. Removed.
  - Generator reply "number of ideas written" was never read (step 4's done-when checks the files). Now "done".
  - All other fields are used: generator `Mechanism` (pooling, matcher), `Meets requirements` (judge's candidate text), typical `<name>: <how>` (matcher), judge quote (evidence-before-verdict, WR rule 14) and `Failure mode` (step 8 Risk), step 8's six fields (the user).
- **Steps and subagents: what removal loses.**
  - *Gate:* runs on tasks where the typical answer is right, at about 15× cost ([V], SUB §6). Kept.
  - *Frame:* no fixed criteria for judging, and the category noun reaches generators (Ward [M], transfer [D]; WR rule 15 checklists [M]). Kept.
  - *Typical samplers (5):* no independent reference; orchestrator-written sets anchor the directions, and a single list of 10 drifts (SUB §1.1–1.2 [S]). Kept.
  - *Directions:* generators share an input, which buys duplicates (SUB rule 1 [S]). Kept.
  - *Generator subagents (4):* `DESIGN.md` principle 6 records that no study shows 4 agents beat 1 at equal tokens [W]. Kept, because only a separate context can withhold the original wording and soft criteria the orchestrator already holds (SUB rule 2 [M] for keeping the parent's material out of fresh-context briefs; WR rule 16 [V]). The single-agent ablation remains the test.
  - *Pool:* near-duplicates reach the judge (SUB rule 8 [S]). Kept.
  - *Matcher subagent:* the orchestrator would grade typicality after clustering. The anchoring argument is [D]. Kept because the alternative, the orchestrator's own novelty sense, is what LLM §2b/SUB §4.4 [S] show is unreliable; the matcher narrows the task to concrete mechanism comparison, and it costs one cheap dispatch. It is ablation 3 in the validation plan. **Flag for T3-Trim:** this is the step whose separate-agent status rests most on [D].
  - *Judge (2 passes):* position bias goes uncontrolled (SUB §4.1 [S]). Kept. *Third pass:* optional, and the panel evidence is [M] (Verga). Kept as optional.
  - *Present:* the user gets no test or neighbours (LLM §4 [M]; SUB rules 12–13). Kept.

### Changes

- `SKILL.md` intro: the overview list was cut; the lever and the output were merged into one paragraph.
- `SKILL.md` sealing and fresh-context rules: each compressed to one sentence plus its reason.
- `SKILL.md` step 1: the example clause folded into the condition.
- `SKILL.md` step 2: criteria definitions merged into one item; the "draw from" sentence and the *why* were dropped.
- `SKILL.md` step 3: "start both together" folded into the typical-set line; the direction definition moved into the list item; the remote-analogy sub-steps were merged; the *why* was reduced to the random-draw reason.
- `SKILL.md` step 4: the three-omission *why* became one sentence; the pointer to the brief was dropped.
- `SKILL.md` step 5 (**orchestrator decision**): pooling copies each cluster's strongest original idea verbatim and never rewrites, trims or expands it. The done-when now checks "copied verbatim from a generator file". The refill was folded into one item.
- `SKILL.md` step 6: the inline *adjacent* definition was dropped, and the *why* shortened.
- `SKILL.md` steps 7 and 8, and "Without subagents": the wording was tightened, and the step 8 *why* dropped.
- `briefs/generator.md` (**orchestrator decision**): each idea's description plus "Meets requirements" lines must be 80–120 words. Three frame placeholders merged into one line; role line folded into the direction line; the cap rationale dropped; reply is now "done".
- `briefs/judge.md`: role line dropped; the per-candidate list became one instruction paragraph; the format shows one line per criterion.
- `briefs/matcher.md`: the `Shared:` field was removed, and the role line dropped.
- `briefs/typical.md`: the request intro and the separate format block were merged into one line.
- `DESIGN.md` step 5: the job reads "wording" rather than "rewrite". Added the one-line reason that equal length is enforced in the generators, so the orchestrator's text never reaches the judge [D].
- `DESIGN.md` Level 2 diagram: the pool box reads "best original idea, verbatim".
- `DESIGN.md` revision history: an entry was appended for this audit (nothing removed).

### Left alone

- `DESIGN.md` rationale for cut *why* lines (Gick & Holyoak, distinct briefs, deduplication, user confirmation, cheapest test, fork-by-default): the decisions they justify remain in the skill. Only the in-skill restatement was cut.
- Step 8's six fields and the step 2 done-when: both long, but every clause is checked or used.
- The "Without subagents" section: it is the only fallback route.
- T2-Evidence's hedges: these were shortened, not removed, where the label carries an evidence boundary ("in human brainstorming", "assumed true of generators too", "a design bet").
- Structure, co-location and leading words: these are T2-Writing's remit.
- **Risk to weigh:** a generator may miss the 80–120-word range, and pooling now has no way to fix it. A far-off-length candidate goes to the judge as written. If that proves common, the fix belongs in the generator brief, not in pooling.

### Line counts after audit

`SKILL.md` 119; briefs: generator 38, judge 29, matcher 30, typical 12; `DESIGN.md` 394.

## T2-Writing

### Findings

- **Information hierarchy.** "Without subagents" is reference only one branch needs, and it already sat at the end of the file. But nothing pointed to it, and it changes steps 3, 4 and 7, so an agent without subagents would find it only after step 7. Branch-only material elsewhere (the refill, the web search, the third judge pass) is one line each and stays inline.
- **Co-location.**
  - Step 7's *why* (judge biases) was separated from the dispatch rules it explains (random order, reversal, blind typical candidate) by the scoring block.
  - In `DESIGN.md`, the equal-length evidence sat under step 5 (Pool). Since T2-Trim, the rule lives in the generator brief (step 4).
- **Leading words.** These were already consistent across the files: *typical set*, *direction*, *mechanism*, *saturation*, *hard*/*soft*, *adjacent*, *candidate*, *pass*, *ruled out*. The matcher brief calls the typical answers "reference answers". This is deliberate: it is the matcher's own frame, and the grade names still carry *typical*. No restated triad was found that a single word would retire.
- **Completion criteria (demand).**
  - Step 3 did not check the list of 8 directions with probabilities, although slots A/B and the refill depend on it. It also did not check that the 15 fields were written down before the draw.
  - Step 5's "every idea belongs to a cluster" could not be checked because nothing recorded membership.
  - Step 7's "every pass you ran" was satisfied by running a single pass.
  - Step 8's "the list is complete" had no stated scope.
- **Premature completion.**
  - Step 5 is the main risk. Clustering about 48 ideas is tedious. The 6-cluster threshold also tempts the agent to split one mechanism into several clusters, which avoids the refill. The criterion now names that move.
  - Step 7: step 8 pulls toward skipping the reversed pass. The criterion now names passes 1 and 2.

### Changes

- `SKILL.md` opening: pointer to "Without subagents", to be read before step 1 because it changes steps 3, 4 and 7.
- `SKILL.md` step 3: the done-when now also requires all 8 directions with their probabilities, and fields drawn from a list of 15 written before the draw.
- `SKILL.md` step 5: pooling writes `pool.md`, where each cluster has a name, a mechanism, `gen-<n>.<number>` members and the verbatim candidate. The done-when now requires each idea to sit under exactly one cluster and no two clusters to share a mechanism.
- `SKILL.md` step 7: the *why* moved directly after the dispatch paragraph. The done-when now requires a verdict on every criterion from passes 1 and 2, and from pass 3 if it was run.
- `SKILL.md` step 8: "Everything else" covers every other *judged candidate*. The done-when checks each of those has its line.
- `SKILL.md` "Without subagents": now says "Run steps 1–8".
- `briefs/matcher.md`, `briefs/judge.md`: `{clusters}` and `{candidates}` are now sourced from `pool.md`.
- `DESIGN.md` step 4: the equal-length evidence moved here from step 5, merged with the "lives in the generator brief" bullet. Step 5 gained the `pool.md` rationale [D].
- `DESIGN.md` writing table: the leading-words row was extended. A new row records the pointer to the fallback branch.
- `DESIGN.md` revision history: entry appended.

### Left alone

- "Without subagents" stays in `SKILL.md`, behind the new pointer, rather than moving to its own file. A separate file would sit outside the audited scope (`SKILL.md`, `briefs/*`, `DESIGN.md`), and the section is only 7 lines.
- Step 8's six-field list and step 7's scoring rules: every run needs them, so they stay in-file.
- **For T3-Writing (dry-run gaps, not structure):**
  - Step 6 does not say what to do when no cluster is graded typical. In that case there is no typical candidate for steps 7 and 8.
  - Step 3 does not say whether the grounded-import field is drawn from the same list of 15, or what happens if the draw repeats the first field.
  - Step 4's done-when does not check the 80–120-word range. T2-Trim flagged this.

### Line counts after audit

`SKILL.md` 119; briefs: generator 38, judge 29, matcher 30, typical 12; `DESIGN.md` 396.

## T3-Evidence

### Findings

Picked the claims whose falsity would change a step, and opened each primary source (arXiv abstract/HTML/PDF, journal abstract via DOI, vendor page). Nothing was marked verified from memory.

| # | Claim (step it drives) | Primary source opened | Verdict |
|---|---|---|---|
| 1 | "Be creative" barely moves diversity: AUT 0.459 → 0.503 vs humans 0.738 (intro; principle 1) | Wenger & Kenett, arXiv 2501.19361 HTML | **Verified.** Prompt was "You are a creative assistant…". 22 models of 2024 vintage (GPT-4o, Llama 3.x, Phi 3, Mistral, Gemini 1.5); the transfer to current models is untested. |
| 2 | Different models give the same answers, 71–82% similar; 79% within-model >0.8 (typical-set proxy, step 3) | Jiang et al., arXiv 2510.22954 HTML §3 | **Verified.** NeurIPS 2025 D&B oral. |
| 3 | In-context regeneration is the most effective lever; "be unique"/paraphrase marginal; GPT-4o 2.88 of 10 (generator brief) | NoveltyBench, arXiv 2504.05228 HTML | **Verified.** Regeneration tested on Claude-3 Opus, GPT-4o and Gemini 2.0 Pro, 100-prompt subset. |
| 4 | Example ideas lower diversity (sealing rule, principle 2) | Meincke et al., arXiv 2402.01727 PDF, Table 2 | **Weakened.** Seeded pool 0.403 vs base 0.377: small, no significance test, GPT-4 only, one domain, authors warn of statistical noise. Now [W]. |
| 5 | Different strategies give pools that overlap little; separate sessions plus selection did not help (step 3, principle 6) | Same PDF, Fig. 4 and conclusion; hybrid 0.393 | **Verified** (first 50 ideas per strategy; authors recommend combining strategies). |
| 6 | Verbalized sampling 1.6–2.1× diversity (step 3 directions) | arXiv 2510.01171 abstract | **Verified.** Creative writing only, as `DESIGN.md` already says. |
| 7 | Position bias: GPT-4 consistent 65% under swap (step 7 two passes) | Zheng et al., arXiv 2306.05685 HTML Table 2 | **Verified.** It favours the first position (30% vs 5%). 2023 judges. |
| 8 | Verbosity and self-preference bias [S] (step 7, length cap) | Zheng Table 3 and §self-enhancement; Panickssery arXiv 2404.13076; Wataoka arXiv 2410.21819 | **Weakened to [M].** GPT-4 failed the padding attack only 8.7% of the time. Zheng found +10%/+25% self-win but wrote that they "cannot determine" whether the bias exists. Self-preference rests on Panickssery (GPT-4, Llama 2) and Wataoka (GPT-4). |
| 9 | LLM novelty judgement near chance: 53.3% vs 56.1% (matcher instead of novelty judging) | Si et al., arXiv 2409.04109 HTML Table 11; Chakrabarty arXiv 2309.14556 | **Verified, with a caveat added.** Expert reviewers agree with each other only 56.1%, so novelty is hard for humans too. |
| 10 | ~5% unique of 4,000 even with prior titles in the prompt (generator cap, refill) | Si et al. 2024 HTML | **Verified.** |
| 11 | One human reranking: 17 of 49 overlap (step 8 one-line list) | Si et al. 2024 HTML | **Verified, made exact.** The reranker was the first author. |
| 12 | Novelty judged at the idea stage did not survive execution (step 8 cheapest test) | Si et al. 2025, arXiv 2506.20803 | **Verified.** 43 experts; drops significant on all metrics, rankings flipped on several. |
| 13 | Yes/no checklists: 46.4% → 52.2% exact agreement (step 2 criteria) | Cook et al., arXiv 2410.03608 | **Verified.** |
| 14 | Abstract framing beats a category label (step 2 function, step 4 omission) | Ward 1994 abstract (doi:10.1006/cogp.1994.1010); Ward, Patterson & Sifonis 2004 abstract (doi:10.1207/s15326934crj1601_1) | **Re-sourced.** The 1994 abstract shows exemplar anchoring and that "instructions and task constraints can lead to greater use of broader knowledge frameworks", but it does not show higher originality. The 2004 paper does: abstract instructions "led to more novel creations". Kept at [M] with the correct citation. |
| 15 | Analogy transfer needs a hint (remote-analogy slot) | Gick & Holyoak 1980 abstract (doi:10.1016/0010-0285(80)90013-4) | **Verified,** and stronger than stated: the analogue came from "a semantically distant domain". |
| 16 | Design fixation; "copied even when told not to" (principle 2) | Jansson & Smith 1991 abstract | **Weakened.** Fixation is confirmed. The "even when told not to" detail is not in the abstract and could not be checked. |
| 17 | Conventional base plus atypical intrusion (grounded import, adjacent grade) | Uzzi et al. 2013 abstract (Science) | **Verified.** "Twice as likely" to be highly cited; correlational. |
| 18 | Serial-order effect (generator "keep going") | Beaty & Silvia 2012 author PDF | **Verified** ("one of the oldest and most robust findings"; n = 133). The transfer to LLMs stays [D]. |
| 19 | Aligned models make poor random choices (shell draw) | West & Potts, arXiv 2505.00047 | **Verified** (they prefer "7"). |
| 20 | Vendor: ~15× tokens (gate); a generic negative gives "a different fixed palette"; propose 4 directions; separate finding from filtering | Anthropic multi-agent post; Opus 4.8 prompting page | **Verified** verbatim. Still [V]. |

Also verified in passing: Doshi & Hauser (PMC11244532: individually more creative, collectively more similar); Ahmed IFG (arXiv 2506.09659: higher diversity at kept quality, no numbers in the abstract).

**Research-note issues** (notes left unchanged):
- HC §2.4 attributes the abstract-framing result to Ward 1994. It belongs to Ward, Patterson & Sifonis 2004, which the note does not cite.
- HC §5's "even when told not to" for Jansson & Smith is not in the abstract.
- SUB §1.3 and its rule 2 present Meincke's seeding effect without noting how small it is or that it was not significance-tested.
- SUB rule 9 rates self-preference [Strong], although Zheng et al. call their own result inconclusive.

### Changes

- `SKILL.md` sealing rule: "examples, which reduce variety" became "examples, which tend to get copied". The copying claim is [S] (WR rule 9, plus fixation), while the variety claim is [W].
- `DESIGN.md` Level 0 row B: position bias [S]; length and self-preference [M].
- `DESIGN.md` principle 2: reasons reordered and re-tagged. Example copying is [S] with the Jansson & Smith detail flagged as unchecked; Meincke seeding is [W] with its numbers; the independence argument is labelled as carrying most of the weight [D].
- `DESIGN.md` principle 4: the bias tags were split (position [S]; verbosity, self-preference and familiarity [M]).
- `DESIGN.md` step 2 table: Ward row re-sourced to Ward 1994 (anchoring) plus Ward, Patterson & Sifonis 2004 (abstract framing → novelty).
- `DESIGN.md` step 3: distinct-briefs scope added (Fig. 4, GPT-4, one domain); Gick & Holyoak notes the distant-domain analogue.
- `DESIGN.md` step 4: "differ, don't imitate" split into [M]/[W]; equal-length bias tag lowered to [M].
- `DESIGN.md` step 7 table: verbosity and self-preference are separate [M] rows with reasons. The near-chance row now gives the 56.1% human baseline. A note dates the bias evidence to 2023–2024 judges. The self-judging rejection was re-tagged [M].
- `DESIGN.md` step 8: Si's reranking attributed to one human (the first author).
- `DESIGN.md` revision history: T3-Evidence entry appended.

### Left alone

- No step, brief or count changed. Every weakened claim either had a second support (sealing: independence plus copying; judge passes: position bias [S]) or drives a cheap safeguard, so the downgrade does not justify removing a step.
- Step 7's *why* ("favour … longer text … their own style") stays. It motivates cheap debiasing, and the claims are [M], not refuted.
- The intro's "changing what each generator works from moves it a lot": supported by claims 3, 5 and 6 at [M]. Not changed.
- Old-model caveat: most judge and diversity results use 2023–2024 models. Only the judge note was added; the validation plan (WR rule 20) already covers re-testing on current models.
- Wording and length of new `DESIGN.md` text: left for T3-Trim and T3-Writing.

### Line counts after audit

`SKILL.md` 119; briefs: generator 38, judge 29, matcher 30, typical 12; `DESIGN.md` 400.

## T3-Trim

### Findings

Simulated removal of every step, subagent, brief and output field. For each: the strongest case for deleting it, and why that case fails (or doesn't).

- **Steps and subagents.**
  - *1 Gate.* Case: the skill is user-invoked, so the user has already judged the task. Fails on a concrete failure: invoked on a convention or naming-by-standard request, the run spends about 15× tokens ([V], SUB §6) to push away from an answer that was right. Kept (3 lines).
  - *2 Frame.* Case: none survives. Every part has a consumer: criteria → judge; function, structure, context → generator; structure → the remote-analogy direction. User confirmation guards the one input every later stage inherits. Kept.
  - *3 Typical set (5 samplers).* Case: the orchestrator could write the typical set. Fails on evidence: it would not be independent, and it would anchor the directions (3′ rejected entries; SUB §1.1–1.2 [S]). Kept.
  - *3 Directions, 8 with probabilities.* Case: the probabilities are a [D] bet. Fails: they are what makes slots A/B and the refill selectable and checkable. Without them, "low-probability" is the orchestrator's unrecorded taste. Kept.
  - *4 Generators (4 subagents).* Case: no study shows 4 beat 1 at equal tokens ([W]). Fails, as T2-Trim found: only a separate context can withhold the wording and soft criteria the orchestrator already holds. Ablation condition 2 remains the decisive test. Kept.
  - *5 Pool.* Case: none. Near-duplicates reach the judge without it (SUB rule 8 [S]). Kept.
  - *6 Matcher subagent* (handed forward by T2-Trim). Strongest case: the anchoring argument is [D]. And T2-Trim's defence ("the alternative is the orchestrator's own novelty sense", LLM §2b/SUB §4.4) conflates task and agent. The narrowing to mechanism-vs-reference comparison comes from the *task*, and the orchestrator could run the same comparison, opening the typical set at step 6 as it already does. On that defence alone, the deletion case wins. It fails on a different concrete failure: the orchestrator chose directions *as* low-probability and wrote every cluster's mechanism line, so it grades its own pipeline. The expected error is grading a cluster distinct because it came from a "low-probability" or "remote analogy" direction, which inflates the shortlist with typical ideas. This is principle 4 (agents that did not generate) applied by analogy to self-preference [M]; the application is [D]. Cost: one dispatch carrying mechanism lines only. **Kept**, with the justification rewritten in `SKILL.md` and `DESIGN.md`. If ablation 3 shows no difference, delete it.
  - *7 Judge, pass 2.* Case: cost. Fails on evidence: position bias [S] (65% swap consistency). *Pass 3:* optional; the only mitigation for Claude judging Claude. Kept, one sentence.
  - *8 Present.* Case: none. The user needs the test and the neighbours (LLM §4 [M]; SUB rules 12–13). Kept.
  - *Without subagents.* The only fallback route. Kept.
  - *Checklist.* Case: the steps are numbered and each has a done-when. Fails, weakly: [V] (WR rule 3), and across about 12 dispatches and their waits, losing your place is a concrete failure. Kept (4 lines).
- **Fields.**
  - Generator `Mechanism` (pool, matcher) and `Meets requirements` (judge text): kept. The deletion case for the second is that the judge may quote the generator's self-assessment as evidence. It fails if the line says *how* the idea meets each requirement. **For T3-Writing:** consider "<one line per hard requirement: how the idea meets it>".
  - Saturation note: step 4's done-when reads it. Kept.
  - Matcher `Closest` and `Differs`: step 8 "Departs from". Kept.
  - Judge quote: evidence before verdict, WR rule 14 [M]. `Failure mode` feeds step 8 Risk. Kept.
  - Step 7 tie-break: averaged small integers tie often. Kept.
  - Step 8's six fields: each is read by the user. *Criteria* carries the "unclear" flags that step 7 promises the user. Kept.
- **No-op sentences deleted.**
  - Generator brief: "Keep going past the first few…". The 12-idea quota and the objective saturation rule already set the depth.
  - `SKILL.md` step 3: "Why separate calls…". The 5-subagent instruction, the brief's one-line format and the five-file done-when already force it; `DESIGN.md` 3′ keeps the reason.

### Changes

- `SKILL.md` step 3: dropped the separate-calls *why*. The "**Directions.**" label and the numbered list became one lead sentence plus a slot list. The random-draw *why* moved into the remote-analogy bullet it explains.
- `SKILL.md` steps 4, 6 and 7: each *why* merged into its dispatch paragraph. Step 6's *why* was rewritten from "likely anchored" to "grading your own work".
- `briefs/generator.md`: the four frame placeholders now sit in one bullet. The header labels became a list. The "keep going" line was cut. The stop rule joined the instruction paragraph, and the saturation-note instruction joined the write instruction.
- `DESIGN.md`:
  - The level-by-level overview became one sentence.
  - Removed the "you are incapable" aside from Level 0 (the writing table keeps it), principle 7 (a bare pointer), the Level 2 role table (it restated the dispatch count), and the five "Design. As in `SKILL.md`…" lines that carried nothing else.
  - Step 4's serial-order line now justifies the quota.
  - Step 6 has a new "Why a separate agent" entry.
  - Revision history: entry appended.

### Left alone

- Budget met without deleting any step, subagent or field. No budget exceptions.
- `SKILL.md` step 6: "Adjacent clusters stay: high-impact work…". Case: steps 7 and 8 already route adjacent candidates. Kept because the default for an agent chasing "outside the typical" is to drop ideas built on a typical base. The *why* is what blocks that.
- `SKILL.md` step 4's omission *why* and the generator brief's "nothing more" line: these look like duplicates, but one gives the reasons and the other the full list (it adds other directions and the typical set). Both are kept.
- `DESIGN.md`: evidence tables, rejected alternatives, "What this cannot fix", the validation plan and history are untouched, apart from the step 6 entry. The "Job." lines and the step 5 clustering limitation are kept: each frames or bounds a decision.
- **For T3-Writing (dry-run, not trim):**
  - The no-shell draw uses the request's third word for both fields, so the two fields always repeat. Flagged by T2-Writing.
  - "Without subagents" says nothing about step 6, so who grades is unstated.
  - The brief headers above `---` are presumably not sent to the subagent, but `SKILL.md` never says so.
  - Step 6 does not say what happens when no cluster is graded typical. Flagged by T2-Writing.

### Line counts after audit

`SKILL.md` 109; briefs: generator 30, judge 29, matcher 30, typical 12; `DESIGN.md` 376.

## T3-Writing

### Findings

**Line classification.** I classified every line of `SKILL.md` and the four briefs as step, completion criterion, in-file reference, pointer or no-op.
- No line was a pure no-op. T2-Trim and T3-Trim had already cut those.
- The lines nearest to no-ops, kept below, are the intro paragraph, step 4's omission *why* and step 6's adjacent *why*.
- Each brief header (above `---`) is reference for the orchestrator. Each body is the subagent's steps plus its own done-check (the file plus "done").

**Dry-run** on "Suggest a name for a weekly newsletter about urban beekeeping". These are the points where I had to guess:
1. **What a subagent receives.** It was unclear whether the brief header above `---` goes to the subagent, or only the body. (T3-Trim)
2. **Category noun.** Here it could be "name" or "newsletter". The definition was "product or category noun", with only the bike-rack example to go on.
3. **Empty context.** The request states no audience or tone, so step 2's Context had no stated value.
4. **Second random field.** It was not said whether it comes from the same list. The no-shell rule reused the third word, so the two fields always repeated. (T2-Writing, T3-Trim)
5. **What pooling copies.** In a naming request the name sits in the entry's `## <number>. <short name>` heading. "Copy its strongest original idea … with its Meets requirements lines" could drop that heading, and with it the actual name.
6. **Off-length entries.** Nothing handled a write-up outside 80–120 words: step 4 doesn't check it and step 5 can't fix it. (T2-Trim, T2-Writing)
7. **Refill directions.** "Two unused directions" did not say which two.
8. **No typical cluster.** Then there is no typical candidate, and steps 7 and 8 lose their bar. This is likely when every direction is low-probability. (T2-Writing, T3-Trim)
9. **Judge labels.** It was unclear whether pass 2 keeps pass 1's labels. Averaging scores across passes needs the same labels. Pass 3's order was also unstated.
10. **Ruled-out typical candidate.** If the typical candidate is ruled out, it has no score. Step 7's and step 8's done-when lines ("score is known/reported") could then never be met.
11. **Shortlist size.** "3–5" gave no rule for choosing a size, and nothing for when fewer than 3 pass.
12. **Fallback route.** "Without subagents" did not say who does the step 6 grading. (T3-Trim)
13. **Generator self-assessment.** "Meets requirements: <one line per hard requirement>" invites a bare "yes", which the judge would then quote as evidence. (T3-Trim)

### Changes

- `SKILL.md` intro:
  - Subagents get only the text below `---`, with placeholders filled from the sources the header names (fixes 1).
  - The pointer now says the fallback changes steps 3, 4, 6 and 7.
- `SKILL.md` step 2:
  - Category noun defined as "the word naming the kind of thing asked about" (fixes 2).
  - Context falls back to "none stated" (fixes 3).
- `SKILL.md` step 3: the grounded-import field comes from the same list; without a shell it uses the fourth word; a repeat takes the next field down (fixes 4).
- `SKILL.md` step 5:
  - The candidate is the strongest idea against `frame.md`'s criteria, preferring entries within 80–120 words. Its whole entry (name, mechanism, description, Meets requirements) is copied verbatim, minus its number (fixes 5 and 6).
  - The refill uses the two lowest-probability unused directions (fixes 7).
- `SKILL.md` step 6: if no cluster is typical, the orchestrator writes up the typical answer that most clusters named as closest, in generator format at 80–120 words, and discloses at step 8 that it did (fixes 8).
- `SKILL.md` step 7:
  - All passes use the same random-letter labels: pass 2 reverses the order, and pass 3 uses a new random order (fixes 9).
  - The done-when now requires a score or a ruled-out mark, including for the typical candidate (fixes 10).
- `SKILL.md` step 8:
  - The shortlist is the top 5 that passed the hard criteria, or all of them if fewer (fixes 11).
  - The typical candidate is reported with its score or its ruled-out mark. "Outscored the new ideas" is now "outscored the top shortlisted idea".
  - The done-when says "result" rather than "score".
- `SKILL.md` "Without subagents": item 3 now covers matching as well as judging (fixes 12).
- `briefs/generator.md`: the Meets requirements line now reads "<one line per hard requirement: how the idea meets it>" (fixes 13).
- `briefs/judge.md`: the `{candidates}` labels are the same in every pass.
- `DESIGN.md`:
  - Step 3 records the draw-without-repeat rule [D].
  - Step 5 says why the whole entry is copied and why in-range entries are preferred [D].
  - Step 6 has a new "No typical cluster" entry [D] explaining the write-up and its disclosure.
  - The writing table's fallback row now lists steps 3, 4, 6 and 7.
  - Revision history: entry appended.

### Final consistency check

- **Step numbers.** `SKILL.md` steps 1–8, the brief headers (judge 2/5/6/7, matcher 3/5, generator 2/3/5, typical 3) and the `DESIGN.md` phases all agree.
- **File names.** `frame.md`, `typical-<k>.md`, `gen-<n>.md`, `pool.md`, `match.md` and `judge-<pass>.md` are used consistently.
- **Placeholders.** Every placeholder has a named source.
- **Leading words.** These are unchanged and consistent: *typical set*, *direction*, *mechanism*, *saturation*, *hard*/*soft*, *adjacent*, *candidate*, *pass*.

### Left alone

- **Kept as reference, not no-ops:**
  - The intro paragraph. It sets the lever that motivates steps 3–4.
  - Step 4's omission *why*. It stops the orchestrator from adding the "helpful" original wording.
  - Step 6's adjacent *why*. It stops ideas with a conventional base from being dropped.
- **Trade-off in the step 6 fallback.** The orchestrator's own wording reaches the judge, for the bar only. The orchestrator also has an interest in a weak bar, which is why the rule asks for "as strongly as you can" and requires disclosure. The alternatives were rejected:
  - A generator dispatched toward the conventional approach costs a full 12-idea dispatch.
  - Skipping the bar would remove it in what is probably the common case.
- **Step 5 wording.** The line "your wording never reaches the judge" was kept: it is true of cluster candidates. The fallback is stated where it happens, at step 6.
- **Shortlist size.** The range 3–5 became a fixed 5, which falls inside the old range. `DESIGN.md` carries no rationale for the range, so nothing there changed.
- **Gate fit.** In the dry-run, the gate passes for naming: the typical names ("The Urban Hive", "Buzz") are generic and likely already taken. The gate wording itself needed no change.
- **Zero hard criteria.** Step 2 allows a frame with no hard criteria, which leaves `{hard_criteria}` empty. This did not occur in the dry-run, so I left it.

### Line counts after audit

`SKILL.md` 109; briefs: generator 30, judge 29, matcher 30, typical 12; `DESIGN.md` 378.
