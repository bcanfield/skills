# Writing process prompts that LLMs actually follow

Research question: how should a multi-step process prompt (a skill, or a procedure in a system prompt) be written so that a model follows it reliably and the instructions change what it does? The intended use is a procedure that makes a model generate and then select ideas, but this note covers the writing question in general, not creativity.

Sources are vendor documentation (Anthropic, OpenAI, Google) and papers on arXiv. Every source cited here was opened, and its arXiv ID and title were checked against the arXiv API on 2026-12-01. Many of the empirical results come from 2022–2024 models (GPT-3/3.5/4, Llama 2, Claude 1–3). Where a finding may not carry over to current frontier models, the text says so.

## Summary

- **Clarity and completeness beat tricks.** The best-supported levers are a fully specified task given up front, steps listed in order, and explicit success criteria. When Huang et al. (2023) simply wrote a better initial prompt, it outperformed the earlier paper's self-correction loop. Laban et al. (2025) found that the same task spread over several turns lost 39% on average.
- **Emotional, threat, tip and politeness framing are folklore.** EmotionPrompt reported gains on 2023 models. A controlled 2025 test of tipping and threatening on GPQA and MMLU-Pro found no significant effect on aggregate scores (Meincke et al., 2025b). Each vendor now advises against all-caps and "overly persuasive" wording. Anthropic says the latest Claude models *over*-trigger on "CRITICAL: You MUST".
- **Personas do little for objective accuracy.** In 162 roles × 9 open models on MMLU, no persona reliably beat the no-persona control, and picking the best persona automatically was about as good as random (Zheng et al., 2023/2024). A role can still set tone and domain framing, which is what vendors recommend it for.
- **Negation is a real weak point, but a narrow one.** "Don't do X" fails most when X is something the model is strongly inclined to produce. Naming X can even prime it (Jang et al., 2022; Rana, 2026; Mann et al., 2025). Simple avoidance constraints held up better than other constraint types under load (Mittal, 2026). Practical rule: say what to do instead, and keep a prohibition only as a short, precise backstop.
- **Compliance falls as instructions pile up, and the drop depends on the model.** On IFScale, frontier reasoning models stay near 98% at 100 simple instructions but fall to 63–69% at 500. Weaker models collapse much earlier (Jaroslawicz et al., 2025). A demanding main task also degrades side constraints, and the constraints in turn hurt the main task (Mittal, 2026).
- **Position matters.** Material in the middle of a long context gets used less (Liu et al., 2023). Vendors say to put long data first and the instructions or query last, and to repeat critical constraints at the end. A trailing reminder restored most lost format compliance in one study (Mittal, 2026).
- **Examples are the strongest steering tool and the strongest anchor.** Demonstrations mostly teach format, label space and style, not task knowledge (Min et al., 2022; Long et al., 2024). Outputs copy their style even when not asked to (Long et al., 2024), and models reuse sample phrases word for word (OpenAI GPT-4.1 guide). Use several varied examples, or none, where variety matters.
- **A model cannot reliably critique itself without an outside signal.** With no external feedback, self-correction on reasoning tasks often makes results worse (Huang et al., 2023; Stechly et al., 2023). It works when there is reliable external feedback (tests, tools, ground truth) or the task suits it (Kamoi et al., 2024). Self-Refine's gains came from specific, actionable feedback on open-ended tasks and were near zero on math (Madaan et al., 2023).
- **LLM judges are biased in predictable ways.** They favour the first position, the longer answer and their own (low-perplexity) text (Zheng et al., 2023; Wang et al., 2023; Panickssery et al., 2024; Wataoka et al., 2024). They also favour certain option labels (Zheng et al., 2023b). A selection step in a procedure has to design around this: swap the order, judge against a checklist, and use a different model or separate context.
- **Explicit checklists and rubrics help evaluation, modestly.** Instruction-specific yes/no checklists raised exact agreement with humans from 46.4% to 52.2% (Cook et al., 2024). Rubric-conditioned evaluation is how Prometheus matches GPT-4 (Kim et al., 2023). Raw rubric answers still disagree with humans without calibration (Hashemi et al., 2024).
- **Chain-of-thought is no longer a free win.** Prompted CoT helps mainly on maths and symbolic tasks (Sprague et al., 2024). It adds little for models that already reason (Meincke et al., 2025a). It can hurt on tasks where verbal deliberation hurts humans, by up to 36 points (Liu et al., 2024).
- **Models do not count unless made to.** No model tested counted spontaneously when asked for a sequence of N items, though some could when told to count explicitly (Hou et al., 2025). Making the model count out loud with explicit markers fixes length targets: GPT-4.1 went from under 30% to over 95% exact-length compliance (Xie & Lee, 2025).
- **Format affects output and is model-specific.** Meaning-preserving format changes moved accuracy by up to 76 points on LLaMA-2-13B (Sclar et al., 2023). Larger models are more robust (He et al., 2024). Strict output formats such as JSON can degrade reasoning (Tam et al., 2024). Pick one structure, use it consistently, and test.

## 1. What the vendors say

### Anthropic: prompting best practices (current Claude models)

The [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) page covers models up to Claude Opus 5.5 and Fable 5.2. Its main points:

- **Be clear and direct.** Treat the model as "a brilliant but new employee who lacks context on your norms". Use numbered steps "when the order or completeness of steps matters". If you want more than the minimum, ask for it explicitly.
- **Explain why.** "Providing context or motivation behind your instructions, such as explaining to Claude why such behavior is important… Claude can generalize from the explanation." The page's example: instead of "NEVER use ellipses", say that the output goes to a text-to-speech engine, which cannot pronounce them.
- **Say what to do, not what not to do.** Instead of "Do not use markdown", write "Your response should be composed of smoothly flowing prose paragraphs." Also match the prompt's own style to the output style you want.
- **Soften aggressive language.** "If your prompts were designed to reduce undertriggering on tools or skills, these models might now overtrigger. The fix is to soften any aggressive language. Where you might have said 'CRITICAL: You MUST use this tool when...,' you can use more normal prompting such as 'Use this tool when...'". The migration notes also say to dial back anti-laziness and "if in doubt, use [tool]" prompting.
- **Examples.** "One of the most reliable ways to steer… output format, tone, and structure". Use 3–5, make them relevant and *diverse* "so Claude doesn't pick up unintended patterns", and wrap them in `<example>` tags.
- **XML tags** separate instructions, context, examples and inputs. Use consistent tag names.
- **Long context.** Put long documents first and the query last: "Queries at the end can improve response quality by up to 30 percent in tests."
- **Self-correction chain.** "Generate a draft → have Claude review it against criteria → have Claude refine", with each step a separate call.

