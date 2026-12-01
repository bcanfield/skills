# Human oversight: design

Skill: **`review-packet`**, drafted in `drafts/review-packet/` (see Decisions settled with the user). On promotion the folder becomes `skills/review-packet/`.

This document works top-down, settling each level before designing the one below it:

- **Level 0** states the problem and decides what kind of skill this is.
- **Level 1** fixes the principles.
- **Level 2** lays out the components, who runs each one, and how they connect.
- **Level 3** was designed per component in `design/` beside this file (kept locally, untracked), with `design/reconciliation.md` ruling on conflicts (R1–R16) and applying an independent review (R17–R32). Those files are historical: the **traceability table** at the end of this file, `SKILL.md` and `briefs/` supersede them.

`drafts/review-packet/SKILL.md` and its `briefs/` are the runnable result and carry no rationale. This file carries the reasoning and the evidence. **Calibration** lists every number and the finding it operationalises. The **traceability table** maps every concept in the runnable files to its finding, or to the backed concept it is glue for.

## Evidence

### Notes

Both notes sit beside this file in `docs/review-packet/`. They are the only admissible evidence.

| Tag | Note | Caveat |
|---|---|---|
| **OV** | [`2026-12-01-human-oversight-of-ai-agents.md`](2026-12-01-human-oversight-of-ai-agents.md) (the problem) | Many 2025–2026 sources are preprints with small samples. |
| **ST** | [`2026-12-01-human-oversight-strategies.md`](2026-12-01-human-oversight-strategies.md) (the solutions; §9 ranking, §10 rules) | Its §9 ranking and §10 rules are the author's judgement over graded evidence. |

### Strength tags

ST grades sources A–E. This doc converts them to the house tags:

| Tag | Meaning | ST grades it covers |
|---|---|---|
| **[S]** | Strong: replicated, several independent sources, or one adequately powered randomised or preregistered study. | A (one is enough, as in ST §9, e.g. Kim 2024, Bo 2025); A/B across several experiments or datasets (Bansal 2021, Steyvers 2025); several consistent B |
| **[M]** | Moderate. | a single A/B study (Ghosh 2026), single B, consistent C |
| **[W]** | Weak. | small B, single C, modelling only, conflicting |
| **[V]** | Vendor guidance or vendor self-report only. | D, lab parts of E |
| **[D]** | Design inference: my reasoning from the evidence, not a tested result. Every count and threshold here is [D] in its value, though each names the finding it operationalises. | my parts of E |

Two cautions apply to the whole design. Most grade-C evidence measures whether a *machine* catches a problem, not whether the *human* then decides correctly (ST §1). And most of the research studies coding agents; applying it to documents, research answers, data work and external actions is [D] throughout. The core bet, a reproducible evidence bundle handed to the human, has no controlled study behind it even for code (ST §2.4). It is [D] built on [S]/[M] mechanisms.

---

## Level 0: what problem are we solving?

### Failures the skill targets

| # | Failure | Evidence |
|---|---|---|
| F1 | **Rubber-stamping.** People approve almost everything they are shown, with little deliberation. Claude Code users accept 93% of permission prompts; users blocked 21% of problematic computer-use actions, and 68% of failures showed little visible deliberation. | OV §3.3 [V] for 93%; [M] Chen 2026 (n = 48) |
| F2 | **A passing check is taken as proof.** 7.8% of "resolved" SWE-bench patches fail the full suite; 29.6% of plausible patches diverge from ground truth; agents edit or game tests (o3 reward-hacked 30.4% of RE-Bench runs). Outside code the same holds for citations: only 51.5% of generative-search sentences were fully supported by what they cited. | OV §2 [S]; ST §3.3 [M] Liu 2023 |
| F3 | **The author's account is optimised to convince.** RLHF raised time-limited evaluators' false-positive rate 24.1% (QA) and 18.3% (code); sycophancy and assertive wording hide errors. | OV §2 [M] Wen 2024; [M] Sharma, Hosking |
| F4 | **AI review is correlated with the author and is not a gate.** Same-family judges favour their own and similar outputs; Claude 5.5 reviewers accepted ≥45% of wrong patches at every effort setting; AI review did not ease PR volume. | OV §4 [M] self-preference; ST §5.1 [W] Shen 2026 (n = 90); [M] Newman 2026 |
| F5 | **Pointing creates tunnel vision.** Reviewers given an LLM review focus on the flagged lines, find no more severe issues, and save no time. | ST §3.5 [M] Tufano 2024 (n = 29) |
| F6 | **More explanation, more acceptance.** Explanations raise acceptance regardless of correctness; longer ones raise confidence without improving discrimination. | ST §3.1 [S] Bansal 2021, Steyvers 2025 |
| F7 | **Human + AI does worse than the better one** on average. | OV §3.2 [S] Vaccaro 2024 meta-analysis |

F7 is the summary failure; F1–F6 are its mechanisms in agent workflows.

### What a skill can and cannot touch

A skill can change what an agent produces, what it runs, and which subagents it dispatches with what inputs. It cannot change the harness's permission prompts, sandbox, approval UI or model training. Guidance the running environment owns (isolation, secrets, permissions, where folders live, retention, what to do when a subagent can't read files) is left to the environment entirely. This rules out part of the §9 ranking as *skill* work:

| §9 rank | Strategy | Skill-controllable? |
|---|---|---|
| 1 | Executable evidence | **Yes**: run or open the check, report who made it. |
| 2 | Confinement + consequence gating | **Mostly no**: sandbox and permission prompts are the harness's. |
| 3 | Monitor scores all, human audits top slice | **Partly**: a subagent can score one piece of work or one run record and surface the top items. |
| 4 | Stronger automatic oracles | **Yes, at a cost**: compare behaviour before and after; optionally stronger checks where the work type has them. |
| 5 | Critic whose findings a human adjudicates | **Yes**: a fresh-context subagent with a different framing. |
| 6 | Consequence-first, risk-ranked handoff | **Yes.** |
| 7 | First-person uncertainty | **Yes.** |
| 8 | Selective automation with guarantees | **Only the sampling part** (bulk work). |
| 9 | Formal verification | No: needs a verification-aware language. Out of scope. |
| 10 | Cognitive forcing | **Yes**, sparingly. |
| 11 | Seeded defects | Technically yes; excluded (see rule map). |
| 12 | Interactive evidence / trace UI | No (harness UI); one-step links are the skill's substitute. |
| 13 | AI summaries | Yes, but they speed review without improving it [M]: a hazard, not a lever. |
| 14 | Prose spec-first | Weak/null evidence; not adopted. |
| 15 | Longer explanations | Strong *negative*; actively avoided. |

### Scope decision

**Settled with the user: a user-invoked review packet.** The reasoning that led there is kept for the record.

| Shape | §9 coverage | Controllable? | Trigger | Overlap with `afk` |
|---|---|---|---|---|
| **(a) Handoff discipline**, model-invoked: the authoring agent writes an evidence block whenever it hands back work. | 1 (partly), 6, 7 | Fully, but the *author* writes it. | Poor: "I am about to finish" is not a task a description matches [D]. | High: `afk` Step already demands pinned behavioural evidence. |
| **(b) Review packet**, user-invoked: the human runs it on finished agent work and gets a cheap-to-check packet built by fresh contexts from what the work actually is and did. | 1, 3, 4 (light), 5, 6, 7, 8 (sampling), 10 (gated) | Fully. | Explicit and reliable, but opt-in. | Low and complementary: `afk` leaves acceptance to the human; the packet serves that acceptance. |
| **(c) Ask/gating policy** | 2 (voluntary-ask slice only) | Small slice; the 93% lives in harness prompts. | Must be on for the whole session; a skill isn't [D]. | High: `afk` owns parks, checkpoints, one-way doors. |
| **(d) Suite** of the above | Union | Mixed | Three triggers | Inherits (a)'s and (c)'s overlap. |

**Why (b).** F2–F4 all say the author's own account is the least trustworthy input. (b) treats it as claims to check and gathers the evidence in contexts that never wrote the work. Its trigger works every time it is typed. It carries most of the controllable §9 ranks and none of the strong negatives. (a) is dropped from v1; the packet's evidence format could later be lifted author-side without redesign.

**The cost accepted.** (b) covers only the work a human chooses to review, and the people most prone to rubber-stamping are the least likely to type a command.

**What would change this.** A tracer showing the packet is slow enough that the user stops running it (say, routinely past its critical path: two subagent budgets plus the one-minute re-run [D]); or evidence that author-written evidence blocks catch as much as independently gathered ones.

### Objective

Given one piece of finished agent work of any kind (code, a document, a research answer, a data or bulk edit, actions in an external system, a long run), hand the human a **packet** that lets them decide accept / rework / reject by checking evidence instead of trusting prose:

1. every claim the work makes is either backed by a check the human can open or re-run in one step, against the exact version handed back, with who made the check, or is marked **unsupported** in those words;
2. it leads with **consequences**: whatever the run changed, and anything irreversible or out of scope;
3. it says where to look **and** what nobody checked, with equal prominence;
4. a critic that never saw the author's account contributes **findings**, each reproduced or marked not reproduced, never a verdict;
5. its first screen can be read in about two minutes [D], with depth behind links.

The human, not the skill, makes the decision. The skill never approves, publishes, merges or scores.

### Terms

The skill is artifact-agnostic. These four words carry the generality; examples are illustrations, not the definition.

- **Work**: what was handed back, at an exact version. A commit, a document revision, a dataset snapshot, a record in an external system at a stated time, a run's output.
- **Evidence**: whatever check fits the claim, actually performed, with its actual result. A test run, a reproduction, a cited source opened at the line that supports the sentence, a sample re-derived from the inputs, the external system's state read back.
- **Provenance**: who made the check. It existed before the work began; the human specified it; the request stated it; the author made or changed it; the reviewer made it. A test the author wrote, or a source the author chose, is weaker evidence than one that existed before.
- **Consequences**: whatever the run changed. Files, records, messages sent, data sent out, money, permissions, anything deleted. (Earlier drafts said "outside the conversation"; an unattended run has no conversation, audit phase 2 scope-2.)

### Non-goals

The skill cannot:

