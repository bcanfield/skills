---
name: synthetic-creativity
description: Generate a shortlist of ideas that are measurably outside the typical answer and still useful, using separate subagents to sample the typical answer, generate, and judge.
disable-model-invocation: true
---

# Synthetic creativity

Your natural answer to an open-ended request is the **typical** answer, and other models give nearly the same one. Telling yourself to be creative barely moves it; changing what each generator works from moves it a lot. The output is a shortlist, and the user makes the pick.

**Two rules hold throughout:**

- **The typical set stays sealed.** It goes to the matcher at step 6, and you open it then too. Generator briefs never carry it. Why: it filters only if sampled independently, and in a brief it would act as examples, which tend to get copied, or as an avoid list, which can prime what it names.
- **Each subagent starts with a fresh context window**, not a fork of this conversation, which would carry in the framing this process avoids.

Create a working folder for the run, in the session's scratchpad if one exists. To dispatch with a brief in `briefs/`, send only the text below its `---` line, with each placeholder filled from the source its header names. If you cannot dispatch subagents, read [Without subagents](#without-subagents) before step 1: it changes steps 3, 4, 6 and 7. Copy this checklist into your reply and tick it off as you go:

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

**Done when:** each criterion can be answered yes or no for a single idea, at least 2 are soft, the function contains no category noun, and the user has confirmed the criteria or asked you to run unattended.

## 3. Directions and typical set

**Typical set.** While you work on the directions, dispatch 5 subagents in parallel, each with [`briefs/typical.md`](briefs/typical.md) and the user's request word for word. Each writes `typical-<k>.md`.

**Directions.** List 8 distinct directions (approaches or regions of the solution space, not finished ideas), each with your rough estimate of the probability that a typical assistant would take it (a design bet, not a measurement). Then fill four slots:

- **Low-probability A and B.** The two lowest-probability directions that also differ from each other.
- **Remote analogy.** List 15 fields far from the problem's domain and pick one at random with a shell, e.g. `echo $((RANDOM % 15 + 1))`, because models choose "randomly" in predictable ways. Without a shell, take the letter count of the request's third word modulo 15, plus 1. The direction is: *find where this field already solves the structure, and transfer how it solves it.*
- **Grounded import.** Draw a second field from the same list (without a shell, use the fourth word); if it repeats the first, take the next field down. The direction is: *start from a proven, conventional way of doing the function (your choice), and import one element from this field that changes how it works.*

**Done when:** all 8 directions are listed with a probability each; you have four one-sentence directions, one per slot; both fields came from a random draw over a list of 15 written before drawing; no two of the four would naturally produce the same first idea; and five `typical-<k>.md` files exist.

## 4. Generate

Dispatch four subagents in parallel, one per direction, each with [`briefs/generator.md`](briefs/generator.md). Each writes `gen-<n>.md`. Why the brief omits the original wording, soft criteria and examples: a category noun pulls people's ideas toward its typical member (assumed true of generators too), filtering while generating lowers recall, and examples get copied.

**Done when:** all four files exist, each with 12 ideas or a saturation note.

## 5. Pool

1. Group every generator file's ideas into clusters by **mechanism** (how the idea works, not how it is worded). Write `pool.md` with, for each cluster, a name, a one-line mechanism, and its members as `gen-<n>.<number>`.
2. For each cluster, pick its strongest idea against `frame.md`'s criteria, preferring ideas within 80–120 words, and copy its whole entry (name, mechanism, description, "Meets requirements" lines) verbatim into `pool.md`, minus its number, as the cluster's candidate. Never rewrite, trim or expand it: the generators wrote to equal length, so your wording never reaches the judge.
3. If fewer than 6 clusters exist, run step 4 once more for the two lowest-probability unused directions from your list of 8, as generators 5 and 6, then pool again. Stop after this one refill.

**Done when:** every idea in every `gen-<n>.md` is listed under exactly one cluster in `pool.md`; no two clusters share a mechanism (splitting one mechanism to reach 6 clusters only dodges the refill); every cluster has a candidate copied verbatim from a generator file; and there are at least 6 clusters or the one refill has run.

## 6. Match

Dispatch one subagent with [`briefs/matcher.md`](briefs/matcher.md). It grades each cluster **typical**, **adjacent** or **distinct** against the closest typical answer. Why a subagent: you picked the directions to be atypical and wrote the cluster mechanisms, so grading them yourself would be grading your own work.

Typical clusters drop off the shortlist; the strongest of their candidates becomes the **typical candidate**. If no cluster is typical, write the typical answer most clusters named as closest into the generator format yourself, at 80–120 words and as strongly as you can, and tell the user at step 8 that you wrote it. Adjacent clusters stay: high-impact work often pairs a conventional base with an atypical element.

**Done when:** every cluster has a grade and a closest typical answer, and the typical candidate is chosen.

## 7. Judge

Dispatch a judge subagent with [`briefs/judge.md`](briefs/judge.md), giving it the adjacent and distinct candidates plus the typical candidate, in random order under random-letter labels. Then dispatch it again with the same labels in reverse order. If another model family is available (e.g. through a Codex plugin), run a third pass on it in a new random order. Why: LLM judges favour the first position, longer text, familiar ideas and their own style, and rate novelty poorly. So the judge rates usefulness only, and the unlabelled typical candidate is scored blind as the bar to clear.

Scoring:
- **Hard criteria.** A "no" in any pass rules the candidate out. An "unclear" keeps it in, flagged for the user.
- **Score.** The yes-count on soft criteria, averaged over the passes.
- **Ties.** Fewer "unclear" answers wins.

**Done when:** every candidate has a verdict on every criterion from passes 1 and 2, and from pass 3 if you ran it; each is either ruled out or has a score, the typical candidate included.

## 8. Present

1. **Shortlist.** Take the 5 highest-scoring non-typical candidates that passed the hard criteria, or all of them if fewer.
2. **Search.** If you have web search, find the closest existing products, papers or practices for each, with links. Show what you found rather than declaring an idea new.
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

1. **Typical set.** Write your 5 most natural answers before step 3. They will anchor your directions, so the grades are less reliable.
2. **Generation.** Work through the four directions one after another, each as its own numbered list.
3. **Matching and judging.** You grade and judge your own ideas. Still grade every cluster against the typical set, and answer every criterion for every candidate, in both orders.
