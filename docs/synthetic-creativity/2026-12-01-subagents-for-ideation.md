# Subagents for ideation: generating, judging and selecting ideas with multiple LLM agents

Research date: 2026-12-01. Primary sources only (papers and first-party vendor docs). Every arXiv ID below was checked against the arXiv API for existence and title; numbers come from the papers' own text or tables.

## Summary

- **Fresh contexts are not a diversity engine by themselves.** Sampling the same prompt many times, whether in one context or many, collapses onto a few modes. Within one model, 79% of query cases show mean pairwise similarity above 0.8, and different models' answers are 71–82% similar to each other (Jiang et al., 2025, *Artificial Hivemind*). The independent-sampling default in NoveltyBench gives frontier models fewer than 3 distinct answers out of 10. The most effective fix NoveltyBench found was **in-context regeneration**: keep the earlier answers in view and ask for a different one (Zhang et al., 2025). So for diversity, "fresh context" beats "shared context" only if the shared context did not tell the model to avoid what it already said. What drives diversity is variation in the *input* (prompt, intent, strategy, model), not isolation.
- **Splitting generation across agents helps when each agent gets a genuinely different input.** That input can be a different seed, strategy, sub-space, persona or model. Idea pools from different prompting strategies overlap little (Meincke et al., 2024), and explicitly factoring out a diverse "intent" first raises conceptual diversity (Ahmed et al., 2025). Identical briefs to identical models mostly buy duplicates: Si et al. (2024) got about 200 unique ideas out of 4,000, even with prior idea titles in the prompt. Meincke et al. found that 40 separate sessions plus group selection were *less* diverse than a single good chain-of-thought prompt.
- **Debate and discussion converge; they do not diverge.** Debate's accuracy gains on reasoning tasks are mostly majority voting under another name. At equal sample budgets, self-consistency matches or beats debate (Huang et al., 2023; Smit et al., 2023; Wang et al., 2024; Zhang et al., 2025; Choi et al., 2025). Agents conform to the majority (Zhang et al., 2023; Weng et al., 2025). For ideation, put interaction *after* independent generation, not before it. The creativity-specific evidence (LLM Discussion, Lu et al., 2024) is positive but rests on LLM judges, and its own ablation shows role-play without discussion scoring higher on one benchmark.
- **Heterogeneous models help less than expected for open-ended output.** They help on reasoning debate (+2.7% to +8.2% over same-model MAD; Zhang et al., 2025), on ReConcile (Chen et al., 2023) and on judge panels (Verga et al., 2024). But frontier models from different vendors produce strikingly similar open-ended content (Jiang et al., 2025), and more accurate models have more correlated errors (Kim et al., 2025). Mixing vendors is a moderate lever, not a fix.
- **Evaluation is the weakest link.** LLM judges have position bias: GPT-4 was consistent under order swap only 65% of the time. They also have verbosity bias and self-preference, and self-preference grows with self-recognition (Zheng et al., 2023; Wang et al., 2023; Panickssery et al., 2024). For creative and novelty judgements, agreement with experts is near chance or worse. On research ideas, the best LLM judge reached 53.3% balanced accuracy against 56.1% human–human agreement (Si et al., 2024). On creative-writing tests, no LLM correlated positively with expert assessors (Chakrabarty et al., 2024). Automated novelty checks against literature search miss known ideas and plagiarism (Beel et al., 2025; Gupta & Pruthi, 2025).
- **Selection works best as a separate, debiased, comparative stage**, with a judge that is not the generator. Use pairwise or tournament comparison with position swapping, a rubric, a panel from different families, and a human on the shortlist. Pairwise is not uniformly better: it is more easily gamed by distractor features than absolute scoring (Tripathi et al., 2025). The AI co-scientist's Elo tournament is the most developed agentic design (Gottweis et al., 2025). Its Elo is self-referential, and the paper reports no component ablation.
- **Multi-agent costs a lot and pays off only for breadth-first, parallelisable work.** Anthropic reports about 15× the tokens of chat, with token usage explaining 80% of performance variance in their research eval. They call tasks with shared context or tight dependencies a poor fit (Anthropic, 2025). OpenAI and Cognition both advise maximising a single agent first. Lossy hand-offs and briefs that conflict or overlap are the dominant failure modes (Cemri et al., 2025; Anthropic, 2025; Yan/Cognition, 2025).

## 1. Context isolation and independence

### 1.1 Repeated independent sampling collapses

