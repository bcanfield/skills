---
name: fresh-ideas
description: Generate a shortlist of ideas that are measurably outside the typical answer and still useful, using separate subagents to sample the typical answer, generate, and judge.
disable-model-invocation: true
---

# Fresh ideas

Your natural answer to an open-ended request is the **typical** answer, and other models give nearly the same one. Telling yourself to be creative barely moves it; changing what each generator works from moves it a lot. The output is a shortlist, and the user makes the pick.

A **mechanism** is what the user does and why it matters, not the setting, theme or medium it happens in: swap the setting and the mechanism stays the same. Pooling, matching and the directions all compare ideas by mechanism.

**Two rules hold throughout:**

- **The typical set stays sealed.** You write `directions.md` before the typical set is sampled and `pool.md` before you open it, and no generator brief ever carries it. Why: the typical set works as a filter only if it was sampled independently. In a brief it would act either as examples, which tend to get copied, or as an avoid list, which can prime what it names.
- **Each subagent starts with a fresh context window**, not a fork of this conversation, which would carry in the framing this process avoids.

Create a working folder for the run, in the session's scratchpad if one exists. To dispatch with a brief in `briefs/`, send only the text below its `---` line, with each placeholder filled from the source its header names. If you cannot dispatch subagents, read [Without subagents](#without-subagents) before step 1: it changes steps 3, 4, 6 and 7. If the user wants a much larger search than one run (many rounds or a large budget), read [Scaling up](scale.md) before step 1. Copy this checklist into your reply and tick it off as you go:

```
- [ ] 1 Gate    - [ ] 2 Frame     - [ ] 3 Directions + typical set
- [ ] 4 Generate    - [ ] 5 Pool  - [ ] 6 Match   - [ ] 7 Judge   - [ ] 8 Present
```

## 1. Gate

Name what the user would lose by getting only the typical answer. If you can't, as is usual for facts, conventions and standard practice, give the typical answer and stop.

**Done when:** one concrete loss is named, or you've answered directly.

## 2. Frame

Write `frame.md` with four parts:

1. **Criteria.** 4–7 yes/no questions a good answer must pass, at least 2 of them **soft**. **Hard** criteria rule out any idea that fails them; **soft** criteria count toward its score.
2. **Function.** What an answer must *do*, without the request's category noun (the word naming the kind of thing asked about): "a bike rack" becomes "keep a bicycle upright and secure while unattended".
3. **Structure.** One or two sentences on what makes the problem hard: what conflicts with what, and what has to flow where.
4. **Context.** The user's stated audience, tone and constraints, word for word, minus the category noun, or "none stated".

Show the user the criteria compactly and ask what is missing or wrong, unless they asked you to run unattended.

**Done when:** each criterion can be answered yes or no from an 80–120-word description of a single idea alone, with no outside facts the judge can't see, at least 2 are soft, each soft criterion is one that some plausible ideas would fail, the function contains no category noun, and the user has confirmed the criteria or asked you to run unattended.

## 3. Directions and typical set

**Directions.** List 8 distinct directions (approaches or regions of the solution space, not finished ideas), each with your rough estimate of the probability that a typical assistant would take it (a design bet, not a measurement). Then fill four slots:

- **Low-probability A and B.** The two lowest-probability directions that also differ from each other.
- **Remote analogy.** Draw two fields from different groups in [`fields.txt`](fields.txt), the list beside this file, with `sort -R fields.txt | awk -F'\t' '!s[$1]++' | head -2 | cut -f2`. Models choose "randomly" in predictable ways. Redraw a field that belongs to the request's own domain. Without a shell, take the request's character count and its word count, each modulo the list's line count, plus 1; on a repeat or a shared group, take the next line in another group. Name each field in its direction and add nothing about it. The first field gives this direction: *find where this field already solves the structure, and transfer its mechanism; the setting stays open.*
- **Grounded import.** The second field gives this direction: *start from a proven, conventional way of doing the function (your choice), and import one element from this field that changes how it works.*

Write all of this to `directions.md`. Then dispatch 5 subagents in parallel, each with [`briefs/typical.md`](briefs/typical.md) and the user's request word for word; each writes `typical-<k>.md`.

**Done when:** `directions.md` lists all 8 directions with a probability each and four one-sentence directions, one per slot; both fields came from the draw over `fields.txt` and appear by name only; no two of the four would naturally produce the same first idea; and five `typical-<k>.md` files exist.

## 4. Generate