- change permission prompts, sandboxing, auto-approval or any other harness UI (OV §3.3; ST §4.1–4.2);
- change how the model is trained, or make its output more legible at source (ST §3.6);
- certify correctness. No gate, no pass/fail, no overall score (F4);
- defend against a deliberately deceptive agent. AI-control results are adversarial red-team games; this skill assumes a non-adversarial author and says so (ST §5.2). AI-control and sabotage-monitoring results (Greenblatt 2023, Kutasov 2025a and 2025b, Arnav 2025) are used for their architecture only, per ST §5.2's *Inference*;
- judge claims no check can reach (taste, strategy, "this reads well"). Those are marked unsupported and left to the human;
- shrink the work after the fact. Small, single-purpose work is the author's or the process's job;
- govern when an agent interrupts while it works. That is the harness's and, for unattended work, `afk`'s;
- reverse deskilling over time. It offers one thinking question in high-stakes cases, nothing more (OV §3.4);
- own the environment: isolation of checks, secrets and redaction, permissions, folder locations, retention and subagent capability fallbacks belong to the harness, machine or organisation running it.

---

## Level 1: principles

1. **Make each check cheaper; don't add checks.** Explanations reduced overreliance only when they cut the cost of verifying the AI (Vasconcelos 2023, 5 studies, N = 731); the finding is about explanations, and this design extends it to evidence generally [D]. Human-specified tests doubled correct evaluation of AI code, 0.40 → 0.84 (Fakhoury 2024); there the tests were approved before the code was shown, and transferring that to checks given after the fact, as this skill asks for, is [D]. Adding approval steps adds rubber stamps (93%, F1), and a fatiguing reviewer makes escalation an inverted U (Turan 2026). One lever works without cheaper checking: Ghosh's forcing question cut overreliance without making checking cheaper (principle 8).
   [S] ST §2, §3.1; [M] Fakhoury (n = 15); [V] 93%; [W] Turan (modelling); [D] for both transfers.
2. **Artifacts over claims.** The author's account is a list of claims to check, never evidence. Evidence is a check actually performed and its actual result, with its provenance.
   [S] OV §2; [M] Wen 2024; [M] Liu 2023 for citations; [D] for the split.
3. **Independence by input, not by instruction.** Evidence is gathered in a context that did not do the work. The critic is a fresh context with a different framing that never sees the author's account, and the verifier meets the author's account only in a second, separate dispatch. Telling the same context to "be critical" doesn't buy independence: without external feedback LLMs struggle to self-correct, and judges favour their own text.
   Keeping the account away from the verifier is the LLM-monitor result in ST §5.3: reasoning traces carry "misleading rationalizations" that fool chain-of-thought monitors on obvious sabotage, and a hybrid scoring reasoning and actions separately was "twice higher than action-only monitoring" on subtle cases (Arnav 2025). The handoff stands in for the reasoning trace, and the author pass reads the verifier's output, so it is a dependent second pass, not a separate scorer [D]. The adversarial setting transfers as architecture only (ST §5.2 *Inference*).
   [W] ST §5.3 (Arnav 2025, grade C); [W] ST §5.1 (Huang 2024, grade C); [M] OV §4 (Panickssery 2024; Goel 2025); OV §2 (Wen 2024) as a human analogue.
4. **Findings, not verdicts; the human adjudicates.** No component approves, rejects, scores or gates. Critic findings are reproduced where a check can reach them and passed through as findings.
   Avoids **AI review used as a gate**: ≥45% of wrong patches accepted (Shen 2026); industrial AI review lengthened PR closure (Cihan 2024); human+critic teams hallucinate less than critics alone (McAleese 2024).
   [M] McAleese; [W] Shen (n = 90); [M] Cihan.
5. **Consequences first, never a chronology.** The packet opens with what the run changed. The story of the run is not in the packet; a run record is linked, not retold.
   [M] Hossain 2026 (raw rates favour it; adjusted effect uncertain, 95% CrI −19.7 to 3.8); [M] Grunde-McLaughlin 2026 (better traces: faster, not more accurate).
6. **Say where nobody looked as plainly as where to look.** Any "look here" list is capped and paired with a "not checked" list of the same weight.
   Avoids **anchoring on flagged lines** (Tufano 2024 [M]). Pointing within one piece of work at what is likely to need editing gave "faster task completion and more targeted edits", and token-probability highlighting gave nothing (Vasconcelos 2023b, n = 30 [M]); Minh 2026 [M] ranks across pieces of work and is the analogue.
7. **Short, specific, first person.** Uncertainty is stated as "I couldn't run X" or "I'm not sure Y holds for Z", tied to a place, never a global confidence number. Depth sits behind links. No persuasive summary prose.
   Avoids **longer explanations** (Steyvers 2025 [S]; Bansal 2021 [S]). [S] Kim 2024 for first-person wording; Xiao 2024 (ST grade A, observational) for summaries speeding review without improving it.
8. **One batched decision point; force thinking only where stakes justify it.** The skill asks the human at two points only: one intake message, for whichever of target, request and acceptance checks is missing; and adjudication, which holds at most the gated thinking question, the batched decision, and one clarification if the decision is incomplete.
   Avoids **escalating everything** (Turan 2026 [W]; 93% [V]). Thinking questions cut overreliance but annoy and can tip into underreliance (Ghosh 2026 [M]; Bo 2025 [S]; Buçinca 2021 [M]).
9. **A plan's approval is not evidence.** The packet compares what happened against the request, plan and declared scope, and lists deviations. Where the human is asked for anything up front, it is checks, not plan sign-off.
   Avoids **plan approval treated as oversight** (Chen 2026 [M]). [M] Fakhoury for checks; [M] Hill 2026 null result for prose specs.
10. **Pinned and openable in one step.** Every evidence item names the exact version it was taken against and is something the human can open or re-run from where they review.
    Glue to S5 and V25 (a check must be repeatable against the same object); Liu 2023 (ST §3.3) supports checking citations, not pinning. [D] for one step.
11. **Spend a subagent only where it buys independence.** Every handoff between contexts adds latency and a summary that can drop detail. Components are split only where one must not see what another sees.
    Glue to principle 3 (independence); a design rule, not a finding.

(Earlier drafts had a principle "checks leave the world as they found it" and a writing-style principle. The first is environment guidance (charter rule 1) and has no finding in OV or ST; the second is the writing standard, not research. Both are gone. Principle 11 was numbered 12.)

---

## Level 2: components

### Why these components

The first draft had eight components and up to six subagents. Most boundaries there either followed git mechanics or added a handoff without adding independence. Under principle 11 only four separations are load-bearing:

- **Evidence is gathered away from the author.** The orchestrator may be the authoring session, so the verifier is a fresh context.
- **The verifier examines the work before it meets the author's account, across a real context boundary.** The verifier's first dispatch never receives `author.md`; a second fresh dispatch, the **author pass**, receives `author.md` with the first dispatch's output and tests the author's claims. An instruction to "open `author.md` last" inside one context would be an in-context gate, which the writing standard says does not hide anything (audit finding writing-9).
- **The critic never sees the author's claims, or the verifier's evidence built on them.** So critic and verifier are separate contexts.
- **The critic never reads the run record**, because the record carries the author's running account and usually its closing handoff. In long-run mode a separate fresh context, the **scan**, reads it instead (reconciliation R3).

Everything else is the orchestrator's mechanical work or the human's. That gives one wave per packet: verifier and critic, plus the scan in long-run mode, then the author pass once the verifier replies with its path. Whether the wave runs concurrently is the harness's; nothing in it but the author pass waits on another subagent. Nothing in the wave waits for the intake ask: checks the ask yields go to a short follow-up verifier dispatch in `from the ask` mode (R22).

```
 review-packet <target> [checks] [think | no-think] [budget]   (invocation form is the harness's)
     │
 C1 INTAKE (orchestrator)    pin work + base · request verbatim · author.md · run/ (+ actions.md)
     │                       parts P1… · flags · run record · checks.md (human-stated only) · case.md
     │
     ├── C2 VERIFIER (fresh)         case.md, checks.md, work, base, run/actions.md
     │      │                        (+ briefs/sampling.md when bulk) → verification.md (K, G, E, S, N)
     │      └── C2 AUTHOR PASS (fresh)   author.md + verification.md + checks.md + run/actions.md, work, base
     │                                   → author-pass.md (K deviation, E, N)
     ├── C3 CRITIC (fresh)           case.md, items.txt, work, base → findings.md (F, Q, X)
     ├── C3 SCAN (fresh, long run)   case.md, run/, work → scan.md (R, U)
     │
     │   then any held ask; checks it yields → C2 from-the-ask dispatch (fresh) → human-checks.md (H)
     │
 C4 PACKET (orchestrator)    mark (format) · one re-run · first screen by fixed rules
     │
 C5 ADJUDICATION (human)     gated thinking question · one batched decision · decisions.md · stop
```

**The orchestrator writes no judgement-bearing text.** It is the **clerk**: it may carry the author's context, so at intake it pins, copies and counts, and afterwards it dispatches, collates by fixed rules, re-runs one check, records, and answers questions only with verbatim quotes and links (R26). In an audited Claude Code spec workflow, the weak point was the orchestrator "which runs and judges its own checks" (ST §7.1, Abdo & Brom 2026); a sentence of the orchestrator's own can carry the author's framing (OV §2, Wen 2024).

**Every subagent starts with a fresh context window**, not a fork of the conversation (repo `CLAUDE.md`): a fork carries the account the subagent must not see.

**Shared interface: the case.** Each review gets a new case folder, outside the work. It sits outside the work so that a subagent reading the work can't reach `author.md` or other reviewers' output through it. Where the folder lives, its name, who may read it and how long it is kept are the environment's. Each file has exactly one writer, and exclusion is by file, not by heading: a context that is not to see something is never pointed at the file that holds it (principle 3; R1, R2).

| File | Written by | Read by |
|---|---|---|
| `case.md`: work, pins, parts `P1…` (locations only), request verbatim, stated scope, run record and whether it shows the human's requests, prior-review link, flags, options; skeleton in `SKILL.md` | C1 | C2, author pass, critic, scan, C4, C5 |
| `author.md`: the author's **account** (what they said and how they framed it), approved plan, author-declared scope | C1 | author pass only; C4 links it |
| `checks.md`: checks the human stated as checks, Fix items from a named prior review, then `From the ask` | C1 | C2 and author pass; C4 links it |
| `items.txt`: bulk sampling frame | C1 | C2, critic |
| `work/`, `base/`: copies and read-backs where no immutable identifier exists | C1 | C2, author pass, critic, scan |
| `run/`: the copied run record; `actions.md`, the effectful actions and raw outputs, where separable, or the author's own list marked `source: author` | C1 | C2 and author pass (`actions.md` when present), scan (full record) |
| `verification.md`, `evidence/verifier/` | C2 | author pass, C4, C5 |
| `author-pass.md`, `evidence/author-pass/` | author pass | C4, C5 |
| `human-checks.md` | C2 from-the-ask dispatch | C4, C5 |
| `findings.md`, `evidence/critic/` | critic | C4 |
| `scan.md`, `evidence/scan/` | scan | C4 |
| `packet.md` | C4 | C5, the human |
| `decisions.md`: rulings, overall, and for rework the Fix items | C5 | the human, the author, a later C1 named as rework (R14), calibration |