- **NoveltyBench** (Zhang et al., 2025, [arXiv 2504.05228](https://arxiv.org/abs/2504.05228)) measures how many *distinct*, high-quality answers a model gives in 10 samples. Under independent resampling at temperature 1.0, GPT-4o produced 2.88 distinct answers out of 10. Many frontier models cluster near 2.8. Within families, larger models were *less* diverse: Gemma 2 2B scored 5.66 and 27B scored 3.03; Llama 3 1B scored 6.74 and 405B scored 3.20.
- **Artificial Hivemind** (Jiang et al., 2025, [arXiv 2510.22954](https://arxiv.org/abs/2510.22954)) collected 50 responses per query from each model at top-p 0.9 and T = 1.0. In 79% of cases, mean pairwise embedding similarity within one model exceeded 0.8. Diversity-oriented decoding (min-p 0.1, T = 2.0) still left 61.2% of pairs above 0.8.
- **Base vs aligned models** (West & Potts, 2025, [arXiv 2505.00047](https://arxiv.org/abs/2505.00047)): aligned models drift towards narrow behaviours in random generation and creative writing. Better scores on common benchmarks correlate with worse scores on these tasks.
- **Verbalized Sampling** (Zhang et al., 2025, [arXiv 2510.01171](https://arxiv.org/abs/2510.01171)) attributes mode collapse partly to typicality bias in preference data. Asking for *k* responses with probabilities in a single prompt raised creative-writing diversity 1.6–2.1× over direct prompting.

**Implication.** Spawning N fresh agents with the same brief is roughly N independent samples from a collapsed distribution. You get more of the same modes.

### 1.2 Seeing previous outputs: helps if instructed to differ, hurts if used as examples

- **In-context regeneration helps.** In NoveltyBench, asking the model for a different answer while all previous answers stay in context was "the most successful approach". GPT-4o, Claude 3 Opus and Gemini 2.0 Pro roughly matched human-writer diversity this way. Paraphrased prompts and a "be unique" system prompt were "only marginally effective" (Zhang et al., 2025, [arXiv 2504.05228](https://arxiv.org/abs/2504.05228)). This **contradicts the naive premise** that fresh contexts are always more diverse than sequential ones.
- **But a long in-context list still exhausts itself.** Meincke, Mollick & Terwiesch (2024, [arXiv 2402.01727](https://arxiv.org/abs/2402.01727)) generated about 1,200 ideas in one GPT-4 session, keeping all earlier ideas in context. The chain-of-thought prompt's diversity advantage over the base prompt held up to about 750 ideas and then disappeared. They estimated about 3,700 reachable ideas for the base prompt and about 4,700 for CoT.
- **Si et al. (2024, [arXiv 2409.04109](https://arxiv.org/abs/2409.04109))** appended the titles of all previously generated ideas to the prompt to avoid repeats. Of 4,000 seed ideas per topic, only about 200 (5%) were non-duplicates at cosine similarity 0.8, and the count of unique ideas plateaued.

### 1.3 Shared prompts and shared examples

- Seeding with example ideas *reduced* diversity in Meincke et al. (2024). Mean cosine similarity, where lower is more diverse, was 0.377 for the base prompt. It was 0.403 when seeded with previous top ideas, and 0.415 and 0.428 for the Girotra et al. baseline and seeded GPT-4 pools. The human student pool scored 0.243; the CoT prompt scored 0.255. Persona prompts ("Steve Jobs", "creative entrepreneur") moved similarity only slightly (0.348–0.411).
- **Separate sessions plus selection did not help there.** "Hybrid brainstorming" used 40 separate GPT-4 sessions, then groups of 4 that picked their best 10. It scored 0.393, worse than the single-session base prompt (Meincke et al., 2024).
- **Different strategies produce non-overlapping pools.** Meincke et al. report that idea overlap between strategies is small and suggest combining strategies.
- **Factoring the input works.** Intent Factored Generation first samples a short "intent" at high temperature, then the answer at low temperature. It raises conceptual diversity while keeping quality (Ahmed et al., 2025, [arXiv 2506.09659](https://arxiv.org/abs/2506.09659)). In agent terms, the orchestrator should vary the *brief*, not only the sample.

**Evidence strength:** moderate. The sources agree on direction, but they use mostly embedding-similarity metrics, few domains and single model families. Meincke et al. tested GPT-4 only, on one product-ideas domain.

## 2. Multi-agent debate and discussion

### 2.1 Original claims

- **Du et al. (2023, [arXiv 2305.14325](https://arxiv.org/abs/2305.14325))**, "Improving Factuality and Reasoning in Language Models through Multiagent Debate". With 3 agents and 2 rounds, arithmetic went from 67.0% for a single agent to 81.8% with debate, and GSM8K went from 77.0% to 85.0%. The paper notes that agents "quickly change their opinion to a consensus answer" and that "the population almost always converges". The debate is a *convergence* mechanism. Its majority-vote baseline used fewer total samples than the debate.
- **Liang et al. (2023, [arXiv 2305.19118](https://arxiv.org/abs/2305.19118))** define **Degeneration-of-Thought**: once a model is confident, self-reflection cannot produce new thoughts. Their MAD setup (an affirmative debater, a negative debater and a judge) helped on counter-intuitive arithmetic and commonsense translation. It needed "adaptive break" and only a "modest level of tit for tat". Their judge "shows a preference to the side with the same LLM as the backbone".
- **Solo Performance Prompting** (Wang et al., 2023, [arXiv 2307.05300](https://arxiv.org/abs/2307.05300)) simulates multiple personas in *one* context. It reported gains on trivia creative writing, Codenames and logic grids, but "cognitive synergy only emerges in GPT-4" and not in GPT-3.5 or Llama2-13b. This is multi-persona without multi-agent, a cheaper baseline any multi-agent design should beat.

### 2.2 Critiques: debate ≈ voting (strong, convergent evidence)

- **Huang et al. (2023, [arXiv 2310.01798](https://arxiv.org/abs/2310.01798)), §4.** On GSM8K with gpt-3.5-turbo at equal response counts, self-consistency beat debate: 85.3 vs 83.2 at 6 responses and 88.2 vs 83.0 at 9. Their conclusion: debate's gain is "not attributed to 'self-correction', but rather to 'self-consistency'".
- **Smit et al. (2023, [arXiv 2311.17371](https://arxiv.org/abs/2311.17371)):** MAD "do[es] not reliably outperform" self-consistency and ensembling. It can win after hyperparameter tuning (for example of agreement level) but is more sensitive to settings.
- **Wang et al. (2024, [arXiv 2402.18272](https://arxiv.org/abs/2402.18272)):** a single agent with strong prompts nearly matches the best discussion method. Discussion wins only when the prompt has no demonstrations.
- **Zhang et al. (2025, [arXiv 2502.08788](https://arxiv.org/abs/2502.08788)),** now titled "Stop Overvaluing Multi-Agent Debate". Across 5 MAD methods, 9 benchmarks and 4 models, MAD often fails to beat CoT or self-consistency despite using more compute.
- **Choi et al. (2025, [arXiv 2508.17536](https://arxiv.org/abs/2508.17536)), "Debate or Vote".** Majority voting accounts for most of MAD's gain. Their model shows debate alone is a martingale over beliefs and does not raise expected correctness.
- Relatedly, plain sampling-and-voting ("Agent Forest") scales with the number of agents, and harder tasks gain more (Li et al., 2024, [arXiv 2402.05120](https://arxiv.org/abs/2402.05120)). Ensembling, not interaction, is the reliable ingredient.

### 2.3 Conformity

- Agent "societies" show conformity and consensus-seeking that mirror social psychology (Zhang et al., 2023, [arXiv 2310.02124](https://arxiv.org/abs/2310.02124)).
- **BenchForm** (Weng et al., 2025, [arXiv 2501.13381](https://arxiv.org/abs/2501.13381)) measures conformity rates across interaction protocols. Conformity rises with majority size and interaction time. Enhanced personas and reflection reduce it somewhat.
- For ideation, conformity means **discussion before independent generation homogenises the pool.** This is an inference from the reasoning-task literature. I found no direct measurement on idea diversity.

### 2.4 Discussion for creativity (contested)

**LLM Discussion** (Lu et al., 2024, [arXiv 2405.06373](https://arxiv.org/abs/2405.06373)) uses three phases (initiation, discussion, convergence) with four role-played agents over five rounds. It beat single-agent and LLM-Debate baselines on originality and elaboration for the Alternative Uses Test, Instances and Similarities. Caveats from the paper itself:

- the main judge was ChatGPT, the same family as the generator;
- LLM–human Kendall τ was 0.52 for originality and only 0.28 for elaboration;
- human raters did not show a win on the Scientific Creativity test;
- in the role-play ablation on the Alternative Uses Test, "role without discussion" scored originality 4.58 and elaboration 4.46, above the full method's 4.44 and 4.22.

The fair reading: **diverse role conditioning carries much of the effect, and the discussion's added value is unproven.**

## 3. Heterogeneous models

- **Helps on reasoning debate.** Heter-MAD randomly routes each turn to GPT-4o-mini or Llama-3.1-70B. That raised every MAD framework tested, by +2.7% to +8.2% over the same-model average (Zhang et al., 2025, [arXiv 2502.08788](https://arxiv.org/abs/2502.08788), Table 4). ReConcile's ablations say diversity from different models is "critical" to its gains (Chen et al., 2023, [arXiv 2309.13007](https://arxiv.org/abs/2309.13007)). Mixture-of-Agents layers multiple open models to beat GPT-4o on AlpacaEval 2.0 (Wang et al., 2024, [arXiv 2406.04692](https://arxiv.org/abs/2406.04692)). That is a quality result, not a diversity result.
- **Limited for open-ended diversity.** Artificial Hivemind reports **inter-model homogeneity**: mean pairwise similarity between different models' responses is 71–82%, for example DeepSeek-V3 vs GPT-4o at 0.81. The 50 most similar responses to a query typically come from about 8 different models. For "write a metaphor about time", 25 models collapse onto two clusters (Jiang et al., 2025). The authors warn that ensembles may not yield true diversity when models share alignment and training priors. They did not run ensemble experiments.
- **Correlated errors.** Across 350+ LLMs, models agree 60% of the time when both are wrong on one leaderboard. Larger, more accurate models have *more* correlated errors even across providers (Kim et al., 2025, [arXiv 2506.07962](https://arxiv.org/abs/2506.07962)).

**Net:** mixing model families is worth doing for judging (section 4) and for convergent reasoning. It is a weak lever for divergent ideation compared with varying the brief. **Contested:** reasoning-task papers and open-ended-diversity papers point in different directions.

## 4. Evaluation agents

### 4.1 Known judge biases

- **Position bias.** GPT-4 judged consistently when answer order was swapped in only 65.0% of cases. Few-shot examples raised this to 77.5% (Zheng et al., 2023, [arXiv 2306.05685](https://arxiv.org/abs/2306.05685)). By reordering, Vicuna-13B could "beat" ChatGPT on 66 of 80 queries with ChatGPT as judge (Wang et al., 2023, [arXiv 2305.17926](https://arxiv.org/abs/2305.17926)). Wang et al. propose a fix: generate evidence before scoring and average over both orders.
- **Verbosity bias.** A "repetitive list" attack, which pads answers with rephrased duplicates, fooled Claude-v1 and GPT-3.5 91.3% of the time and GPT-4 8.7% of the time (Zheng et al., 2023).
- **Self-preference.** In Zheng et al. (2023), GPT-4 favoured itself by a 10% higher win rate and Claude-v1 by 25%. Panickssery et al. (2024, [arXiv 2404.13076](https://arxiv.org/abs/2404.13076)) found that LLMs recognise their own outputs, and that self-preference strength is linearly correlated with self-recognition. Liang et al. (2023) saw judges favour the debater from their own model. Kim et al. (2025) showed judges inflate the accuracy of weaker models whose errors match their own.

### 4.2 Separate judge vs self-evaluation

- Intrinsic self-correction without external feedback does not reliably improve reasoning and sometimes degrades it (Huang et al., 2023).
- In the AI Scientist, "the automated novelty check and search are self-assessed by each model for its own ideas". The authors note over-estimation of novelty, interestingness and feasibility (Lu et al., 2024, [arXiv 2408.06292](https://arxiv.org/abs/2408.06292)).
- A **Panel of LLM evaluators (PoLL)** made of several smaller models from disjoint families beat a single GPT-4 judge and showed less intra-model bias, at more than 7× lower cost (Verga et al., 2024, [arXiv 2404.18796](https://arxiv.org/abs/2404.18796)).
- **Counterpoint (vendor guidance only).** For Anthropic's research-agent evals, "a single LLM call with a single prompt outputting scores from 0.0–1.0" against a rubric was "the most consistent and aligned with human judgements" compared with multiple judges (Anthropic, 2025). That setting was factual research with checkable criteria, not creative quality.

### 4.3 Pairwise vs pointwise; tournaments; rubrics (contested)

- **For pairwise:** PairS frames evaluation as ranking via uncertainty-guided pairwise comparisons and beats direct scoring on long-form evaluation tasks (Liu et al., 2024, [arXiv 2403.16950](https://arxiv.org/abs/2403.16950)).
- **Against pairwise:** generators can flip pairwise preferences by embedding distractor features. Pairwise preferences flipped in about 35% of cases against 9% for absolute scores (Tripathi et al., 2025, [arXiv 2504.14716](https://arxiv.org/abs/2504.14716)).
- **Tournaments:**
  - Si et al. (2024) ranked AI ideas with a Swiss-system tournament of pairwise Claude-3.5 judgements over 5 rounds. When a human reranked the same pool, only 17 of 49 top ideas overlapped with the LLM's selection.
  - The AI co-scientist uses Elo starting at 1,200. Top hypotheses get multi-turn debate matches and lower-ranked ones get single-turn comparisons. A Proximity agent's similarity graph dedupes ideas and pairs similar ones (Gottweis et al., 2025, [arXiv 2502.18864](https://arxiv.org/abs/2502.18864)).
- **Rubrics:** Anthropic's rubric judge (above) and ResearchAgent derive reviewing criteria from human judgements (Baek et al., 2024, [arXiv 2404.07738](https://arxiv.org/abs/2404.07738)). Rubrics help most when the criteria are checkable. For originality they still rest on the judge's sense of what is novel (section 4.4).

### 4.4 Judging novelty and creative quality: unreliable

- **Research ideas** (Si et al., 2024), balanced accuracy against human reviewers:

  | Judge | Balanced accuracy |
  |---|---|
  | Human–human agreement | 56.1% |
  | Claude-3.5 pairwise (best LLM) | 53.3% |
  | GPT-4o pairwise | 45.0% |
  | AI-Scientist reviewer | 43.3% |
  | Random | 50% |

  The paper names "failures of LLM self-evaluation" as an open problem.
- **Creative writing:** on the 14-test TTCW, "none of the LLMs positively correlate with the expert assessments" (Chakrabarty et al., 2024, [arXiv 2309.14556](https://arxiv.org/abs/2309.14556), CHI 2024).
- **Calibration on contested items:** LM judges and reward models are less calibrated to humans exactly where annotators disagree, which is typical of creative output (Jiang et al., 2025).
- **Retrieval-based novelty checks:**
  - Beel et al. (2025, [arXiv 2502.14297](https://arxiv.org/abs/2502.14297)) found the AI Scientist's literature review "often misclassif[ied] established concepts (e.g., micro-batching for SGD) as novel".
  - Gupta & Pruthi (2025, [arXiv 2502.16487](https://arxiv.org/abs/2502.16487)) had 13 experts examine 50 LLM-generated research documents. 24% were paraphrased or heavily borrowed from existing work, and automated plagiarism detectors failed to catch them.

**Evidence strength:** strong for the biases. Strong for "LLMs are poor novelty and creativity judges" in the measured domains (NLP research ideas and fiction).

## 5. Idea-generation systems built from agents

- **Tree of Thoughts** (Yao et al., 2023, [arXiv 2305.10601](https://arxiv.org/abs/2305.10601)). Generate k = 5 plans, have the model vote 5 times for the best, then repeat for passages. In creative writing, GPT-4 scored coherence at 7.56 for ToT vs 6.93 for CoT. Humans preferred ToT in 41 of 100 pairs and CoT in 21. The gain comes from *generate several, then select comparatively*, all with one model.
- **AI Scientist** (Lu et al., 2024, [arXiv 2408.06292](https://arxiv.org/abs/2408.06292)). An archive-driven idea loop with self-scored novelty, a Semantic Scholar novelty check and an automated reviewer. Independent evaluation found poor novelty assessment, 42% of experiments failing on code errors, and hallucinated numbers in some papers (Beel et al., 2025).
- **AI co-scientist** (Gottweis et al., 2025, [arXiv 2502.18864](https://arxiv.org/abs/2502.18864); v2 is retitled "Accelerating scientific discovery with Co-Scientist").
  - Agents: a Supervisor plus Generation, Reflection, Ranking (Elo tournament), Proximity (dedupe and clustering), Evolution and Meta-review.
  - Elo rose with test-time compute across 203 goals with "no evidence of performance saturation as measured by Elo".
  - On GPQA, selecting the top-Elo answer gave 78.4% top-1 accuracy, suggesting Elo tracks correctness where ground truth exists.
  - Experts rated novelty 3.64/5 and impact 3.09/5 on 11 goals.
  - The authors concede Elo is auto-evaluated and "may favour results with attributes that do not necessarily align with scientists' preferences".
  - In the portion I read, I found **no component ablation** (for example, with vs without Proximity, or debate vs single-turn matches).
- **Si et al. (2024)** used retrieval-augmented generation, 4,000 seeds, deduplication and a Swiss-tournament ranker. AI ideas were judged *more novel* than expert ideas (p < 0.05) and slightly less feasible. The ranker disagreed substantially with human reranking, and duplication capped the yield.
- **ResearchAgent** (Baek et al., 2024, [arXiv 2404.07738](https://arxiv.org/abs/2404.07738)) uses literature graph retrieval plus multiple reviewing agents with human-elicited criteria for iterative refinement. It reports gains under both human and model evaluation.

**What the ablations and audits show.** The robust parts are:

- over-generate, then deduplicate (Si et al.; co-scientist Proximity);
- comparative ranking over many candidates (ToT; co-scientist; Si et al.);
- grounding in retrieved literature.

The weak parts are self-assessed novelty and LLM-judged final quality. No system I read isolates the contribution of *multiple agents* against one model running the same stages sequentially.

## 6. Practical agent architecture (vendor guidance)

- **Anthropic, "How we built our multi-agent research system"** (2025, [link](https://www.anthropic.com/engineering/multi-agent-research-system)).
  - An Opus 4 lead with Sonnet 4 subagents beat single-agent Opus 4 by 90.2% on an internal research eval.
  - Agents use about 4× the tokens of chat and multi-agent systems about 15×. "Token usage by itself explains 80% of the variance."
  - Domains that need shared context or have many dependencies "are not a good fit for multi-agent systems today", and most coding tasks have fewer truly parallelisable parts.
  - Briefs must include "an objective, an output format, guidance on the tools and sources to use, and clear task boundaries". Without them, agents "duplicate work, leave gaps".
  - Subagents should write outputs to the filesystem rather than passing everything through the lead, to avoid information loss (the "game of telephone").
  - Synchronous lead-waits-for-batch execution is a named bottleneck.
- **Anthropic, "Building effective agents"** (2024, [link](https://www.anthropic.com/engineering/building-effective-agents)).
  - Find "the simplest solution possible, and only increas[e] complexity when needed".
  - *Parallelization – voting* means running the same task several times "to get diverse outputs".
  - *Orchestrator-workers* suits tasks whose subtasks cannot be predicted.
  - *Evaluator-optimizer* works "when we have clear evaluation criteria".
- **Claude Code subagents docs** ([link](https://code.claude.com/docs/en/sub-agents), read 2026-12-01).
  - A non-fork subagent "starts with a fresh, isolated context window". It does not see the conversation history, only "the delegation prompt Claude writes".
  - It *does* receive the CLAUDE.md hierarchy and git status, so "fresh" subagents still share standing instructions.
  - A **fork** "inherits the entire conversation so far" (same system prompt, tools, model and history) and shares the parent's prompt cache. That makes it cheaper, but it carries all the parent's priors. The docs suggest forks "when you want to try several approaches in parallel from the same starting point".
  - Only the final result returns to the parent.
  - Running many subagents that return detailed results "can consume significant context".
- **OpenAI, "A practical guide to building agents"** ([PDF](https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf)).
  - "Maximize a single agent's capabilities first. More agents ... can introduce additional complexity and overhead."
  - Split agents for complex conditional logic or tool overload.
  - Describes the manager (agents-as-tools) and decentralized (handoff) patterns.
- **Cognition, "Don't Build Multi-Agents"** (Yan, 2025, [link](https://cognition.com/blog/dont-build-multi-agents)). This is a vendor post, not a paper.
  - "Share context, and share full agent traces, not just individual messages."
  - "Actions carry implicit decisions, and conflicting decisions carry bad results."
  - Its Flappy Bird example shows subagents misreading under-specified subtasks.
- **Empirical failure taxonomy.** MAST covers 1,600+ traces across 7 multi-agent frameworks. It finds 14 failure modes in three groups (system design, inter-agent misalignment, task verification) and notes that multi-agent gains on benchmarks "are often minimal" (Cemri et al., 2025, [arXiv 2503.13657](https://arxiv.org/abs/2503.13657)).

## 7. Cost-benefit and failure modes for ideation

| Failure mode | What happens | Evidence |
|---|---|---|
| Homogenised briefs | Identical briefs give near-duplicate pools; agents in parallel buy samples, not diversity | Si et al. 2024; Jiang et al. 2025; Meincke et al. 2024 |
| Shared examples or anchors | Seed ideas in every brief pull all agents to the same region | Meincke et al. 2024 |
| Forked context | A fork inherits the parent's framing, so there is no isolation benefit for divergence | Claude Code docs |
| Premature discussion | Conformity and convergence shrink the pool | Du et al. 2023; Zhang et al. 2023; Weng et al. 2025 |
| Lossy hand-off or summary bottleneck | The orchestrator receives summaries only, drops detail, and its own taste filters the pool | Anthropic 2025; Claude Code docs; Cognition 2025 |
| Self-judging | The generator over-rates its own ideas, and the same model family favours itself | Panickssery et al. 2024; Lu et al. 2024; Liang et al. 2023 |
| Judge as novelty oracle | Misses prior art and plagiarism | Beel et al. 2025; Gupta & Pruthi 2025; Si et al. 2024 |
| Cost | About 15× chat tokens; returns diminish as the idea space depletes (about 750 ideas in Meincke) | Anthropic 2025; Meincke et al. 2024 |

**When it pays:**

- the space is large and can be partitioned (different sub-domains, strategies, constraints or lenses);
- each worker needs heavy independent retrieval or tool use;
- you need wall-clock parallelism;
- the selection stage can use criteria that are cheap to verify.

**When it does not:**

- a single good prompt can already enumerate the space (CoT list, verbalized sampling, in-context regeneration);
- the ideas depend on shared context the briefs would have to compress;
- the "agents" differ only in name.

## Design rules this implies

1. **Vary the input, not just the context.** Give each generator a distinct brief: a different strategy, sub-space, constraint, intent or lens. Never give N agents the same brief. **[Strong]** (Si et al. 2024; Jiang et al. 2025; Zhang et al. 2025 NoveltyBench; Ahmed et al. 2025; Meincke et al. 2024)
2. **Use fresh-context (non-fork) subagents for divergent generation, and keep the parent's draft ideas and examples out of their briefs.** **[Moderate]** for the anchoring effect of shared examples (Meincke et al. 2024); **[vendor-guidance-only]** for what forks and fresh subagents see (Claude Code docs).
3. **Inside each generator, ask for many ideas in one call with explicit "different from the above" pressure.** Use a CoT list or verbalized sampling, and run in-context regeneration until saturation, rather than one idea per agent. **[Moderate]** (NoveltyBench; Verbalized Sampling; Meincke et al. 2024)
4. **Generate independently first; allow interaction only after the pool is frozen.** Never run discussion or debate before independent generation. **[Moderate]** Conformity and convergence are strong on reasoning tasks; the effect on idea pools is inferred (Du et al. 2023; Zhang et al. 2023; Weng et al. 2025).
5. **Do not use debate where majority vote or self-consistency would do.** Compare any debate stage against an equal-budget vote baseline. **[Strong]** (Huang et al. 2023; Smit et al. 2023; Wang et al. 2024; Zhang et al. 2025; Choi et al. 2025)
6. **Personas and roles are a cheap diversity knob with a small, inconsistent effect.** Prefer substantive strategy or constraint differences over celebrity personas. **[Weak–moderate]** (Meincke et al. 2024; Lu et al. 2024 ablation; Wang et al. 2023 SPP, GPT-4-only)
7. **Mixing model families helps judging and convergent reasoning more than divergent ideation.** Do not count on it to break the hivemind. **[Moderate, contested]** (Zhang et al. 2025 Heter-MAD; Chen et al. 2023; vs Jiang et al. 2025; Kim et al. 2025)
8. **Deduplicate explicitly (embedding similarity or clustering) before evaluation.** Expect most raw ideas to be near-duplicates. **[Strong]** (Si et al. 2024; co-scientist Proximity agent)
9. **The judge must not be the generator, and ideally not the same model family.** Use a panel of different-family judges where you can. **[Strong]** for self-preference (Zheng et al. 2023; Panickssery et al. 2024; Liang et al. 2023); **[moderate]** for panels (Verga et al. 2024; Kim et al. 2025).
10. **Debias every comparative judgement.** Swap positions and aggregate, have the judge state evidence before the verdict, and control for length. **[Strong]** (Zheng et al. 2023; Wang et al. 2023)
11. **Use comparative (pairwise or tournament) ranking to shortlist from a large pool, plus an anchored rubric.** Do not rely on pairwise alone where generators could exploit surface features. **[Moderate, contested]** (Liu et al. 2024; Yao et al. 2023; Gottweis et al. 2025 vs Tripathi et al. 2025)
12. **Treat LLM novelty and creativity scores as a coarse filter, not a verdict.** A human (or ground truth) makes the final pick from the shortlist. **[Strong]** (Si et al. 2024; Chakrabarty et al. 2024; Jiang et al. 2025)
13. **Do not trust automated literature-search novelty checks to catch prior art.** Show the retrieved neighbours to the human, not a "novel: true" flag. **[Moderate]** (Beel et al. 2025; Gupta & Pruthi 2025; Lu et al. 2024 own caveat)
14. **Write each worker's full output to a file and have the selector read the files.** Do not funnel the pool through the orchestrator's summary. **[Vendor-guidance-only]** (Anthropic 2025; Claude Code docs; Cognition 2025)
15. **Brief each worker with an objective, output format, sources and boundaries, plus an explicit "your slice is X, others cover Y".** **[Vendor-guidance-only]** (Anthropic 2025)
16. **Start with one agent and a good list prompt; add agents only when the space can be partitioned or each slice needs heavy independent retrieval.** Budget for about 15× tokens and stop when new ideas' similarity to the pool plateaus. **[Moderate]** for depletion (Meincke et al. 2024; Si et al. 2024); **[vendor-guidance-only]** for cost and fit (Anthropic 2025; OpenAI guide; Anthropic 2024).
17. **Ablate your own pipeline** (single agent vs multi-agent at equal token budget) before keeping the extra agents. No published ideation system has shown the multi-agent part is what helps. **[Weak]**: this is an absence of evidence (co-scientist reports no ablation; Cemri et al. 2025 find minimal gains).

## What I did not verify

- The AI co-scientist HTML was truncated after the drug-repurposing section. I did not read its later sections, so a component ablation there cannot be fully ruled out.
- The LLM Discussion role-play ablation numbers (Appendix I) were read through a summarising fetch, not a direct table read.
- NoveltyBench's in-context-regeneration numbers are shown only in a figure. The direction is from the text; the magnitudes are not stated.
- No source directly measured conformity's effect on *idea-pool* diversity, so rule 4 extrapolates from reasoning-task results.

## References

- Ahmed, E. et al. (2025). Intent Factored Generation: Unleashing the Diversity in Your Language Model. [arXiv:2506.09659](https://arxiv.org/abs/2506.09659)
- Anthropic (2024). Building effective agents. https://www.anthropic.com/engineering/building-effective-agents
- Anthropic (2025). How we built our multi-agent research system. https://www.anthropic.com/engineering/multi-agent-research-system
- Anthropic. Claude Code docs: Subagents. https://code.claude.com/docs/en/sub-agents (read 2026-12-01)
- Baek, J. et al. (2024). ResearchAgent: Iterative Research Idea Generation over Scientific Literature with Large Language Models. [arXiv:2404.07738](https://arxiv.org/abs/2404.07738)
- Beel, J. et al. (2025). Evaluating Sakana's AI Scientist: Bold Claims, Mixed Results, and a Promising Future? [arXiv:2502.14297](https://arxiv.org/abs/2502.14297)
- Cemri, M. et al. (2025). Why Do Multi-Agent LLM Systems Fail? [arXiv:2503.13657](https://arxiv.org/abs/2503.13657)
- Chakrabarty, T. et al. (2024). Art or Artifice? Large Language Models and the False Promise of Creativity. CHI 2024. [arXiv:2309.14556](https://arxiv.org/abs/2309.14556)
- Chen, J. C.-Y. et al. (2023). ReConcile: Round-Table Conference Improves Reasoning via Consensus among Diverse LLMs. [arXiv:2309.13007](https://arxiv.org/abs/2309.13007)
- Choi, H. K. et al. (2025). Debate or Vote: Which Yields Better Decisions in Multi-Agent Large Language Models? [arXiv:2508.17536](https://arxiv.org/abs/2508.17536)
- Du, Y. et al. (2023). Improving Factuality and Reasoning in Language Models through Multiagent Debate. [arXiv:2305.14325](https://arxiv.org/abs/2305.14325)
- Gottweis, J. et al. (2025). Towards an AI co-scientist (v2: Accelerating scientific discovery with Co-Scientist). [arXiv:2502.18864](https://arxiv.org/abs/2502.18864)
- Gupta, T. & Pruthi, D. (2025). All That Glitters is Not Novel: Plagiarism in AI Generated Research. [arXiv:2502.16487](https://arxiv.org/abs/2502.16487)
- Huang, J. et al. (2023). Large Language Models Cannot Self-Correct Reasoning Yet. [arXiv:2310.01798](https://arxiv.org/abs/2310.01798)
- Jiang, L. et al. (2025). Artificial Hivemind: The Open-Ended Homogeneity of Language Models (and Beyond). [arXiv:2510.22954](https://arxiv.org/abs/2510.22954)
- Kim, E. et al. (2025). Correlated Errors in Large Language Models. [arXiv:2506.07962](https://arxiv.org/abs/2506.07962)
- Li, J. et al. (2024). More Agents Is All You Need. [arXiv:2402.05120](https://arxiv.org/abs/2402.05120)
- Liang, T. et al. (2023). Encouraging Divergent Thinking in Large Language Models through Multi-Agent Debate. [arXiv:2305.19118](https://arxiv.org/abs/2305.19118)
- Liu, Y. et al. (2024). Aligning with Human Judgement: The Role of Pairwise Preference in Large Language Model Evaluators. [arXiv:2403.16950](https://arxiv.org/abs/2403.16950)
- Lu, C. et al. (2024). The AI Scientist: Towards Fully Automated Open-Ended Scientific Discovery. [arXiv:2408.06292](https://arxiv.org/abs/2408.06292)
- Lu, L.-C. et al. (2024). LLM Discussion: Enhancing the Creativity of Large Language Models via Discussion Framework and Role-Play. [arXiv:2405.06373](https://arxiv.org/abs/2405.06373)
- Meincke, L., Mollick, E. & Terwiesch, C. (2024). Prompting Diverse Ideas: Increasing AI Idea Variance. [arXiv:2402.01727](https://arxiv.org/abs/2402.01727)
- OpenAI (2025). A practical guide to building agents. https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf
- Panickssery, A., Bowman, S. R. & Feng, S. (2024). LLM Evaluators Recognize and Favor Their Own Generations. [arXiv:2404.13076](https://arxiv.org/abs/2404.13076)
- Si, C., Yang, D. & Hashimoto, T. (2024). Can LLMs Generate Novel Research Ideas? A Large-Scale Human Study with 100+ NLP Researchers. [arXiv:2409.04109](https://arxiv.org/abs/2409.04109)
- Smit, A. et al. (2023). Should we be going MAD? A Look at Multi-Agent Debate Strategies for LLMs. [arXiv:2311.17371](https://arxiv.org/abs/2311.17371)
- Tripathi, T. et al. (2025). Pairwise or Pointwise? Evaluating Feedback Protocols for Bias in LLM-Based Evaluation. [arXiv:2504.14716](https://arxiv.org/abs/2504.14716)
- Verga, P. et al. (2024). Replacing Judges with Juries: Evaluating LLM Generations with a Panel of Diverse Models. [arXiv:2404.18796](https://arxiv.org/abs/2404.18796)
- Wang, J. et al. (2024). Mixture-of-Agents Enhances Large Language Model Capabilities. [arXiv:2406.04692](https://arxiv.org/abs/2406.04692)
- Wang, P. et al. (2023). Large Language Models are not Fair Evaluators. [arXiv:2305.17926](https://arxiv.org/abs/2305.17926)
- Wang, Q. et al. (2024). Rethinking the Bounds of LLM Reasoning: Are Multi-Agent Discussions the Key? [arXiv:2402.18272](https://arxiv.org/abs/2402.18272)
- Wang, X. et al. (2022). Self-Consistency Improves Chain of Thought Reasoning in Language Models. [arXiv:2203.11171](https://arxiv.org/abs/2203.11171)
- Wang, Z. et al. (2023). Unleashing the Emergent Cognitive Synergy in Large Language Models: A Task-Solving Agent through Multi-Persona Self-Collaboration (Solo Performance Prompting). [arXiv:2307.05300](https://arxiv.org/abs/2307.05300)
- Weng, Z. et al. (2025). Do as We Do, Not as You Think: the Conformity of Large Language Models. [arXiv:2501.13381](https://arxiv.org/abs/2501.13381)
- West, P. & Potts, C. (2025). Base Models Beat Aligned Models at Randomness and Creativity. [arXiv:2505.00047](https://arxiv.org/abs/2505.00047)
- Yan, W. / Cognition (2025). Don't Build Multi-Agents. https://cognition.com/blog/dont-build-multi-agents
- Yao, S. et al. (2023). Tree of Thoughts: Deliberate Problem Solving with Large Language Models. [arXiv:2305.10601](https://arxiv.org/abs/2305.10601)
- Zhang, H. et al. (2025). Stop Overvaluing Multi-Agent Debate — We Must Rethink Evaluation and Embrace Model Heterogeneity (v1 title: If Multi-Agent Debate is the Answer, What is the Question?). [arXiv:2502.08788](https://arxiv.org/abs/2502.08788)
- Zhang, Jiayi et al. (2025). Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity. [arXiv:2510.01171](https://arxiv.org/abs/2510.01171)
- Zhang, Jintian et al. (2023). Exploring Collaboration Mechanisms for LLM Agents: A Social Psychology View. [arXiv:2310.02124](https://arxiv.org/abs/2310.02124)
- Zhang, Y. et al. (2025). NoveltyBench: Evaluating Language Models for Humanlike Diversity. [arXiv:2504.05228](https://arxiv.org/abs/2504.05228)
- Zheng, L. et al. (2023). Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena. [arXiv:2306.05685](https://arxiv.org/abs/2306.05685)