Dispatch four subagents in parallel, one per direction, each with [`briefs/generator.md`](briefs/generator.md). Each writes `gen-<n>.md`. Why the brief omits the original wording, soft criteria and examples: a category noun pulls people's ideas toward its typical member (assumed true of generators too), filtering while generating lowers recall, and examples get copied.

**Done when:** all four files exist, each with 12 ideas or a saturation note.

## 5. Pool

1. Group every generator file's ideas into clusters by **mechanism**. Write `pool.md` with, for each cluster, a name, a one-line mechanism, and its members as `gen-<n>.<number>`.
2. For each cluster, pick its strongest idea against `frame.md`'s criteria, preferring ideas within 80–120 words, and copy its name, mechanism and description verbatim into `pool.md` as the cluster's candidate, leaving out its number. Never rewrite, trim or expand the candidate. The generators wrote to equal length, so your wording never reaches the judge.
3. If fewer than 6 clusters exist, run step 4 once more for the two lowest-probability unused directions from your list of 8, as generators 5 and 6, then pool again. Stop after this one refill.

**Done when:** every idea in every `gen-<n>.md` is listed under exactly one cluster in `pool.md`; no two clusters share a mechanism (splitting one mechanism to reach 6 clusters only dodges the refill); every cluster has a candidate copied verbatim from a generator file; and there are at least 6 clusters or the one refill has run.

## 6. Match

Dispatch one subagent with [`briefs/matcher.md`](briefs/matcher.md). It grades each cluster **typical**, **adjacent** or **distinct** against the closest typical answer. Why a subagent: you picked the directions to be atypical and wrote the cluster mechanisms, so grading them yourself would be grading your own work.

Typical clusters drop off the shortlist. Adjacent clusters stay, because high-impact work often pairs a conventional base with an atypical element.

The **typical candidate** is the typical answer whose mechanism the most samplers gave; on a tie, take the lowest `<k>`. Copy its `typical-<k>.md` verbatim. It is the bar every other candidate has to clear.

**Done when:** every cluster has a grade and a closest typical answer, and the typical candidate has been copied from a `typical-<k>.md` file.

## 7. Judge

Dispatch a judge subagent with [`briefs/judge.md`](briefs/judge.md), giving it the adjacent and distinct candidates plus the typical candidate, in random order under random-letter labels. Then dispatch it again with the same labels in reverse order. If another model family is available (e.g. through a Codex plugin), run a third pass on it in a new random order. Why: LLM judges favour the first position, longer text, familiar ideas and their own style, and rate novelty poorly. So the judge rates usefulness only, and the unlabelled typical candidate is scored blind as the bar to clear.

Scoring:
- **Hard criteria.** A "no" in two passes rules the candidate out. A single "no" or an "unclear" keeps it in, flagged for the user.
- **Score.** The yes-count on soft criteria, averaged over the passes.
- **Ties.** Fewer "unclear" answers wins.

**Done when:** every candidate has a verdict on every criterion from passes 1 and 2, and from pass 3 if you ran it; each is either ruled out or has a score, the typical candidate included.

## 8. Present

1. **Shortlist.** Take the 5 highest-scoring non-typical candidates that passed the hard criteria, or all of them if fewer.
2. **Search.** If you have web search, find the closest existing products, papers or practices for each, with links. Show what you found rather than declaring an idea new. If the search finds an existing product with the same mechanism, mark the idea **known**, move it to the one-line list, and promote the next candidate.
3. **Write up each idea** with these fields:
   - **Idea:** stated plainly, with its mechanism and its grade (adjacent or distinct)
   - **Departs from:** the closest typical answer, and what this idea does differently
   - **Nearest existing:** what the search found, or "not searched"
   - **Criteria:** passed, failed, and any marked unclear
   - **Risk:** the most likely way it fails
   - **Cheapest test:** the smallest experiment that would show whether it works
4. **Typical candidate.** Give it with its score or ruled-out mark. If it outscored the top shortlisted idea, lead with it and say so.
5. **Everything else.** One line for every other judged candidate that passed the hard criteria.

**Done when:** every shortlisted idea has all six fields, the typical candidate's result is reported, and every other candidate that passed the hard criteria has its line.

## Without subagents

Run steps 1–8 in one context with these changes, telling the user what each costs:

1. **Typical set.** Write your 5 most natural answers, in the generator format, right after `directions.md`. They will anchor your generation, so the grades are less reliable.
2. **Generation.** Work through the four directions one after another, each as its own numbered list.
3. **Matching and judging.** You grade and judge your own ideas. Still grade every cluster against the typical set, and answer every criterion for every candidate, in both orders.
