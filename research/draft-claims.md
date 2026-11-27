# Verifying the claims in `drafts/creativity/SKILL.md`

Ticket: bcanfield/skills#3. Sources were read from arXiv abstracts and PDFs, Europe PMC abstracts and PMC full text (2026-11-27). Where only an abstract was read, it says so.

## Summary

| # | Claim | Verdict |
|---|-------|---------|
| 1 | Preference tuning (RLHF) reduces output diversity ("mode collapse") | Holds with rewording |
| 2 | Different models overlap heavily | Holds (the cause is a hypothesis) |
| 3 | AI-assisted stories rated more creative but more alike | Holds with rewording |
| 4 | GPT-4 outscores most people on divergent-thinking tests | Holds with rewording |
| 5 | Higher temperature: less coherent, barely more novel | Holds with rewording |

## 1. RLHF reduces output diversity ("mode collapse")

Verdict: holds with rewording.

- Kirk, Mediratta, Nalmpantis, Luketina, Hambro, Grefenstette, Raileanu, "Understanding the Effects of RLHF on LLM Generalisation and Diversity", 2023 (ICLR 2024). https://arxiv.org/abs/2310.06452 . Abstract: "RLHF significantly reduces output diversity compared to SFT across a variety of measures." The comparison is RLHF against SFT, not against the pretrained base model.
- Padmakumar and He, "Does Writing with Language Models Reduce Content Diversity?", ICLR 2024. https://arxiv.org/abs/2309.05196 . Writing with InstructGPT (feedback-tuned), but not base GPT-3, reduced diversity across authors; they attribute it to the model's contributions.
- Cause of the narrowing: Zhang et al., "Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity", 2025. https://arxiv.org/abs/2510.01171 . They argue the main driver is "typicality bias in preference data, whereby annotators systematically favor familiar text", not the algorithm. This supports "raters favour the familiar", but it is one paper's argument, not settled fact.
- "Mode collapse" is the label this literature (e.g. Zhang et al.) uses for post-training diversity loss. It is borrowed from GAN terminology.

Wording notes:
- Kirk et al. measured RLHF against SFT. The "wide range after pretraining" half of the story rests on general knowledge, not on this citation. Suggested: "Preference tuning narrows it. Studies find RLHF-tuned models produce less diverse output than models tuned with supervised fine-tuning alone."
- "Raters favour the familiar" should read as a leading explanation ("research points to ...").

## 2. Different models overlap heavily

Verdict: holds. The cause is a hypothesis.

- Jiang et al., "Artificial Hivemind: The Open-Ended Homogeneity of Language Models (and Beyond)", 2025 (NeurIPS 2025). https://arxiv.org/abs/2510.22954 . Only the abstract was read: different models give "strikingly similar outputs" on 26K open-ended queries (Infinity-Chat), alongside repetition within a single model.
- Wenger and Kenett, "Large language models are homogeneously creative", PNAS Nexus, 2026 (preprint "We're Different, We're the Same: Creative Homogeneity Across LLMs", 2025, https://arxiv.org/abs/2501.19361 ). Full text read via PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC13010328/ . On the Alternative Uses Task, population variability was about 0.46 for LLMs vs 0.70 for humans; the pattern held across three tasks. Individual originality was roughly comparable to humans.
- Causes: Wenger and Kenett do not test them. They suggest shared training data, architecture and optimisation, but the within-family evidence was weak (the Llama family drop was not significant). Their main hypothesis is similar internal representations across models; alignment tuning is plausible but untested.

Wording notes: the draft's "likely because they share training data and tuning methods" is hedged, but the leading hypothesis is representational similarity. Suggested: "different models overlap heavily, possibly because they learn similar representations from similar data and tuning."

## 3. AI-assisted stories rated more creative but more alike

Verdict: holds with rewording.

- Doshi and Hauser, "Generative AI enhances individual creativity but reduces the collective diversity of novel content", Science Advances 10(28), 2024. https://www.science.org/doi/10.1126/sciadv.adn5290 (403 to the fetcher; read via PMC https://pmc.ncbi.nlm.nih.gov/articles/PMC11244532/ and the arXiv version 2312.00506).
- 293 writers, 600 evaluators. Writers given AI story ideas: novelty up 5.4% (one idea) to 8.1% (five ideas), usefulness up 3.7% to 9.0%. Stories were also rated better written and more enjoyable. AI-assisted stories were more similar to each other, and about 5% closer to the AI-generated ideas.
- Gains were largest for less creative writers; highly creative writers gained little. Authors flag limits: very short stories (8 sentences), controlled AI use, online participants rather than professional writers.

Wording notes: "writers using AI" overstates. Writers were given AI-generated story ideas, and the effect was modest and concentrated in less creative writers. Suggested: "In one study, writers given AI-generated story ideas wrote stories rated modestly more creative, but those stories were more similar to one another than stories written without AI."

## 4. GPT-4 outscores most people on divergent-thinking tests

Verdict: holds with rewording.

- Hubert, Awa, Zabelina, "The current state of artificial intelligence generative language models is more creative than humans on divergent thinking tasks", Scientific Reports, 2024. https://doi.org/10.1038/s41598-024-53303-w . 151 humans vs GPT-4 on the Alternative Uses Task, Consequences Task and Divergent Association Task (read via the Europe PMC abstract; full text was blocked): AI "robustly more creative" on each; controlling for fluency, more original and elaborate.
- Counterpoint: Koivisto and Grassini, "Best humans still outperform artificial intelligence in a creative divergent thinking task", Scientific Reports, 2023. https://doi.org/10.1038/s41598-023-40858-3 . 256 humans vs three chatbots on the AUT (abstract only): AI better on average, but "the best human ideas still matched or exceed those of the chatbots." Not GPT-4 alone.
- Both compare against participant averages, and these tasks measure divergent-thinking scores, not real-world creativity.

Wording notes: "outscores most people" is a fair gloss of "outperforms the human average", but name the tests and the caveat. Suggested: "GPT-4 scored above the average human participant on standard divergent-thinking tests, though the best human responses still matched or beat it."

## 5. Raising temperature reduces coherence, barely increases novelty

Verdict: holds with rewording.

- Peeperkorn, Kouwenhoven, Brown, Jordanous, "Is Temperature the Creativity Parameter of Large Language Models?", ICCC 2024. https://arxiv.org/abs/2405.00492 . Temperature is "weakly correlated with novelty, and unsurprisingly, moderately correlated with incoherence, but there is no relationship with either cohesion or typicality." The authors conclude its influence on creativity is "far more nuanced and weak" than the "creativity parameter" claim suggests.
- Limits: a single open model (a quantised Llama 2 variant), story generation only, 36 human raters; the authors name the study size as the key limitation.

Wording notes: "less coherent" is a little stronger than "moderately correlated with incoherence" (the paper found no effect on cohesion), and it rests on one small study. Suggested: "In one study, higher temperature was moderately linked to incoherence but only weakly to novelty." The line "Noise isn't a new idea" is rhetoric and unaffected.

## Not verified

- Full text of Hubert et al. and of Jiang et al. (abstracts only); Koivisto and Grassini (abstract only).
- The draft's point 4 ("the model can't flag a cliché") and the "wide range after pretraining" statement carry no citation and were outside the ticket.
