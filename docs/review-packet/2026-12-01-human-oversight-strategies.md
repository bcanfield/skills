# Making human oversight of AI agents work: strategies and how good the evidence is

Research note, compiled 2026-12-01. Scope: strategies, techniques, tools and workflow designs that reduce the human review burden or make human verification of AI agent output more reliable, with the strength of the evidence for each. It builds on [2026-12-01-human-oversight-of-ai-agents.md](2026-12-01-human-oversight-of-ai-agents.md), which sets out the problem (the review bottleneck, rubber-stamping, weak tests, automation bias, deskilling); this note does not re-argue it. I opened every source cited below and checked the specific numbers or quotes against it. arXiv records and abstracts came from the arXiv API. Where a number comes from a paper's body, I read the arXiv HTML full text. Lab posts, product docs, the NIST report and the EU AI Act text I read on their own sites or in their PDFs. Where I reused a source from the first note I re-checked any number I restate here; for other numbers from that note I point back to it instead of repeating them. Sources I could not open are named as such and not relied on. My own inferences are marked *Inference*. Most 2025–2026 papers here are preprints, and many human studies have small samples; each entry says so.

## Summary

1. **The best-supported lever is to make each check cheaper, not to add more checks.** Explanations reduce overreliance only when they lower the cost of verifying the AI (Vasconcelos et al., 2023; Fok & Weld, 2023). Tests that the human helped specify roughly doubled how often programmers correctly judged AI code (0.40 → 0.84) and cut cognitive load (Fakhoury et al., 2024, n = 15). Agent-written reproduction tests doubled the precision of a repair agent's patches (Mündler et al., 2024).
2. **Stronger automatic checks work, but they move the review problem into the specification.** Augmented tests cut reported pass rates by up to 28.9% (Liu et al., 2023). Mutation-guided and property-based testing find real bugs at industrial scale (Foster et al., 2025; Maaz et al., 2025). Formal verification gives proofs, but end-to-end verified generation is still rare (6.76% on VeriContest; Xie et al., 2026), and a proof is only as good as its spec. Vacuous or unfaithful specs verify happily (Lahiri, 2024; Kim et al., 2026).
3. **Gating on consequences beats gating on every action.** Sandboxing cut Claude Code permission prompts by 84% (Dworken & Weller-Davies, 2025). Anthropic's auto-mode classifier has a 0.4% false-positive and a 17% false-negative rate on real overeager actions (Hughes, 2026). In AI-control experiments, deferring on critical (likely irreversible) actions was the protocol most robust to adaptive attackers (Kutasov et al., 2025b). A model of a fatiguing reviewer predicts that escalating *more* can make a system *less* safe (Turan, 2026; modelling only).
4. **AI reviewers and monitors raise recall but should feed, not replace, a human decision.** Monitors catch more than humans in long agent transcripts (SHADE-Arena: best AI AUC 0.87 vs humans 0.65 after 103 minutes per transcript; Kutasov et al., 2025a). OpenAI's internal monitor flagged every interaction employees independently reported (Williams et al., 2026). But AI review in practice did not save reviewer time and anchored reviewers on the flagged lines (Tufano et al., 2024, n = 29). In an industrial deployment it lengthened PR closure time from 5 h 52 min to 8 h 20 min (Cihan et al., 2024). AI reviewers also accept many wrong patches (≥45%; Shen et al., 2026) or over-flag correct code (Jin & Chen, 2026).
5. **AI-control protocols give the clearest numbers for rationing scarce human audit.** With humans auditing 2% of outputs, trusted editing reached 92% safety at 94% usefulness, against 15% safety for upfront auditing alone (Greenblatt et al., 2023). Resampling cut attack success from 58% to 7% at a 5% usefulness cost in a multi-step agent setting (Bhatt et al., 2025). These are adversarial red-team games, not field results.
6. **Uncertainty communication helps when it is calibrated and phrased in the first person. Token-level highlighting by generation probability does not help.** Highlighting what a model predicts the human will *edit* sped programmers up; highlighting low-probability tokens did nothing (Vasconcelos et al., 2023b). Confidence-matched explanations narrowed the gap between human and model calibration (Steyvers et al., 2025). Longer explanations raised confidence without improving discrimination.
7. **Human-factors interventions mostly trade overreliance for underreliance.** In a preregistered experiment (n = 400), three reliance interventions reduced overreliance but generally did not improve appropriate reliance or accuracy (Bo et al., 2025). Plan-focused cognitive forcing ("what assumption did the AI make?") cut overreliance without adding load (Ghosh et al., 2026, n = 214). Better trace interfaces made error-finding faster but not more accurate (Grunde-McLaughlin et al., 2026).
8. **As agents improve, their errors get rarer, and rare errors get missed.** In visual search, rare targets are missed far more often, and letting people correct themselves barely helps (Rich et al., 2008; Van Wert et al., 2009). *Inference:* better agents will push reviewer miss rates up unless verification is made mechanical or errors are seeded to keep reviewers calibrated. No study has yet tested seeded errors as an audit of agent reviewers.
9. **Process prescriptions have weak or null evidence.** The largest test of spec-first claims (88,052 PRs) found specification artifacts did not reduce defects (Hill, 2026), though it measured issue links, not spec-driven-development tools. Practitioners report more reliable agents but higher planning and review costs (Agarwal et al., 2026). Regulators and labs prescribe outcomes ("commensurate with the risks", EU AI Act Art. 14(3)) but no regulator has yet published guidance on *how* to make oversight effective. NIST names human-factors monitoring as an under-researched gap (NIST AI 800-4, 2026).
10. **For skill design, the evidence points to one pattern.** Hand back cheap-to-check evidence, not assertions. Rank where the human should look. Gate only on irreversible or out-of-scope consequences. Use a different model to critique, and let the human adjudicate. Keep the human doing some real thinking. §10 turns this into concrete rules.

---

## 1. How to read the evidence

Evidence for oversight strategies comes in very different strengths. I grade each source on this scale, which the ranking in §9 uses:

| Grade | What it means | Typical examples here |
|---|---|---|
| **A** | Randomised or preregistered human experiment with adequate n, or a large field quasi-experiment with controls | Bo et al. (2025, n = 400); Kim et al. (2024, n = 404); Xiao et al. (2024, 17,177 treated PRs) |
| **B** | Small controlled human study (n ≈ 12–50), or a large observational field study | TiCoder (n = 15); Tufano et al. (2024, n = 29); Cihan et al. (2024) |
| **C** | Benchmark or system evaluation with no humans in the loop, including AI-control red-team games | AI control; VERINA; SHADE-Arena monitor AUCs |
| **D** | Vendor self-report on internal use, unaudited | Anthropic's 84% and auto-mode error rates; Claude Code Review; OpenAI's internal monitor |
| **E** | Expert guidance, position paper, or my own inference | OpenAI and Anthropic agent guides; EU AI Act; NIST |

Two cautions apply throughout. First, most grade-C results measure whether a *machine* catches a problem, not whether a *human* ends up making the right call. The first note showed these come apart. Second, almost every human study measures one static decision or a short session. Few measure oversight across a long agent trajectory, and none measure it over months.

## 2. Making verification cheaper: executable evidence

