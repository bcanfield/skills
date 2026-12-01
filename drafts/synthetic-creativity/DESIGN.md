# Synthetic creativity: design

This document works top-down, settling each level before designing the one below it:

- **Level 0** states the problem.
- **Level 1** fixes the principles.
- **Level 2** lays out the phases and who runs each one.
- **Level 3** designs each phase in detail.

`SKILL.md` is the runnable result. It carries the steps; this file carries the reasoning and the evidence.

## Evidence

### Notes

All notes are in `docs/research/`:

| Tag | Note | Caveat |
|---|---|---|
| **HC** | `human-creativity.md` | Mostly checked at abstract level; about 8 classic sources were cited from memory. |
| **LLM** | `llm-creativity-limits.md` | — |
| **SUB** | `subagents-for-ideation.md` | — |
| **WR** | `writing-for-llms.md` | — |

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
| A | **Generation collapses to the mode.** An aligned model's answers to an open prompt fall into a few typical clusters. Different models land on the *same* clusters. Telling the model to "be creative" has only a small effect (AUT variability 0.459 → 0.503, against 0.738 for humans). Changing the input does far more. | LLM §1–3, §6 [S] |
| B | **Selection re-imports the mode.** Reward models and annotators favour typical text. LLM judges favour the first position, longer text, low-perplexity (familiar) text, and their own outputs. Their agreement with experts on novelty is near chance. An LLM asked to pick "the best" idea tends to pull back toward the typical. | LLM §2b, §3; SUB §4; WR §12 [S] |
| C | **Judged novelty ≠ realised value.** Ideas rated as more novel lost that advantage once they were carried out. | LLM §4 (Si et al. 2025) [M, one study] |

**Why a process can work at all.** The suppressed range is still latent in the model, and changing what the model is conditioned on can reach it (LLM §6–7). This is also why the opening line of the user's original draft, "you are incapable", is false. The skill states the real mechanism instead.

**Objective.** The goal is a shortlist for a human, not "the creative answer". Each shortlisted idea:

1. is graded against an *independently sampled* set of typical answers, rather than against the model's sense of what is unusual;
2. passes usefulness criteria that were fixed and confirmed before any idea existed;
3. comes with the typical answer it departs from, the nearest existing work, its main risk, and the cheapest test.

**Non-goals.** The process cannot do these (LLM §6–7; SUB §4.4):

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

   Exhortation has a small effect. Caps and emphasis are vendor-discouraged. Threats and tips had no effect in a controlled test, though on knowledge benchmarks rather than creativity.
   [S] LLM §1, §6; SUB §1; [M] WR §3, §5.
2. **Sample "typical" independently, and keep it out of generation.** Several fresh agents answering the bare request give a real sample of the typical, because models share it. That sample must not reach generators, for three reasons:
   - example ideas *lower* diversity (Meincke 2024, SUB §1.3);
   - people told not to copy an example still copy it (Jansson & Smith, HC §5);
   - naming a forbidden default shifts the model to an adjacent default (Anthropic, WR §1).

   [M] for each finding; [D] for the combination.
3. **Generate wide, then filter separately.**
   - Generation and evaluation are separable phases (HC §2, §3.2 [S]).
   - Filtering during generation lowers recall (WR §1, rule 16 [V]).
   - HC §4.4 shows that *blocking obvious answers* helps people, which is consistent with keeping generators on non-obvious directions rather than with filtering inside generation.
4. **Judge usefulness against criteria fixed in advance, with agents that did not generate. Keep novelty out of the judge.**
   - Fixing the criteria first means they cannot bend toward the ideas.
   - Yes/no checklists improve agreement with humans.
   - The judge works blind, with order swapped and length controlled.
   - Novelty comes from a separate matcher's comparison against the typical set, plus a search. LLM novelty ratings are near chance and biased toward the familiar.

   [S] for the biases; [M] for checklists; [D] for splitting novelty from judging.
