# Audit process

The skill goes through nine audits, arranged as three tiers of three. Each audit runs in a fresh-context agent, which:

1. reads this file;
2. applies its audit by editing the skill files directly;
3. appends an entry to `AUDIT-LOG.md`.

The audits run one at a time, in the order below. Each auditor sees the files exactly as the previous audit left them.

## Scope

**Under audit:**
- `SKILL.md`
- `briefs/*.md`
- `DESIGN.md`

**Evidence base:** the four notes in `docs/research/`.

**Writing reference:** the `writing-for-agents` skill at `~/.claude/plugins/cache/claude-plugins-official/mattpocock-skills/1.3.1/skills/productivity/writing-for-agents/`. Read both `SKILL.md` and `SKILL-MECHANICS.md` there.

## Order

Within each tier the audits run in this order:

1. **Evidence.** It runs first so nothing unsupported survives to be polished.
2. **Trim.** It runs second, cutting against text whose claims have already been checked.
3. **Writing.** It runs last because it shapes the final wording.

```
T1-Evidence → T1-Trim → T1-Writing → T2-Evidence → T2-Trim → T2-Writing → T3-Evidence → T3-Trim → T3-Writing
```

## Rules for every audit

- **The goal is fixed:** a procedure that gets an LLM agent to produce ideas that are outside the typical answer and still useful. An edit that makes the skill shorter, cleaner or better-sourced but less able to do that is wrong.
- **Authority:**
  - `SKILL.md` and the briefs are what runs.
  - `DESIGN.md` carries the reasoning.
  - Evidence lives in `DESIGN.md`, not in `SKILL.md`.
- **Removals and protections:**
  - When you cut something from `SKILL.md`, remove its rationale from `DESIGN.md` too.
  - Never remove `DESIGN.md`'s rejected-alternatives entries or its revision history.
- **Keep the pieces consistent.** Placeholders in the briefs, the instructions in `SKILL.md` that fill them, and the step numbers in all three files must stay in sync.
- **What not to do:**
  - Don't commit.
  - Don't touch files outside `skills/synthetic-creativity/`, apart from appending to the log.
  - Don't change the research notes. If a note is wrong, say so in the log.
- **Log entry.** Append to `AUDIT-LOG.md` under a heading `## <audit id>`, containing:
  - the findings;
  - each change made, as file plus a one-line summary;
  - anything considered and deliberately left alone, with the reason;
  - line counts of `SKILL.md`, the briefs and `DESIGN.md` after the audit.

---

## Tier 1: surface

Each Tier 1 audit fixes clear defects.

**T1-Evidence.** Check every claim in `DESIGN.md` that cites a note against that note.
- Does the cited section say it?
- Is the number exact?
- Does the strength tag match the note's own rating?

Fix misquotes, wrong section references and inflated tags. Any claim with no source becomes [D], or is removed.

**T1-Trim.** Remove:
- duplication between `SKILL.md`, the briefs and `DESIGN.md`, keeping one source of truth per meaning;
- restatements within a file;
- sentences that repeat the step's heading.

**T1-Writing.** Apply `writing-for-agents` for:
- **Negations:** rewrite them as positive targets, keeping a prohibition only as a hard guardrail paired with its positive.
- **Completion criteria:** every step ends on a checkable one.
- **Placeholders:** every brief placeholder is filled by a named instruction in `SKILL.md`.
- **Frontmatter:** it is correct for a user-invoked skill.

## Tier 2: substance

Each Tier 2 audit questions whether the content earns its place.

**T2-Evidence.** This audit extends from cited claims to *every* assertion in `SKILL.md` and the briefs: each "why" line, each rationale, and each number or count. Each one must trace to:
- a cited claim in `DESIGN.md` that T1 verified; or
- an explicit [D] entry in `DESIGN.md` that says it is a design choice.

Any assertion phrased as fact without such a trace gets one of three fixes: rephrase it as a choice, source it, or remove it. Also check that every [D] inference is labelled as an inference wherever `SKILL.md` relies on it, and not stated as a finding.

**T2-Trim.** Every sentence must change the agent's behaviour compared with what it would do by default. Delete the no-ops: whole sentences, not just words.
- **Fields and outputs.** For each output field, check that a later step or the user actually uses it.
- **Steps and subagents.** For each one, state in the log what is lost if it is removed. Merge or remove any whose loss is not backed by evidence.
- **Target.** Cut `SKILL.md` and the briefs by at least 20% from their post-T1 length. If you cannot cut that much without losing effectiveness, stop and explain why in the log.

**T2-Writing.** Apply `writing-for-agents` for structure:
- **Information hierarchy.** Separate steps from reference, and push reference needed by only some branches behind a pointer.
- **Co-location.** Keep each concept's rule, reason and caveat together.
- **Leading words.** Find repeated concepts that a single leading word can carry, and use each leading word consistently across all files.
- **Completion criteria.** Make each one demanding: exhaustive where exhaustiveness matters.
- **Premature completion.** Find where a later step tempts the agent to rush the current one, and sharpen that step's criterion.

## Tier 3: adversarial

Each Tier 3 audit assumes defects remain and hunts for them.

**T3-Evidence.**
1. **Load-bearing claims.** Find the 8–12 claims the design depends on most: claims whose falsity would change a step.
2. **Primary sources.** Open the primary source for each of them, not the research note. Use the arXiv abstract or paper, the journal page, or the vendor doc. Use WebFetch, or the Scrapling MCP tools through ToolSearch when a page is blocked.
3. **Verify.** Confirm the claim, its number, and that it applies in the direction the design uses it.
4. **Fix.** Downgrade, rewrite or remove anything that does not hold. Pay particular attention to:
   - claims resting on the human-creativity sources that note cited from memory;
   - single-group preprints;
   - results from older models applied to current ones.
5. **Log.** Record each claim's verdict: verified, weakened or removed.

**T3-Trim.** Simulate removal, step by step.
- **For each step, brief and output field:**
  - argue the strongest case for deleting it;
  - delete it unless that case fails on evidence or on a concrete failure you can describe.
- **Budget:** `SKILL.md` at no more than 110 lines and each brief at no more than 30 lines. Exceed the budget only if you log the specific effectiveness loss that a cut would cause.
- **`DESIGN.md`:**
  - cut exposition that does not justify a decision;
  - keep evidence, rejected alternatives and history.

**T3-Writing.** Do a line-by-line pass and an execution dry-run.
1. **Classify every line** of `SKILL.md` and the briefs as one of:
   - a step;
   - a completion criterion;
   - in-file reference;
   - a pointer;
   - a no-op.

   Delete the no-ops.
2. **Dry-run the skill** without dispatching anything. Read it as an agent executing it on this sample request: "Suggest a name for a weekly newsletter about urban beekeeping." Note every point where you would have to guess:
   - an ambiguous instruction;
   - an unstated input;
   - a placeholder whose source is unclear;
   - a done-check you could not evaluate.

   Fix each one.
3. **Final consistency check:** step numbers, file names, placeholders and leading words across all files.