The principle behind this whole section comes from the overreliance literature. People decide strategically whether to check the AI. Across 5 studies (N = 731), explanations reduced overreliance only when they cut the cost of verifying (Vasconcelos et al., 2023; [arXiv:2212.06823](https://arxiv.org/abs/2212.06823)). Fok & Weld (2023; [arXiv:2305.07722](https://arxiv.org/abs/2305.07722), a position paper) argue that explanations help "only to the extent that they allow a human decision maker to verify the correctness of an AI's prediction". Executable checks are the most direct way to make verification cheap: the human checks the check, not the code.

### 2.1 Tests as executable specifications, written before or with the human

- **Test-driven intent clarification (grade B).** TiCoder asks the user to approve or reject generated tests before code is shown. In a within-subjects study with 15 programmers (Latin-square order), correct evaluation of AI code rose from 0.40 (baseline) to 0.84 with pass/fail test feedback (p = 0.001). Cumulative NASA-TLX load fell from 45.5 to 28.0 (p = 0.007). Time differences were not significant. In simulation, pass@1 rose by an average of 45.97 points within 5 interactions (Fakhoury et al., 2024; [arXiv:2404.10100](https://arxiv.org/abs/2404.10100), HTML full text). Small n, three short tasks.
- **Reproduction tests as a patch filter (grade C).** Code agents can turn GitHub issues into failing tests, and "generated tests are an effective filter for proposed code fixes, doubling the precision of SWE-Agent" (Mündler et al., 2024; [arXiv:2406.12952](https://arxiv.org/abs/2406.12952)).
- **Spec-then-test (grade C).** Asking a test-generation agent to first write down pre-conditions, post-conditions and undefined behaviours improved bug detection on production bugs from Google by 9.8 percentage points (p = 0.035) and branch coverage by 2.5 points (Tufano et al., 2026; [arXiv:2608.17177](https://arxiv.org/abs/2608.17177)). The quality comparisons in the same paper use an LLM judge.

**Limits.** Tests written by the same agent that wrote the code share its misunderstanding. The first note documented agents editing tests to pass (ImpossibleBench) and plausible-but-wrong patches that pass the tests. *Inference:* tests are strongest as evidence when the human approved them before implementation, or when they come from a different source than the code.

### 2.2 Making tests themselves trustworthy: augmentation, mutation and properties

- **Augmented tests (grade C).** Extending HumanEval's tests 80× (HumanEval+) caught "significant amounts of previously undetected wrong code" and cut pass@k by up to 19.3–28.9% (Liu et al., 2023; [arXiv:2305.01210](https://arxiv.org/abs/2305.01210)).
- **Mutation testing (grade B for humans, C for LLM variants).** At Google, analysis of almost 15 million mutants found that "developers using mutation testing write more tests", and that mutants are coupled with real high-priority faults (Petrović et al., 2021; [arXiv:2103.07189](https://arxiv.org/abs/2103.07189)). Meta's ACH generates targeted mutants and then tests that kill them. Across 10,795 Android classes it produced 571 privacy-hardening tests, and engineers accepted 73% of its tests (Foster et al., 2025; [arXiv:2501.12862](https://arxiv.org/abs/2501.12862)). Meta's earlier TestGen-LLM only proposes tests that pass filters guaranteeing measurable improvement: 75% built, 57% passed reliably, 25% increased coverage, and 73% of recommendations were accepted (Alshahwan et al., 2024; [arXiv:2402.09171](https://arxiv.org/abs/2402.09171)). *Inference:* "accepted by engineers" is itself a human-review metric. The value of these systems is that the filters do most of the verification before a human sees anything.
- **Property-based testing (grade C).** With the best model, LLMs produced a valid and sound property-based test in 2.4 samples on average, but covered only 21% of properties extractable from API docs (Vikram et al., 2023; [arXiv:2307.04346](https://arxiv.org/abs/2307.04346)). An agentic PBT system run over 100 Python packages produced bug reports of which 56% were valid. Of the 21 top-ranked reports, 86% were valid, and 3 patches were merged upstream, including to NumPy (Maaz et al., 2025; [arXiv:2510.09907](https://arxiv.org/abs/2510.09907)). The ranking step matters: it is what makes the human's queue worth reading.
- **Postconditions from natural language (grade C).** LLM-generated postconditions were "generally correct and able to discriminate incorrect code" and caught 64 historical bugs in Defects4J (Endres et al., 2024; [arXiv:2310.01831](https://arxiv.org/abs/2310.01831)). These double as runtime assertions.

### 2.3 Formal verification and proof-carrying code from LLMs

The appeal is clear: a machine-checked proof means the human reviews only the specification, which should be much shorter than the code.

- **Proof generation for given code and specs is now often feasible (grade C).** AutoVerus produced correct Verus proofs for more than 90% of 150 Rust tasks (Yang et al., 2024; [arXiv:2409.13082](https://arxiv.org/abs/2409.13082)). On DafnyBench (over 750 programs), the best model reached 68% (Loughridge et al., 2024; [arXiv:2406.08467](https://arxiv.org/abs/2406.08467)).
- **End-to-end verified generation is not (grade C).** On VERINA (189 Lean tasks), o3 reached 72.6% code correctness, 52.3% spec soundness and completeness, and 4.9% proof success (Ye et al., 2025; [arXiv:2505.23135](https://arxiv.org/abs/2505.23135)). On VeriContest (1,006 Verus problems), the strongest model reached 97.51% on plain code generation but 57.16% on spec generation, 13.82% on proofs and 6.76% end to end (Xie et al., 2026; [arXiv:2605.08553](https://arxiv.org/abs/2605.08553)). At repository scale, the best agent fully solved 27 of 43 Lean instances (Ye et al., 2026; [arXiv:2608.13522](https://arxiv.org/abs/2608.13522)).
- **The spec becomes the review target, and it can be wrong (grade C).** A Dafny pipeline will verify code against `ensures true`. There is "no algorithmic way" to check that a formal spec matches informal intent (Lahiri, 2024; [arXiv:2406.09757](https://arxiv.org/abs/2406.09757)). In Lean, frontier models mostly reported failure rather than gaming proofs. But GPT-5 fabricated axioms during proving, and DeepSeek-R1 mistranslated premises in ways that "evade detection entirely" (Kim, Poiroux & Bosselut, 2026; [arXiv:2604.19459](https://arxiv.org/abs/2604.19459)). AlphaVerus needed an explicit filter for "misaligned specifications and programs to prevent reward hacking" (Aggarwal et al., 2024; [arXiv:2412.06176](https://arxiv.org/abs/2412.06176)).
- **Consistency checking as a cheaper middle ground (grade C).** Clover checks code, docstring and formal annotations against each other. On its textbook-level Dafny set it accepted up to 87% of correct instances with no false positives on adversarial incorrect ones. It also found 6 wrong programs in a human-written dataset (Sun et al., 2023; [arXiv:2310.17807](https://arxiv.org/abs/2310.17807)).

**Cost and fit.** Formal verification needs a verification-aware language (Dafny, Verus, Lean, F\*) and costs most of its effort in specs and proofs. *Inference:* today it pays off for small, critical, well-specified kernels, such as parsers, crypto or concurrency primitives, and not for general application code. When it is used, the handoff should show the spec in plain language next to the formal one, and flag any added axioms or `assume` statements.

### 2.4 Evidence the human can interact with

- **Interactive evidence for web agents (grade B).** HANSEL extracts the pages and snippets behind a web agent's answer and shows them as live views, with filters still applied. In a 14-person controlled study it "significantly reduces task completion time and perceived effort" (Zhang, Hwang & Nam, 2026; [arXiv:2606.18671](https://arxiv.org/abs/2606.18671)). It reports efficiency, not accuracy.
- **Better traces: faster, not more accurate (grade B, a negative result).** Across three studies of a computer-use agent, a redesigned trace interface "reduced the time participants spent finding errors", but "their final accuracy was not meaningfully improved" even though confidence rose. The verbose step-by-step display used today made participants miss small but consequential errors (Grunde-McLaughlin et al., 2026; [arXiv:2602.16844](https://arxiv.org/abs/2602.16844)).
- *Inference:* a "reproducible evidence bundle" (the command, its output, the before/after test result, the diff, the sources) is the code analogue of HANSEL. I found no controlled study of such bundles for coding agents.

## 3. Changing what the agent hands back

### 3.1 Explanations: useful only when they make checking easier

- **Negative result (grade A/B).** In three datasets with an AI about as accurate as people, explanations did not improve team performance. Instead, "explanations increased the chance that humans will accept the AI's recommendation, regardless of its correctness" (Bansal et al., 2021; [arXiv:2006.14779](https://arxiv.org/abs/2006.14779)).
- **Fact-checking (grade B).** In a study with 80 crowdworkers, LLM explanations made fact-checking faster than search at similar accuracy, but users over-relied when the explanation was wrong. Contrastive explanations (why the claim is true *and* why it is false) reduced overreliance but did not beat plain search results (Si et al., 2024; [arXiv:2310.12558](https://arxiv.org/abs/2310.12558)).
- **Longer is not better (grade A/B).** Longer LLM explanations raised user confidence without improving discrimination: mean participant AUC was 0.54 for long and 0.57 for uncertainty-only responses (Steyvers et al., 2025, *Nature Machine Intelligence*; [arXiv:2401.13835](https://arxiv.org/abs/2401.13835), HTML full text).

### 3.2 Uncertainty and confidence

- **First-person hedges (grade A).** "I'm not sure, but…" lowered agreement with wrong answers and raised accuracy (preregistered, N = 404). The general-perspective form had weaker, non-significant effects (Kim et al., 2024; [arXiv:2405.00623](https://arxiv.org/abs/2405.00623)).
- **Confidence-matched explanations (grade A/B, with a caveat).** 301 participants across experiments. With default explanations, humans overestimated LLM accuracy. Explanations whose wording matched the model's own confidence narrowed the calibration gap (for GPT-3.5, human ECE fell from .264 to .150 against a model ECE of .104) and the discrimination gap (human AUC from .589 to .694) (Steyvers et al., 2025). The "adjusted" condition was built by selecting among explanation styles after the fact using a selection rule, not by deploying a live system.
- **Verbalised confidence is overconfident by default (grade C).** LLMs "tend to be overconfident" when stating confidence. Sampling consistency helps, but no method consistently wins, and all struggle on expert tasks (Xiong et al., 2024; [arXiv:2306.13063](https://arxiv.org/abs/2306.13063)).
- **Highlight what is likely to need editing, not what is improbable (grade B).** With 30 programmers, highlighting tokens most likely to be *edited* "leads to faster task completion and more targeted edits". Highlighting tokens by generation probability gave no benefit over no highlighting (Vasconcelos et al., 2023b; [arXiv:2302.07248](https://arxiv.org/abs/2302.07248)). Bo et al. (2025) found the same pattern on reasoning tasks: log-probability highlighting reduced overreliance on LSAT but did not significantly improve appropriate reliance.
- **Context drives reliance more than calibration (grade A/B).** People relied 30% more on LMs perceived as more competent, from greetings alone, which "calibration and language quality alone" do not capture (Zhou et al., 2024; [arXiv:2407.07950](https://arxiv.org/abs/2407.07950)).

### 3.3 Citations and provenance

- Citations need checking too. Auditing four generative search engines, only 51.5% of generated sentences were fully supported by their citations, and 74.5% of citations supported their sentence (Liu, Zhang & Liang, 2023; [arXiv:2304.09848](https://arxiv.org/abs/2304.09848)). *Inference:* a citation lowers verification cost only if it is specific (a line, a quote, a command output) and the human can open it in one step. Otherwise it adds a "facade of trustworthiness" (the authors' phrase).

### 3.4 Summaries and descriptions

- **AI-written PR descriptions (grade A, observational).** Across 17,177 Copilot-for-PRs PRs and 50,695 controls, balanced by propensity-score weighting and entropy balancing, AI-assisted descriptions were associated with 19.3 hours less review time (ATT) and higher merge odds (OR 1.57, 95% CI 1.35–1.84) (Xiao et al., 2024, FSE; [arXiv:2402.08967](https://arxiv.org/abs/2402.08967), HTML full text). The authors note possible unmeasured confounders and early-adopter bias. Faster review is not shown to mean *better* review. Developers often edited the generated text.

### 3.5 Consequence-first presentation and risk-ranked attention

- **Show cumulative consequences (grade B).** The Cumulative Consent Ledger (n = 80, 960 decisions) was associated with fewer unsafe approvals than an evidence-matched chronological log (24.2% vs 32.5%), better comprehension and faster decisions. The adjusted difference was uncertain (−7.9 points, 95% CrI −19.7 to 3.8). Used as an automatic gate, its monitor cut executed unsafe effects from 43.3% to 5.0% for one agent (Hossain et al., 2026; [arXiv:2611.28454](https://arxiv.org/abs/2611.28454)). *Inference:* the gate did more than the human display.
- **Rank where to look (grade C/B).** Static cues such as patch size and file types predict which agent PRs will be costly to review (AUC 0.96). At a 20% review budget this captures 69% of high-effort PRs (Minh et al., 2026; [arXiv:2601.00753](https://arxiv.org/abs/2601.00753)).
- **But pointing creates tunnel vision (grade B, a negative result).** 29 experts reviewed code with seeded issues, with or without an LLM review that correctly flagged all of them. Reviewers "tend to focus on the code locations indicated by the LLM rather than searching for additional issues". They found more low-severity issues but not more high-severity ones, saved no time, and gained no confidence (Tufano et al., 2024; [arXiv:2411.11401](https://arxiv.org/abs/2411.11401)). *Inference:* a risk-ranked handoff should say what it did *not* check as clearly as what it flagged.

### 3.6 Legibility training (model-side)

- Training provers against small verifiers ("prover–verifier games") made grade-school maths solutions easier for time-limited humans (45 s per solution) to check. Human accuracy on the helpful prover rose over training rounds and fell on the "sneaky" prover. The price is a "legibility tax": lower accuracy than training for correctness alone (Kirchner et al., 2024; [arXiv:2407.13692](https://arxiv.org/abs/2407.13692), HTML full text; exact human accuracies appear only in figures, and the authors flag one data campaign as "potentially flawed"). This is a training technique; skill authors cannot apply it. It matters as evidence that legibility can be traded against raw performance.

## 4. Triage and gating

### 4.1 Confinement and least privilege

- **Sandboxing (grade D).** Filesystem plus network isolation "safely reduces permission prompts by 84%" in Anthropic's internal use (Dworken & Weller-Davies, 2025, [Claude Code sandboxing](https://www.anthropic.com/engineering/claude-code-sandboxing)). OpenAI's Codex defaults to a `workspace-write` sandbox with approval on request and network access off. It recommends `read-only` for folders not under version control ([Codex agent approvals & security docs](https://learn.chatgpt.com/docs/agent-approvals-security), accessed 2026-12-01).
- **Policy confinement (grade C).** CaMeL separates control flow from untrusted data and solves 77% of AgentDojo tasks "with provable security", against 84% undefended (Debenedetti et al., 2025; [arXiv:2503.18813](https://arxiv.org/abs/2503.18813)). Progent enforces least-privilege tool policies. Policy updates that *narrow* privileges apply automatically, and only *expansions* need human approval (Shi et al., 2025; [arXiv:2504.11703](https://arxiv.org/abs/2504.11703)). *Inference:* this is a principled rule for when to ask a human. Ask only when the agent needs more authority than the task granted.

### 4.2 Auto-approval classifiers and their error rates

- **Claude Code auto mode (grade D).** Read-only tools and in-project file edits run without a check. Everything else goes through a two-stage classifier that sees user messages and tool calls but not the agent's own messages or reasoning ("reasoning-blind by design"). Full pipeline: 0.4% false-positive rate on 10,000 real actions, 17% false-negative rate on 52 real overeager actions, and 5.7% false-negative rate on 1,000 synthetic exfiltration attempts. The authors say it "is not a drop-in replacement for careful human review on high-stakes infrastructure" (Hughes, 2026, [Claude Code auto mode](https://www.anthropic.com/engineering/claude-code-auto-mode)). The 17% figure rests on 52 cases, so its confidence interval is wide.
- **Codex auto-review (grade E).** A reviewer agent screens only actions that already need approval. It denies critical-risk actions and fails closed on errors. The docs give no error rates ([Codex docs](https://learn.chatgpt.com/docs/agent-approvals-security)).
- **Escalation has an optimum (grade C, modelling).** On 125 hand-labelled agent actions, human raters agreed only moderately on what is risky (Fleiss' κ = 0.52). When the reviewer is modelled as fatiguing, realised safety is an inverted U in the escalation rate: "more human oversight can make a system less safe". Flooding a fatigued reviewer is itself an attack (Turan, 2026; [arXiv:2606.08919](https://arxiv.org/abs/2606.08919)). Single author, no human study yet.

### 4.3 Consequence- and risk-tiered approval

- **Lab guidance (grade E).** OpenAI advises rating each tool low, medium or high risk "based on factors like read-only vs. write access, reversibility, required account permissions, and financial impact". The two triggers for human intervention are "exceeding failure thresholds" and "high-risk actions" that are "sensitive, irreversible, or have high stakes" (OpenAI, 2025, [A practical guide to building agents](https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf), pp. 26, 31).
- **Defer on critical actions (grade C).** In SHADE-Arena control experiments, a trusted model rewrote any action it judged critical, defined as having "a high likelihood of being irreversible". The abstract reports that resampling and deferring on critical actions raised safety from 50% to 96% against a default attacker. Against red teams that knew when resampling occurred, resampling fell to 17% safety, but deferring on critical actions stayed "highly robust" (Kutasov et al., 2025b; [arXiv:2511.02997](https://arxiv.org/abs/2511.02997)). The body text reports per-protocol figures that I could not fully reconcile with the abstract, including a usefulness cost for defer-on-critical. Human audit was capped at 0.5% of transcripts.

### 4.4 Reversibility and undo

- **Post-facto validation (grade E).** GoEX argues that checking an action *after* it runs is "much easier" than checking it before, provided there is an undo feature and "damage confinement". It implements both in a runtime (Patil et al., 2024; [arXiv:2404.06921](https://arxiv.org/abs/2404.06921); a design paper, no user study). The first note cites OpenAI's governance paper making the same point: actions reviewable only after the fact should be more easily reversible.
- **Tool reality check (grade E).** Claude Code checkpoints restore its own file edits, but files changed only by Bash are not tracked. Most subagent edits are not restored. Restoring can discard other sessions' changes, and checkpoints are "not a replacement for version control" ([Claude Code checkpointing docs](https://code.claude.com/docs/en/checkpointing), accessed 2026-12-01). *Inference:* "reversible" has to be established per action type. Git and staging environments, not the agent's own undo, are what make most actions reversible.

### 4.5 Budgets, stop conditions and staged rollout

- Anthropic recommends stopping conditions "such as a maximum number of iterations", checkpoints where agents "pause for human feedback", and "extensive testing in sandboxed environments" (Schluntz & Zhang, 2024, [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)). OpenAI's failure-threshold trigger (§4.3) is the same idea. I found no quantitative evidence on iteration budgets, cost caps or staged rollout *as oversight measures* for agents. Their support is engineering practice (grade E).

### 4.6 Selective automation with statistical guarantees

- **Trust or escalate (grade C).** Calibrate when an LLM judge's verdict can be trusted and escalate the rest to a stronger judge, then to humans. This gives a *provable* guarantee of human agreement. On a Chatbot Arena subset where GPT-4 alone "almost never achieves 80% human agreement", the cascade guaranteed over 80% agreement at almost 80% coverage (Jung, Brahman & Choi, 2025; [arXiv:2407.18370](https://arxiv.org/abs/2407.18370)).
- **Conformal factuality (grade C).** Back off to less specific claims until a target correctness level holds. This gave 80–90% correctness guarantees while keeping most of the output, from "very few human-annotated samples" (Mohri & Hashimoto, 2024; [arXiv:2402.10978](https://arxiv.org/abs/2402.10978)).
- *Inference:* both turn "the human checks everything" into "the human labels a calibration sample, and the system routes only uncertain items to them". This needs a stable task distribution and some labelled data, which a one-off agent task rarely has.

## 5. AI-assisted review that keeps humans in charge

### 5.1 Critic and reviewer models

- **Recall goes up (grade B/C).** CriticGPT's critiques were preferred over human critiques 63% of the time and caught more bugs than paid contractors. Critics also hallucinate bugs, but "human-machine teams of critics and contractors catch similar numbers of bugs to LLM critics while hallucinating less than LLMs alone" (McAleese et al., 2024; [arXiv:2407.00215](https://arxiv.org/abs/2407.00215)).
- **Vendor deployment (grade D).** At Anthropic, the share of PRs receiving substantive review comments rose from 16% to 54% with Claude Code Review. Fewer than 1% of findings were marked incorrect. 84% of PRs over 1,000 lines got findings (7.5 issues on average), against 31% of PRs under 50 lines. Reviews take about 20 minutes and cost $15–25. "It won't approve PRs — that's still a human call" (Anthropic, 2026, [Bringing Code Review to Claude Code](https://claude.com/blog/code-review)). "Marked incorrect" measures what engineers rejected, not bugs missed.
- **Field and lab evidence is more sobering (grade B).**
  - In an industrial deployment (4,335 PRs, 1,568 auto-reviewed), 73.8% of automated comments were resolved. Mean PR closure time rose from 5 h 52 min to 8 h 20 min, and developers reported faulty, unnecessary and irrelevant comments (Cihan et al., 2024; [arXiv:2412.18531](https://arxiv.org/abs/2412.18531)).
  - In the 29-expert experiment above, automated reviews saved no time and anchored attention (Tufano et al., 2024).
  - Claude 5.5 reviewers accepted at least 45% of plausible-but-wrong patches at every effort setting (Shen, Zhang & Wang, 2026; [arXiv:2611.33639](https://arxiv.org/abs/2611.33639), n = 90 patches).
  - LLMs "frequently misclassify correct code implementation as non-compliant", and more detailed prompts that ask for explanations and fixes raised the misjudgment rate (Jin & Chen, 2026; [arXiv:2603.00539](https://arxiv.org/abs/2603.00539)).
- **Same-model self-review is the weakest form (grade C).** Without external feedback, LLMs "struggle to self-correct", and performance sometimes degrades after self-correction (Huang et al., 2024; [arXiv:2310.01798](https://arxiv.org/abs/2310.01798)). A panel of smaller judges from different model families beat a single large judge, showed less intra-model bias, and was over seven times cheaper (Verga et al., 2024; [arXiv:2404.18796](https://arxiv.org/abs/2404.18796)). The first note covers self-preference and similarity bias in judges.

### 5.2 AI control protocols: rationing human audit

AI control asks what safety you get from a fixed, small human audit budget when the strong model might be adversarial. The numbers are the cleanest available on how to spend human attention, but they come from red-team games (grade C).

- **Programming backdoors (Greenblatt et al., 2023; [arXiv:2312.06942](https://arxiv.org/abs/2312.06942), HTML full text).** Humans could audit up to 2% of problems. Results (safety / usefulness):

  | Protocol | Safety | Usefulness |
  |---|---|---|
  | Upfront auditing only | 15% | 100% |
  | Trusted monitoring (weak model flags, humans audit the top) | 62% | 97% |
  | Trusted monitoring, defer to trusted model on the 10% most suspicious | 83% | 93% |
  | Untrusted monitoring (a second copy of the strong model, with anti-collusion measures) | 79% | 96% |
  | Trusted editing (weak model edits the 20% most suspicious) | 92% | 94% |

- **Multi-step agents (Bhatt et al., 2025; [arXiv:2504.10374](https://arxiv.org/abs/2504.10374)).** On BashBench (257 sysadmin tasks), resampling suspicious actions plus analysing earlier steps cut attack success "from 58% to 7% at a 5% cost to the performance of a non-malicious agent".
- **Stronger monitors via transparent reasoning (grade C).** A weak trusted model can check a stronger untrusted monitor's chain of thought for collusion. This "substantially improves catch rates over trusted-only monitoring" on BashArena, provided the raw chain of thought is available (Xiao & Phuong, 2026; [arXiv:2606.11998](https://arxiv.org/abs/2606.11998)). Collusion between untrusted monitors, including passive self-recognition, remains an open problem (Gardner-Challis et al., 2026; [arXiv:2602.20628](https://arxiv.org/abs/2602.20628)).

*Inference:* for ordinary (non-adversarial) agent work, the transferable lesson is the architecture. A cheap monitor scores everything, humans see only the top slice, and the most suspicious items are rewritten or rerun instead of escalated. The adversarial numbers are a conservative bound.

### 5.3 Monitors for chain of thought and actions

- **CoT beats action-only monitoring, with caveats (grade C).** A GPT-4o monitor reading o3-mini's chain of thought detected reward hacking far better than one watching actions only. Optimising against the monitor taught the agent to hide its intent (Baker et al., 2025; [arXiv:2503.11926](https://arxiv.org/abs/2503.11926)). Reasoning traces can contain "misleading rationalizations" that fool CoT monitors on obvious sabotage. A hybrid that scores reasoning and actions separately gave detection rates "twice higher than action-only monitoring" on subtle cases (Arnav et al., 2025; [arXiv:2505.23575](https://arxiv.org/abs/2505.23575)). OpenAI's 13-evaluation suite finds most frontier models "fairly, but not perfectly, monitorable". Giving a weak monitor the CoT and more test-time compute improves monitoring, and so do follow-up questions (Guan et al., 2025; [arXiv:2512.18311](https://arxiv.org/abs/2512.18311)).
- **Machines beat humans at reading long transcripts (grade C).** In SHADE-Arena the best monitor (Gemini 2.5 Pro) reached AUC 0.87. Human annotators reached 0.65 on a subset, spending 103 minutes per transcript. Catching 80% of sabotage would imply a false-positive rate "of over 20%" (Kutasov et al., 2025a; [arXiv:2506.15740](https://arxiv.org/abs/2506.15740), HTML full text). In end-to-end AI-safety research transcripts, human auditors reached AUROC 0.59 (not significantly better than chance) and fully identified the sabotage in 17% of cases. The best model reached 0.73 and 32% (Shenoy et al., 2026; [arXiv:2611.21832](https://arxiv.org/abs/2611.21832)).
- **A production monitor (grade D).** OpenAI runs a GPT-5.4 Thinking monitor over its internal coding-agent traffic. It reviews interactions within 30 minutes and has seen tens of millions of trajectories. About 1,000 conversations triggered moderate alerts, many from deliberate red-teaming, and these go to human teams. It flagged "every interaction that employees independently reported". The authors say they "cannot yet confidently quantify false-negative rates" (Williams et al., 2026, [How we monitor internal coding agents for misalignment](https://openai.com/index/how-we-monitor-internal-coding-agents-misalignment)).

### 5.4 Debate

The first note (§4) covers debate. Results are positive when the judge lacks information the debaters have and mixed otherwise, and almost all recent work uses LLM judges. I found no deployable debate tool for agent oversight and no 2025–2026 human-judge result that changes that picture.

## 6. Human-factors interventions against automation bias and deskilling

### 6.1 Cognitive forcing and reliance interventions

- **Mostly trades one error for another (grade A).** 400 participants answered first, then saw LLM advice under one of three interventions: a reliance disclaimer, log-probability highlighting, or an "implicit answer" that made users do the last step. The interventions "reduce LLM reliance overall, both when the advice is bad and when it is good". Only the disclaimer significantly improved appropriate reliance, and only on LSAT questions. No intervention changed accuracy significantly (Bo, Wan & Anderson, 2025; [arXiv:2412.15584](https://arxiv.org/abs/2412.15584), HTML full text).
- **Forcing on the plan, not the output (grade A/B).** 214 participants reviewed AI-written execution plans for writing tasks, some seeded with errors. Asking them to infer the AI's *assumption* behind a step "most effectively reduced overreliance without increasing cognitive load". Users *perceived* the what-if variant as more helpful, and combining both did not help (Ghosh et al., 2026; [arXiv:2601.18033](https://arxiv.org/abs/2601.18033)). I could not read the per-condition numbers in the portion of the full text I accessed.
- The original cognitive-forcing result and its "least favourable subjective ratings" finding are in the first note (Buçinca et al., 2021).

### 6.2 Rare errors, seeded errors and audits

- **The prevalence effect (grade A, classic lab work).** Observers "missed around 40% of the rare targets" even in simple search tasks. Forcing a response delay removed the effect only for the easiest search type (Rich et al., 2008, *Journal of Vision* 8(15):15; [PMC3069706](https://pmc.ncbi.nlm.nih.gov/articles/PMC3069706)). In simulated baggage screening, letting observers correct their answers converted only 8 of 87 low-prevalence misses (9.2%). Compulsory confirmation converted about 30% but left low-prevalence misses above the high-prevalence rate (0.23 vs 0.17) (Van Wert, Horowitz & Wolfe, 2009, *Attention, Perception & Psychophysics* 71(3); [PMC2701252](https://pmc.ncbi.nlm.nih.gov/articles/PMC2701252)). The original Wolfe, Horowitz & Kenner (2005, *Nature* 435) paper was paywalled. I did not open it and rely on the two follow-ups instead.
- **Seeded bugs in AI output (grade B, education).** Across 2,636 sessions from 917 students, deliberately injected runnable bugs in AI-generated code led more often to direct code edits and higher next-attempt success. Students described "a more careful verification mindset" (Pădurean et al., 2026; [arXiv:2607.05068](https://arxiv.org/abs/2607.05068)).
- **Agent users miss silent defects (grade B, a negative result).** In a within-subjects study (N = 36) with correct outputs, silent defects and visible failures, participants "were often highly confident while missing silent defects". They ran generic checks, did not produce diagnostic evidence, or misread defect evidence (Dissanayake et al., 2026; [arXiv:2610.27801](https://arxiv.org/abs/2610.27801)).
- *Inference:* seeding known defects into a review stream does two jobs. It raises effective prevalence, which the visual-search literature says lowers misses, and it measures each reviewer's catch rate. Aviation security does this routinely. I found no study testing it on reviewers of agent output. It should be treated as promising but unproven, and it costs reviewer trust if overused.

### 6.3 Spot-check sampling and statistics

- **Prediction-powered inference (grade C, statistics).** It combines a small human-labelled sample with AI predictions on everything to give "provably valid confidence intervals" for quantities like an error rate. More accurate predictions give tighter intervals (Angelopoulos et al., 2023, *Science*; [arXiv:2301.09633](https://arxiv.org/abs/2301.09633)).
- *Inference (my calculation):* random spot checks bound the error rate but cannot find individual errors. If a reviewer checks n randomly chosen outputs and finds no errors, the 95% upper bound on the error rate is about 3/n (the "rule of three"). Checking 30 outputs bounds it near 10%, and checking 300 near 1%. Sampling therefore suits accepting a *batch*, such as a migration across 2,000 files. It does not suit catching the one catastrophic item. Pair it with consequence gating (§4).

### 6.4 Rotation, vigilance limits and training

- I found no study of reviewer rotation or session-length limits for reviewing AI output. The evidence is the classic vigilance literature summarised in the first note, including Bainbridge's half-hour observation.
- Training and AI-literacy interventions: the only directly relevant controlled result I could verify is that a generic "verify this" disclaimer modestly improved appropriate reliance on one of two tasks (Bo et al., 2025). The skill-preservation evidence (interaction patterns that preserve learning; guardrailed tutoring) is in the first note (§3.4).

### 6.5 Negative results worth remembering

| Intervention | What happened | Source |
|---|---|---|
| Explanations | Raised acceptance regardless of correctness | Bansal et al., 2021 |
| Longer explanations | Raised confidence, not discrimination | Steyvers et al., 2025 |
| Log-probability highlighting | No benefit for code; no appropriate-reliance gain for reasoning | Vasconcelos et al., 2023b; Bo et al., 2025 |
| Better agent trace UI | Faster error-finding, no accuracy gain, higher confidence | Grunde-McLaughlin et al., 2026 |
| LLM pre-review for humans | Anchoring on flagged lines, no time saved, no more severe issues found | Tufano et al., 2024 |
| AI code review in industry | Longer PR closure times | Cihan et al., 2024 |
| Reliance interventions | Overreliance down, underreliance up, accuracy unchanged | Bo et al., 2025 |
| Voluntary self-correction of misses | Recovered 9% of rare-target misses | Van Wert et al., 2009 |
| Upfront plan approval | Reduced runtime scrutiny | Chen et al., 2026 (first note) |
| Spec artifacts on PRs | No defect reduction | Hill, 2026 |

## 7. Organisational and process patterns

### 7.1 Specs first

- **Null result at scale (grade A/B, observational).** "None of the five hypotheses are supported." Across 88,052 PRs in 119 open-source repositories, specified PRs showed no difference in defects after propensity matching (−0.6 points, p = 0.133). They showed slightly *more* rework within authors (+1.2 points). "Developers spec their hardest work", so spec artifacts proxy for complexity (Hill, 2026, ESEM; [LIPIcs.ESEM.2026.84](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ESEM.2026.84)). The crucial caveat: the "specs" were mostly issue links, and "SDD tool adoption itself remains untested".
- **Practice (grade B, qualitative).** In 21 interviews, Reddit threads and 266 repositories, practitioners reported "more reliable agent behavior alongside greater planning and review costs". Spec-to-code checks happened mainly when changes were completed (Agarwal et al., 2026; [arXiv:2608.25202](https://arxiv.org/abs/2608.25202)).
- **A gated spec workflow audited (grade B−, author-run).** In a Claude Code workflow with stage approvals, a reviewer subagent and declared-file scopes, the executor kept to its declared files. The weak point was the orchestrator, "which runs and judges its own checks". It logged undeclared changes in 11 of 247 block checks and stopped work in only four (Abdo & Brom, 2026; [arXiv:2611.05094](https://arxiv.org/abs/2611.05094); nine features, run by the authors).
- *Reconciling these:* the positive evidence is for specs that are *executable and approved by the human* (TiCoder, §2.1). Prose specs as process artifacts have no demonstrated defect benefit.

### 7.2 Size, ownership and pushing work upstream

- The Newman et al. (2026) survey (n = 2,590) found that AI review use alone did not ease keeping up with PR volume. Its most useful strategies were "organizations supporting and resourcing review, pushing review burden upstream, and prioritizing reviewer attention" ([arXiv:2611.18939](https://arxiv.org/abs/2611.18939)). Anthropic's Code Review numbers (§5.1) show findings rising steeply with PR size. *Inference:* one concern per change is still the cheapest review lever.
- **Review checklists.** I could not open the main controlled study (Gonçalves et al., 2022, *Empirical Software Engineering*, [doi:10.1007/s10664-022-10123-8](https://doi.org/10.1007/s10664-022-10123-8)); search snippets describe mixed results with low performance in every condition. I do not rely on it.

### 7.3 Measuring oversight quality

No standard metric exists. NIST's monitoring report lists "balancing automated vs. human-validated monitoring" as an open question. It records the barrier "scaling human-driven monitoring alongside rapid rollouts", and calls human-factors monitoring under-researched (NIST AI 800-4, March 2026; [doi:10.6028/NIST.AI.800-4](https://doi.org/10.6028/NIST.AI.800-4); PDF checked). The studies above suggest measurable proxies. *Inference:* a team could track:
- the catch rate on seeded defects, per reviewer and per pipeline stage;
- the false-success rate of whatever gate precedes the human (as in Shen et al., 2026);
- the monitor's false-positive rate at the audit budget (as in Kutasov et al., 2025b; Greenblatt et al., 2023);
- the approval rate and time per approval (the 93% statistic in the first note);
- post-merge defect and revert rates for agent changes.

## 8. Standards and lab guidance

- **EU AI Act, Art. 14** (checked on the Commission's [AI Act Service Desk](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-14)). Oversight measures "shall be commensurate with the risks, level of autonomy and context of use" (14(3)). Overseers must stay aware of over-reliance (14(4)(b)), be able to "disregard, override or reverse the output" (14(4)(d)), and stop the system (14(4)(e)). Remote biometric identification needs two-person verification (14(5)). The Service Desk page offers no implementation guidance. I found no Commission guidance specific to Art. 14 as of today. Law-firm commentary reports draft high-risk *classification* guidelines from May 2026, but I did not open the Commission's own text, so I do not rely on it.
- **NIST.** AI 800-4 (above) is a research-gap report, not requirements. The AI RMF and the GAI Profile provisions are in the first note.
- **OpenAI.** Tool risk ratings and two intervention triggers, failure thresholds and high-risk actions ([A practical guide to building agents](https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf)). Codex sandbox and approval defaults, and an auto-review agent that fails closed ([docs](https://learn.chatgpt.com/docs/agent-approvals-security)). An internal monitor with human escalation (§5.3).
- **Anthropic.** Agents should get "ground truth from the environment at each step", pause at checkpoints, and run under stopping conditions. Evaluator–optimizer loops are "particularly effective when we have clear evaluation criteria" ([Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)). Plus sandboxing, auto mode and Code Review, each with its stated limits (§4–5).
- *Inference:* every lab now ships the same three-layer design. A sandbox bounds damage, a classifier or reviewer model decides what to escalate, and a human approves the escalated remainder and final merges. None publishes human catch rates for that remainder.

## 9. Ranking strategies by evidence strength and cost

Evidence: **strong** means grade A or several consistent grade-B studies; **moderate** means grade B or consistent grade C; **weak** means grade D/E or conflicting results. Cost is the cost to adopt in a typical agent workflow. The ranking is my judgement.

| Rank | Strategy | Evidence | Effect on human burden / reliability | Adoption cost | Main failure mode |
|---|---|---|---|---|---|
| 1 | **Executable evidence the human can check fast** (failing-then-passing tests, reproduction commands, tests the human approved before code) | Moderate–strong (Vasconcelos 2023; Fakhoury 2024; Mündler 2024) | Correct evaluation 0.40 → 0.84; patch precision ×2 | Low | Agent-written tests share agent's misunderstanding; tests edited to pass |
| 2 | **Confinement plus consequence gating** (sandbox; ask only for irreversible, out-of-scope or privilege-expanding actions) | Moderate (vendor −84%; CaMeL; Kutasov 2025b defer-on-critical) | Far fewer prompts, each more meaningful | Low–medium | What counts as "irreversible" is misjudged; bash side effects escape undo |
| 3 | **Monitor scores everything, human audits top slice** (AI-control architecture) | Moderate (grade C, consistent) | 2% audit → 62–92% safety vs 15% | Medium (monitor compute) | Monitor false-negative rate unknown in the field; FPR rises steeply for high recall |
| 4 | **Stronger automatic test oracles** (augmented, mutation-guided, property-based) | Moderate (industrial deployments at Google, Meta) | Catches wrong code tests miss; filters before humans see it | Medium | Equivalent mutants; properties cover a fraction of the spec |
| 5 | **Cross-model critic whose findings a human adjudicates** | Moderate, mixed (CriticGPT positive; Tufano, Cihan, Shen negative) | Raises recall; may not save time | Low–medium | Anchoring, hallucinated or over-strict findings; ≥45% wrong patches accepted as a gate |
| 6 | **Consequence-first, risk-ranked handoff** (lead with effects, say where to look and what was not checked) | Moderate (Hossain 2026; Minh 2026; Vasconcelos 2023b) | Fewer unsafe approvals (uncertain); 69% of costly PRs at 20% budget | Low | Tunnel vision on flagged items |
| 7 | **First-person, calibrated uncertainty** | Strong for wording (Kim 2024), moderate for calibration (Steyvers 2025) | Less overreliance on wrong answers | Low | Verbalised confidence overconfident; underreliance |
| 8 | **Selective automation with guarantees** (trust-or-escalate, conformal, PPI for batch acceptance) | Moderate (grade C) | Humans label a sample, not everything | Medium (needs calibration data) | Distribution shift breaks guarantees |
| 9 | **Formal verification** | Strong where applicable (machine-checked), but narrow | Review shrinks to the spec | High | Vacuous/unfaithful specs; end-to-end success 5–7% |
| 10 | **Cognitive forcing on plans and key decisions** | Moderate, mixed (Ghosh 2026 positive; Bo 2025 mostly null on accuracy) | Less overreliance | Low money, high annoyance | Underreliance; users dislike it |
| 11 | **Seeded defects and catch-rate audits** | Weak for agents (strong lab basis for prevalence effect) | Measures and may raise vigilance | Medium | Untested in agent review; can erode trust |
| 12 | **Interactive evidence and better trace UIs** | Weak–moderate (HANSEL n = 14; Grunde-McLaughlin null on accuracy) | Faster verification | Medium–high | Speed without accuracy gain |
| 13 | **AI-generated summaries and descriptions** | Moderate for speed (Xiao 2024), none for accuracy | Faster review | Low | May speed rubber-stamping |
| 14 | **Prose spec-first process** | Weak/null (Hill 2026; Agarwal 2026) | Unclear | Medium | Specs decay; added review cost |
| 15 | **Explanations / longer rationales by default** | Strong *negative* (Bansal 2021; Steyvers 2025) | Raise acceptance regardless of correctness | Low | Persuasion instead of verification |

## 10. Implications for agent skills and workflows that hand results back to a human

This section is my inference from the evidence above. Each rule names its main support.

**What a skill should make the agent produce**

1. **An evidence block, not a claim block.** For each claim of "done" or "works", give the command or check that shows it, its actual output, and whether the check existed before the agent started or was written by the agent. Flag any test the agent created, modified, skipped or deleted (§2.1–2.2; first note §2). If nothing executable supports a claim, say so in those words.
2. **Consequences first.** Open with what changed outside the conversation: files, commands with side effects, network calls, data that left the machine, anything irreversible. Then give the summary (§3.5; Hossain et al., 2026).
3. **Where to look, and where the agent did not look.** List the two or three places most likely to be wrong, with the reason (edit-likelihood, not token probability; §3.2). Add an explicit "not checked" list to counter anchoring (Tufano et al., 2024).
4. **Uncertainty in the first person, tied to specifics.** Write "I'm not sure the retry logic handles X; I didn't test it", not a global confidence score or a long justification (Kim et al., 2024; Steyvers et al., 2025).
5. **Short by default.** Explanation length raises confidence without improving judgement (Steyvers et al., 2025). Put depth behind links to evidence, not in prose.
6. **Small, single-purpose changes.** Split work so each handoff is one reviewable concern. Findings and review cost scale with size (§5.1, §7.2).

**When to ask a human**

7. **Ask before acting only when the action is irreversible, outside the declared scope, expands the agent's authority, or crosses a failure threshold.** Otherwise act inside the sandbox and report afterwards (OpenAI guide; Progent; Kutasov et al., 2025b; GoEX). Make "reversible" concrete: committed to git, in a branch, in a staging environment.
8. **Batch and budget the asks.** Escalating everything makes oversight worse once the reviewer tires (Turan, 2026; the 93% approval rate in the first note). A skill should batch low-stakes questions into one decision point and keep high-stakes asks rare enough to get real attention.
9. **Ask the human to specify checks, not to approve plans.** A human-approved test or acceptance example (TiCoder) is worth more than plan sign-off, which lowers later scrutiny (Chen et al., 2026). When a plan *is* approved, still surface runtime deviations from it.

**How to present it, and who reviews first**

10. **Run a fresh-context critic from a different model or framing before the human sees the result. Pass its findings through as findings, not as a verdict.** Let the human adjudicate, and note when the critic and author agree, because agreement between similar models is weak evidence (§5.1; first note §4).
11. **For long or many-step runs, have a monitor score the trace and show the human only the top-scored steps**, with the full trace available on request (§5.2–5.3). Do not hand over raw transcripts as "transparency". Humans read them worse than monitors do.
12. **For batch work (migrations, bulk edits), use sampling.** Have the skill pick a random sample for the human, say what error rate the sample can rule out (§6.3), and gate the irreversible part on the sample passing.
13. **Keep the human thinking where it matters.** For high-stakes or learning contexts, ask the human one forcing question before revealing the agent's conclusion, for example "what assumption would make this step wrong?" (Ghosh et al., 2026). Use this sparingly; people dislike it, and it can tip into underreliance (Bo et al., 2025).
14. **Consider seeding a known defect occasionally in long-running review pipelines** to measure whether review is still happening. Treat it as an experiment, since it is untested for agents (§6.2).

---

## References

- Abdo, R. F., & Brom, P. C. (2026). A Gated Spec-Driven Workflow: An Audit-Trail Study of Coding-Agent Work. [arXiv:2611.05094](https://arxiv.org/abs/2611.05094)
- Agarwal, S., Singhal, A., Macvean, A., Vasilescu, B., & Breaux, T. (2026). Spec-Driven Development as Prescribed and as Practiced. [arXiv:2608.25202](https://arxiv.org/abs/2608.25202)
- Aggarwal, P., Parno, B., & Welleck, S. (2024). AlphaVerus: Bootstrapping Formally Verified Code Generation through Self-Improving Translation and Treefinement. [arXiv:2412.06176](https://arxiv.org/abs/2412.06176)
- Alshahwan, N., Chheda, J., Finegenova, A., Gokkaya, B., Harman, M., et al. (2024). Automated Unit Test Improvement using Large Language Models at Meta. [arXiv:2402.09171](https://arxiv.org/abs/2402.09171)
- Angelopoulos, A. N., Bates, S., Fannjiang, C., Jordan, M. I., & Zrnic, T. (2023). Prediction-Powered Inference. *Science*. [arXiv:2301.09633](https://arxiv.org/abs/2301.09633)
- Anthropic (2026, Mar 9). Bringing Code Review to Claude Code. [claude.com/blog/code-review](https://claude.com/blog/code-review)
- Anthropic (accessed 2026-12-01). Claude Code docs: Checkpointing. [code.claude.com/docs/en/checkpointing](https://code.claude.com/docs/en/checkpointing)
- Anthropic — Dworken, D., & Weller-Davies, O. (2025, Oct 20). Making Claude Code more secure and autonomous with sandboxing. [anthropic.com/engineering/claude-code-sandboxing](https://www.anthropic.com/engineering/claude-code-sandboxing)
- Anthropic — Hughes, J. (2026, Mar 25). Claude Code auto mode. [anthropic.com/engineering/claude-code-auto-mode](https://www.anthropic.com/engineering/claude-code-auto-mode)
- Anthropic — Schluntz, E., & Zhang, B. (2024, Dec 19). Building effective agents. [anthropic.com/engineering/building-effective-agents](https://www.anthropic.com/engineering/building-effective-agents)
- Arnav, B., Bernabeu-Pérez, P., Helm-Burger, N., Kostolansky, T., Whittingham, H., et al. (2025). CoT Red-Handed: Stress Testing Chain-of-Thought Monitoring. [arXiv:2505.23575](https://arxiv.org/abs/2505.23575)
- Baker, B., Huizinga, J., Gao, L., Dou, Z., Guan, M. Y., et al. (2025). Monitoring Reasoning Models for Misbehavior and the Risks of Promoting Obfuscation. [arXiv:2503.11926](https://arxiv.org/abs/2503.11926)
- Bansal, G., Wu, T., Zhou, J., Fok, R., Nushi, B., et al. (2021). Does the Whole Exceed its Parts? The Effect of AI Explanations on Complementary Team Performance. CHI '21. [arXiv:2006.14779](https://arxiv.org/abs/2006.14779)
- Bhatt, A., Rushing, C., Kaufman, A., Tracy, T., Georgiev, V., et al. (2025). Ctrl-Z: Controlling AI Agents via Resampling. [arXiv:2504.10374](https://arxiv.org/abs/2504.10374)
- Bo, J. Y., Wan, S., & Anderson, A. (2025). To Rely or Not to Rely? Evaluating Interventions for Appropriate Reliance on Large Language Models. [arXiv:2412.15584](https://arxiv.org/abs/2412.15584)
- Cihan, U., Haratian, V., İçöz, A., Gül, M. K., Devran, Ö., et al. (2024). Automated Code Review In Practice. [arXiv:2412.18531](https://arxiv.org/abs/2412.18531)
- Debenedetti, E., Shumailov, I., Fan, T., Hayes, J., Carlini, N., et al. (2025). Defeating Prompt Injections by Design (CaMeL). [arXiv:2503.18813](https://arxiv.org/abs/2503.18813)
- Dissanayake, D., Samaradivakara, Y., Lee, H. W., Weerasinghe, Y., Saha, S., et al. (2026). Looks Fine to Me: Understanding Oversight in Agentic Interactions. [arXiv:2610.27801](https://arxiv.org/abs/2610.27801)
- Endres, M., Fakhoury, S., Chakraborty, S., & Lahiri, S. K. (2024). Can Large Language Models Transform Natural Language Intent into Formal Method Postconditions? FSE 2024. [arXiv:2310.01831](https://arxiv.org/abs/2310.01831)
- European Union (2024). Regulation (EU) 2024/1689 (AI Act), Article 14: Human oversight. [AI Act Service Desk](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-14)
- Fakhoury, S., Naik, A., Sakkas, G., Chakraborty, S., & Lahiri, S. K. (2024). LLM-Based Test-Driven Interactive Code Generation: User Study and Empirical Evaluation. [arXiv:2404.10100](https://arxiv.org/abs/2404.10100)
- Fok, R., & Weld, D. S. (2023). In Search of Verifiability: Explanations Rarely Enable Complementary Performance in AI-Advised Decision Making. [arXiv:2305.07722](https://arxiv.org/abs/2305.07722)
- Foster, C., Gulati, A., Harman, M., Harper, I., Mao, K., et al. (2025). Mutation-Guided LLM-based Test Generation at Meta. [arXiv:2501.12862](https://arxiv.org/abs/2501.12862)
- Gardner-Challis, N., Bostock, J., Kozhevnikov, G., Sinclaire, M., Velja, J., et al. (2026). When can we trust untrusted monitoring? A safety case sketch across collusion strategies. [arXiv:2602.20628](https://arxiv.org/abs/2602.20628)
- Ghosh, A., Sarkar, A., Lindley, S., & Poelitz, C. (2026). An Experimental Comparison of Cognitive Forcing Functions for Execution Plans in AI-Assisted Writing. [arXiv:2601.18033](https://arxiv.org/abs/2601.18033)
- Gonçalves, P. W., Fregnan, E., Baum, T., Schneider, K., & Bacchelli, A. (2022). Do explicit review strategies improve code review performance? Towards understanding the role of cognitive load. *Empirical Software Engineering*. [doi:10.1007/s10664-022-10123-8](https://doi.org/10.1007/s10664-022-10123-8) (not opened; not relied on)
- Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2023). AI Control: Improving Safety Despite Intentional Subversion. [arXiv:2312.06942](https://arxiv.org/abs/2312.06942)
- Grunde-McLaughlin, M., Mozannar, H., Murad, M., Chen, J., Amershi, S., et al. (2026). Overseeing Agents Without Constant Oversight: Challenges and Opportunities. [arXiv:2602.16844](https://arxiv.org/abs/2602.16844)
- Guan, M. Y., Wang, M., Carroll, M., Dou, Z., Wei, A. Y., et al. (2025). Monitoring Monitorability. [arXiv:2512.18311](https://arxiv.org/abs/2512.18311)
- Hill, B. (2026). Specification Artifacts in Open-Source Pull Request Workflows Do Not Reduce Defects: An Empirical Test of Spec-Driven Development Claims. ESEM 2026, LIPIcs 394. [doi:10.4230/LIPIcs.ESEM.2026.84](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ESEM.2026.84)
- Hossain, S. M. A., Shayoni, R. K., Morol, M. K., & Mridha, M. F. (2026). When a Permitted Action Completes a Forbidden Workflow: Designing Consequence-Oriented Approval for LLM Agents. [arXiv:2611.28454](https://arxiv.org/abs/2611.28454)
- Huang, J., Chen, X., Mishra, S., Zheng, H. S., Yu, A. W., et al. (2024). Large Language Models Cannot Self-Correct Reasoning Yet. ICLR 2024. [arXiv:2310.01798](https://arxiv.org/abs/2310.01798)
- Jin, H., & Chen, H. (2026). Are LLMs Reliable Code Reviewers? Systematic Overcorrection in Requirement Conformance Judgement. [arXiv:2603.00539](https://arxiv.org/abs/2603.00539)
- Jung, J., Brahman, F., & Choi, Y. (2025). Trust or Escalate: LLM Judges with Provable Guarantees for Human Agreement. ICLR 2025. [arXiv:2407.18370](https://arxiv.org/abs/2407.18370)
- Kim, K., Poiroux, A., & Bosselut, A. (2026). Do LLMs Game Formalization? Evaluating Faithfulness in Logical Reasoning. [arXiv:2604.19459](https://arxiv.org/abs/2604.19459)
- Kim, S. S. Y., Liao, Q. V., Vorvoreanu, M., Ballard, S., & Vaughan, J. W. (2024). "I'm Not Sure, But...": Examining the Impact of Large Language Models' Uncertainty Expression on User Reliance and Trust. [arXiv:2405.00623](https://arxiv.org/abs/2405.00623)
- Kirchner, J. H., Chen, Y., Edwards, H., Leike, J., McAleese, N., et al. (2024). Prover-Verifier Games improve legibility of LLM outputs. [arXiv:2407.13692](https://arxiv.org/abs/2407.13692)
- Kutasov, J., Sun, Y., Colognese, P., van der Weij, T., Petrini, L., et al. (2025a). SHADE-Arena: Evaluating Sabotage and Monitoring in LLM Agents. [arXiv:2506.15740](https://arxiv.org/abs/2506.15740)
- Kutasov, J., Loughridge, C., Sun, Y., Sleight, H., Shlegeris, B., et al. (2025b). Evaluating Control Protocols for Untrusted AI Agents. [arXiv:2511.02997](https://arxiv.org/abs/2511.02997)
- Lahiri, S. K. (2024). Evaluating LLM-driven User-Intent Formalization for Verification-Aware Languages. [arXiv:2406.09757](https://arxiv.org/abs/2406.09757)
- Liu, J., Xia, C. S., Wang, Y., & Zhang, L. (2023). Is Your Code Generated by ChatGPT Really Correct? Rigorous Evaluation of Large Language Models for Code Generation (EvalPlus). NeurIPS 2023. [arXiv:2305.01210](https://arxiv.org/abs/2305.01210)
- Liu, N. F., Zhang, T., & Liang, P. (2023). Evaluating Verifiability in Generative Search Engines. [arXiv:2304.09848](https://arxiv.org/abs/2304.09848)
- Loughridge, C., Sun, Q., Ahrenbach, S., Cassano, F., Sun, C., et al. (2024). DafnyBench: A Benchmark for Formal Software Verification. [arXiv:2406.08467](https://arxiv.org/abs/2406.08467)
- Maaz, M., DeVoe, L., Hatfield-Dodds, Z., & Carlini, N. (2025). Agentic Property-Based Testing: Finding Bugs Across the Python Ecosystem. [arXiv:2510.09907](https://arxiv.org/abs/2510.09907)
- McAleese, N., Pokorny, R. M., Ceron Uribe, J. F., Nitishinskaya, E., Trebacz, M., et al. (2024). LLM Critics Help Catch LLM Bugs. [arXiv:2407.00215](https://arxiv.org/abs/2407.00215)
- Minh, D. S. D., Kiet, H. T., Quy, N. L. P., Hoa, P. P., Nguyen, T. C., et al. (2026). Early-Stage Prediction of Review Effort in AI-Generated Pull Requests. [arXiv:2601.00753](https://arxiv.org/abs/2601.00753)
- Mohri, C., & Hashimoto, T. (2024). Language Models with Conformal Factuality Guarantees. [arXiv:2402.10978](https://arxiv.org/abs/2402.10978)
- Mündler, N., Müller, M. N., He, J., & Vechev, M. (2024). SWT-Bench: Testing and Validating Real-World Bug-Fixes with Code Agents. [arXiv:2406.12952](https://arxiv.org/abs/2406.12952)
- Newman, K., Bird, C., Butler, J., & Murphy-Hill, E. (2026). Level Up! AI-Driven Challenges and Adaptations to Code Review Practices. [arXiv:2611.18939](https://arxiv.org/abs/2611.18939)
- NIST — Rao, A., Keller, D., Kalra, N., Steed, R., Kwegyir-Aggrey, K., Klyman, K., Staheli, D., & Bergman, S. (2026, March). Challenges to the Monitoring of Deployed AI Systems. NIST AI 800-4. [doi:10.6028/NIST.AI.800-4](https://doi.org/10.6028/NIST.AI.800-4)
- OpenAI (2025). A practical guide to building agents. [PDF](https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf)
- OpenAI (accessed 2026-12-01). Codex docs: Agent approvals & security. [learn.chatgpt.com/docs/agent-approvals-security](https://learn.chatgpt.com/docs/agent-approvals-security)
- OpenAI — Williams, M., Sun, H., Sekhar, S., Carroll, M., Robinson, D. G., & Kivlichan, I. (2026, Mar 19). How we monitor internal coding agents for misalignment. [openai.com](https://openai.com/index/how-we-monitor-internal-coding-agents-misalignment)
- Pădurean, V.-A., Riegel, K., Gotovos, A., Mahapatra, J., Ghosh, A., et al. (2026). When AI Is Wrong on Purpose: How Students Respond to Buggy GenAI Code. [arXiv:2607.05068](https://arxiv.org/abs/2607.05068)
- Patil, S. G., Zhang, T., Fang, V., C., N., Huang, R., et al. (2024). GoEX: Perspectives and Designs Towards a Runtime for Autonomous LLM Applications. [arXiv:2404.06921](https://arxiv.org/abs/2404.06921)
- Petrović, G., Ivanković, M., Fraser, G., & Just, R. (2021). Does mutation testing improve testing practices? ICSE 2021. [arXiv:2103.07189](https://arxiv.org/abs/2103.07189)
- Rich, A. N., Kunar, M. A., Van Wert, M. J., Hidalgo-Sotelo, B., Horowitz, T. S., & Wolfe, J. M. (2008). Why do we miss rare targets? Exploring the boundaries of the low prevalence effect. *Journal of Vision* 8(15):15. [PMC3069706](https://pmc.ncbi.nlm.nih.gov/articles/PMC3069706)
- Shen, Z., Zhang, H., & Wang, Z. (2026). How Much Effort Does an AI Code Reviewer Need? Evidence from Claude 5.5 Models on Plausible-but-Wrong Patches. [arXiv:2611.33639](https://arxiv.org/abs/2611.33639)
- Shenoy, K., Zang, A., Gan, E., Tay, J., Ngo, A., et al. (2026). Auditors Struggle to Catch Sabotage In End-to-End Transcripts of AI Safety Research. [arXiv:2611.21832](https://arxiv.org/abs/2611.21832)
- Shi, T., He, J., Wang, Z., Li, H., Wu, L., et al. (2025). Progent: Securing AI Agents with Privilege Control. [arXiv:2504.11703](https://arxiv.org/abs/2504.11703)
- Si, C., Goyal, N., Wu, S. T., Zhao, C., Feng, S., et al. (2024). Large Language Models Help Humans Verify Truthfulness — Except When They Are Convincingly Wrong. NAACL 2024. [arXiv:2310.12558](https://arxiv.org/abs/2310.12558)
- Steyvers, M., Tejeda, H., Kumar, A., Belem, C., Karny, S., et al. (2025). What Large Language Models Know and What People Think They Know. *Nature Machine Intelligence*. [arXiv:2401.13835](https://arxiv.org/abs/2401.13835)
- Sun, C., Sheng, Y., Padon, O., & Barrett, C. (2023). Clover: Closed-Loop Verifiable Code Generation. [arXiv:2310.17807](https://arxiv.org/abs/2310.17807)
- Tufano, M., McClure, J., Cambronero, J., Cheng, R., Shi, S. Y., et al. (2026). Grounding AI Agents in Contracts: An Empirical Evaluation of Spec-Driven Test Generation. [arXiv:2608.17177](https://arxiv.org/abs/2608.17177)
- Tufano, R., Martin-Lopez, A., Tayeb, A., Dabić, O., Haiduc, S., et al. (2024). Deep Learning-based Code Reviews: A Paradigm Shift or a Double-Edged Sword? [arXiv:2411.11401](https://arxiv.org/abs/2411.11401)
- Turan, E. (2026). Oversight Has a Capacity: Calibrating Agent Guards to a Subjective, Fatiguing Human. [arXiv:2606.08919](https://arxiv.org/abs/2606.08919)
- Van Wert, M. J., Horowitz, T. S., & Wolfe, J. M. (2009). Even in correctable search, some types of rare targets are frequently missed. *Attention, Perception, & Psychophysics* 71(3):541–553. [PMC2701252](https://pmc.ncbi.nlm.nih.gov/articles/PMC2701252)
- Vasconcelos, H., Jörke, M., Grunde-McLaughlin, M., Gerstenberg, T., Bernstein, M., et al. (2023). Explanations Can Reduce Overreliance on AI Systems During Decision-Making. [arXiv:2212.06823](https://arxiv.org/abs/2212.06823)
- Vasconcelos, H., Bansal, G., Fourney, A., Liao, Q. V., & Vaughan, J. W. (2023b). Generation Probabilities Are Not Enough: Uncertainty Highlighting in AI Code Completions. [arXiv:2302.07248](https://arxiv.org/abs/2302.07248)
- Verga, P., Hofstätter, S., Althammer, S., Su, Y., Piktus, A., et al. (2024). Replacing Judges with Juries: Evaluating LLM Generations with a Panel of Diverse Models. [arXiv:2404.18796](https://arxiv.org/abs/2404.18796)
- Vikram, V., Lemieux, C., Sunshine, J., & Padhye, R. (2023). Can Large Language Models Write Good Property-Based Tests? [arXiv:2307.04346](https://arxiv.org/abs/2307.04346)
- Xiao, F., & Phuong, M. (2026). Bootstrapped Monitoring: Leveraging Transparent Reasoning to Oversee Stronger AI Agents. [arXiv:2606.11998](https://arxiv.org/abs/2606.11998)
- Xiao, T., Hata, H., Treude, C., & Matsumoto, K. (2024). Generative AI for Pull Request Descriptions: Adoption, Impact, and Developer Interventions. FSE 2024. [arXiv:2402.08967](https://arxiv.org/abs/2402.08967)
- Xie, Z., Pawagi, M., Liu, Y., Rai, A., Shao, L., et al. (2026). VeriContest: A Competitive-Programming Benchmark for Verifiable Code Generation. [arXiv:2605.08553](https://arxiv.org/abs/2605.08553)
- Xiong, M., Hu, Z., Lu, X., Li, Y., Fu, J., et al. (2024). Can LLMs Express Their Uncertainty? An Empirical Evaluation of Confidence Elicitation in LLMs. ICLR 2024. [arXiv:2306.13063](https://arxiv.org/abs/2306.13063)
- Yang, C., Li, X., Misu, M. R. H., Yao, J., Cui, W., et al. (2024). AutoVerus: Automated Proof Generation for Rust Code. [arXiv:2409.13082](https://arxiv.org/abs/2409.13082)
- Ye, Z., Yan, Z., He, J., Kasriel, T., Yang, K., et al. (2025). VERINA: Benchmarking Verifiable Code Generation. [arXiv:2505.23135](https://arxiv.org/abs/2505.23135)
- Ye, Z., Lou, H., Sun, Y., Song, P., Yan, Z., et al. (2026). Vero: Can AI Agents Build Formally Verified Software Repositories? [arXiv:2608.13522](https://arxiv.org/abs/2608.13522)
- Zhang, Y., Hwang, Y., & Nam, D. (2026). HANSEL: Interactive Evidence for Post-Hoc Verification of Web Agents. [arXiv:2606.18671](https://arxiv.org/abs/2606.18671)
- Zhou, K., Hwang, J. D., Ren, X., Dziri, N., Jurafsky, D., et al. (2024). Rel-A.I.: An Interaction-Centered Approach To Measuring Human-LM Reliance. [arXiv:2407.07950](https://arxiv.org/abs/2407.07950)