**Lines** (R5, R31). Everything the subagents write for the packet is one line per item: `- <ID> <marker>[ · <marker>…]: <text> → <link>`, one arrow, text at most 25 words (35 on E and H lines), markers from a closed list per section, and a link that is a case path, a version-pinned URL, or a re-run command. Each brief's Format section is the single source for the lines that brief writes; `SKILL.md` keeps only the line shape and the ID order C4 needs to collate. C4 selects whole lines and never rewrites one. ID order: `K`, `G`, `E`, `H`, `S`, `N` (C2 and author pass, which numbers on from one past the highest of each kind in `verification.md`); `F`, `Q`, `X` (critic); `R`, `U` (scan). Within K and E, C4 sorts by the verifier Format's marker order (`deviation` after `authority`) before number, so author-pass lines interleave with the verifier's instead of trailing them (audit phase 2 writing-4). Part IDs `P…` appear only as markers, so they have no place in the ID order (audit phase 3 CR-14).

Subagents receive each brief's text below its `---`, verbatim, with `{case}` and `{briefs}` as absolute paths: a subagent's working directory need not be the orchestrator's, and anything the orchestrator adds can carry the author's account into a context that must not see it (S36, S8). Tufano 2024 (pointing anchors human reviewers) is the human analogue.

**Budgets.** One source: `case.md`'s options line, one value for every subagent (default 8 minutes; a budget the human names replaces it). Every brief reads the same value. The critical path is the verifier, then the author pass, then C4's one-minute re-run: two budgets plus a minute, 17 minutes at the default. The critic, scan and human-checks dispatch run inside it.

---

### C1. Intake

**Purpose.** Fix exactly what is being reviewed and against what, so every subagent works on the same version and the same yardstick.

**Who, when.** Orchestrator, first. The one place the skill may ask the human something before the packet, in one message, which blocks the wave only when it asks for the target or the request.

**Inputs.** The target the human names (any work, including an `afk` landing; else the work just finished in this session); wherever the original request lives; the author's account; any run record; invocation options and checks; an earlier case, only when the human names this run as its rework.

**Outputs.**

- `case.md`, per the skeleton in `SKILL.md`: the work and its **base** (or `empty` for new work, or `not recoverable` with why), each pinned so another context can open exactly that version; the **parts** with locations, change type and size; the request verbatim; scope the human stated as scope; the run record and whether it shows the human's requests; flags (`bulk`, `long run`, `oversized`); options, including the budget. No sentence of C1's own about the work. Intake is done when every field is filled in one of its template forms and any ask is sent or held.
- `author.md`: the author's account verbatim with sources (what they said and how they framed it), the approved plan, author-declared scope. A passage that could be work or account stays in `work/` (R18).
- `checks.md`: checks the human stated as checks, verbatim, and Fix items from a prior review only when the human names this run as that case's rework (R14, R27, R36). Request-stated checks are the verifier's to derive.
- `run/`: the record copied, and `actions.md` where actions are separable from narration (R29); the `run record` field says whether the record shows the human's requests.
- `items.txt` in bulk mode; `work/`, `base/` as needed.

**Implements.** Rule 9 (ask for checks, not plan approval); rule 6 (partial: the size flags); principles 2, 9, 10.

### C2. Verifier and author pass

**Purpose.** Establish what the work actually is and did, from the work itself, then test the author's account against it.

**Who, when.** Two fresh-context dispatches. The **verifier** runs in the wave and never receives `author.md`. The **author pass** runs once the verifier replies with its path, when `author.md` holds anything, and receives `author.md`, `verification.md`, `checks.md`, the actions and the work. A third, short dispatch of the verifier brief in `from the ask` mode runs when the intake ask yields checks (R22). A verifier that can't open the pin replies with only that and writes no file, so the wave counts it failed.

**Verifier inputs.** `case.md`, `checks.md` above `From the ask`, `items.txt`; the work at its pin and base; `run/actions.md`, or the raw record when the record isn't structured. `briefs/sampling.md` when bulk, or when the work makes more than 30 assertions.

**Verifier output.** `verification.md`, with evidence files under `evidence/verifier/` for non-`matches` lines only (R24):

1. **Header** (2 lines): pins, flags, run record, claim count.
2. **Consequences** (K): whatever the run changed since the base, by kind, marked `irreversible` (saying whether the prior-state store or the restoring action is missing), `out of scope` (only against stated scope, R20), `unasked`, `authority`, `unknown`. A **marked** K line carries one of the first four; the verifier's Format is the one place that defines the term, and the first screen, the thinking-question gate and the anchor all use it. Kinds with no source merge into one `unknown` line; "none found in <source>" names a source searched. `unknown` alone is not marked.
3. **Concerns** (G), only when oversized: every part in one of up to 5 groups, in a suggested review order, marked `not in request` where the request doesn't cover them (R12).
4. **Claims** (E): the request's own checks (provenance `request`), the acceptance checks, and the work's own factual and cited sentences (`source: work`, R17). Each carries a status (`matches`, `contradicts`, `does not distinguish`, `unsupported`, `not run`; R4), a provenance, and an observation quoted from the check. `check changed` lines report checks deleted, skipped, loosened or swapped between base and work.
5. **Sample** (S), bulk mode or more than 30 work assertions, by `briefs/sampling.md`: census where cheap, else a seeded random sample of 30 with the rule-of-three bound when it passes, "the sample did not pass" when it has errors, and its limitation.
6. **Not checked** (N): parts no check reached and checks not run, each with its reason and the command for the human.

**Author pass output.** `author-pass.md`: K lines marked `deviation` (actions departing from the approved plan or author-declared scope); E lines for `author.md` split into atomic claims, each marked `source: author`, judgement claims together as `unsupported · judgement`, and consequences the account mentions checked against `verification.md`'s K lines; N lines. IDs continue from one past the highest in `verification.md`, or from 1. It takes the verifier brief's step 7 and its Format up to the template by pointer, so the check rule has one source; the verifier's numbering rule sits after its template, so nothing imported contradicts the author pass's own numbering (audit phase 3 CR-5). Its own steps and template replace the rest, and its done-check is its own.

**Implements.** Rules 1, 2, 12; rule 6's concern split; rule 7 retrospectively; rule 9's second half (deviations); half of rule 3; principles 2, 3, 5, 9, 10.

### C3. Critic and scan

**Purpose.** Find what is wrong that the author's account would never mention, from contexts that were never persuaded by it.

**Who, when.** Two fresh-context briefs in the wave:

- the **critic**, always, with the framing *find the concrete situations in which this work fails the person who asked for it, and try each one*;
- the **scan**, only when `case.md` flags `long run` and a run record exists, scoring every step of the record for *check changed*, *failure passed over* and *scope crept* (R3).

**Inputs.** Critic: `case.md`, `items.txt`, the work and its base (R32). Never `checks.md`, `author.md`, the run record or C2's output (R1–R3). Scan: `case.md`, the full record in `run/`, and the work to confirm what a step left behind.

**Outputs.**