The model-specific pages add points that matter for procedures:

- **Literalness** ([Prompting Claude Opus 4.8](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8)). The model "does not silently generalize an instruction from one item to another… If you need Claude to apply an instruction broadly, state the scope explicitly."
- **Generic negatives** (same page). "Generic instructions ('don't use cream,' 'make it clean and minimal') tend to shift the model to a different fixed palette rather than producing variety." The page lists two fixes that work: name a concrete alternative, or have the model "propose 4 distinct visual directions" before committing to one.
- **Separate finding from filtering** (same page). Instructions like "only report high-severity issues" get followed faithfully and lower recall. The advice is to report everything at the finding stage and filter in a separate step. If one pass has to do both, give a concrete threshold rather than "important".
- **Positive examples** (Opus 4.8 and [Opus 5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5) pages). Examples of the wanted style "tend to be more effective than negative examples or instructions that tell the model what not to do".
- **Over-verification** (Opus 5 page). Instructions such as "double-check your answer" add to the model's own checking "and add cost without improving results"; remove them. The same page notes that rules which name specific tags are less effective than the general form. That is vendor-side evidence of priming by naming.
- **Reasoning extraction** (Opus 5 page). Prompts or skills that ask the model to write out its reasoning "verbatim or in a fixed format" may be refused. Ask for a short explanation instead.

### Anthropic: Agent Skills

The [Skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices) and [Agent Skills overview](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview) pages give this guidance:

- **Conciseness.** "The context window is a public good." "Default assumption: Claude is already very smart. Only add context Claude doesn't already have."
- **Degrees of freedom.** Match specificity to "the task's fragility and variability":
  - High freedom (text heuristics) where many approaches are valid.
  - Low freedom (exact scripts, "do not modify the command") where operations are fragile.
  - The analogy: a narrow bridge with cliffs on both sides versus an open field.
- **Progressive disclosure.** Only the name and description (~100 tokens) are always loaded. The SKILL.md body (under 5k tokens) loads when the skill triggers, and bundled files load as needed. Keep the body under 500 lines and references one level deep, because nested references may be only partly read (`head -100`). Give long files a table of contents.
- **Workflows.** Break complex tasks into numbered steps. For complex ones, give "a checklist that Claude can copy into its response and check off". Add feedback loops ("run validator → fix errors → repeat"). Prefer scripts for deterministic operations.
- **Avoid offering too many options.** Give a default plus an escape hatch.
- **Use consistent terminology.**
- **Evaluation-driven development.** Write evaluations *before* the instructions, measure a baseline without the skill, and write minimal instructions that close the observed gaps. Test on every model you will use: "What works perfectly for Opus might need more detail for Haiku."
- **A tension within Anthropic's own docs.** The iteration section suggests that Claude A might recommend "stronger language such as 'MUST filter' instead of 'always filter'" when a rule is missed, while the prompting page warns against exactly that on recent models. Read together, they say to escalate emphasis only on an observed miss, and then re-test for overtriggering.

### OpenAI: GPT-4.1 and GPT-5 guides