5. **The human makes the final pick, and every idea ships with a test.** [S] SUB §4; [M] LLM §4.
6. **Spend agents only where they buy a different input or an independent view.** Parallel agents given the same brief buy duplicates. SUB rule 16 says to start with one agent and add more only when the space can be partitioned. Directions are a partition, but no study shows that 4 agents beat 1 agent working through 4 directions at equal tokens. That is the first ablation to run. [M] SUB §1, §6; [V] for cost (about 15×).
7. **Write the procedure plainly.**
   - One job per step, each with a checkable completion criterion.
   - Positive targets, and a *why* for each non-obvious rule.
   - Calm wording.
   - Visible counts.
   - No idea-examples in any brief.

   [M]/[V] WR rules 2, 5–7, 9, 17.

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
 3 DIRECTIONS (orchestrator)          3′ TYPICAL SET (5 fresh samplers,
   8 with probabilities → 4 slots        bare request, 1 answer each, sealed)
     │                                │
 4 GENERATE (4 fresh agents,          │
   one direction each, numbered       │
   different-mechanism lists → files) │
     │                                │
 5 POOL (orchestrator)                │
   cluster by mechanism; candidate =  │
   best original text, 80–120 words   │
     │                                │
 6 MATCH (fresh matcher) ◄────────────┘  typical / adjacent / distinct + reasons
     │
 7 JUDGE (fresh judge, both orders; optional third pass on another model family)
     │      blind yes/no/unclear checklist, typical candidate hidden among the others
 8 PRESENT (orchestrator)        search the top ideas → shortlist + one-line list of the rest
