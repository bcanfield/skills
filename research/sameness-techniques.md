# Techniques that measurably reduce LLM output sameness

Resolves issue #2. Sources are arXiv abstracts/pages and, for verbalized sampling, the paper's HTML body (first ~100k of 234k chars read). Where only an abstract was read, that is stated. No technique below was run by us.

## Ranked by evidence strength

| # | Technique | Evidence | Strength | Single-session skill? |
|---|-----------|----------|----------|-----------------------|
| 1 | Chain-of-thought before ideating | [Meincke et al. 2024](https://arxiv.org/abs/2402.01727) (GPT-4): CoT gave the highest idea diversity of all prompts tested, near human-group level. [Deng et al. 2026](https://arxiv.org/abs/2602.20408): CoT reduces fixation on early outputs; best when combined with personas. | Moderate: two experimental papers, one task family (product ideation), abstracts only read, no effect sizes. | Yes, free. |
| 2 | Verbalized sampling (ask for N candidates with probabilities, in one call) | [Zhang et al. 2025](https://arxiv.org/abs/2510.01171): 1.6-2.1x semantic diversity on poems/stories/jokes; human study (1-4 scale, VS-Standard vs direct): poem 1.90 -> 2.39, story 2.74 -> 3.06, joke 1.83 -> 3.01. Recovers ~66.8% of the base model's diversity. Gains larger on larger models (1.5-2x). Orthogonal to temperature. | Moderate-strong for creative writing: 10 models, 100 prompts per task, 90 human annotators. Quality claimed "comparable", not quantified in what I read; the paper's 25.7% human-score claim is unverified. LLM judge is Claude-3.7-Sonnet. Authors' own method, preprint. | Yes. One call, k candidates; cost is one longer output. Its limitations appendix lists latency and model-scale dependence. |
| 3 | Persona / perspective injection | [Kambhatla et al., EMNLP Findings 2025](https://arxiv.org/abs/2505.17390): personas raise lexical diversity, more in larger models, but fine-grained personas add little over a length cutoff. Deng et al.: ordinary-person personas improve knowledge partitioning but amplify fixation; with CoT, diversity beat humans. | Mixed. Lexical diversity is a weak proxy for ideas. Helps mainly paired with CoT. | Yes. Vary persona per candidate; coarse personas suffice. |
| 4 | Multiple independent generations (fresh contexts) | Deng et al.: independent LLM sessions are LESS diverse than independent humans, so resampling alone does not close the gap. [NoveltyBench](https://arxiv.org/abs/2504.05228) (20 models): in-context regeneration elicits more diversity, but models still lack distributional diversity. | Moderate that naive resampling is insufficient; favours in-context (seeing prior outputs) over blind fresh sessions. | Yes. Fresh context mainly removes the user's framing bias; it won't diversify by itself. |
| 5 | Random stimuli / unrelated words | [Agrawal & Goyal 2026](https://arxiv.org/abs/2601.18053): prepending random words raised diversity across several LLMs on list tasks (Gemma3-4B median items 22 -> 32; figure from a search summary, not verified). | Weak. Single preprint, list-naming tasks, no quality analysis read. Benchmark papers warn random is not creative. | Yes, trivial. Needs a quality filter. |
| 6 | Listing and excluding obvious answers | No direct benchmark found for prompt-level exclusion lists. Related: [Avoidance Decoding](https://arxiv.org/abs/2509.02170) penalises similarity to earlier outputs at decode time (not promptable); NoveltyBench says in-context regeneration helps. | Weak/indirect. Plausible, untested as such. | Yes. Mechanism sound (model sees its earlier answers); effect size unknown. |
| 7 | Cross-domain analogy, web novelty checks, human-specific context | No primary study found measuring sameness reduction for any of these. Meincke et al. (below) attribute part of the convergence to users giving similar prompts, which supports human-specific context, but that is read only via press coverage. | Anecdotal / mechanism-only. Do not claim a measured benefit. | Yes (web check needs a search tool; fallback: skip). |

## Context: the problem is real and measured

- [Padmakumar & He, ICLR 2024](https://arxiv.org/abs/2309.05196): essays co-written with InstructGPT, not base GPT-3, became more alike across authors; the model's text caused it.
- [Doshi & Hauser, Science Advances 2024](https://doi.org/10.1126/sciadv.adn5290): GPT-4 story ideas made stories more creative individually but more similar to each other (search summary).
- Meincke, Nave, Terwiesch, Nature Human Behaviour 2025 (secondary coverage only): ChatGPT-assisted brainstorming less diverse in 37 of 45 comparisons. They recommend CoT and varied prompts.
- [Kirk et al.](https://arxiv.org/abs/2310.06452): RLHF substantially narrows output diversity vs SFT.
- [Jiang et al., Artificial Hivemind, NeurIPS 2025 D&B oral](https://arxiv.org/abs/2510.22954): different models give strikingly similar open-ended answers. Metrics not read (abstract only).
- NoveltyBench: 20 SOTA models show far less diversity than humans; larger models often less diverse than smaller ones.
- Temperature: [Peeperkorn et al., ICCC 2024](https://arxiv.org/abs/2405.00492) (Llama 2-Chat, narrative task): weak correlation with novelty, moderate with incoherence, none with typicality. Supports the draft's claim that temperature is not the fix (one model, one task; abstract/summary only).

## Takeaways for the spec

1. Best-supported single-session recipe: CoT plus several candidates in one call (verbalized-sampling style), each under a different persona or angle. The evidence is two separate paper families, not one study testing the combination.
2. Plain resampling in fresh contexts is not a diversity technique on its own; do not rely on it. Awareness of earlier outputs is what helped in NoveltyBench.
3. Cross-domain analogy, web novelty checks and human context are unmeasured here; keep them as judgement-based steps and say so.
4. Gains concentrate in larger models and creative-writing-style tasks. Quality was mostly unmeasured or LLM-judged. Diversity metrics can be gamed by randomness.
5. The draft's "Why it happens" claims 1-3 and 5 are backed above; claim 4 (model can't flag a cliche) has no source found here.

## Not verified

- Full text of Meincke 2024 and Deng 2026 (abstract only; no effect sizes, models, or quality measures).
- Nature Human Behaviour paper (secondary coverage only); Doshi & Hauser via search summary.
- Verbalized sampling cost figures and limitations appendix (second half of the HTML unread).
- Random-concepts effect sizes (search summary only).
- Any quality-preservation claim for techniques 3-7.