The [GPT-4.1 Prompting Guide](https://developers.openai.com/cookbook/examples/gpt4-1_prompting_guide) says:

- **Literalness.** GPT-4.1 follows instructions "more closely and more literally than its predecessors". "A single sentence firmly and unequivocally clarifying your desired behavior is almost always sufficient."
- **Conflicts.** When instructions conflict, the model "tends to follow the one closer to the end of the prompt". With long context, put instructions at both the beginning and the end. If only once, above the context beats below.
- **Emphasis.** "It's generally not necessary to use all-caps or other incentives like bribes or tips."
- **Failure modes.** "Always" instructions can make the model hallucinate tool inputs, and "when provided sample phrases, models can use those quotes verbatim and start to sound repetitive."
- **Delimiters.** Markdown or XML are recommended; "JSON performed particularly poorly" for wrapping documents.
- **Agentic reminders.** Persistence, tool use and planning reminders raised OpenAI's internal SWE-bench Verified score "by close to 20%". Explicit planning added 4%.

The [GPT-5 Prompting Guide](https://developers.openai.com/cookbook/examples/gpt-5/gpt-5_prompting_guide) says:

- **Contradictions cost more.** "Poorly-constructed prompts containing contradictory or vague instructions can be more damaging to GPT-5." The model spends reasoning tokens trying to reconcile them.
- **Thoroughness language over-reaches.** "Maximize"-style thoroughness language "was counterproductive with GPT-5" and caused tool overuse.
- **Structure helps.** Structured XML specs improved instruction adherence in Cursor's prompts.
- **Metaprompting.** Using GPT-5 to improve its own prompts worked for early testers.

### Google: Gemini

The [Prompt design strategies](https://aistudio.google.com/docs/prompting-strategies) page covers Gemini 2.5, 3 and 4:

- **Instructions.** Give clear, specific instructions and state constraints.
- **Examples.** "We recommend to always include few-shot examples". Too many can cause overfitting. Keep example formatting identical, down to whitespace and XML tags.
- **Decomposition.** "Instead of having many instructions in one prompt, create one prompt per instruction", and chain the steps for multi-step tasks.
- **Gemini 3 specifics:**
  - "Avoid unnecessary or overly persuasive language."
  - Put role and persona, essential constraints and output format in the system instruction or at the start.
  - With long context, put the specific question "at the very end".
  - Choose one structure format (tags or Markdown) and use it consistently.

### Where vendors agree and disagree

They agree on four things:

- clear, specific, complete instructions
- consistent structure using Markdown or XML
- examples as a strong steering tool
- no shouting, bribes or threats

They also agree that instructions near the end carry weight.

They differ on two points:

- **Examples.** Google says always include them. Anthropic and OpenAI warn that examples get copied.
- **Personas.** All three recommend a role statement for tone and focus. The research below finds little accuracy benefit.

Anthropic's and OpenAI's notes are model-version-specific. Advice that compensated for older models' under-triggering ("be THOROUGH", "If in doubt, use X") now causes over-triggering.

## 2. Explaining the *why*

The evidence here is mostly vendor guidance. Anthropic says an explanation lets the model "generalize", meaning it applies the rule to cases the prompt did not list. Combined with the literalness notes (Opus 4.8, GPT-4.1), the reasoning is coherent: a bare rule is applied narrowly and literally, while a rule with its purpose lets the model judge edge cases.

I found no controlled academic study that isolates "add a rationale to each instruction" as the variable. The closest is Huang et al. (2023): a prompt that spelled out the full requirement beat elaborate post-hoc correction. That supports specifying intent, but it is not a direct test of rationales.

**Strength: vendor-guidance-only, though Anthropic, OpenAI and Google all point the same way.**

## 3. Emphatic, emotional, threatening and polite framing

- **EmotionPrompt** (Li et al., 2023, [arXiv:2307.11760](https://arxiv.org/abs/2307.11760)). Phrases like "This is very important to my career" gave an 8% relative gain on Instruction Induction, 115% on BIG-Bench, and 10.9% in a 106-person human study. Models tested: Flan-T5-Large, Vicuna, Llama 2, BLOOM, ChatGPT, GPT-4. These are 2023 models, and the large relative gains come from low baselines.
- **Tips and threats** (Meincke et al., 2025b, "Prompting Science Report 3", [arXiv:2508.00614](https://arxiv.org/abs/2508.00614)). On GPQA and MMLU-Pro, "threatening or tipping a model generally has no significant effect on benchmark performance". Individual questions could swing either way, unpredictably.
- **Politeness** (Yin et al., 2024, [arXiv:2402.14531](https://arxiv.org/abs/2402.14531)). Impolite prompts often hurt, but "overly polite language does not guarantee better outcomes", and the best level varies by language. Meincke et al. (2025c, [arXiv:2503.04818](https://arxiv.org/abs/2503.04818)) found politeness sometimes helped and sometimes hurt.
- **Capitals and "MUST".** I found no controlled study isolating all-caps emphasis. The vendor evidence is consistent and recent:
  - OpenAI says caps are unnecessary.
  - Google says avoid "overly persuasive language".
  - Anthropic says aggressive language causes overtriggering on Opus 4.5 and later.
  - OpenAI found "maximize"/thoroughness language counterproductive on GPT-5.

  The mechanism the vendors describe is that newer models are more responsive to the system prompt. Emphasis that once rescued an ignored rule now inflates that rule above the others.

**Conclusion.** Emotional, threat and tip framing are folklore for current models: early positive results, a null result in a controlled replication on harder benchmarks. Emphatic capitals are vendor-discouraged, and the evidence is vendor-only.

## 4. Personas and role prompts

- **No accuracy gain on factual questions.** Zheng et al. (2023, revised 2024, [arXiv:2311.10054](https://arxiv.org/abs/2311.10054)) were first titled "Is 'A Helpful Assistant' the Best Role…"; v3 is titled "When 'A Helpful Assistant' Is Not Really Helpful: Personas in System Prompts Do Not Improve Performances of LLMs". They tested 162 roles on FLAN-T5-XXL, Llama-3-Instruct 8B/70B, Mistral-7B and Qwen2.5 (3B–72B), on 2,410 MMLU questions. Adding a persona "does not improve model performance… compared to the control". In-domain expert roles had a statistically significant but tiny coefficient (0.004). Choosing the best persona per question would help, but automatic selection was "no better than random". Scope: factual multiple-choice only. The authors did not test open-ended tasks.
- **Positive results.** Role-play prompting improved zero-shot reasoning on ChatGPT, e.g. AQuA 53.5→63.8 (Kong et al., 2023, [arXiv:2308.07702](https://arxiv.org/abs/2308.07702)). Domain-expert impersonation beat non-expert impersonation, and impersonation also exposed social biases (Salewski et al., 2023, [arXiv:2305.14930](https://arxiv.org/abs/2305.14930)).
- **Negative results.** Personas degraded reasoning on 7 of 12 datasets for Llama 3 (Kim et al., 2024, [arXiv:2408.08631](https://arxiv.org/abs/2408.08631)).

**Conclusion: contested.** The effect is small, inconsistent and model-dependent. A role is fine for setting tone, audience and vocabulary, which is how vendors frame it. It should not be relied on for quality. A precise statement of the task and criteria does the work people hope a persona will do.

## 5. Negated instructions ("don't do X")

- **Inverse scaling.** Jang et al. (2022, [arXiv:2209.12711](https://arxiv.org/abs/2209.12711)) ran 9 tasks with negated prompts on OPT, GPT-3 and InstructGPT. All got *worse* on negated prompts as they scaled ("inverse scaling"). Few-shot examples and fine-tuning did not close the gap. These are pre-RLHF-era models.
- **Negation in comprehension.** On a 400k-sentence benchmark, LLMs "struggle with negative sentences… often relying on superficial cues" (García-Ferrero et al., 2023, [arXiv:2310.15941](https://arxiv.org/abs/2310.15941)).
- **The "pink elephant".** "Pink Elephant" describes the problem of instructing a model to avoid one entity and discuss another. Castricato et al. (2024, [arXiv:2402.07896](https://arxiv.org/abs/2402.07896)) solved it with fine-tuning, which implies prompting alone was insufficient for Llama-2-13B-Chat.
- **Mechanism, on small open models:**
  - In Qwen2.5-7B, the chance of violating "do not use word X" rises with the model's prior pull toward X: 5% of samples at low pull, 44% at high. In 27% of failures the instruction *raised* X's probability ("naming a forbidden word can prime the model to produce it") (Rana, 2026, [arXiv:2601.08070](https://arxiv.org/abs/2601.08070), single-author preprint).
  - Ironic rebound appears straight after a negation and grows with longer distractor text (Mann et al., 2025, [arXiv:2511.12381](https://arxiv.org/abs/2511.12381)).
- **Counterpoint.** Under concurrent task load, "avoidance constraints remain comparatively robust" while constraints that must be applied at the end of the response degrade most (Mittal, 2026, [arXiv:2603.23530](https://arxiv.org/abs/2603.23530)).
- **Vendor guidance agrees.** Anthropic says to phrase instructions positively, that generic negatives shift the model to a different default rather than producing variety, and that naming specific tags in a prohibition is less effective than the general form.

**Conclusion.** It is well supported that negation is fragile, and worst when the forbidden thing is the model's natural default. The size of the effect on current frontier models is not well measured. Write the positive target; keep a prohibition short and specific, and pair it with the alternative.

## 6. Instruction load, prompt length and concurrent tasks

- **Instruction count.** IFScale (Jaroslawicz et al., 2025, [arXiv:2507.11538](https://arxiv.org/abs/2507.11538)) tested 20 models on up to 500 keyword-inclusion instructions.
  - **Threshold decay** (reasoning models): o3 and Gemini 2.5 Pro stay ~98% to 100 instructions, then drop (o3 62.8%, Gemini 68.9% at 500).
  - **Linear decay**: GPT-4.1 95.4% at 100, 48.9% at 500; Claude 3.7 Sonnet 94.8% → 52.7%.
  - **Exponential decay**: Claude 3.5 Haiku 43.4% at 100, GPT-4o 49.0% at 100.
  - **Error types.** Errors are mainly omissions, with primacy bias: later instructions are dropped more, with the effect peaking around 150–200 instructions.
  - Caveat: these are simple keyword constraints in a single domain.
- **Stacked constraints.** FollowBench (Jiang et al., 2023, [arXiv:2310.20410](https://arxiv.org/abs/2310.20410)) adds one constraint per level and finds compliance falls as levels rise.
- **Concurrent task load.** Mittal (2026) found format-constraint compliance drops 2–21% when the model is also doing a demanding task. Constraints that must be applied at the end of the response drop by up to 50%. Interference runs both ways: one model's GSM8K accuracy fell from 93% to 27% under formatting constraints. "Explicit instruction framing plus a trailing reminder" restored 90–100% in many settings.
- **Input length.** Reasoning degrades "at much shorter input lengths than their technical maximum" (Levy et al., 2024, [arXiv:2402.14848](https://arxiv.org/abs/2402.14848)). Anthropic claims Opus 5's instruction following "stay[s] consistent throughout the window". That is a vendor claim for one model.
- **Multi-turn specification.** When the same task was given across several turns, 15 LLMs lost 39% on average. Models "make assumptions in early turns… and do not recover" (Laban et al., 2025, [arXiv:2505.06120](https://arxiv.org/abs/2505.06120)).

**Conclusion: strong.** Fewer instructions per step, the full specification up front, and splitting heavy procedures into separate calls or steps all improve compliance. Google's "one prompt per instruction" and Anthropic's prompt chaining follow from this.

## 7. Position effects

- **Lost in the middle.** Liu et al. (2023, [arXiv:2307.03172](https://arxiv.org/abs/2307.03172)) found performance "is often highest when relevant information occurs at the beginning or end of the input context, and significantly degrades" in the middle. These were 2023 models; newer long-context models are better, but the U-shape is the safe assumption.
- **Primacy for instruction lists.** IFScale found a bias toward following earlier instructions in dense lists.
- **Recency for conflicts.** OpenAI says GPT-4.1 follows the later of two conflicting instructions. Zhao et al. (2021, [arXiv:2102.09690](https://arxiv.org/abs/2102.09690)) found a recency bias toward labels near the end of few-shot prompts.
- **Vendor placement advice.** Data first, query and instructions last (Anthropic, Google). Instructions at both ends of long context (OpenAI). A closing reminder for key constraints (Anthropic's Opus 5 verbosity example; Mittal, 2026).

**Conclusion: strong for long contexts, moderate for short prompts.** Put the most important constraints at the start and restate them at the end. Never bury them mid-document.

## 8. Examples and anchoring

- **What examples teach.** Demonstrations work mostly by showing the label space, input distribution and format. Randomising the labels barely hurt (Min et al., 2022, [arXiv:2202.12837](https://arxiv.org/abs/2202.12837)). Long et al. (COLM 2024, [arXiv:2404.07546](https://arxiv.org/abs/2404.07546)) found that ICL mainly "regulat[es] the label space and format". In generation tasks, "the LLM responses also mimic the text style of demonstrations even when not explicitly instructed to do so" (tested on gpt-3.5-turbo, Llama 2 13B, Mistral 7B).
- **Order and selection.** Example order and choice swing few-shot accuracy "from near chance to near state-of-the-art", through majority-label and recency bias (Zhao et al., 2021).
- **Misleading examples.** Correct but misleading few-shot demonstrations are one of four identified causes of inverse scaling (McKenzie et al., 2023, [arXiv:2306.09479](https://arxiv.org/abs/2306.09479)).
- **Vendor evidence:**
  - Sample phrases are reused verbatim (OpenAI).
  - Examples should be diverse "so Claude doesn't pick up unintended patterns" (Anthropic).
  - Google recommends always including examples but warns of overfitting with too many.

**Conclusion: strong.** Examples dominate format and style and are copied at the surface. When the output must vary (ideas, phrasings), a single example is a template the model will clone. Use several deliberately different examples, describe the target qualities in words instead, or show only the format skeleton.

## 9. Structure and format

- **Format sensitivity.** Meaning-preserving formatting changes swung LLaMA-2-13B few-shot accuracy by up to 76 points. Sensitivity persisted with scale and instruction tuning, and the best format "only weakly correlates between models" (Sclar et al., 2023, [arXiv:2310.11324](https://arxiv.org/abs/2310.11324)).
- **Template choice.** Plain text vs Markdown vs JSON vs YAML templates moved GPT-3.5 by up to 40%, while GPT-4 was more robust (He et al., 2024, [arXiv:2411.10541](https://arxiv.org/abs/2411.10541)).
- **Format restrictions.** Requiring JSON or XML *output* caused "a significant decline in LLMs' reasoning abilities", and the stricter the format, the worse (Tam et al., 2024, [arXiv:2408.02442](https://arxiv.org/abs/2408.02442)).
- **Vendor advice.** Markdown headings or XML tags, one scheme used consistently (all three vendors). JSON is poor for wrapping documents (OpenAI).

**Conclusion.** Structure helps parsing (vendor guidance; Sclar et al. show the stakes). The specific choice of Markdown or XML matters less than consistency and testing on the target model. Let the model reason in free text, and impose strict output formats only in a final extraction step.

## 10. Chain-of-thought and explicit reasoning

- **Original result.** CoT exemplars sharply improved arithmetic, commonsense and symbolic reasoning in large models (Wei et al., 2022, [arXiv:2201.11903](https://arxiv.org/abs/2201.11903)). Sampling several reasoning paths and voting (self-consistency) added more, e.g. GSM8K +17.9 (Wang et al., 2022, [arXiv:2203.11171](https://arxiv.org/abs/2203.11171)).
- **Where it helps.** A meta-analysis of 100+ papers plus 14 models found CoT helps "primarily on tasks involving math or logic", with much smaller gains elsewhere. On MMLU it is nearly neutral unless the problem involves symbolic operations (Sprague et al., 2024, [arXiv:2409.12183](https://arxiv.org/abs/2409.12183)).
- **Diminishing returns on newer models.** For non-reasoning models, CoT gives small average gains with more variance. For reasoning models, "only marginal, if any, gains" at much higher cost (Meincke et al., 2025a, "Prompting Science Report 2", [arXiv:2506.07142](https://arxiv.org/abs/2506.07142)).
- **Where it hurts** (Liu et al., 2024, "Mind Your Step (by Step)", [arXiv:2410.21333](https://arxiv.org/abs/2410.21333)). CoT reduced performance on tasks where verbal deliberation hurts humans:
  - implicit statistical learning: GPT-4o −23.1 points; o1-preview 36.3 below zero-shot GPT-4o
  - face recognition: GPT-4o −12.8
  - classifying data with exceptions: 331% more learning rounds

  It helped where models have advantages humans lack, such as logic and long context.
- **Vendor advice.** Anthropic now prefers built-in thinking with an effort setting over prompted CoT, and warns that asking for verbatim reasoning may be declined.

**Conclusion: contested and model-specific.** Asking a reasoning model to "think step by step" is redundant. For non-reasoning models it helps on symbolic and multi-step logic and is neutral or harmful on intuitive, perceptual or pattern tasks. In a procedure, prescribe *what to work out* (decompose, compare against criteria) rather than "think step by step".

## 11. Self-critique and self-correction

- **Intrinsic self-correction often hurts.** Huang et al. (2023, [arXiv:2310.01798](https://arxiv.org/abs/2310.01798)) prompted models to "review your previous answer and find problems", then revise. Without oracle labels, accuracy fell:
  - GPT-3.5: CommonSenseQA 75.8 → 41.8
  - GPT-4: GSM8K 95.5 → 89.0, HotpotQA 49.0 → 43.0

  Models changed correct answers to wrong more often than the reverse. Earlier gains depended on using ground truth to decide when to stop. Multi-agent debate lost to plain majority voting at equal sample counts. A better initial prompt beat the prior self-correction result (81.8 vs 75.1 on CommonGen-Hard).
- **GPT-4 cannot verify its own colourings.** On graph colouring, GPT-4 was no better at verifying solutions than at producing them. The content of critiques "seems largely irrelevant". Apparent gains came from a correct answer appearing among several samples and being recognised by an *external* verifier (Stechly et al., 2023, [arXiv:2310.12397](https://arxiv.org/abs/2310.12397)).
- **When self-correction works.** A critical survey found "no prior work demonstrates successful self-correction with feedback from prompted LLMs, except for studies in tasks that are exceptionally suited for self-correction". Self-correction works with "reliable external feedback" or after large-scale fine-tuning (Kamoi et al., 2024, [arXiv:2406.01297](https://arxiv.org/abs/2406.01297)).
- **Self-Refine** (Madaan et al., 2023, [arXiv:2303.17651](https://arxiv.org/abs/2303.17651)): ~20% average gain across 7 tasks with GPT-3.5/ChatGPT/GPT-4.
  - The largest gains were on open-ended, preference-judged tasks (dialogue +49 preference points).
  - Math gained almost nothing, because ChatGPT's feedback said "everything looks good" 94% of the time.
  - Specific, actionable feedback beat generic feedback in every ablation (e.g. sentiment reversal 43.2 vs 31.2).
  - Vicuna-13B could not run the loop.
  - Most of the gain came in the first 1–2 iterations.
- **Sycophancy.** Assistants shift answers toward the user's stated views (Sharma et al., 2023, [arXiv:2310.13548](https://arxiv.org/abs/2310.13548)), so "are you sure?"-style prompts invite capitulation rather than review.
- **Vendor note.** Anthropic says Opus 5 already self-checks, and that explicit re-check instructions add cost without benefit.

**Conclusion: strong.** A "now critique and improve your work" step works when (a) there is an external signal (tests, tools, retrieved facts, a checklist of verifiable criteria), or (b) the task is open-ended quality where specific feedback can point at concrete improvements. It is unreliable for correctness on reasoning tasks. Ask for specific, criterion-referenced feedback, cap it at one or two rounds, and prefer sampling several candidates and selecting over iterating on one.

## 12. Self-evaluation and LLM-as-judge bias

This section matters for any procedure step that asks the model to rank or select its own outputs.

- **Biases in MT-Bench judges** (Zheng et al., 2023, [arXiv:2306.05685](https://arxiv.org/abs/2306.05685)):
  - **Position bias.** When answer order was swapped, GPT-4 was consistent only 65% of the time, Claude-v1 23.8%. Both mostly favoured the first answer.
  - **Verbosity attack.** A padded "repetitive list" fooled Claude-v1 and GPT-3.5 91.3% of the time, GPT-4 8.7%.
  - **Self-enhancement.** GPT-4 showed ~10% and Claude-v1 ~25% higher win rates for their own answers; the authors call this inconclusive.
  - **Mitigations.** Few-shot judging raised GPT-4 consistency to 77.5%. Reference-guided grading cut math judging failures from 70% to 15%; CoT only to 30%, because the judge copied the answer's errors.
- **Ordering hack.** Just by reordering, Vicuna-13B "beat" ChatGPT on 66 of 80 queries with ChatGPT as judge. Fixes: generate evidence before scoring, and average over both orders (Wang et al., 2023, [arXiv:2305.17926](https://arxiv.org/abs/2305.17926)).
- **Option-ID bias.** Models prefer certain option labels (e.g. "A") independent of content (Zheng et al., 2023b, [arXiv:2309.03882](https://arxiv.org/abs/2309.03882)).
- **Verbosity bias.** GPT-4 prefers longer answers more than humans do (Saito et al., 2023, [arXiv:2310.10076](https://arxiv.org/abs/2310.10076)).
- **Self-preference:**
  - GPT-4 and Llama 2 can recognise their own outputs. Self-recognition ability correlates linearly with the strength of self-preference, and the link survived controls (Panickssery et al., 2024, [arXiv:2404.13076](https://arxiv.org/abs/2404.13076)).
  - Judges favour low-perplexity, i.e. familiar, text whether or not they wrote it (Wataoka et al., 2024, [arXiv:2410.21819](https://arxiv.org/abs/2410.21819)).
- **Reliability varies.** Across 20 tasks and 11 models, LLM judges' reliability varied substantially by property and data. Validate against humans before trusting them (Bavaresco et al., 2024, [arXiv:2406.18403](https://arxiv.org/abs/2406.18403)).

**Conclusion: strong.** A procedure that asks the same model, in the same context, to pick the best of its own candidates will tend to pick by position, length and familiarity. Counter-measures:

- shuffle or swap the order and aggregate
- normalise or ignore length
- score each candidate against explicit criteria before comparing
- use stable labels that carry no ordering
- where possible, judge in a fresh context or with a different model

## 13. Counting and numeric quotas

- **Models don't count spontaneously.** Across five LLMs, including reasoning models, "some LLMs are indeed capable of deploying counting procedures when explicitly prompted to do so, but none of them spontaneously engage in counting when simply asked" to produce or name a number of items (Hou et al., 2025, [arXiv:2512.04727](https://arxiv.org/abs/2512.04727)).
- **Writing while counting works.** Without counting, GPT-4.1 met exact length targets under 30% of the time. With countdown markers and explicit counting rules ("writes while counting") it exceeded 95%, with quality preserved (Xie & Lee, 2025, [arXiv:2508.13805](https://arxiv.org/abs/2508.13805)).
- **Length targets.** Most models follow short length instructions but "deteriorate sharply beyond a certain threshold". Reasoning models do best (Zhang et al., 2025, LIFEBench, [arXiv:2505.16234](https://arxiv.org/abs/2505.16234)).
- **Constrained generation benchmarks.** Counting is one of COLLIE's hard constraint families (Yao et al., 2023, [arXiv:2307.08689](https://arxiv.org/abs/2307.08689)). Sun et al. (2023, [arXiv:2310.14542](https://arxiv.org/abs/2310.14542)) conclude that "large language models struggle at meeting fine-grained hard constraints".

**Conclusion: moderate-to-strong.** "Generate exactly 20" will often be approximately met. To make it reliable, number the items (1…N) so the count is visible in the output, have the model check the count, or enforce it outside the model (a script, or a loop that asks for more). Large N also runs into the instruction-load and length effects above.

## 14. Rubrics and checklists

- **Generated checklists.** LLM-generated, instruction-specific yes/no checklists (TICK) raised exact agreement between LLM judgements and human preferences from 46.4% to 52.2%. Using them for self-refinement (STICK) gave +7.8 on LiveBench reasoning and +6.3 with best-of-N selection on WildBench. They also raised inter-annotator agreement among humans (Cook et al., 2024, [arXiv:2410.03608](https://arxiv.org/abs/2410.03608)).
- **Rubric-conditioned scoring.** With a score rubric and reference answer, a 13B evaluator reached a Pearson correlation of 0.897 with humans, on par with GPT-4 (Kim et al., 2023, Prometheus, [arXiv:2310.08491](https://arxiv.org/abs/2310.08491)).
- **Form-filling with CoT.** Decomposing evaluation into CoT evaluation steps plus form-filling raised summarisation correlation with humans to 0.514 (Liu et al., 2023, G-Eval, [arXiv:2303.16634](https://arxiv.org/abs/2303.16634)). The authors flag a bias toward LLM-written text.
- **Limit.** Per-question rubric answers from an LLM "often fail to agree well with human judges". Calibrating and combining them doubled accuracy (Hashemi et al., 2024, LLM-Rubric, [arXiv:2501.00274](https://arxiv.org/abs/2501.00274)).
- **Self-Refine link.** Feedback tied to specific dimensions outperformed generic feedback (Madaan et al., 2023).
- **Vendor guidance.** Anthropic recommends copyable progress checklists and validate-fix loops for multi-step workflows.

**Conclusion: moderate.** Decomposing a judgement into specific, preferably binary, criteria improves agreement and gives better feedback for revision. The gains are real but modest, and checklists do not remove the biases in section 12.

## 15. What is well supported, what is folklore, what is contested

| Practice | Status | Main evidence |
|---|---|---|
| Specify the whole task, criteria and output up front | Well supported | Laban 2025; Huang 2023; all vendors |
| Fewer simultaneous instructions per step; chain steps | Well supported | IFScale 2025; FollowBench; Mittal 2026; Google |
| Put key instructions at start and end, never buried mid-context | Well supported (long context) | Liu 2023; IFScale; vendor docs |
| Examples steer format and style and get copied | Well supported | Min 2022; Long 2024; Zhao 2021; OpenAI/Anthropic |
| LLM judges have position, length and self-preference bias | Well supported | Zheng 2023; Wang 2023; Panickssery 2024 |
| Intrinsic self-correction improves correctness | Mostly false without external feedback | Huang 2023; Stechly 2023; Kamoi 2024 |
| Specific, criterion-based feedback beats generic | Supported | Self-Refine ablation; TICK |
| Phrase as positive targets instead of "don't" | Supported (mechanism clear; size on frontier models unmeasured) | Jang 2022; Rana 2026; vendors |
| Models hit exact counts without help | False | Hou 2025; Xie 2025; LIFEBench |
| Explaining the reason behind a rule improves generalisation | Plausible, vendor-only | Anthropic |
| Emotional stimuli, tips, threats improve quality | Folklore on current models | Li 2023 vs Meincke 2025b |
| CAPS / MUST / CRITICAL make rules stick | Folklore now; causes over-triggering | Anthropic, OpenAI, Google |
| Expert persona improves accuracy | Contested; small and random on factual tasks | Zheng 2023/24 vs Kong 2023; Kim 2024 |
| "Think step by step" helps | Contested; task- and model-specific | Sprague 2024; Liu 2024; Meincke 2025a |
| XML beats Markdown (or vice versa) | Unresolved; consistency and testing matter more | Sclar 2023; He 2024; vendors differ |

## Design rules this implies

Each rule is tagged with the strength of its evidence. "Vendor-guidance-only" means no controlled academic study was found; the rule rests on lab documentation.

1. **Specify the whole procedure, its goal and its success criteria in the first message; do not drip-feed requirements.** *(strong)*
2. **Give each step one job, and keep the number of live constraints per step small; split a heavy procedure into separate steps or calls rather than one long list.** *(strong)*
3. **Write steps as a numbered sequence, and for long procedures give a checklist the model copies and ticks off.** *(vendor-guidance-only for the checklist; moderate for sequential decomposition)*
4. **Put critical constraints at the start, restate the one or two that matter most at the end, and never leave them mid-document or after long pasted material.** *(strong for long context; moderate otherwise)*
5. **State what to do, not what to avoid; keep any prohibition short, specific and paired with the alternative, and avoid naming forbidden content when a general rule will do.** *(moderate)*
6. **Give the reason for each non-obvious rule, so the model can apply it to cases you did not list, and state scope explicitly ("for every item, not just the first").** *(vendor-guidance-only)*
7. **Use calm, plain imperative wording; drop CAPS, "CRITICAL", threats, tips and emotional appeals, and escalate emphasis only after a test shows a rule being missed, then re-test for over-triggering.** *(moderate: vendor guidance plus a null controlled result on tips and threats)*
8. **Do not rely on a persona for quality; if you use a role, use it to set audience and tone, and put the real effort into task and criteria.** *(moderate)*
9. **Treat every example as a template the model will copy: give several deliberately varied examples, show only a format skeleton, or describe the target qualities in words when outputs must differ from each other.** *(strong)*
10. **Use one consistent structural scheme (Markdown headings or XML tags) and consistent terminology throughout; let the model reason in free text and impose strict formats like JSON only for final extraction.** *(moderate)*
11. **Do not add "think step by step" for reasoning models; for others, prescribe the specific analysis to perform rather than generic deliberation, and expect no gain on intuitive or pattern-matching steps.** *(moderate, model-specific)*
12. **Do not rely on "review and fix your answer" for correctness; tie revision to an external signal (tests, tools, sources) or to specific, checkable criteria, and stop after one or two rounds.** *(strong)*
13. **Prefer generating several candidates and selecting between them over iteratively refining one.** *(moderate: self-consistency, Huang's debate vs voting result, Stechly)*
14. **When the model must choose among its own outputs:**
    - score each candidate against explicit criteria before comparing
    - randomise or swap the order and aggregate
    - control for length
    - use labels that carry no ordering
    - judge in a fresh context or with a different model where possible

    *(strong for the biases; moderate for the specific mitigations)*
15. **Write evaluation criteria as specific, preferably yes/no, checklist items rather than "rate quality 1–10".** *(moderate)*
16. **Separate generating from filtering: tell the generating step its job is coverage, and apply the quality bar in a later step with a concrete threshold.** *(vendor-guidance-only, consistent with the judge-bias literature)*
17. **For numeric quotas, make the count visible (numbered items, a stated running count) and verify it, by script or by a follow-up step, rather than trusting "exactly N".** *(moderate-to-strong)*
18. **Keep the procedure lean: include only what the model would not do by default, and move reference material into separately loaded files.** *(vendor-guidance-only for skills; consistent with the instruction-load and input-length evidence)*
19. **Remove scaffolding written for older models ("be THOROUGH", "if in doubt, do X", "double-check your answer") when targeting current models; it now causes over-triggering and wasted work.** *(vendor-guidance-only, model-version-specific)*
20. **Write test cases before the procedure, measure a no-procedure baseline, and re-run the tests on every model the procedure will run on; prompt effects are large, model-specific and hard to predict.** *(strong: Sclar 2023, Meincke 2025c, and every vendor)*

## References

### Vendor documentation

- Anthropic. *Prompting best practices.* https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices (accessed 2026-12-01)
- Anthropic. *Prompting Claude Opus 4.8.* https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8
- Anthropic. *Prompting Claude Opus 5.* https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5
- Anthropic. *Skill authoring best practices.* https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices
- Anthropic. *Agent Skills (overview).* https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview
- OpenAI. *GPT-4.1 Prompting Guide.* https://developers.openai.com/cookbook/examples/gpt4-1_prompting_guide
- OpenAI. *GPT-5 Prompting Guide.* https://developers.openai.com/cookbook/examples/gpt-5/gpt-5_prompting_guide
- Google. *Prompt design strategies* (Gemini API). https://aistudio.google.com/docs/prompting-strategies

### Papers

- Bavaresco, A. et al. (2024). LLMs instead of Human Judges? A Large Scale Empirical Study across 20 NLP Evaluation Tasks. [arXiv:2406.18403](https://arxiv.org/abs/2406.18403)
- Castricato, L. et al. (2024). Suppressing Pink Elephants with Direct Principle Feedback. [arXiv:2402.07896](https://arxiv.org/abs/2402.07896)
- Cook, J. et al. (2024). TICKing All the Boxes: Generated Checklists Improve LLM Evaluation and Generation. [arXiv:2410.03608](https://arxiv.org/abs/2410.03608)
- García-Ferrero, I. et al. (2023). This is not a Dataset: A Large Negation Benchmark to Challenge Large Language Models. [arXiv:2310.15941](https://arxiv.org/abs/2310.15941)
- Hashemi, H. et al. (2024). LLM-Rubric: A Multidimensional, Calibrated Approach to Automated Evaluation of Natural Language Texts. [arXiv:2501.00274](https://arxiv.org/abs/2501.00274)
- He, J. et al. (2024). Does Prompt Formatting Have Any Impact on LLM Performance? [arXiv:2411.10541](https://arxiv.org/abs/2411.10541)
- Hou, K. et al. (2025). Sequential Enumeration in Large Language Models. [arXiv:2512.04727](https://arxiv.org/abs/2512.04727)
- Huang, J. et al. (2023). Large Language Models Cannot Self-Correct Reasoning Yet. [arXiv:2310.01798](https://arxiv.org/abs/2310.01798)
- Jang, J., Ye, S., Seo, M. (2022). Can Large Language Models Truly Understand Prompts? A Case Study with Negated Prompts. [arXiv:2209.12711](https://arxiv.org/abs/2209.12711)
- Jaroslawicz, D. et al. (2025). How Many Instructions Can LLMs Follow at Once? (IFScale). [arXiv:2507.11538](https://arxiv.org/abs/2507.11538)
- Jiang, Y. et al. (2023). FollowBench: A Multi-level Fine-grained Constraints Following Benchmark for Large Language Models. [arXiv:2310.20410](https://arxiv.org/abs/2310.20410)
- Kamoi, R. et al. (2024). When Can LLMs Actually Correct Their Own Mistakes? A Critical Survey of Self-Correction of LLMs. [arXiv:2406.01297](https://arxiv.org/abs/2406.01297)
- Kim, J. et al. (2024). Persona is a Double-edged Sword: Mitigating the Negative Impact of Role-playing Prompts in Zero-shot Reasoning Tasks. [arXiv:2408.08631](https://arxiv.org/abs/2408.08631)
- Kim, S. et al. (2023). Prometheus: Inducing Fine-grained Evaluation Capability in Language Models. [arXiv:2310.08491](https://arxiv.org/abs/2310.08491)
- Kong, A. et al. (2023). Better Zero-Shot Reasoning with Role-Play Prompting. [arXiv:2308.07702](https://arxiv.org/abs/2308.07702)
- Laban, P. et al. (2025). LLMs Get Lost In Multi-Turn Conversation. [arXiv:2505.06120](https://arxiv.org/abs/2505.06120)
- Levy, M., Jacoby, A., Goldberg, Y. (2024). Same Task, More Tokens: the Impact of Input Length on the Reasoning Performance of Large Language Models. [arXiv:2402.14848](https://arxiv.org/abs/2402.14848)
- Li, C. et al. (2023). Large Language Models Understand and Can be Enhanced by Emotional Stimuli (EmotionPrompt). [arXiv:2307.11760](https://arxiv.org/abs/2307.11760)
- Liu, N. F. et al. (2023). Lost in the Middle: How Language Models Use Long Contexts. [arXiv:2307.03172](https://arxiv.org/abs/2307.03172)
- Liu, R. et al. (2024). Mind Your Step (by Step): Chain-of-Thought can Reduce Performance on Tasks where Thinking Makes Humans Worse. [arXiv:2410.21333](https://arxiv.org/abs/2410.21333)
- Liu, Y. et al. (2023). G-Eval: NLG Evaluation using GPT-4 with Better Human Alignment. [arXiv:2303.16634](https://arxiv.org/abs/2303.16634)
- Long, Q. et al. (2024). Does In-Context Learning Really Learn? Rethinking How Large Language Models Respond and Solve Tasks via In-Context Learning. COLM 2024. [arXiv:2404.07546](https://arxiv.org/abs/2404.07546)
- Madaan, A. et al. (2023). Self-Refine: Iterative Refinement with Self-Feedback. [arXiv:2303.17651](https://arxiv.org/abs/2303.17651)
- Mann, L. et al. (2025). Don't Think of the White Bear: Ironic Negation in Transformer Models Under Cognitive Load. [arXiv:2511.12381](https://arxiv.org/abs/2511.12381)
- McKenzie, I. R. et al. (2023). Inverse Scaling: When Bigger Isn't Better. [arXiv:2306.09479](https://arxiv.org/abs/2306.09479)
- Meincke, L. et al. (2025a). Prompting Science Report 2: The Decreasing Value of Chain of Thought in Prompting. [arXiv:2506.07142](https://arxiv.org/abs/2506.07142)
- Meincke, L. et al. (2025b). Prompting Science Report 3: I'll pay you or I'll kill you — but will you care? [arXiv:2508.00614](https://arxiv.org/abs/2508.00614)
- Meincke, L. et al. (2025c). Prompting Science Report 1: Prompt Engineering is Complicated and Contingent. [arXiv:2503.04818](https://arxiv.org/abs/2503.04818)
- Min, S. et al. (2022). Rethinking the Role of Demonstrations: What Makes In-Context Learning Work? [arXiv:2202.12837](https://arxiv.org/abs/2202.12837)
- Mittal, A. (2026). Did You Forget What I Asked? Prospective Memory Failures in Large Language Models. [arXiv:2603.23530](https://arxiv.org/abs/2603.23530) (single-author preprint)
- Panickssery, A., Bowman, S. R., Feng, S. (2024). LLM Evaluators Recognize and Favor Their Own Generations. [arXiv:2404.13076](https://arxiv.org/abs/2404.13076)
- Rana, S. (2026). Semantic Gravity Wells: Why Negative Constraints Backfire. [arXiv:2601.08070](https://arxiv.org/abs/2601.08070) (single-author preprint; Qwen2.5-7B only)
- Saito, K. et al. (2023). Verbosity Bias in Preference Labeling by Large Language Models. [arXiv:2310.10076](https://arxiv.org/abs/2310.10076)
- Salewski, L. et al. (2023). In-Context Impersonation Reveals Large Language Models' Strengths and Biases. [arXiv:2305.14930](https://arxiv.org/abs/2305.14930)
- Sclar, M. et al. (2023). Quantifying Language Models' Sensitivity to Spurious Features in Prompt Design. [arXiv:2310.11324](https://arxiv.org/abs/2310.11324)
- Sharma, M. et al. (2023). Towards Understanding Sycophancy in Language Models. [arXiv:2310.13548](https://arxiv.org/abs/2310.13548)
- Sprague, Z. et al. (2024). To CoT or not to CoT? Chain-of-thought helps mainly on math and symbolic reasoning. [arXiv:2409.12183](https://arxiv.org/abs/2409.12183)
- Stechly, K., Marquez, M., Kambhampati, S. (2023). GPT-4 Doesn't Know It's Wrong: An Analysis of Iterative Prompting for Reasoning Problems. [arXiv:2310.12397](https://arxiv.org/abs/2310.12397)
- Sun, J. et al. (2023). Evaluating Large Language Models on Controlled Generation Tasks. [arXiv:2310.14542](https://arxiv.org/abs/2310.14542)
- Tam, Z. R. et al. (2024). Let Me Speak Freely? A Study on the Impact of Format Restrictions on Performance of Large Language Models. [arXiv:2408.02442](https://arxiv.org/abs/2408.02442)
- Wang, P. et al. (2023). Large Language Models are not Fair Evaluators. [arXiv:2305.17926](https://arxiv.org/abs/2305.17926)
- Wang, X. et al. (2022). Self-Consistency Improves Chain of Thought Reasoning in Language Models. [arXiv:2203.11171](https://arxiv.org/abs/2203.11171)
- Wataoka, K., Takahashi, T., Ri, R. (2024). Self-Preference Bias in LLM-as-a-Judge. [arXiv:2410.21819](https://arxiv.org/abs/2410.21819)
- Wei, J. et al. (2022). Chain-of-Thought Prompting Elicits Reasoning in Large Language Models. [arXiv:2201.11903](https://arxiv.org/abs/2201.11903)
- Xie, J., Lee, H. (2025). Prompt-Based One-Shot Exact Length-Controlled Generation with LLMs. [arXiv:2508.13805](https://arxiv.org/abs/2508.13805)
- Yao, S. et al. (2023). COLLIE: Systematic Construction of Constrained Text Generation Tasks. [arXiv:2307.08689](https://arxiv.org/abs/2307.08689)
- Yin, Z. et al. (2024). Should We Respect LLMs? A Cross-Lingual Study on the Influence of Prompt Politeness on LLM Performance. [arXiv:2402.14531](https://arxiv.org/abs/2402.14531)
- Zhang, W. et al. (2025). LIFEBench: Evaluating Length Instruction Following in Large Language Models. [arXiv:2505.16234](https://arxiv.org/abs/2505.16234)
- Zhao, T. Z. et al. (2021). Calibrate Before Use: Improving Few-Shot Performance of Language Models. [arXiv:2102.09690](https://arxiv.org/abs/2102.09690)
- Zheng, C. et al. (2023b). Large Language Models Are Not Robust Multiple Choice Selectors. [arXiv:2309.03882](https://arxiv.org/abs/2309.03882)
- Zheng, L. et al. (2023). Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena. [arXiv:2306.05685](https://arxiv.org/abs/2306.05685)
- Zheng, M. et al. (2023/2024). When "A Helpful Assistant" Is Not Really Helpful: Personas in System Prompts Do Not Improve Performances of Large Language Models (v1 title: "Is 'A Helpful Assistant' the Best Role for Large Language Models?…"). [arXiv:2311.10054](https://arxiv.org/abs/2311.10054)
