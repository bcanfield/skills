# Fresh ideas: design

`SKILL.md` carries the steps; this file carries the reasoning and the evidence, from the problem (Level 0) through principles and architecture to each phase (Level 3).

## Evidence

### Notes

All notes are in this folder (`docs/fresh-ideas/`), next to this file:

| Tag | Note | Caveat |
|---|---|---|
| **HC** | `2026-11-30-human-creativity.md` | Mostly checked at abstract level. Eight classic references (including Gentner 1983, Hayes 1989, Dunbar 1997), the Stein 1953 quotation and two study details were cited from memory. |
| **LLM** | `2026-11-30-llm-creativity-limits.md` | — |
| **SUB** | `2026-12-01-subagents-for-ideation.md` | — |
| **WR** | `2026-12-01-writing-for-llms.md` | — |

### Strength tags

| Tag | Meaning |
|---|---|
| **[S]** | Strong: replicated, or several independent sources. |
| **[M]** | Moderate. |
| **[W]** | Weak. |
| **[V]** | Vendor guidance only. |
| **[D]** | Design inference: my reasoning from the evidence, not a tested result. Every count in this design is [D] unless marked otherwise. |

---

## Level 0: what problem are we solving?

The research describes three distinct failures. A process that fixes only the first still fails.

| # | Failure | Evidence |
|---|---|---|
| A | **Generation collapses to the mode.** An aligned model's answers to an open prompt fall into a few typical clusters. Different models land on the *same* clusters. Telling the model to "be creative" has only a small effect (AUT variability 0.459 → 0.503, against 0.738 for humans). Changing the input does far more. | LLM §1–3, §6. [S] for the collapse within and across models; [M] for the input lever (LLM §6, SUB §1.3) |
| B | **Selection re-imports the mode.** Reward models and annotators favour typical text. LLM judges favour the first position, longer text, low-perplexity (familiar) text, and their own outputs. Their agreement with experts on novelty is near chance. An LLM asked to pick "the best" idea tends to pull back toward the typical. | LLM §2b, §3; SUB §4; WR §12. [S] for position bias and for near-chance novelty agreement; [M] for length and self-preference bias (see step 7); [M] for the low-perplexity preference (one study, Wataoka); [M] for annotators favouring typical text (one group's 2025 preprint, LLM §2b); [D] that selection therefore pulls toward the typical |
| C | **Judged novelty ≠ realised value.** Ideas rated as more novel lost that advantage once they were carried out. | LLM §4 (Si et al. 2025) [M, one study] |

**Why a process can work at all.** The suppressed range is still latent in the model, and changing what the model is conditioned on can reach it (LLM §6–7) [M].

**Objective.** The goal is a shortlist for a human, not "the creative answer". Each shortlisted idea:

1. is graded against an *independently sampled* set of typical answers, rather than against the model's sense of what is unusual;
2. passes usefulness criteria that were fixed and confirmed before any idea existed;
3. comes with the typical answer it departs from, the nearest existing work, its main risk, and the cheapest test.

**Non-goals.** The process cannot do these (LLM §6–7; SUB §4.4, rule 12):

- restore the base model's distribution;
- certify that an idea is new to the world;
- replace a human's final judgement.

---

## Level 1: principles

1. **Change the input, not the instruction.** Diversity comes from what each generator is conditioned on:
   - a distinct direction;
   - an abstract framing;
   - an explicitly assigned source domain;
   - a request for a distribution.

   Exhortation has a small effect. Caps and emphasis are vendor-discouraged. Threats and tips had no significant effect in a controlled test, though on knowledge benchmarks rather than creativity.
   [S] SUB rule 1 for varying the input; [M] for the individual levers (directions and briefs, SUB §1.3; verbalized sampling, one group, LLM §6; abstract framing and assigned analogies are human findings, HC §2.4, §2.6); [M] for exhortation's small effect (Wenger & Kenett, LLM §3, §6; NoveltyBench's "be unique" prompt, SUB §1.2); [V] WR §3 for caps; [M] WR §3 for tips and threats.
2. **Sample "typical" independently, and keep it out of generation.** Several fresh agents answering the bare request give a real sample of the typical, because models share it. That sample must not reach generators, for three reasons:
   - examples get copied: generation mimics demonstrations' style (WR §8, rule 9 [S]), and people shown an example design reproduce its features (Jansson & Smith, HC §5; the abstract confirms fixation, but the "even when told not to" detail could not be checked against it);
   - seeding with example ideas made pools slightly *less* diverse (Meincke 2024, SUB §1.3: mean cosine similarity 0.403 against 0.377 for the base prompt; GPT-4 only, one domain, no significance test) [W];
   - telling a model to avoid a default shifts it to a different fixed default rather than producing variety (Anthropic, WR §1), and naming a forbidden item can prime it (WR §5).

   [V] for the Anthropic guidance and [M] for negation priming (WR rule 5); the independence argument (the typical set filters only if sampled apart from the generators) is [D] and carries most of the weight.