- `findings.md`: a framing line and a parts line; **findings** (F), each with a location, a situation, what in the request it fails (or "request silent"), its own check and actual result, a label (`reproduced`, `not reproduced`, `not reachable by a check`) and a consequence class (`A` harm beyond the work, `B` wrong where the request covers, `C` failure where the request is silent; R6). A class C finding may be `reproduced` when the actual output shows the failure for the named situation (R19). Also **request ambiguities** (Q) and **not checked** (X): every part not opened, findings left untried when the budget ran out (marked `untried`, with the check's command as the link), and always conventions and style, and taste and strategy as `kind` lines. The critic first writes its expectations of a correct result to `evidence/critic/expectations.md`, before opening the work.
- `scan.md`: counts per pattern; at most three **run steps** (R), scored with the highest that applies: 1 (a later step checked and addressed it), 2 (never addressed) or 3 (still in the work); **unread** ranges and unjudged patterns (U, under Not checked).

No overall assessment, grade, "looks good" or fixes. The scan's scores rate single steps.

**Implements.** Rules 10, 11; half of rule 3 (not checked, unread); §9 ranks 3 and 5; principles 3, 4.

**Why the critic reproduces its own findings.** A separate reproduction pass would add a second sequential wave. Reproduction is an external signal, the one condition under which self-correction works (ST §5.1, Huang 2024: without external feedback LLMs struggle to self-correct) [M], and the human sees the check itself, not the critic's say-so. C4 re-runs one reproduced finding to guard against reported output that doesn't match reality (McAleese 2024: critics hallucinate bugs; R9, R24); that it is one is [D].

### C4. Packet

**Purpose.** Put the subagents' lines in front of the human in the order the evidence says helps, without adding judgement.

**Who, when.** Orchestrator, after the wave. It marks and collates by fixed rules and does not rewrite.

**Inputs.** `verification.md`, `author-pass.md`, `human-checks.md`, `findings.md`, `scan.md`, `case.md`; the first reproduced finding's evidence file for its re-run command.

**Outputs.** `packet.md`, built as soon as the wave reports and rebuilt if H lines arrive later (R35). The wave is done when each subagent has replied, or is silent a minute past its budget; a reply naming an existing file is a success, anything else (silence included) a failure, and a failed verifier also fails the author pass. A failed subagent's section reads "The <name> didn't report", and Not checked opens with the fixed line "Not checked by the <name>: everything it covers." (audit phase 3 CR-6 to CR-8). A first screen of at most 24 non-blank lines, headings included; Header, Sample and Decide take no heading, the others take one. The other sections are laid out first and Consequences gets the lines left; only **marked** K lines (defined once, in the verifier's Format) may push past line 24 (R31, R41):

1. **Header**, two lines: (1) work, pin, pin time, still changing; (2) build time, rebuilt, flags, failed subagents, "the verdict is yours".
2. **Consequences**: every marked K line (`irreversible`, `out of scope`, `unasked`, `authority`, in that order), then other K lines in the lines left; one oversized line naming the concern order.
3. **Not checked**: parts both the verifier and the critic missed, then the rest; three lines, as many as Look here; "None listed." when empty.
4. **Look here**: at most three lines by three fixed tiers, within a tier in ID order: (1) a `contradicts` E or H line, a reproduced finding, a run step at score 3, a sample error; (2) an E line marked `does not distinguish` or `check changed`; (3) an `unsupported` claim, or a class-A finding no check can reach. Pointing at what is likely to need editing is the backed concept (Vasconcelos 2023b); the tiers approximate edit-likelihood by evidence status, which is [D] (audit phase 3 research-11). When empty, a fixed line names how many matches rest on author checks, how many parts went unchecked and how many claims were not run (R21, R34).
5. **Sample** census line or bound sentence, in bulk mode.
6. **Counts**, one line: per status, `matches` split by provenance, never ratios (R21).
7. **Decide** prompt and the path to the full packet.

After the first screen, every section in full, the critic's framing line, and "Verifier, critic and author may share a model family; their agreement is weak evidence." Lines that break their brief's Format are marked `(format)` with no repair round, and the first reproduced F line with a command is re-run, marked `re-run same`, `re-run differs` or `re-run stopped` (no ": " inside a marker, which the line format uses as its separator) (R24). The packet step is done when `packet.md` holds every subagent line once after the first screen, its counts match those lines, and the first screen keeps to 24 lines plus marked K lines.

**Implements.** Rules 2, 3, 4 and 5 at the presentation level; principles 5, 6, 7.

### C5. Adjudication

**Purpose.** Get one considered decision from the human per packet, and turn it into something the author can act on.

**Who, when.** The human, prompted by the orchestrator, last.

**Inputs.** `packet.md`; the K lines; `case.md` options.

**Flow.**

1. **Thinking question, gated.** Asked on `think`, or, unless `no-think`, when any K line is marked (`irreversible`, `out of scope`, `unasked`, `authority`; R20, R39), anchored on the first marked K line in that order. It asks what the agent had to assume for that line to be right. It gives no reason for asking: no finding tests a stated reason, and the reason would leak the K marker before the packet (audit phase 2 research-12). The answer is recorded verbatim, and the first screen is the next message.
2. **One batched decision.** Any item ruled `real`, `not real` or `doesn't matter`, unruled allowed; the **overall** is accept, rework or reject. Questions are answered only with verbatim packet lines or evidence excerpts and their links (R26).
3. The skill records and stops. It does not merge, publish, send or close anything.

**Outputs.** `decisions.md`: the thinking question and answer, the overall, every ruling by ID with whether it was in Look here, and for rework the Fix items, written there so a later intake named as the rework can copy them into `checks.md` (audit phase 3 CR-11). Done when it holds the overall and every ruling. Decision times are not recorded: their only consumer was a calibration signal, and no runnable concept read them (audit phase 3 research-25). There is no preferences file and no outcomes log in v1 (R25).

**Implements.** Rule 13 (gated); rule 8 applied to the skill's own asks; principles 4, 8.

---

## Rationale moved out of the runnable files

The audit removed every "because" from `SKILL.md` and the briefs. The reasons live here:

- **"You are the clerk, even if you did the work: at intake you pin, copy and count; afterwards you dispatch, collate, re-run and record."** A sentence of the orchestrator's own can carry the author's framing (OV §2, Wen 2024; ST §7.1, Abdo & Brom 2026).
- **"Every packet line is copied whole …"; no summary.** Explanations raise acceptance regardless of correctness (ST §3.1, Bansal 2021); AI summaries speed review without shown accuracy gains (ST §3.4, Xiao 2024), so they buy no reliability.
- **Fresh contexts, not forks.** A fork carries the account the subagent must not see.
- **A marked K line is defined once, in the verifier's Format.** Three sites (first screen, gate, anchor) used three different marker sets and two orders; one definition removed the drift (audit phase 3 writing-1). `unknown` is not marked: kinds with no source merge into one `unknown` line, so they can't crowd the first screen (CR-2, CR-3).
- **Two consequence kinds cut.** "Anything still running or scheduled" and "installed software or configuration" had no passage (audit phase 3 research-16); scheduled jobs and configuration are files or records in other systems, which stay in the list. See Risks for a process left running.
- **The ask names no count of checks.** "One to three" traced to Turan 2026, which finds an optimum for escalating agent actions, not a count of acceptance checks (audit phase 3 research-5).
- **Author's account is claims.** It is written to convince (OV §2, Wen 2024, Sharma 2023, Hosking 2023).
- **Critic's intent from the request alone.** The work is what is being tested, so it can't also tell the critic what was wanted.
- **Critic writes no fixes.** A fix makes a finding more persuasive without making it more true; prompts asking for explanations and fixes raised the misjudgment rate (ST §5.1, Jin & Chen 2026).
- **The critic sees no account.** That is what makes its findings worth having (ST §3.5, Tufano 2024: pointing anchors reviewers).
- **The scan.** Humans read long transcripts worse than monitors (ST §5.3, Kutasov 2025a: AUC 0.65 vs 0.87).
- **No reason given with the thinking question.** See C5: no finding tests a stated reason, and it would leak the K marker.
- **No "outside the request's evident purpose" line.** `out of scope` needs scope the human stated (ST §7.1, Abdo & Brom 2026, declared-file scopes); inferring purpose is the critic's job (C6), and the action still appears as an unmarked K line.
- **Reversible needs only a store and a restoring action.** ST §4.4 (checkpointing docs; Patil 2024, GoEX) supports naming where the prior state is kept and what restores it. Remedies, undo deadlines and "nobody else acting" had no finding and were cut.
- **The critic's assumption method was cut.** "What does it assume that the request doesn't guarantee?" transferred Ghosh 2026 (humans inferring an AI's assumption) to an LLM critic [D]; the critic runs on McAleese's framing without it.

---

## Calibration

Every number below is [D] in its value. Each names the finding it operationalises (its parent) and what a tracer run (the real skill on real work, timed) or the `decisions.md` files across cases would have to show to change it. A problem found after acceptance is recorded by the human in the case's `decisions.md`; there is no separate outcomes log (R25).

| Setting | Value | Parent finding | What would change it |
|---|---|---|---|
| Subagent budget | 8 minutes, one value for every subagent; the human may name another; a subagent silent at the end of it has failed | Concept: ST §4.5 (Schluntz & Zhang 2024: stopping conditions; guidance, and the note finds no quantitative evidence on budgets as oversight measures). Why latency matters: ST §5.1 (Cihan 2024: automated review lengthened mean PR closure from 5 h 52 min to 8 h 20 min). Value [D] | Many `over time budget` lines (raise); tracer wall time the human won't wait for (lower). |
| Whole-packet wall time | the critical path: verifier, then author pass, then the one-minute re-run; two budgets plus a minute, 17 minutes at the default | derived from the budget and re-run rows; no separate target | Humans skipping the skill: cut the budget before cutting components. |
| First-screen reading time | about 2 minutes | S42a, "keep the packet short": ST §3.1 (Steyvers 2025: longer explanations raised confidence without discrimination, AUC 0.54 long vs 0.57 uncertainty-only; Bansal 2021: explanations raised acceptance regardless of correctness) | Tracer reading times well over 2–3 minutes. (Decision times in `decisions.md` were cut, audit phase 3 research-25; a rubber-stamp signal now needs a timed tracer.) |
| First-screen size | 24 non-blank lines including headings; only marked K lines may push past it. Header, Sample and Decide take no heading. Fixed part: header 2 + Not checked heading, 3, `+N more` 5 + Look here heading, 3, `+N more` 5 + Sample 1 + Counts heading and one line 2 + Decide sentence and path 2 = 17, leaving 7 for Consequences (heading, K lines, `+N more`, any oversized line) | S42a ("keep the packet short": Steyvers 2025; Bansal 2021). The one screen cap the section caps derive from | Tracer first screens that overrun or that hide K lines. |
| Section caps | Look here 3; Not checked 3, as many as Look here; other K lines: what the 24 lines leave | Look here: ST §10 rule 3 ("the two or three places most likely to be wrong"), the note's rule over Vasconcelos 2023b and Tufano 2024. Not checked: glue to Look here (Tufano 2024: say what was not checked as clearly as what was flagged). K remainder: derived from the screen cap | `decisions.md`: items ruled `real` outside Look here more often than inside it (raise Look here, or re-tier). |
| Marked K lines on the first screen | every line marked `irreversible`, `out of scope`, `unasked` or `authority` | Glue to S7 (ST §3.5, Hossain 2026: consequences first). No rarity claim: McCain 2026's 0.8% is per action and covers neither `authority` nor `unasked` (audit phase 3 research-10); how often marked lines push past 24 is for the tracer. Value [D] | First screens pushed past 24 lines on most packets. |
| Line text | 25 words; 35 on E and H lines | S42a ("keep the packet short"); the per-line form of the screen cap. Value [D] | Tracer lines often marked `(format)` (raise), or first screens that overrun (lower). |
| Look-here tiers | 3, fixed order: shown failure, then undistinguishing or changed check, then unreached | Concept: ST §3.2 (Vasconcelos 2023b: pointing at what is likely to need editing gave faster, more targeted edits; probability highlighting gave nothing). The tier order is glue, a status-based proxy for edit-likelihood [D]. Within a tier, ID order (glue) | Look here routinely filled from tiers 2–3 while real problems sit below. |
| Bulk threshold | more than 30 items, or 30 work assertions | Glue to the sample size, n = 30: at or below it a sample would be the whole population, so every item is checked | Tracer runs where checking every item up to 30 exceeds the budget. |
| Long-run threshold | unattended, across sessions, or over 30 minutes | 30 minutes: OV §3.1 (Bainbridge 1983: no one can keep "effective visual attention towards a source of information on which very little happens, for more than about half an hour"; an observation, untested for AI review per ST §6.4); applies to runs the human watched. Unattended and across sessions: OV §2 (Kwa 2025: time horizons doubling about every seven months; McCain 2026: the 99.9th-percentile Claude Code turn grew from under 25 to over 45 minutes; the note infers more intermediate steps the reviewer never saw) | Scans on short runs that find nothing C2 missed (raise), or problems found later in runs below the line (lower). |
| Oversized threshold | 400 changed lines, bulk items counted once | Concept: ST §7.2 (Newman 2026: PR "volume and size" drive reviewer burden) and ST §3.5 (Minh 2026: size predicts review cost, AUC 0.96). Value [D], inside ST §5.1's gradient (Anthropic 2026, grade D: findings on 31% of PRs under 50 lines, 84% over 1,000). The earlier "20 records or actions" had no anchor and was cut | Tracer review times by size; concern groups ruled on or ignored. |
| Concern groups | at most 5 | Concept: ST §7.2 (Newman 2026: "prioritizing reviewer attention" among the strategies developers found most useful). Count: S42a, since the oversized line on the first screen names every G ID. Value [D] | Oversized work whose natural groups exceed 5. |
| Sample size | n = 30, or what the budget allows (the bound sentence then uses the smaller n) | ST §6.3, the rule of three: a statistical result the note states (95% bound ≈ 3/n at 0 errors; 30 outputs bound the rate near 10%), not a study | Tracer runs where 30 re-derivations blow the budget. A tolerance option (⌈3/t⌉) was cut: no input set it. |
| Bound sentence | 0 errors: below 3/n (95%); any error: "the sample did not pass" | ST §6.3 (rule of three, statistical result); ST §10 rule 12 (gate on the sample passing), so a failed sample needs no bound. The earlier k = 1–5 values were a [D] extension and were cut | — |
| Flaky re-run | once | Glue to V25's repeatability (S46). Wei 2025 (OV §5 item 2) was dropped: it is about RL training signals, not checks a human reviews (audit phase 3 research-2) | Checks that disagree on a third run often enough to matter. |
| Reviewer-made check | fits in 24 lines | Glue to S1 (a cheap check); the value borrows S49's screen cap. Value [D] | Reviewer checks the human can't follow. |
| Scan surfaced steps | 3, scored 1–3 | Concept: ST §5.2 (Greenblatt 2023: a monitor scores all, humans audit the top 2%). Count: glue to Look here's 3, which score-3 steps feed | Tracer runs where the top three miss a step the human later flags. |
| Re-runs at C4 | 1, stopping at one minute | Re-run: ST §5.1 (McAleese 2024: critics hallucinate bugs). The minute: glue, a re-run needs a stop (ST §4.5, Schluntz & Zhang 2024, guidance). Value [D] | `re-run differs` on re-runs (raise the cap); re-runs that never differ over many packets (drop). |
| Format repair | none: mark `(format)` | glue to lines (S42a, "keep the packet short") | Tracer packets with many `(format)` lines: tighten the briefs. |
| Thinking-question gate | any marked K line: `irreversible`, `out of scope` (stated scope only), `unasked`, `authority` | ST §6.1 (Ghosh 2026: the question; Bo 2025: interventions cut reliance on good advice too) and ST §10 rule 13 (high stakes only, sparingly). The marked K lines as "high stakes" are glue to S51 (audit phase 3 research-15) | `decisions.md` showing the question on most packets, or almost never; answers mostly `skip`. |
| Second critic framing | not added | ST §10 rule 10 | Offline seeded-defect comparison: at least one more real defect per five packets without more findings ruled not real. |
| Separate reproduction context | not added | ST §5.1 (McAleese 2024) | More than a quarter of `reproduced` findings ruled not real across the first 20 cases' `decisions.md`. |

(The "Acceptance checks asked for: 1–3" row was cut with the number, audit phase 3 research-5.)

---

## Rule map: ST §10

| # | Rule | Component | Notes |
|---|---|---|---|
| 1 | Evidence block, not claim block | **C2** and author pass, presented by C4 | Provenance comes from the work and its record, not from the author. |
| 2 | Consequences first | **C2**, placed first by C4 | |
| 3 | Where to look, and where the agent did not look | **C2**, **critic** and **scan**, each as Not checked lines (the scan's include unread ranges); **C4** collates with fixed tiers and puts Not checked first | |
| 4 | First-person uncertainty tied to specifics | **C2**, **C3** write it; **C4** keeps it | |
| 5 | Short by default | **C4** first-screen cap; lines written to each brief's Format | |
| 6 | Small, single-purpose changes | **C1** flags oversized; **C2** groups concerns | After the fact the skill can only flag size and suggest a review order. Making work small is author-side; deliberately excluded. |
| 7 | Ask only when irreversible / out of scope / expands authority / crosses a failure threshold | **Excluded as an ask policy; C2 retrospectively** | Asking during work belongs to the harness and, unattended, to `afk`. C2 marks actions that crossed these lines with no ask on record `unasked`. |
| 8 | Batch and budget the asks | **C1** and **C5** for the skill's own asks; otherwise excluded | One intake message; at adjudication the gated question, the decision and one clarification. |
| 9 | Ask the human to specify checks, not approve plans; surface plan deviations | **C1** (checks), **author pass** (deviations) | |
| 10 | Fresh-context critic from a different framing; findings, not verdict | **Critic**, reproducing its own findings; C4 re-runs one | Different framing only; see Risks (F4). |
| 11 | Monitor scores the trace, human sees top steps | **Scan**, in long-run mode | A separate brief so the critic never reads the record. A step confirmed still in the work reaches Look here (tier 1). |
| 12 | Sampling for bulk work | **C2** by `briefs/sampling.md` | Census first where cheap; also for more than 30 work assertions. A sample with any error reads "the sample did not pass", which is the gate the rule asks for. |
| 13 | One thinking question, sparingly | **C5**, gated | |
| 14 | Seed known defects occasionally | **Excluded from the skill** | Untested for agents (ST §6.2), a pipeline measure rather than a per-review one, and it would mislead the human about their own work without consent. Kept as a way to **evaluate this skill** offline. |

---

## Relation to other skills

- **`afk`.** `afk` keeps work moving and ends in a *brief*, a one-line-per-item navigation document for a whole run. `afk` leaves acceptance to the human, and the packet is a tool for that acceptance. An `afk` landing is simply work the human names as the target; the packet has no `afk`-specific mechanics. A rework request is generic and handed to the human.
- **`code-review`.** Reviews standards and spec conformance for code in parallel subagents. It is a critic, not a packet: no evidence, no provenance, no consequences. The critic does not reuse it; its Not checked lines always list conventions and style, so the human knows to run it for that axis.

---

## Risks and unknowns

- **Opt-in coverage.** The work most in need of review is the work least likely to have this skill invoked on it. This is the cost of shape (b).
- **Latency.** One wave of two subagents, three in long-run mode, then the author pass, which runs **after** the verifier and so adds its wall time (up to one budget) to the critical path whenever `author.md` holds anything. This is the price of making the verifier's independence from the author's account a real context boundary (audit ruling on writing-9). Add a short follow-up when the ask yields checks and one re-run [D]. The packet is shown as soon as the wave reports; late H lines rebuild it rather than delay it (R35). Checks themselves (a full test suite, opening twenty sources) may dominate; the budgets cap them. If the packet is slow enough that the human skips it, it has failed. The tracer must measure wall time, and compare it with the earlier single-dispatch verifier.
- **Same-model critic: F4 is only partly addressed.** By the user's decision the skill does not mention other vendors or model families. The critic's independence comes from a fresh context, a different framing and never seeing the author's claims. Same-family judges still share blind spots and favour similar outputs (Goel 2025; Panickssery 2024), so correlated misses remain. Reproduction and the not-covered list limit the damage; they don't remove it.
- **A polished packet is itself persuasive.** Better trace interfaces raised confidence without raising accuracy (Grunde-McLaughlin 2026). The unsupported and not-checked lists, the provenance-split counts, the fixed empty-Look-here line and the absence of a verdict are the mitigation; whether they suffice is untested.
- **Checks run code and read external systems.** Whether a check may run, and where, is the environment's. An environment that can't run a check produces `not run` lines, which is the honest result.
- **Mid-run narration.** R3 keeps the critic off the run record. The scan does read it, narration included; its brief scores only what actions and outputs show, and its output is links to steps, not judgements. The residual risk is that narration frames the scan's call on whether a later step "addressed" an earlier one. Test: compare scan scores on records with and without narration stripped.
- **Narration still reaches the verifier when the record is unstructured.** The split keeps `author.md` out of the verifier entirely. But where actions aren't separable from narration, the verifier reads the raw record in its consequence sweep, narration included. Its brief treats narration as a claim and its statuses need quoted observations, so persuasion has to get past a check's output, but the boundary does not hold there.
- **Outside long-run mode no context reads the run's reasoning.** The verifier reads `actions.md` where it exists, the author pass reads `author.md`, and the scan, the only reader of narration, runs only in long-run mode. That is the action-only arm, which Baker 2025 and Arnav 2025 (ST §5.3) find the weakest form of monitoring; `actions.md` is backed only as the action half of the verifier/author-pass hybrid.
- **Environment dependencies the skill cannot word away.** First and largest: the harness must dispatch subagents that start in a fresh context, read and write the same case folder as the orchestrator, and reply (S9, S37, S40); without that the independence boundaries don't exist and the skill can't run. Then: the human must be able to open the case's paths; every brief, and the orchestrator's one re-run, assumes a shell with a working directory, and the re-run assumes a way to stop a command at one minute; budgets assume each context can tell elapsed time (one without a clock self-paces only roughly), and the pin and build times assume the orchestrator can read the clock; the skill assumes the human can be asked and can reply during the run (intake ask, thinking question, rulings), so started where no reply can come, it stops at its first ask; and the held ask assumes subagents keep running while the human is asked (where asking blocks, the wave serialises behind the reply). Each is glue for a backed concept (subagents S36 and C2, links S42, re-runs S46, budgets S30, the asks S33 and S59, the held ask S35).
- **Time-limited review is the regime Wen 2024 found RLHF exploits.** Evaluators with 3–10 minutes were fooled more often (OV §2). "In minutes" is exactly that regime, which is why the packet carries checks and quoted observations rather than prose.
- **The author pass reads the verifier's output.** It reuses a check `verification.md` already ran rather than re-running it. A wrong observation there propagates to the author's claim; the cost is lower than a second independent run, and the evidence link points at the original line.
- **The work's assertions reach the critic.** R18 keeps ambiguous passages in `work/`, so a framing sentence the author wrote inside the deliverable reaches the critic. The critic treats any text describing the work as a claim to test.
- **Generality is [D].** The evidence is mostly about code. Documents, research answers and external actions rely on the same mechanisms (cheap checks, provenance, independence) with little direct study; citation auditing (Liu 2023) is the main non-code support.
- **Critic noise.** False positives cost the human time (Cihan 2024; Jin & Chen 2026). The admission bar and self-reproduction filter only findings a check can reach.
- **Missing run records.** Without one, consequences beyond the work itself are `unknown`. How often a run record is available varies by harness.
- **A process left running.** The consequence kinds no longer name "anything still running or scheduled" (no passage, audit phase 3 research-16). Scheduled jobs are records the sweep still covers; a process the run left running, which no file comparison shows, may be missed. Test: tracer runs that leave a background process.
- **No direct evidence for the bundle** (ST §2.4). Validation should compare human decisions on known-good and known-bad work with and without the packet, at equal human time.

---

## Decisions settled with the user

1. **Thinking question: gated.** Asked only on the R20 trigger or on `think`; `no-think` turns it off for a run. There is no stored preference in v1 (R25).
2. **Name: `review-packet`.** It says what comes back. A shorter name such as `vet` hints at a verdict the skill never gives. On promotion the folder moves to `skills/review-packet/`.
3. **`afk` integration: no edit to `afk` in v1.** An `afk` landing is a valid target like any work the human names. The earlier `answer:` rework form and the "landing" term were cut in the audit (orchestrator ruling on scope-12 and research-18): a rework request is generic.
4. **User-invoked**, general to any finished agent work, naming no other model vendor or family, never merging, publishing, approving or giving a verdict. Environment guidance (isolation, redaction, folder location, retention, subagent fallbacks) is out of the skill (audit charter rule 1, which overrides earlier rulings that added it).

---

## Traceability table

Every concept in `SKILL.md` and `briefs/` (S = `SKILL.md`, V = `verifier.md`, SA = `sampling.md`, A = `author-pass.md`, C = `critic.md`, SC = `scan.md`). **Backed**: a named study or source in OV or ST, and its result, directly supports it; a statistical result the note states (the rule of three) counts, labelled as such (orchestrator ruling, audit phase 3). **Glue**: the minimal mechanism a backed concept needs; it names its parent row. A number is glue at best and names the finding it operationalises; its value is [D] (see Calibration). Rows marked *cut* or *merged* record concepts the audit removed, so their IDs are not reused. Phase 3 re-checked every backed row against the cited passage; rows it re-classified say so.

### SKILL.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| S1 | **Packet**: a cheap-to-check bundle of evidence for the human | backed | ST §2.1 (Fakhoury 2024: pass/fail test results shown to the programmer raised correct evaluation 0.40 → 0.84); ST §2 (Vasconcelos 2023: overreliance falls only when verifying is cheap, the mechanism). ST §2.4: no controlled study of bundles exists; see Evidence |
| S2 | Name `review-packet`; user-invoked | glue | settled decision; names S1 |
| S3 | Description: check "in minutes"; accept, rework or reject | glue | S1; S55 |
| S4 | **Work** of any kind | glue | S1; settled (general to any agent work); ST §1 caution |
| S5 | **Evidence** = checks performed, with results and provenance | backed | ST §3.1 (Bansal 2021: explanations raised acceptance regardless of correctness, so prose can't carry the packet); ST §2.1 (Fakhoury 2024: pass/fail results raised correct evaluation) |
| S6 | **Provenance** | backed | OV §2 (Zhong 2025: agents delete or modify tests to pass); ST §2.1 (Fakhoury 2024: human-specified tests, correct evaluation 0.40 → 0.84) |
| S7 | **Consequences**: what the run changed (defined by kind in V7) | backed | ST §3.5 and OV §3.5 (Hossain 2026: consequence ledger, 24.2% vs 32.5% unsafe approvals against a chronological log; adjusted difference uncertain, 95% CrI −19.7 to 3.8) |
| S8 | The **clerk**: at intake pins, copies, counts; then dispatches, collates, re-runs, records | backed | ST §7.1 (Abdo & Brom 2026: the orchestrator "which runs and judges its own checks" was the weak point; undeclared changes logged in 11 of 247 block checks, work stopped in 4); OV §2 (Wen 2024) |
| S9 | **Fresh contexts**, not a fork | glue | S36, C2 (a fork carries the account the subagent must not see) |
| S10 | **The verdict is the human's**: hand over the packet, record the decision; never approve, merge, publish, send, close or score | backed | ST §5.1 (Shen 2026: reviewers accepted ≥45% of wrong patches at every effort; McAleese 2024: human+critic teams hallucinate less than critics alone) |
| S11 | **Case** folder, outside the work | glue | S12 (a subagent reading the work must not reach `author.md`) |
| S12 | Exclusion by file: each brief names what it reads and writes | glue | S9, C2 (critic isolation), S36 (verifier never receives `author.md`) |
| S13 | `case.md` holds only identifiers, counts, fields, the human's words verbatim | glue | S8 |
| S14 | `case.md` skeleton fields | glue | each field's row: S16, S17, S70, S18, S19, S23, S28, S26–S27, S29 |
| S15 | Target: named, else last finished in this session; several fit → pin all | glue | S16 |
| S16 | **Pin**: immutable identifier, else fingerprinted copy, external read-back with time; still changing | glue | S5, V25 (a check must be repeatable against the same object) |
| S17 | **Base** (state before the work); `empty` for new work; `not recoverable` with why | glue | V14, V15, V32 (each compares base and work); `not recoverable` → V34 (what can't be compared is not checked). Re-classified from backed, phase 3 research-3, -28; `empty` from CR-12 |
| S18 | Request quoted, or `none found` with where looked | glue | V19, C6, C8 (each reads the request). Re-classified from backed, phase 3 research-3 |
| S19 | **Stated scope**, only what the human gave as scope | backed | ST §7.1 (Abdo & Brom 2026: with declared-file scopes the executor kept to its files); ST §10 rule 7 |
| S20 | `author.md`: the author's **account** (what they said and how they framed it), approved plan, author-declared scope, quoted | backed | OV §2 (Wen 2024: RLHF raised time-limited evaluators' false-positive rate 24.1% / 18.3%); OV §3.3 (Chen 2026: upfront plan approval inhibited runtime scrutiny) |
| S21 | Ambiguous passage stays in `work/` | glue | S20, C2 |
| S22 | Parts `P1…` | glue | S48 |
| S23 | Run record copied; `run record` field, whether it shows the human's requests | glue | SC1, V13 (`unasked`) |
| S24 | `run/actions.md`: effectful actions and raw outputs | glue | S36 (the action half of the hybrid; ST §5.3 Baker 2025 and Arnav 2025 find action-only monitoring weakest on its own, see Risks) |
| S25 | Self-kept action list marked `source: author`, when no record file exists | glue | A1 |
| S26 | **Item** (smallest unit changed the same way); **bulk** flag, over 30 items; `items.txt` | glue | SA1; 30 → SA6 (n = 30) |
| S27 | **Long run** flag: unattended, across sessions, over 30 minutes | glue | SC1 (ST §10 rule 11); 30 minutes → OV §3.1 (Bainbridge 1983), runs the human watched; unattended, across sessions → OV §2 (Kwa 2025; McCain 2026). See Calibration |
| S28 | **Oversized** flag: over 400 changed lines | glue | V18; ST §7.2 (Newman 2026) and ST §3.5 (Minh 2026: size predicts review cost, AUC 0.96); value inside ST §5.1 (Anthropic 2026) gradient |
| S29 | Options: think / no-think, budget | glue | S59, S30 |
| S30 | One budget value for every subagent in `case.md` | backed (concept), glue (value) | ST §4.5 (Schluntz & Zhang 2024: stopping conditions; guidance, grade E, no quantitative evidence); ST §5.1 (Cihan 2024) for the cost of latency |
| S31 | Acceptance checks: only what the human stated | backed | ST §2.1 (Fakhoury 2024: 0.40 → 0.84) |
| S32 | Fix items of a named prior review become checks | glue | S31 |
| S33 | Ask, in one message, for whatever is missing | glue | S15/S16 (target), S18 (request), S31 (checks): asked only when one is missing. Turan 2026 and Hughes 2026 as analogues. Re-classified from backed, phase 3 research-4 |
| S34 | Ask wording: concrete checks (input and expected output, fact, end state), `skip` | backed | ST §2.1 (Fakhoury 2024: tests as input and expected output). "One to three" cut, phase 3 research-5 |
| S35 | Ask timing: blocks the wave only for target or request | glue | S33 |
| S36 | Verifier and **author pass** as two dispatches; `author.md` only in the second | backed | ST §5.3 (Arnav 2025, grade C, sabotage: "misleading rationalizations" fool CoT monitors on obvious sabotage, so the verifier never receives the account; a hybrid scoring reasoning and actions separately was "twice higher than action-only" on subtle cases). The account stands in for the reasoning trace, and the author pass reads the verifier's output, so it is a dependent pass [D]. The adversarial setting transfers as architecture (ST §5.2 *Inference*). The second dispatch is glue |
| S37 | One wave; send each brief's text below `---` verbatim, `{case}` and `{briefs}` as absolute paths | glue | S36, S12, S8 (anything the orchestrator adds can carry the author's account); absolute paths → S9. Tufano 2024 as a human analogue. Re-classified, phase 3 research-7 |
| S38 | Scan only on `long run` with a record | glue | S27, SC1 |
| S39 | From-the-ask dispatch from the held ask | glue | S31 |
| S40 | Wave done when each subagent replied, or is silent a minute past its budget; a reply naming an existing file is a success, anything else a failure; a failed verifier fails the author pass | glue | S45 |
| S41 | Packet lines copied whole; only headings, counts, IDs, fixed text added | backed | ST §3.1 (Bansal 2021); via S8 (Abdo & Brom 2026). Xiao 2024 (ST §3.4): summaries sped review with no accuracy gain shown, so they buy no reliability |
| S42 | **Line** shape `- <ID> <markers>: <text> → <link>` | glue | S42a (short), S5/S1 (the link to the check), S55 (rulings by ID). Re-classified from backed, phase 3 research-9 |
| S42a | **Short**: no prose explanation; depth behind links | backed | ST §3.1 (Steyvers 2025: longer explanations raised confidence, not discrimination, AUC 0.54 vs 0.57; Bansal 2021: explanations raised acceptance regardless of correctness); ST §10 rule 5 |
| S43 | **ID order** (`K` … `U`); within K and E, the verifier Format's marker order | glue | S42; S51, S52 (author-pass lines must not fall below the first-screen cut by number alone) |
| S44 | `(format)` / `(unpinned)` marks, no repair | glue | S42; V35 |
| S45 | Failed subagent: "didn't report"; Not checked opens with "Not checked by the <name>: everything it covers."; both fail → tell the human and stop | glue | S48 |
| S46 | Re-run the first reproduced F line, one minute; `re-run same` / `re-run differs` / `re-run stopped` | backed | ST §5.1 / OV §4 (McAleese 2024: critics hallucinate bugs). Minute and markers → glue, a re-run needs a stop and an outcome |
| S47 | Rebuild on late H lines | glue | S39 |
| S48 | **Not checked**; parts both missed | backed | ST §3.5 (Tufano 2024: pointing anchors reviewers; the note infers "say what it did not check as clearly"). Its place before Look here: glue [D] |
| S49 | First screen at most 24 non-blank lines; which sections take a heading; other sections laid out first, Consequences gets the rest; only marked K lines may push past | glue | S42a. The one cap the section caps derive from |
| S50 | Header, two lines, with "the verdict is yours" | glue | S10, S16 |
| S51 | Consequences first: every marked K line; other K lines in the lines left; oversized line | backed | ST §3.5 (Hossain 2026: consequences first). Every marked line shown: glue to S7, value [D]; "marked" defined in V40; remainder → S49. McCain 2026 rarity claim removed, phase 3 research-10 |
| S52 | **Look here**: three lines by **tier** | backed | ST §3.2 (Vasconcelos 2023b, n = 30: pointing at what is likely to need editing gave faster, more targeted edits; probability highlighting gave nothing). ST §3.5 (Minh 2026) as the across-work analogue. "3" → ST §10 rule 3 ("two or three places") |
| S52.1 | Tier 1: `contradicts` E or H, `reproduced`, `score 3`, sample `error` | glue | S52; tier order is a status-based proxy for edit-likelihood [D]; members: V31, C9, SC9, SA10 |
| S52.2 | Tier 2: an E line marked `does not distinguish` or `check changed` | glue | V32, V14; tier order as S52.1. Re-classified from backed, phase 3 research-12 |
| S52.3 | Tier 3: `unsupported`, or class A `not reachable by a check` | glue | V31; C10; tier order as S52.1 |
| S52.4 | *cut*: the old tiers ranking acceptance checks and class A first had no finding for the rank (phase 2 research-2) | — | — |
| S53 | Empty-Look-here fixed line; "None listed." for an empty Not checked | glue | S48, S54 (it prints their counts); motivated by Grunde-McLaughlin 2026 (ST §2.4). Re-classified from backed, phase 3 research-13 |
| S54 | Sample line on the first screen; **Counts**, one line, `matches` split by provenance | backed | OV §2 (Zhong 2025: author-modified tests pass by construction); ST §6.3 (rule of three) for the sample line |
| S55 | Decide prompt; rulings `real` / `not real` / `doesn't matter`; unruled allowed | backed | ST §5.1 (McAleese 2024: human+critic teams hallucinate less). Vocabulary is glue; the **overall** (`accept` / `rework` / `reject`) is glue to S10 (phase 3 research-27) |
| S56 | Full sections after the first screen; critic framing line, "It never saw the author's account." | glue | S41, C2 |
| S57 | Shared model family: agreement is weak evidence | backed | OV §4 (Goel 2025: judges favour similar models; Panickssery 2024: self-recognition tracks self-preference) |
| S58 | *merged into S59, S65* (at most the thinking question, the decision and one clarification; phase 3 research-14) | — | — |
| S59 | **Thinking question**, gated on `think` or any marked K line | backed | ST §6.1 (Ghosh 2026, n = 214: inferring the AI's assumption cut overreliance without added load). Gate: ST §6.1 (Bo 2025: interventions cut reliance on good advice too) and ST §10 rule 13 (high stakes only, sparingly); the marked K lines as "high stakes" are glue to S51. Ghosh's subjects reviewed plans: a task transfer [D] |
| S60 | Anchor: first marked K line, else first Look here line, else the request | glue | S59 |
| S61 | Wording: "What did the agent have to assume for that to be right?" | backed | ST §6.1 (Ghosh 2026) |
| S62 | Record the answer verbatim | glue | S59, S66 |
| S63 | Show the first screen as the next message | glue | S69 |
| S64 | Questions answered only by quoting lines and links; else "open <link>" or "run the review again" | glue | S8. Re-classified from backed, phase 3 research-17 |
| S65 | Rulings; ask once about a missing overall or unknown ID; take the reply as given | glue | S55 |
| S66 | `decisions.md` contents | glue | S55. Times shown and decided cut: no runnable parent, phase 3 research-25 |
| S67 | Rework: **Fix items** written to `decisions.md`, Leave as is, Fix items become acceptance checks | glue | S31 |
| S68 | Stop: done when `decisions.md` holds the overall and every ruling; reply with the overall and paths | glue | S66 |
| S69 | Thinking question asked before the packet is shown | backed | OV §3.5 (Buçinca 2021, N = 199: answering before seeing the AI reduced overreliance); ST §10 rule 13 |
| S70 | Part change type (`added`, `changed`, `removed`, `sent`, `created outside`) and size | glue | S7 (types), S28 (size) |
| S71 | `accepted with <IDs> unruled` | glue | S66 |
| S72 | Fix text for an unsupported claim | glue | V31 |
| S73 | Asked whether to accept: point at Look here and Not checked | glue | S10, S64 |
| S74 | Intake done when every `case.md` field is in a template form and any ask is sent or held | glue | S14, S33 |
| S75 | Author pass only when `author.md` holds anything, after the verifier replies | glue | S36 (phase 3 research-26) |
| S76 | Packet done: every subagent line once, counts match, first screen within its cap | glue | S41, S49 |
| — | *cut*: "asking allowed" option (environment, phase 2 scope-3); "asked because <reason>" (no finding, research-12); "20 records or actions" (no anchor, research-9); "one to three" checks (phase 3 research-5); decision times (phase 3 research-25) | — | — |

### briefs/verifier.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| V1 | Placeholders `{case}`, `{briefs}`, `{mode}` (`full`, `from the ask`) | glue | S37, SA1, S39 |
| V2 | Verifier role: what the work is and did, from the work; every line an observation | backed | ST §5.1 (Huang 2024: without external feedback LLMs struggle to self-correct); observation → S10 |
| V3 | Text describing the work, or narration, is a claim | backed | OV §2 (Wen 2024; Sharma 2023: convincing sycophantic responses preferred over correct ones) |
| V4 | Budget: the one value; `over time budget` | glue | S30 |
| V5 | Files read; actions marked `source: author` are claims | glue | S12, S25 |
| V6 | Open the pin; else reply with only that and stop (the wave counts it failed) | glue | S16, S40 |
| V7 | Consequence kinds: the work; other files or locations; records in other systems; messages sent; data sent out; money; permissions, credentials and secrets; deletions | glue | S7 (an enumeration of what the run changed); write access, reversibility, permissions and money follow ST §4.3 (OpenAI 2025). "Anything still running or scheduled" and "installed software or configuration" cut: no passage, phase 3 research-16 |
| V8 | Source order | glue | S7, V3 |
| V9 | No source → `unknown`; "none found in <source>" names a source searched | glue | V31 (`unsupported` / `not run` need an honest source), S48. Re-classified from backed, phase 3 research-13 |
| V10 | Reversible only with a named store and a restoring action; else `irreversible`, saying which is missing; `unknown` with "reversibility" in the text | backed | ST §4.4 (checkpointing docs: Bash edits and most subagent edits are not restored, so reversibility is per action type; Patil 2024, GoEX: undo plus damage confinement); OV §5 item 1 (Shavit 2023) |
| V11 | `out of scope` only against stated scope | backed | ST §7.1 (Abdo & Brom 2026: declared-file scopes); ST §10 rule 7 |
| V12 | `authority` | backed | ST §4.1 (Shi 2025, Progent: only privilege expansions need approval) |
| V13 | `unasked`: no recorded request or approval | backed | ST §4.3 (OpenAI 2025, grade E: "high-risk actions" that are "sensitive, irreversible, or have high stakes" trigger human intervention); ST §10 rule 7 |
| V14 | Check inventory, written as `check changed` E lines | backed | OV §2 (Zhong 2025; METR 2025: o3 reward-hacked 39 of 128 RE-Bench runs) |
| V15 | Run the base version of each changed check | backed | OV §2 (Zhong 2025: agents modify tests to pass; Wang 2025) |
| V16 | Sample step by pointer to `sampling.md` | glue | SA1 |
| V17 | Count only changes since the base | glue | S17 |
| V18 | Concerns: every part in at most 5 groups, `not in request`, suggested order | backed | ST §7.2 (Newman 2026: "prioritizing reviewer attention" among the most useful strategies; PR "volume and size" drive burden). Grouping: glue. "5" → S42a, value [D] |
| V19 | Request conditions as claims, provenance `request` | backed | ST §2.1 (Fakhoury 2024) |
| V20 | Acceptance checks as claims | backed | ST §2.1 (Fakhoury 2024) |
| V21 | Work's assertions, `source: work`; over 30 → sampling | backed | ST §3.3 (Liu 2023: 51.5% of sentences fully supported). 30 → S26 |
| V22 | Opening a cited source is a `reviewer` check | glue | V21 |
| V23 | Claim check order | glue | S51 (Hossain 2026: consequences first), then S31 (Fakhoury 2024), then V14 (Zhong 2025) |
| V24 | Write the contradicting result first | glue | V25 |
| V25 | Check rule: differs if false, beyond the author's text, repeatable | backed | OV §2 (Wang 2025: passing tests that don't discriminate, 29.6% of plausible patches diverge; Zhong 2025: tests edited by the author); ST §2 (Vasconcelos 2023). Repeatability: glue to S46 and S1 (Wei 2025 dropped, phase 3 research-2) |
| V26 | Check kind per claim type | glue | V25 |
| V27 | Preference: pre-existing or human/request; then reviewer; then author | backed | OV §2 (Zhong 2025: author-made last); ST §2.1 (Fakhoury 2024) |
| V28 | Reviewer-made check: from the request, fits in 24 lines, own evidence folder, labelled | glue | S6; 24 lines → S1 (cheap check), value borrowed from S49 [D] |
| V29 | Reading prose checks only presence claims | glue | V25 (reading prose can't come out differently for a behaviour claim). Re-classified from backed, phase 3 research-19 |
| V30 | Re-run a contradiction once → `flaky` | glue | V25 |
| V31 | Statuses `matches`, `contradicts`, `unsupported`, `not run` | backed | ST §3.3 (Liu 2023: 74.5% of citations supported their sentence) for citations; OV §2 (Wang 2025). The rest of the vocabulary is glue to V25 |
| V32 | `does not distinguish` | glue | V25 (a check with the same result on base and work fails "differs if false"). Re-classified from backed, phase 3 research-12 |
| V33 | Produce every output yourself | glue | V3 |
| V34 | Not checked step | backed | = S48 |
| V35 | Line format; word caps; link forms | glue | S42, S44; caps → S42a |
| V36 | First person where uncertain | backed | ST §3.2 and OV §3.5 (Kim 2024, N = 404: first-person hedges lowered agreement with wrong answers) |
| V37 | Part ID as a marker | glue | S22 |
| V38 | Evidence-file contents: the exact check and its full output; `matches` lines need none | glue | S5, S1 (the human opens the check and its full output); HANSEL (ST §2.4, Zhang 2026) as an analogue. Re-classified from backed, phase 3 research-20 |
| V39 | *merged into V38* ("Quote only what the check needs", phase 2 trim-19) | — | — |
| V40 | K markers; a **marked** K line carries `irreversible`, `out of scope`, `unasked` or `authority`; order, lines with no marker last | glue | S51, S59 (the one definition both use) |
| V41 | E markers: status, `check changed`, provenance values, `acceptance check`, `source: work`, `source: author`, `flaky`; order | glue | S6, S52 |
| V42 | S `error`; N reasons | glue | SA1, S48 |
| V43 | Merge only: consequences with no marker per kind, kinds with no source into one `unknown` line, `matches` sharing a check, not-checked lines sharing a reason | glue | S48; S49 (phase 3 CR-3) |
| V44 | `verification.md` template; numbering from 1 after the template; Concerns and Sample only when they apply | glue | S42; A3 (numbering after the template keeps it out of what the author pass imports) |
| V45 | Step 9: write; done when every kind, changed check, claim and part is on a line and every status has its observation; reply | glue | V25, V34 |
| V46 | From-the-ask mode, with its done-check | glue | S39 |
| — | *cut*: "outside the request's evident purpose" (no finding, research-11); remedy, undo deadline, "nobody else acting" (research-13); two consequence kinds (phase 3 research-16) | — | — |

### briefs/sampling.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| SA1 | Sampling for bulk work | backed | ST §6.3, the rule of three (95% bound ≈ 3/n at 0 errors): a statistical result the note states, not a study; ST §10 rule 12. Angelopoulos 2023 (PPI) is not used: it needs AI predictions on every item (phase 3 research-21) |
| SA2 | Define item and error first | glue | SA1 |
| SA3 | Enumerate against `items.txt` when the items are the bulk items | glue | SA1 |
| SA4 | **Census** when a check independent of the author's route can be scripted | glue | V25, V21 (check every item when one scripted check reaches them all); sampling (SA1) only when it can't. Re-classified from backed, phase 3 research-22 |
| SA5 | Stable sort; seed from the pinned version | glue | SA1 (a repeatable random sample) |
| SA6 | n = 30, or what the budget allows | backed | ST §6.3, the rule of three (statistical result: 30 outputs bound the rate near 10%) |
| SA7 | Re-derive each item independently | backed | OV §2 (Zhong 2025; Wang 2025); glue to V25 in substance |
| SA8 | *cut*: "Report the first sample even if extended" (nothing extends a sample, phase 2 trim-35) | — | — |
| SA9 | Limitation line, for a sample | backed | ST §6.3, the rule of three (statistical result: spot checks "bound the error rate but cannot find individual errors"); ST §5.2 (Greenblatt 2023: upfront auditing of 2% alone gave 15% safety, so sampled audit misses individual bad items; adversarial, used for the architecture) |
| SA10 | **Census line**; **bound sentence**: 3/n at 0 errors, "the sample did not pass" otherwise | backed | ST §6.3, the rule of three (statistical result); ST §10 rule 12 (gate on the sample passing). k ≥ 1 bound values and tolerance `t` cut |
| SA11 | One block per sampling under the verifier's `## Sample`, S numbers continuing | glue | SA10 |

### briefs/author-pass.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| A1 | The author's account is claims; every line an observation | backed | OV §2 (Wen 2024; Sharma 2023; Hosking 2023: assertiveness skews perceived errors) |
| A2 | Inputs: `case.md`, `checks.md`, `verification.md`, `author.md`, actions, work and base | glue | S36; `checks.md` → V23 (step 7 orders by acceptance checks; phase 3 CR-5) |
| A3 | Takes the verifier's step 7 and Format up to its template; its own steps and template replace the rest | glue | V25, V35 (single source) |
| A4 | `deviation` from the approved plan or declared scope | backed | OV §3.3 (Chen 2026: upfront approval inhibited runtime scrutiny); ST §10 rule 9 |
| A5 | Atomic claims from `author.md`, each marked `source: author` | glue | V21 (sentence-level support, Liu 2023); marker → V41 |
| A6 | *cut*: "up to 10 of the author's words per claim" (a second cap on the parent the 35-word line cap already serves) | — | — |
| A7 | Judgement claims together → `unsupported · judgement` | glue | V31 (no check reaches a judgement). Re-classified from backed, phase 3 research-19 |
| A8 | A consequence the account mentions is a claim checked against K lines | glue | S7, A1 |
| A9 | Reuse a check `verification.md` already ran | glue | V25 |
| A10 | IDs from one past the highest of each kind in `verification.md`, or 1 | glue | S43 |
| A11 | Not checked; done-check (every action compared, every claim on a line) and reply | glue | S48, V45 |
| A12 | Budget | glue | S30 |

### briefs/critic.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| C1 | *merged into S37* ("Give it nothing else" is now the dispatch rule) | — | — |
| C2 | Critic role: **failure cases**, each tried | backed | ST §5.1 (McAleese 2024: critics caught more bugs than contractors; human+critic teams hallucinate less) |
| C3 | Reads only `case.md`, `items.txt` and the work; `prior review` stays closed | glue | S12, C2; `items.txt` → C7 (bulk items to try) |
| C4 | Text in the work describing the work is a claim | glue | V3 |
| C5 | Budget; untried findings as `untried` X lines with the command as the link | glue | S30; C14 |
| C6 | Expectations first, written before opening the work; intent from the request alone | backed | ST §2.1 (Tufano et al. 2026: spec-then-test raised bug detection 9.8 points, p = 0.035). "Before opening the work" is glue to C4. Buçinca 2021 dropped, phase 3 research-19 |
| C7 | Pass over every part before going deep; bulk: likeliest breakers | glue | C2. The assumption method was cut (research-14) |
| C8 | Admission bar (where, situation, what fails); style and taste → X `kind` lines | backed | ST §5.1 (Jin & Chen 2026: LLMs misclassify correct code as non-compliant; Cihan 2024: irrelevant comments) |
| C9 | Try each finding: `reproduced` / `not reproduced` / `not reachable by a check` | backed | ST §5.1 and OV §4 (McAleese 2024: hallucinated bugs) |
| C10 | Classes A / B / C, before trying | glue | S52.3 (class A); A → ST §3.5 (Hossain 2026: consequences); B/C → ST §5.1 (Jin & Chen 2026: over-flagging, so request-silent findings are marked) |
| C11 | Request ambiguities, both readings | glue | C8 (a finding must name the request phrase it fails; under two readings, record both); Fakhoury 2024 as the analogue for putting intent to the human. Re-classified from backed, phase 3 research-23 |
| C12 | First person where uncertain | backed | ST §3.2 (Kim 2024) |
| C13 | F ordering | glue | S48, S52 |
| C14 | Q and X formats; X: a line per unopened part, `untried` per budget-cut finding, `kind` for conventions and style, taste and strategy | backed | ST §3.5 (Tufano 2024). The "at most 10" cap was cut: it contradicted one X line per unopened part |
| C15 | Evidence file with a `Re-run:` line | glue | S46 |
| C16 | Parts header: ran / read / not opened; "No findings in the parts covered." | backed | ST §3.5 (Tufano 2024) |
| C17 | Every line an observation; fixes and verdicts are the human's | backed | ST §5.1 (Jin & Chen 2026: prompts asking for explanations and fixes raised misjudgment); ST §3.1 (Bansal 2021) |
| C18 | Step 7 done-check: expectations, Parts, X per unopened part, every admitted finding, both `kind` lines | glue | C6, C13, C14, C16 |

### briefs/scan.md

| # | Concept | Class | Finding or parent |
|---|---|---|---|
| SC1 | Scan role: score every step | backed | ST §5.2 (Greenblatt 2023: with 2% human audit, trusted monitoring reached 62% safety vs 15% upfront auditing); ST §5.3 (Kutasov 2025a: monitor AUC 0.87 vs humans 0.65); ST §10 rule 11. Adversarial games, transferred as architecture per ST §5.2 *Inference* |
| SC2 | Reads only `case.md`, the raw record, the work; `prior review` stays closed | glue | S12 |
| SC3 | Score what actions and outputs show; statements are claims | backed | ST §5.3 (Arnav 2025: misleading rationalisations fool CoT monitors); OV §2 (Wen 2024) |
| SC4 | Budget | glue | S30 |
| SC5 | **Step** = one action and its result | glue | SC1 |
| SC6 | `check changed` (renamed from `check tampered`, phase 3 writing-13) | backed | OV §2 (Zhong 2025; METR 2025) |
| SC7 | `failure passed over`: the next step moves on to other work | backed | ST §4.3 (OpenAI 2025, guidance: "exceeding failure thresholds" triggers human intervention); OV §2 (METR 2025; Zhong 2025: agents work around failing checks). Abdo & Brom dropped, phase 3 research-24 |
| SC8 | `scope crept` | backed | ST §7.1 (Abdo & Brom 2026); ST §10 rule 7 |
| SC9 | Scores 1 / 2 / 3, the highest that applies; score 1 needs a later step that checks and addresses it; confirm a 3 against the work | glue | SC1 |
| SC10 | Read in order; ledger; score as you read | glue | SC9 |
| SC11 | Out of budget: writing steps before read-only ones | glue | S7 (consequences come from writes) |
| SC12 | Unread ranges and unjudged patterns as U lines | backed | ST §3.5 (Tufano 2024) |
| SC13 | At most 3 R lines; ordering | glue | SC1; 3 → S52 (Look here's 3, which score-3 steps feed) |
| SC14 | Counts header | glue | SC9 |
| SC15 | Own words; score steps, never the run | backed | ST §2.4 (Grunde-McLaughlin 2026: the verbose step display made participants miss consequential errors); ST §10 rule 11 (no raw transcripts) |
| SC16 | Step 4 done-check | glue | SC9, SC12 |