```

**Agents.** About 11–12 small subagents in total:

| Role | Count |
|---|---|
| Typical-set samplers | 5 |
| Generators | 4 |
| Matcher | 1 |
| Judge | 1, run in 2 passes |
| Judge on another model family | optional |

The samplers and the matcher are cheap: a single answer, or mechanism lines only.

**Two routes to originality.** The dual-pathway model (HC §6) maps onto the structure:

- *Flexibility* is the breadth across generators.
- *Persistence* is the depth within each generator's list.

**Single-context fallback.** The fallback in SKILL.md gives up the independence of the typical set and of the judging, and it tells the user so. It does not pretend that sealing still holds.

---

## Level 3: phases

### 1. Gate

**Job.** Decide whether new options are worth about 15× the token cost [V, SUB §6].

**Design.**

- Name one concrete loss from getting only the typical answer.
- If no loss can be named, answer directly. This covers facts, conventions, and requests for the standard approach.
- The skill is user-invoked, so this mainly catches cases where it was invoked on the wrong task.

**Evidence.** Typical answers are often individually good: LLM §3 [M], where AI-assisted stories rated better individually. This is indirect support for "typical is often right", so it is tagged [D].

### 2. Frame

**Job.** Turn the request into material that generators and judges can use without the request's category noun.

**Design.** The orchestrator writes four things:

- **Criteria.** 4–7 yes/no criteria, each tagged hard or soft, with at least 2 soft so scores can separate the candidates.
- **Function.** The job without the category noun.
- **Structure.** The relations that make the problem hard.
- **Context.** The user's stated audience, tone and constraints, copied word for word.

The user then confirms the criteria, unless they asked for an unattended run.

**Evidence.**

| Claim | Source | Strength |
|---|---|---|
| Creativity is novelty plus usefulness | HC §1 | [S] |
| Abstract framing beats a category label for originality | Ward 1994, HC §2.4 | [M] (human; abstract-level) |
| Analogy maps relational structure | HC §2.6 | [M] (Gentner cited from memory) |
| Yes/no checklists raise judge–human agreement from 46.4% to 52.2% | WR §14 | [M] |

**Why the user confirms.** The author of `frame.md` cannot check their own blind spots, and every later stage inherits any error in it [D].

**Rejected.**

- *Free-form "what good looks like".* It can't be checked, so judges fall back on taste.
- *Dropping the context.* Tone, audience and register matter for names and premises. Only the category noun needs to go.

### 3′. Typical set

**Job.** Sample the typical answer independently.

**Design.**

- 5 fresh samplers each receive only the request, word for word, and give the one answer they would most naturally give.
- Their output is sealed until the matching step.

**Evidence.**

- Independent samples of the same prompt pile up on a few modes, which is exactly what this step wants to measure (SUB §1.1, Artificial Hivemind, NoveltyBench) [S].
- Cross-model similarity of 71–82% makes one model's typical answers a reasonable proxy for "what an assistant would say" (LLM §3) [S].

**Rejected.**

- *One sampler listing 10 answers.* That is in-context regeneration, the method SUB §1.2 found *most* diversifying. Items 6–10 drift away from the typical, so too many clusters would be marked typical.
- *Having the orchestrator write the typical set.* It isn't independent, and it would anchor the directions.
- *Putting the typical set into briefs as an "avoid" list.* This was v1's riskiest move, and principle 2 rules it out.

### 3. Directions

**Job.** Choose four genuinely different inputs for the generators.

**Design.**

1. List 8 directions, each with an estimated probability that a typical assistant would take it.
2. Fill four slots:
   - **Two low-probability directions** that differ from each other.
   - **One remote analogy.** The field comes from a random draw, and the generator is explicitly told to transfer how that field solves the problem's structure.
   - **One grounded import.** The generator picks a proven way of doing the function as its base and imports one element from a randomly drawn distant field.

**Evidence.**

- **Distinct briefs.** They give pools that overlap little (Meincke 2024; intent-factored generation, Ahmed 2025; SUB §1.3) [M].
- **Verbalized sampling.** It gives 1.6–2.1× the diversity on answers (LLM §6) [M, one group]. Using it on *directions*, and trusting the model's probability estimates as a measure of typicality, are both [D]: Tian et al. measured confidence in *correctness*, not typicality.
- **Proposing several directions first.** Anthropic's guidance is to propose several distinct directions before committing to one (WR §1) [V].
- **Random draws.** Aligned models make poor random choices (West & Potts, LLM §2a) [M].
- **Analogy.** People rarely apply an analogue they have just read until they are explicitly told to. Transfer was high once hinted (Gick & Holyoak, HC §2.6) [M]. So the brief does the hinting. Dunbar's lab observations found that distant analogies served explanation more often than discovery. This slot is therefore a bet, and the validation plan tests it.
- **Grounded import.** It follows the conventional-base-plus-atypical-element pattern (Uzzi 2013, HC §7) [M, correlational]. The *generator* chooses the base, so the orchestrator never names the typical answer in a brief. The matcher's "adjacent" grade means these ideas are not discarded as typical.

**Rejected.**

- *Personas as a slot.* Their effect is small and inconsistent (Meincke 2024; SUB rule 6) [W–M].
- *Starting with more than 4 generators.* Duplication rises with scale (Si 2024: about 5% unique out of 4,000; SUB §1.2), and each extra direction is harder to keep distinct [D]. A thin pool triggers a refill round instead.
- *An orchestrator-named "most proven approach" as the base.* It puts the typical answer into a brief. A review caught this in v2.

### 4. Generate

**Job.** Explore each direction in depth.

**Design.**

- **Agents.** Four fresh subagents run in parallel.
- **Brief contents.** Each brief gets:
  - the function, structure and context;
  - the hard criteria;
  - one direction.
- **Each generator's list.**
  - It is numbered, and every idea must use a mechanism not already on it.
  - It stops at 12 ideas, or at saturation (two attempts in a row that only restate an existing mechanism).
  - It includes odd ideas, as long as they meet the hard criteria.
- **Output.** Each generator writes its list to a file.

**Evidence.**

- **In-context regeneration.** Keeping prior ideas visible and asking each new one to differ was the most effective method in NoveltyBench. It does not fix the underlying distributional deficit (SUB §1.2; LLM §6) [M].
- **Differ, don't imitate.** Prior ideas shown as material to differ from raise diversity, while ideas shown as examples to imitate lower it (SUB §1.2–1.3) [M].
- **Persistence.** Depth within one category is one of the two routes to originality (HC §6) [M].
- **Serial order.** Later ideas are more original (HC §4.4) [S]. This is why the brief says to keep going.
- **Writing to files.** It keeps the orchestrator's summary from becoming the bottleneck (SUB rule 14) [V].
- **Visible numbering.** It makes the quota checkable (WR rule 17) [M].
- **The 12-idea cap and the saturation rule.** Both are [D]. Meincke and Si saw depletion only at hundreds to thousands of ideas.

**Rejected.**

- *One idea per agent.* That buys one sample from the mode per agent.
- *Debate between generators.* It is no better than voting at equal budget, and conformity collapses the pool (SUB §2) [S].
- *Soft criteria in the briefs.* Generators would filter early and lose recall.

### 5. Pool

**Job.** Turn about 40 raw ideas into distinct candidates without the orchestrator's rewrite reaching the judge.

**Design.**

1. Cluster the ideas by mechanism.
2. For each cluster, take the strongest *original* idea, with its "Meets requirements" lines, and fit it to 80–120 words. That text is the cluster's candidate.
3. If fewer than 6 clusters exist, run one refill round with two unused directions. The refill briefs list no existing clusters, so typical answers cannot leak in.

**Evidence.**

- **Deduplication.** Most raw ideas are near-duplicates, so deduplicate before judging (SUB rule 8) [S].
- **Equal length.** It controls the judge's verbosity bias (WR rule 14) [S].
- **Original text.** It keeps the orchestrator out of the funnel (SUB rule 14) [V].

**Limitation.** Clustering is an LLM judgement made without embeddings. If an embedding tool is available, use it.

### 6. Match

**Job.** Grade each cluster against the typical set, with reasons the user can see.

**Design.**

- **Inputs.** A fresh matcher sees only:
  - the cluster mechanisms;
  - the five typical answers.
- **Grades.** It grades each cluster:
  - **typical:** same mechanism as a typical answer;
  - **adjacent:** a typical base plus an element that changes how it works;
  - **distinct:** neither.

  Each grade comes with the closest typical answer and the mechanism they share.
- **Outcome.**
  - Typical clusters leave the shortlist, and the strongest of them becomes the hidden typical candidate.
  - Adjacent clusters stay in.

**Evidence.**

- This is still an LLM judgement. It is narrowed to comparing mechanisms against concrete references, which is a far easier task than rating "how novel" an idea is. Its reasoning is exposed to the user, and the matcher did not cluster the pool, so it is not anchored by it [D].
- Keeping adjacent ideas follows the Uzzi pattern (HC §7) [M].

### 7. Judge

**Job.** Score usefulness without favouring the typical, the first position, the longer text, the familiar, or the judge's own style.

**Design.**

- **Inputs.** A fresh judge receives:
  - the criteria;
  - the candidates, under random letters, in random order, with the typical candidate hidden among them.
- **Per-criterion verdicts.** For each criterion it gives a quote, then yes, no, or unclear. An unfamiliar approach that is hard to verify gets *unclear*, not no.
- **Second pass.** The judge runs again with the candidate order reversed.
- **Optional third pass.** If another model family is available, it judges a third time. Keeping it as a separate pass stops the model effect being confounded with the order effect.
- **Hard criteria.** A "no" in any pass eliminates the candidate. An "unclear" keeps it, flagged for the user.
- **Score.** The yes-count on soft criteria, averaged over the passes. Ties go to the candidate with fewer unclear answers.

**Evidence.**

| Claim | Source | Strength |
|---|---|---|
| Position bias: GPT-4 was consistent under order swap only 65% of the time | SUB §4.1 | [S] |
| Verbosity bias and self-preference | SUB §4.2; WR §12 | [S] |
| Low-perplexity (familiarity) preference | Wataoka 2024, WR §12 | [M] |
| Quoting evidence before the verdict, order swaps, neutral labels | WR rule 14 | [M] |
| Judge panels drawn from several model families | Verga 2024 | [M] |
| LLM judges agree with experts about novelty at roughly chance level | SUB §4.4; LLM §3 | [S] |

Two choices are design inferences [D]:

- The "unclear" verdict is aimed at the familiarity bias. Requiring proof within 80–120 words would favour mechanisms the reader already knows.
- Hiding the typical candidate among the others gives an honest bar.

**Rejected.**

- *Pairwise tournaments.* Pairwise preferences flipped 35% of the time, against 9% for absolute scores (Tripathi 2025). The pool here is small [M, contested].
- *Generators judging their own ideas.* Self-preference [S].
- *"Rate creativity 1–10".* [S] against.
- *Iterative self-refinement of the winners.* It is unreliable without an external signal (WR §11) [S].

### 8. Present

**Job.** Give the user a shortlist they can actually choose from.

**Design.**

- **Shortlist.** The top 3–5 non-typical candidates.
- **Search.** Look each one up for nearest existing work, and show what was found rather than a novelty verdict.
- **Fields.** Each shortlisted idea gets six:
  - the idea, with its mechanism and grade;
  - what it departs from;
  - the nearest existing work;
  - the criteria it passed, failed, or left unclear;
  - its main risk;
  - its cheapest test.
- **Typical candidate.** Report its score too, and lead with it if it won.
- **Everything else.** List every other cluster that passed the hard criteria, one line each.

**Evidence.**

- **Shown, not judged.** Automated novelty checks miss prior art, so the neighbours are shown instead (SUB rule 13) [M].
- **Cheapest test.** It addresses the gap between ideation and execution (LLM §4) [M].
- **Human final pick.** It is backed by SUB rule 12 [S].
- **The one-line list.** The LLM's top 49 ideas overlapped the human experts' top picks on only 17 (Si 2024, SUB §4.3). So the human sees beyond the LLM's own ranking [M].

---

## How the skill text is written

| Choice | Evidence |
|---|---|
| The opening states the real mechanism and its small-versus-large lever, not "you are incapable". | LLM §6–7 [S] |
| Calm imperative wording with no MUST or capital letters. The sealing rule carries its reason, which is to keep the typical set independent as a filter. | WR rules 6, 7 [M/V] |
| Each step has a job, its steps, a *why*, and a done-when check. Citations live here, not in the skill. | WR rules 2, 6, 18 [V] |
| Briefs are disclosed reference in `briefs/`, each listing its placeholders and their sources. | WR rule 18; writing-for-agents [V] |
| No example ideas anywhere. The bike-rack example illustrates the *framing* format, not an idea. | WR rule 9 [S] |
| Positive targets: "each new idea uses a mechanism none above uses", "judge each candidate on its own". | WR rule 5 [M] |
| Leading words: *typical set*, *sealed*, *direction*, *mechanism*, *saturation*, *adjacent*. | writing-for-agents |

---

## What this cannot fix

- **The underlying distribution.** Every generator is still the aligned model. A base model would be more diverse but isn't available here (LLM §6).
- **Breadth of the typical set.** Five samples from one model underestimate how wide the typical answer really is.
- **Claude judging Claude.** This remains true unless another model family is used. Blinding, length control, the unclear verdict and the checklist reduce self-preference but do not remove it.
- **Absolute novelty.** Novelty is measured relative to the typical set and a web search, not to the world.
- **Mechanism judgements.** Clustering and matching are still LLM judgements about mechanisms. Their reasoning is shown to the user so it can be checked.
- **A new typical.** If many people run this exact process, its outputs could become a new shared typical (Doshi & Hauser). The random draws partly protect against this.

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