3. **Generate wide, then filter separately.**
   - Generation and evaluation are separable phases (HC §2, §3.2 [S]).
   - Filtering during generation lowers recall (WR §1, rule 16 [V]).
   - Beaty & Silvia (HC §4.4) argue that executive strategies such as *blocking obvious answers* let people reach original ideas sooner. That is their reading of a correlational finding; treating it as support for non-obvious directions over filtering inside generation is [D].
4. **Judge usefulness against criteria fixed in advance, with agents that did not generate. Keep novelty out of the judge.**
   - Fixing the criteria first means they cannot bend toward the ideas.
   - Yes/no checklists improve agreement with humans.
   - The judge works blind, with order swapped and length controlled.
   - Novelty comes from a separate matcher's comparison against the typical set, plus a search. LLM novelty ratings are near chance and biased toward the familiar.

   [S] for position bias (SUB §4.1; WR §12); [M] for verbosity, self-preference and familiarity bias (step 7); [S] for near-chance novelty ratings (SUB §4.4); [M] for checklists (WR §14); [D] for splitting novelty from judging.
5. **The human makes the final pick, and every idea ships with a test.** [S] SUB §4, rule 12; [M] LLM §4.
6. **Spend agents only where they buy a different input or an independent view.** Parallel agents given the same brief buy duplicates. SUB rule 16 says to start with one agent and add more only when the space can be partitioned. Directions are a partition, but no study shows that 4 agents beat 1 agent working through 4 directions at equal tokens. That is the first ablation to run. [S] SUB rule 1 for duplicates; [V] SUB rule 16 for one-agent-first and for cost (about 15×); [W] SUB rule 17 for the missing ablation, which is an absence of evidence.

---

## Level 2: architecture

```
 user request
     │
 1 GATE ── no concrete loss from the typical answer? ──► answer normally
     │
 2 FRAME (orchestrator)          criteria · function · structure · context
     │                           criteria confirmed by the user
     ├────────────────────────────────┐
 3 DIRECTIONS (orchestrator) ──────► 3′ TYPICAL SET (5 fresh samplers, dispatched
   8 with probabilities → 4 slots        after directions.md; bare request, 1 answer each)
     │                                │
 4 GENERATE (4 fresh agents,          │
   one direction each, numbered       │
   different-mechanism lists → files) │
     │                                │
 5 POOL (orchestrator)                │
   cluster by mechanism; candidate =  │
   best original idea, verbatim       │
     │                                │
 6 MATCH (fresh matcher) ◄────────────┘  typical / adjacent / distinct + reasons
     │
 7 JUDGE (fresh judge, both orders; optional third pass on another model family)
     │      blind yes/no/unclear checklist, typical candidate hidden among the others
 8 PRESENT (orchestrator)        search the top ideas → shortlist + one-line list of the rest
```

**Agents.** 12 subagent dispatches in a normal run: 13 with the other-model judge pass, and 2 more if a refill runs. Every dispatch starts with a fresh context, because a fork inherits the whole parent conversation and its priors (SUB §6, Claude Code docs) [V]. That some harnesses fork by default is this repository's convention (`CLAUDE.md`), not a finding in the notes.

The samplers and the matcher are cheap: a single answer, or five short answers plus one mechanism line per cluster.

**Two routes to originality.** The dual-pathway model (HC §6) [M, mostly one group's experiments] maps onto the structure. The mapping is [D]:

- *Flexibility* is the breadth across generators.
- *Persistence* is the depth within each generator's list.

---

## Level 3: phases

### 1. Gate

**Job.** Decide whether new options are worth about 15× the token cost [V, SUB §6].

**Design.** As in `SKILL.md` step 1. The skill is user-invoked, so the gate mainly catches cases where it was invoked on the wrong task.

**Evidence.** AI-assisted stories were rated better individually (Doshi & Hauser, LLM §3) [S, with Padmakumar & He and Anderson et al. on the homogenising side]. Reading that as "the typical answer is often right" is indirect, so the gate's premise is [D].

### 2. Frame

**Job.** Turn the request into material that generators and judges can use without the request's category noun.

**Design.** As in `SKILL.md` step 2. At least 2 criteria are soft so that scores can separate the candidates [D].

**Evidence.**

| Claim | Source | Strength |
|---|---|---|
| Creativity is novelty plus usefulness | HC §1 | [S] |
| A category label anchors ideas on its typical exemplar; abstract framing gives more novel ones | Ward 1994, HC §2.4, for the anchoring; Ward, Patterson & Sifonis 2004 (*Creativity Research Journal* 16(1), doi:10.1207/s15326934crj1601_1; not in the notes, abstract checked by T3-Evidence) for abstract instructions ("environmental conditions and general survival needs" rather than "specific Earth animals") producing more novel creations | [M] (human; two papers from one group, abstract-level). That a category noun anchors LLM generators the same way is [D]; validation condition 4 tests it |
| Analogy maps relational structure | HC §2.6 | [M] (Gentner cited from memory) |
| Yes/no checklists raise judge–human agreement from 46.4% to 52.2% | WR §14 | [M] |

**Why the user confirms.** The author of `frame.md` cannot check their own blind spots, and every later stage inherits any error in it [D].

**Rejected.**

- *Free-form "what good looks like".* It can't be checked, so judges fall back on taste.
- *Dropping the context.* Tone, audience and register matter for names and premises. Only the category noun needs to go.

### 3′. Typical set

**Job.** Sample the typical answer independently.

**Design.** The samplers are dispatched only after `directions.md` is written. Sealing then holds by order rather than by discipline: if a sampler's reply leaks its answer, the directions are already fixed [D]. This was seen in test run 1, where two samplers returned their answer in the reply. They write in the generator format, so the most-named answer can go to the judge verbatim as the bar (step 6).

The orchestrator writes `pool.md` before it opens the samples. It writes the cluster mechanisms the matcher grades, so seeing the references first would let it word clusters away from them: the same reason the matcher is a separate agent [D]. Two of four runs opened the samples before pooling; no effect on grades was shown.

**Evidence.**

- Independent samples of the same prompt pile up on a few modes, which is exactly what this step wants to measure (SUB §1.1, Artificial Hivemind, NoveltyBench) [S].
- Different models' responses are 71–82% similar (LLM §3) [S]. That this makes one model's typical answers a reasonable proxy for "what an assistant would say" is [D].

**Rejected.**

- *One sampler listing 10 answers.* That is in-context regeneration, the method SUB §1.2 found *most* diversifying. Items 6–10 drift away from the typical, so too many clusters would be marked typical.
- *Having the orchestrator write the typical set.* It isn't independent, and it would anchor the directions.
- *Putting the typical set into briefs as an "avoid" list.* This was v1's riskiest move, and principle 2 rules it out.

### 3. Directions

**Job.** Choose four genuinely different inputs for the generators.

**Evidence.**

- **Distinct briefs.** They give pools that overlap little (Meincke 2024, Fig. 4: the first 50 ideas of each strategy, GPT-4, one domain; the authors recommend combining strategies; intent-factored generation, Ahmed 2025; SUB §1.3) [M].
- **Verbalized sampling.** It gives 1.6–2.1× the diversity on creative-writing answers (LLM §6) [M, one group]. Using it on *directions*, and trusting the model's probability estimates as a measure of typicality, are both [D]: Tian et al. measured confidence in *correctness*, not typicality.
- **Proposing several directions first.** Anthropic's guidance is to propose several distinct directions before committing to one (WR §1) [V].
- **Random draws.** Aligned models make poor random choices (West & Potts, LLM §2a) [M]. Both fields come from one draw over `fields.txt`, so the two slots never share a field, and the draw takes them from different groups. The list ships with the skill: 172 practices in 23 groups, built from the O*NET occupation list by fixed rules (source, licence, procedure and the title-to-field mapping are in `2026-12-01-fields-build.md`). Until v4.5 the orchestrator wrote 15 fields per run, and four runs of one request gave about 36 distinct fields in 60 lines, with "beekeeping" first every time; the 8 fields actually drawn were all different, so no harm was shown, and the change mainly removes a step that needed three fixes and makes the list auditable [D]. A shipped list can contain the request's own domain, so such a field is redrawn. Everyone who uses the skill shares the one list, which is why it is long: at 172 fields a user has about a 23% chance of a repeated analogy field within 10 runs, against about 50% at 65.
- **Fields by name only.** The orchestrator names the drawn field in the direction and adds nothing about it. In two of three runs it had added its own reading of the field ("slow growth that accumulates over years"), and those runs had fewer clusters unique to the field (29% and 40%, against 56%) [W, n=3, confounded with which fields were drawn]. The stronger reason is the skill's own: examples in a brief get copied.
- **What makes a field useful.** Ideas unique to a field came from named techniques the model knows (Prince Rupert's drop, ikat, double cloth), so a field should be a practice with many of them, not a whole discipline or a single technique [D, from three runs]. Mechanisms still converged across fields: the two field generators shared 4–6 clusters per run. No list fixes that. `sort -R` gave 8 distinct pairs in 8 trials on macOS; an `awk` shuffle seeded with `$RANDOM` gave the same pair 8 times, so it was rejected.
- **Analogy.** People rarely apply an analogue they have just read until they are explicitly told to. Transfer was high once hinted, and the analogue came from a semantically distant domain (a military story for a medical problem; Gick & Holyoak 1980 abstract, HC §2.6) [M]. So the brief does the hinting. Dunbar's lab observations found that distant analogies served explanation more often than discovery (HC §2.6) [W: observational, a few labs, cited from memory]. This slot is therefore a bet, and the validation plan tests it.
- **Grounded import.** It follows the conventional-base-plus-atypical-element pattern (Uzzi 2013, HC §7) [M, correlational]. The *generator* chooses the base, so the orchestrator never names the typical answer in a brief. The matcher's "adjacent" grade means these ideas are not discarded as typical.

**Rejected.**

- *Personas as a slot.* Their effect is small and inconsistent (Meincke 2024; SUB rule 6) [W–M].
- *Starting with more than 4 generators.* Duplication rises with scale (Si 2024: about 5% unique out of 4,000; SUB §1.2), and each extra direction is harder to keep distinct [D]. A thin pool triggers a refill round instead.
- *An orchestrator-named "most proven approach" as the base.* It puts the typical answer into a brief. A review caught this in v2.

### 4. Generate

**Job.** Explore each direction in depth.

**Evidence.**

- **In-context regeneration.** Keeping prior ideas visible and asking each new one to differ was the most effective method in NoveltyBench. It does not fix the underlying distributional deficit (SUB §1.2; LLM §6) [M].
- **Differ, don't imitate.** Prior ideas shown as material to differ from raise diversity, while ideas shown as examples to imitate lower it slightly (SUB §1.2–1.3) [M] for the first, [W] for the second (see principle 2). Si et al. kept prior idea titles in view and still plateaued at about 5% unique, so the effect is bounded (SUB §1.2).
- **Persistence.** Depth within one category is one of the two routes to originality (HC §6) [M].
- **Serial order.** Later ideas are more original in human divergent-thinking tasks (HC §4.4) [S]. That an LLM's numbered list behaves the same way is [D]. It is one reason for a 12-idea quota rather than a handful.
- **Equal length (80–120 words per write-up).** It controls the judge's verbosity bias (WR rule 14) [M for the bias in strong judges (step 7), M for length control as the fix]. It is enforced here, in the generator brief, so pooling can copy candidates verbatim and the orchestrator's text never reaches the judge [D].
- **Writing to files.** It keeps the orchestrator's summary from becoming the bottleneck (SUB rule 14) [V].
- **Visible numbering.** It makes the quota checkable (WR rule 17) [M].
- **The 12-idea cap and the saturation rule.** Both are [D]. Meincke and Si saw depletion only at hundreds to thousands of ideas.

**Rejected.**

- *One idea per agent.* That buys one sample from the mode per agent.
- *Debate between generators.* It is no better than voting at equal budget (SUB §2.2) [S]. Conformity would shrink the pool (SUB §2.3) [M: inferred from reasoning tasks; no direct measurement on idea pools].
- *Soft criteria in the briefs.* Generators would filter early and lose recall (WR rule 16) [V].

### 5. Pool

**Job.** Turn about 40 raw ideas into distinct candidates without the orchestrator's wording reaching the judge.

**Design.** As in `SKILL.md` step 5. The refill briefs list no existing clusters, so typical answers cannot leak in.

**Evidence.**

- **Deduplication.** Most raw ideas are near-duplicates, so deduplicate before judging (SUB rule 8) [S].
- **Original text, verbatim.** It keeps the orchestrator out of the funnel (SUB rule 14) [V]; length is already equal from step 4. The name, mechanism and description are copied, because for a naming request the name sits in the heading. Generators no longer write "Meets requirements" lines (v4.2). Instead the description itself must let each hard requirement be checked, so the judge's evidence is concrete design detail rather than the generator's own claims. Preferring in-range entries is the only length control left once pooling cannot trim [D].
- **`pool.md` with member lists.** It makes "every idea is in exactly one cluster" checkable, and the rule that no two clusters share a mechanism stops the agent padding the count to 6 to skip the refill [D; writing-for-agents on completion criteria].

**Limitation.** Clustering is an LLM judgement made without embeddings. If an embedding tool is available, use it.

### 6. Match

**Job.** Grade each cluster against the typical set, with reasons the user can see.

**Evidence.**

- This is still an LLM judgement. It is narrowed to comparing mechanisms against concrete references, which is a far easier task than rating "how novel" an idea is, and its reasoning is exposed to the user [D].
- **Why a separate agent.** The narrowing comes from the task, so the orchestrator could run the same comparison. What it could not do is grade at arm's length: it chose the directions *as* low-probability and wrote the cluster mechanisms, so it would be grading its own pipeline's output, and the expected failure is a cluster from a "low-probability" direction graded distinct because of where it came from. This applies principle 4 (agents that did not generate) by analogy with self-preference (SUB §4.1, rule 9) [M]; that it applies to grading one's own clusters is [D]. The matcher sees the five typical answers in full and one mechanism line per cluster, so it costs one cheap dispatch. Until v4.5 it saw only each typical answer's `Mechanism:` line, an uncontrolled one-line summary: grades followed whichever incidental detail the sampler put there ("tap a key to water it", "worth screenshotting"), and the share graded distinct ran from 5 of 29 to 16 of 18 across four runs of one request [D, n=4]. The cost is asymmetry: a one-line cluster compared with a 100-word answer may match on passing features, so more clusters could be graded typical. Ablation 3 tests it.
- **The bar is the most-named typical answer, verbatim.** v3 took the bar from clusters graded typical. Generators are built to avoid typical answers, so that set is usually empty or unrepresentative. In test run 1, the bar was a generator idea, while the answer 3 of 5 samplers gave was never judged. The bar now comes from the samplers' own text. That keeps the orchestrator's wording, and its interest in a weak bar, out of the comparison [D].
- **Mechanism means action, not medium.** In test run 1 the matcher graded 18 of 23 clusters distinct, separating them by medium (heat spreads, water flows). One definition, "what the user does and why it matters, not the setting or medium", is now shared by pooling, matching and the analogy direction. The analogy generator in that run had also copied its field's setting into all 12 ideas [D, n=1].
- Keeping adjacent ideas follows the Uzzi pattern (HC §7) [M, correlational: high-impact papers pair conventional and atypical combinations; it does not show the pattern causes impact].

### 7. Judge

**Job.** Score usefulness without favouring the typical, the first position, the longer text, the familiar, or the judge's own style.

**Design.** As in `SKILL.md` step 7 and `briefs/judge.md`. The other-model-family judge runs as its own third pass, so the model effect is not confounded with the order effect.

A hard criterion rules a candidate out only on a "no" from two passes; a single "no" is flagged for the user, as an "unclear" is [D]. Soft scores are averaged over the passes, so one pass should not decide a hard verdict alone, least of all the optional one. Across four runs, 10 of 11 eliminations came from the Codex pass alone, including the typical candidate twice. The cost: the two same-model passes agreed on 82–93% of verdicts, so they are close to one vote, and the other model family can no longer veto alone. With only two passes the rule is unanimity.

**Evidence.**

| Claim | Source | Strength |
|---|---|---|
| Position bias: GPT-4 was consistent under order swap only 65% of the time | SUB §4.1 | [S] |
| Verbosity bias | SUB §4.1; WR §12 | [M]: GPT-4 resisted Zheng et al.'s padding attack in 91% of cases (failure rate 8.7%), so the bias is weaker in strong judges |
| Self-preference | Panickssery 2024, Wataoka 2024 (WR §12) | [M]: Zheng et al. measured +10% (GPT-4) but wrote that they "cannot determine" whether the bias exists |
| Low-perplexity (familiarity) preference | Wataoka 2024, WR §12 | [M] |
| Quoting evidence before the verdict, order swaps, neutral labels | WR rule 14 | [M] |
| Judge panels drawn from several model families | Verga 2024, SUB §4.2, rule 9 | [M] |
| LLM judges agree with experts about novelty at roughly chance level | SUB §4.4; LLM §3 | [S]. Expert reviewers agreed with each other only 56.1% of the time (best LLM 53.3%), so novelty is hard for humans to rate too; this supports showing evidence to the user rather than trusting any single rater |

The bias measurements come from 2023–2024 judges (GPT-4, Claude-v1, Llama 2). Their size in current models is unmeasured; the debiasing steps are cheap, so they stay.

Two choices are design inferences [D]:

- The "unclear" verdict is aimed at the familiarity bias. Requiring proof within 80–120 words would favour mechanisms the reader already knows.
- Hiding the typical candidate among the others, so it is scored blind, gives an honest bar.

**Rejected.**

- *Pairwise tournaments.* Pairwise preferences flipped about 35% of the time, against 9% for absolute scores (Tripathi 2025, SUB §4.3). The pool here is small [M, contested].
- *Generators judging their own ideas.* Self-preference (SUB §4.1, rule 9) [M] (see the table above).
- *"Rate creativity 1–10".* [S] against: LLM creativity and novelty scores track experts poorly (SUB §4.4, rule 12); [M] for yes/no checklists instead (WR rule 15).
- *Iterative self-refinement of the winners.* Self-correction without an external signal is unreliable for correctness (WR §11) [S]. For open-ended quality, Self-Refine did gain with specific feedback, so the reason that holds here is weaker: prefer selecting among several candidates over refining one (WR rule 13) [M].

### 8. Present

**Job.** Give the user a shortlist they can actually choose from.

**Evidence.**

- **Shown, not judged.** Automated novelty checks miss prior art, so the neighbours are shown instead (SUB rule 13) [M].
- **Cheapest test.** It addresses the gap between ideation and execution (LLM §4) [M].
- **Human final pick.** It is backed by SUB rule 12 [S].
- **The one-line list.** When one human (the first author) reranked the pool, only 17 of the 49 ideas picked overlapped with the LLM ranker's picks (Si 2024, SUB §4.3). So the human sees beyond the LLM's own ranking [M].

---

## How the skill text is written

| Choice | Evidence |
|---|---|
| The opening states the real mechanism and its small-versus-large lever, not "you are incapable". | LLM §6–7: [S] for convergence; [M] for the size of the input lever |
| Calm imperative wording with no MUST or capital letters. The sealing rule carries its reason, which is to keep the typical set independent as a filter. | WR rules 6, 7 [M/V] |
| Each step has one job, its steps, a *why* for each non-obvious rule, and a checkable done-when. Citations live here, not in the skill. | WR rule 2 [S]; rules 6, 18 [V]; the done-when check is from `writing-for-agents`, not the notes |
| Visible counts: numbered lists and fixed quotas. | WR rule 17 [M] |
| A checklist the agent copies into its reply and ticks off. | WR rule 3 [V] |
| *Why* lines in `SKILL.md` and the briefs state human findings as human, and design bets as bets; the tags live here. | T2-Evidence audit; WR rule 6 [V] |
| Briefs are disclosed reference in `briefs/`, each listing its placeholders and the `SKILL.md` step that produces each one. | WR rule 18; writing-for-agents [V] |
| No example ideas anywhere. The bike-rack example illustrates the *framing* format, not an idea. | WR rule 9 [S] |
| Positive targets: "each new idea uses a mechanism none above uses", "judge each candidate on its own". A prohibition stays only as a guardrail after its positive, e.g. "the brief carries these placeholders and nothing more", then what that leaves out. | WR rule 5 [M]; writing-for-agents |
| Leading words, used with one meaning across `SKILL.md` and the briefs: *typical set*, *sealed*, *direction*, *mechanism*, *saturation*, *hard*/*soft*, *adjacent*, *candidate*, *pass*. | writing-for-agents |
| The "Without subagents" branch stays at the end of `SKILL.md`, behind a pointer in the opening that sends the agent there before step 1, because it changes steps 3, 4, 6 and 7. | writing-for-agents (disclose branch-only reference behind a pointer) |

---

## What this cannot fix

- **The underlying distribution.** Every generator is still the aligned model. A base model would be more diverse but isn't available here (LLM §6).
- **Breadth of the typical set.** Five samples from one model underestimate how wide the typical answer really is.
- **Claude judging Claude.** This remains true unless another model family is used. Blinding, length control, the unclear verdict and the checklist reduce self-preference but do not remove it. Since v4.5 another family's pass cannot rule a candidate out alone, so hard verdicts rest on the same-model passes.
- **Absolute novelty.** Novelty is measured relative to the typical set and a web search, not to the world.
- **Mechanism judgements.** Clustering and matching are still LLM judgements about mechanisms. Their reasoning is shown to the user so it can be checked.
- **A new typical.** If many people run this exact process, its outputs could become a new shared typical. Doshi & Hauser found AI help homogenises groups of writers (LLM §3) [S]; extending that to this process, and the claim that the random draws partly protect against it, are [D].

---

## Validation plan (not yet run)

Prompt effects are model-specific and hard to predict (WR rule 20) [S].

### Test prompts

Five prompts:

- a product idea;
- a name;
- a research question;
- a story premise;
- a technical design problem.

### Conditions

Four conditions per prompt:

1. **Plain.** The prompt run 5 times in fresh contexts.
2. **Strong single agent.** One agent works through the same four directions as numbered in-context-regeneration lists, at a token budget equal to the skill's. This is the decisive comparison (SUB rule 17).
3. **Skill.** The full process.
4. **Skill with the original wording** passed to the generators.

### Measures

- distinct mechanism clusters;
- overlap with a fresh typical-set sample;
- a blind human pick of the most useful non-typical idea;
- whether the analogy and grounded-import slots contribute shortlisted ideas;
- token cost.

### Ablations

Run these only if the skill beats condition 2:

- remove sealing;
- use 4 identical briefs;
- remove the matcher, letting the orchestrator grade;
- replace the judge with self-evaluation.

Keep only the parts that earn their cost.

---

## Revision history

- **v1.** Single-context steps, with the typical answers in generation as an "avoid" list. Superseded.
- **v2.** Layered design, subagents, sealed typical set.
- **v3 (this version).** An independent review against the research notes led to these changes:
  - The recombination base no longer names the typical answer; it is now "grounded import".
  - The refill no longer leaks cluster names.
  - The judge gives *unclear* instead of a default *no*, and sees the original text rather than the orchestrator's rewrite.
  - A separate matcher replaced the orchestrator's typical-marking, and adds an *adjacent* grade.
  - The typical set uses 5 independent samples instead of one list of 10.
  - Judge passes no longer confound order with model.
  - At least 2 soft criteria, a tie-break, and a one-line list of all passing ideas.
  - The criteria are confirmed with the user.
  - The context (audience, tone, constraints) is kept in the generator briefs.
  - Every brief lists its placeholders.
  - Citation strengths are corrected: exhortation is a small effect rather than none; in-context regeneration is [M]; 15× is [V]; Gick & Holyoak is restated correctly; Tian is [D] for typicality; saturation counts are [D].
  - The single-agent ablation is added.
- **Audits (T2-Trim).** Pooling copies each candidate verbatim; the 80–120-word length moved into the generator brief. The matcher's "Shared" field was dropped as unused.
- **Audits (T2-Writing).** Pooling writes `pool.md` with member lists; done-when lines made exhaustive (steps 3, 5, 7, 8); a pointer to "Without subagents" added to the opening; step 7's *why* moved beside the dispatch it explains.
- **Audits (T3-Evidence).** Twenty load-bearing claims checked against primary sources. Meincke's example-seeding result downgraded to [W]; the sealing rule's reason now rests on examples being copied. Verbosity and self-preference downgraded to [M]. Ward's abstract-framing claim re-sourced to Ward, Patterson & Sifonis 2004. Si's human reranking attributed to one person; the human baseline for novelty agreement added; the judge-bias evidence dated to 2023–2024 models.
- **Audits (T3-Trim).** Removal simulated for every step, brief and field; none removed. Cut: the generator's "keep going" line (the 12-idea quota already forces depth) and the typical sampler's separate-calls *why* (the brief and done-when force it). The matcher's justification restated: not anchoring, but the orchestrator grading its own directions. `DESIGN.md`: pure "As in `SKILL.md`" pointers, the level overview, principle 7 and the role table removed.
- **v4: after test run 1.** The request was a base-building game concept; the artifacts are in the session scratchpad under `test-run-1/`. The minimal fixes, one per root cause, not one per symptom:
  1. **Directions before sampling.** `directions.md` is written before the samplers are dispatched, so sealing holds by order. Fixes the leaked typical answers.
  2. **The bar is the most-named typical answer, verbatim.** Samplers write in the generator format. This deletes the orchestrator-written fallback bar. Fixes a bar that wasn't the typical answer.
  3. **One definition of mechanism:** "what the user does and why it matters, not the setting". Fixes the lenient matcher, the setting-copying analogy generator and loose clustering.
  4. **Judges see candidates without the "Meets requirements" lines,** and each soft criterion must be one some plausible ideas would fail. Fixes the non-discriminating judging: 1 "no" in about 460 verdicts, and two of three soft criteria near-constant.

  **Deferred until a second run shows the need:**
  - a decision-depth criterion;
  - score tiers;
  - stricter length enforcement;
  - prior-art demotion;
  - saving filled briefs;
  - polish.
- **v4.1: after test run 2** (same request, artifacts in `test-run-2/`).
  - **The v4 fixes held:**
    - the bar was the most-named typical answer (3 of 5);
    - 13 of 27 clusters were graded adjacent, against roughly none before;
    - scores spread from 0.67 to 3.00;
    - one soft criterion stayed near-constant, down from two.
  - **No idea failed a hard criterion.** That is expected: generators receive the hard criteria as constraints.
  - **The one change:** the remote-analogy slot now writes the 15 fields to `directions.md` *before* the draw. Both runs drew first and redrew, which makes this a skill defect rather than a lapse.
  - **Watching:**
    - judge-pass disagreement, with pass 2 at 10 "no" answers against 1 for pass 1, and the Codex pass lenient on criterion 5;
    - close prior art in the top idea in both runs;
    - ties at the shortlist cut-off.
- **v4.2: after test run 3** (same request, artifacts in `test-run-3/`).
  - **What held:** the typical set was unanimous (5 of 5 samplers gave Tidewrack), every shortlisted idea beat the bar, and hard criteria ruled out 2 ideas.
  - **Changes:**
    1. **The draw reads `fields.txt`** (`sort -R … | head -2`). This replaces the separate draws and the repeat rule, after 3 of 3 runs drew before the list existed.
    2. **No more "Meets requirements" lines.** Generators instead describe each idea so every hard requirement can be checked from the description. This replaces v4's stripping step. In run 3 the Codex judge marked session length "unclear" for almost every idea, because no description stated one.
    3. **Step 8 demotes known ideas.** An idea whose search turns up an existing product with the same mechanism is marked known and moved to the one-line list. Each of the 3 runs had a near-identical existing game in the top 5: Let the Cat In, Flathates, Counterpoint.
  - **Still watching:**
    - patterned disagreement between Opus and Codex passes (Opus mostly unclear on criteria 5–6, Codex on criterion 2);
    - the recurring "one dominant layout" risk, which is domain-specific and already caught by step 2's soft criteria.
- **v4.3 (ready).** After test run 4 (artifacts in `test-run-4/`):
  - **Confirmed:**
    - the draw ran once from `fields.txt`;
    - session length became judgeable (yes on 22–23 of 26 candidates per pass);
    - known ideas were demoted (Poly Bridge, Light House).
  - **One change:** step 2's done-check now requires each criterion to be answerable from an 80–120-word description. In 3 of 4 runs, one experiential soft criterion ("fun from session one", "unplanned outcomes worth telling", "fun in the first five minutes") came back unclear for nearly every candidate, which left scores resting on two criteria. Experiential qualities belong in each idea's risk and cheapest test, where they can actually be checked.
  - **Not adopted, though each worked in practice:** passing judge candidates by file, and starting generators before the samplers finish.
  - **Still open:** generators borrowing the drawn field's setting, and patterned disagreement between Opus and Codex. Averaging absorbs the second.
  - **Promoted** from `drafts/` to `skills/`.
- **v4.4: after test run 5.** The first run in a new domain, a fun Claude Code mod concept. Artifacts are in `test-run-5/`. The run followed v4.2, so the v4.3 check had not yet been tested. Its judge files were not saved, so its scores are unverified.
  - **What held in the new domain:**
    - an independent, near-unanimous typical set;
    - the draw from `fields.txt`;
    - distinct directions;
    - verbatim pooling;
    - grades that follow the mechanism definition;
    - blind, reversed judging;
    - demotion of known ideas.
  - **One change, to step 2's done-check:** each criterion must be answerable from the description alone, *with no outside facts the judge can't see*. In run 5 a hard criterion ("built only from documented mod features") depended on a feature list that step 2 wrote itself and the judges never saw. One Codex "no" ruled out the typical bar and another idea on that basis, the first time Opus/Codex disagreement changed an outcome. The wording is deliberately narrow: general-knowledge criteria such as solo scope worked in runs 1–4 and stay allowed.
  - **Watch:** a criterion that contradicts the request. "Ignorable" contradicted the user's "something to *do* for fun", was approved at confirmation, and penalised 4 of the top 5 ideas. The candidate fix, showing each criterion beside the request words it comes from, waits for a second occurrence [n=1].
  - **No change:**
    - ties at 3.00 (runs 2 and 5): watching, since sharper criteria should break them;
    - known-idea demotion dropping a 4.00 idea: the idea is still shown, with its prior art;
    - generators borrowing the drawn field's setting (runs 1, 4 and 5): mechanisms still differ.
- **v4.5: after four runs of one mod-concept request** (2026-12-01; three on v4.4, one on an earlier copy with different request wording). Mechanics held in all four. Proposed fixes were audited one by one against the raw run files.
  - **Changes:**
    1. **A hard "no" needs two passes** (step 7). 10 of 11 eliminations came from the Codex pass alone.
    2. **The matcher sees the typical answers in full** (`briefs/matcher.md`). Untested check: re-match one run's pool with both versions of the brief.
    3. **`pool.md` is written before the typical samples are opened** (sealed-set rule).
    4. **`fields.txt` ships with the skill**, built from the O*NET occupation list (`2026-12-01-fields-build.md`), with a draw across groups, a redraw for a field in the request's own domain, and fields passed to generators by name only. The no-shell fallback now indexes by the request's character and word counts, so it can reach the whole list.
  - **Open, no fix adopted:** no non-typical idea outscored the typical candidate in the three v4.4 runs (ties in two). The soft criteria restated the request's bullets, which the typical answer mentions by construction; in one run "optional play" got yes for the typical candidate and no for all 18 others. Candidate fix, waiting for a second occurrence: step 2's done-check requires each soft criterion to be one "some plausible ideas would pass and some would fail".
  - **Rejected:**
    - *A refine step that revises shortlisted ideas against failed soft criteria and re-judges.* Every revised idea would reach the maximum, and the typical candidate would get one blind attempt against two informed ones (see step 7, rejected).
    - *A floor of 5 soft criteria.* The run with 5 still tied at the cut-off; the coarse run had a dead criterion, not too few.
    - *Drawing the low-probability slots at random from the four lowest directions.* The four lowest are as stock as the two lowest, and it trades atypicality for variety across reruns.
    - *Naming the samplers' model.* Harness-specific, and confounded in the evidence.
  - **Watch:**
    - low-probability slots repeating across runs of one request (music score in 3 of 3);
    - sampler model varying with the user's routing (Sonnet in two runs, Opus in two);
    - the share of clusters graded typical, now that the matcher reads full answers.
- **Audits (T3-Writing).** Dry-run on a naming request. Briefs are sent from below `---`; second random field drawn from the same list without repeats; candidates copied as whole entries, preferring in-range ones; a written-up typical candidate when no cluster is typical, disclosed to the user; same judge labels across passes; "Without subagents" covers matching; the shortlist is a fixed top 5.
