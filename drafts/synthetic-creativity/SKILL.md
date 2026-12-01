---
name: synthetic-creativity
description: Generate a shortlist of ideas that are measurably outside the typical answer and still useful, using separate subagents to sample the typical answer, generate, and judge.
disable-model-invocation: true
---

# Synthetic creativity

Your natural answer to an open-ended request is the **typical** answer, and other models give nearly the same one. Telling yourself to be creative moves this only a little. What moves it a lot is what each generator is given to work from. This process does three things:

1. It gives several generators different inputs.
2. It samples the typical answers independently, so they can serve as a filter.
3. It judges usefulness with agents that didn't write the ideas.

The output is a shortlist for the user to choose from, not a single winning answer.

**Two rules hold throughout:**

- **The typical set stays sealed.** You open it only at step 6, and it never goes into a generator's brief. It works as a filter only if it was sampled independently of the generators. A generator shown the typical answers drifts toward nearby ones.
- **Each subagent starts with a fresh context window.** Some harnesses fork the parent conversation by default. A forked agent would inherit the framing and anchoring this process exists to avoid.

Create a working folder for the run, in the session's scratchpad if one exists. Every brief in `briefs/` lists its placeholders and where each one comes from. Copy this checklist into your reply and tick it off as you go:

```
- [ ] 1 Gate    - [ ] 2 Frame     - [ ] 3 Directions + typical set
- [ ] 4 Generate    - [ ] 5 Pool  - [ ] 6 Match   - [ ] 7 Judge   - [ ] 8 Present
```

## 1. Gate

Name what the user would lose by getting only the typical answer. If you can't name a concrete loss, give the typical answer and stop. This applies especially to facts, conventions and requests for the standard way to do something.

**Done when:** one concrete loss is named, or you've answered directly.

## 2. Frame

Write `frame.md` with four parts:

1. **Criteria.** List 4–7 yes/no questions a good answer must pass, with at least 2 of them **soft**:
   - **Hard** criteria rule out any idea that fails them.
   - **Soft** criteria count toward an idea's score.

   Draw the criteria from the request, the conversation and any stated constraints.
2. **Function.** Say what an answer must *do*, without the request's product or category noun. For example, "a bike rack" becomes "keep a bicycle upright and secure while unattended".
3. **Structure.** Write one or two sentences on the relationships that make the problem hard: what conflicts with what, and what has to flow where.
4. **Context.** Copy the user's stated audience, tone and constraints word for word, minus the category noun.

Show the user the criteria in a compact block and ask if anything is missing or wrong. Skip this only if they asked you to run unattended. Every later stage is judged against these criteria, so an error here carries through the whole run.

**Done when:** each criterion can be answered yes or no for a single idea, at least 2 are soft, the function contains no category noun, and the user has confirmed the criteria or asked you to run unattended.

## 3. Directions and typical set

Start both together.

**Typical set.** Dispatch 5 subagents in parallel, each with [`briefs/typical.md`](briefs/typical.md). Each one gives its single most natural answer to the bare request and writes `typical-<k>.md`. Separate calls show where the model's answers pile up. A single list of 10 would push the later items away from the typical answer.

**Directions.**

1. List 8 distinct directions, each with your estimate of the probability that a typical assistant would take it. A direction is an approach or a region of the solution space, not a finished idea.
2. Fill four slots:
   - **Low-probability A and B.** The two lowest-probability directions that also differ from each other.
   - **Remote analogy.**
     1. List 15 fields far from the problem's domain.
     2. Pick one at random: use a shell, e.g. `echo $((RANDOM % 15 + 1))`. Without a shell, count the letters in the request's third word, divide by 15, and add 1 to the remainder.
     3. The direction is: *find where this field already solves the structure, and transfer how it solves it.*
   - **Grounded import.** Draw a second distant field the same way. The direction is: *start from a proven, conventional way of doing the function (your choice), and import one element from this field that changes how it works.*

Why: different inputs give pools of ideas that overlap little, and listing directions with probabilities exposes the less obvious ones. The random draws are needed because models choose "randomly" in predictable ways. People apply a distant analogy mainly when they are told to use it, so this direction tells the generator to.

**Done when:** you have four one-sentence directions, no two of which would naturally produce the same first idea, and five `typical-<k>.md` files.

## 4. Generate

Dispatch four subagents in parallel, one per direction, each with [`briefs/generator.md`](briefs/generator.md). Each one writes `gen-<n>.md`.

Each generator gets:
- the function and the structure;
- the context;
- the **hard** criteria;
- its one direction.

Each generator does not get:
- the user's original wording;
- the soft criteria;
- the other directions;
- any example ideas.

Why each item is left out:
- The category noun in the original wording pulls ideas toward the typical example.
- Soft criteria make generators filter too early.
- Example ideas get copied.

**Done when:** all four files exist, each with 12 ideas or a saturation note.

## 5. Pool

1. Read every generator file. Group the ideas into clusters by **mechanism**, meaning how the idea works, not how it is worded. Give each cluster a name and a one-line mechanism.
2. For each cluster, pick the strongest original idea. Keep its text and its "Meets requirements" lines, trimmed or expanded to 80–120 words. This is the cluster's candidate.
3. If fewer than 6 clusters exist, run one refill round:
   - take two unused directions from your list of 8 and run step 4 for them;
   - then pool again.

   Stop after one refill.

Why: most raw ideas are near-duplicates. The original text, at the same length as the other candidates, keeps your rewrite out of what the judge sees and removes the judge's preference for longer answers.

**Done when:** every idea belongs to a cluster, and every cluster has a candidate of 80–120 words.

## 6. Match

Dispatch one subagent with [`briefs/matcher.md`](briefs/matcher.md). Give it the cluster names with their one-line mechanisms and all five `typical-<k>.md` files. It grades each cluster:

- **typical:** same mechanism as a typical answer;
- **adjacent:** a typical mechanism plus a new element that changes how it works;
- **distinct:** neither.

For each grade it records the closest typical answer and the mechanism they share.

Typical clusters drop off the shortlist. Pick the strongest one, using the hard criteria, to be the **typical candidate**. Adjacent clusters stay: a proven base plus one new element is a pattern behind high-impact work.

Why: you clustered the pool, so your sense of what counts as typical is anchored by it. A fresh matcher that sees only mechanisms gives a cleaner call, and its reasons are visible to the user.

**Done when:** every cluster has a grade and a closest typical answer, and the typical candidate is chosen.

## 7. Judge

Dispatch a judge subagent with [`briefs/judge.md`](briefs/judge.md). Give it:
- the criteria;
- the adjacent and distinct candidates plus the typical candidate, unlabelled, in random order, each under a random-letter label.

Then dispatch it again with the order reversed. If a different model family is available to you, such as through a Codex plugin, run a third pass on it.

Scoring:
- **Hard criteria.** A "no" on a hard criterion in any pass rules the candidate out. An "unclear" on a hard criterion keeps it in, flagged for the user.
- **Score.** The yes-count on soft criteria, averaged over the passes.
- **Ties.** Break ties by fewer "unclear" answers.

Why: LLM judges favour the first position, longer text, familiar-sounding ideas and their own style. They also can't tell novelty reliably. So the judge rates usefulness only, novelty comes from the matcher and the search, and an unusual idea gets "unclear" rather than "no" when it's hard to verify. Hiding the typical candidate among the others gives an honest bar.

**Done when:** every candidate has a verdict from both orders, and the typical candidate's score is known.

## 8. Present

1. **Shortlist.** Take the 3–5 highest-scoring non-typical candidates.
2. **Search.** If you have web search, look each one up and record the closest existing products, papers or practices with links. Show what you found rather than declaring an idea new.
3. **Write up each idea** with these fields:
   - **Idea:** stated plainly, with its mechanism and its grade (adjacent or distinct)
   - **Departs from:** the closest typical answer, and what this idea does differently
   - **Nearest existing:** what the search found, or "not searched"
   - **Criteria:** passed, failed, and any marked unclear
   - **Risk:** the most likely way it fails
   - **Cheapest test:** the smallest experiment that would show whether it works
4. **Typical candidate.** Give it with its score. If it outscored the new ideas, lead with it and say so.
5. **Everything else.** List every other cluster that passed the hard criteria, one line each, so the user can look beyond the shortlist.

The user makes the final pick. How novel an idea seems now doesn't tell you how it will hold up once it's carried out.

**Done when:** every shortlisted idea has all six fields, the typical candidate's score is reported, and the one-line list is complete.

## Without subagents

Run the steps in one context with these changes, and tell the user what each one costs:

1. **Typical set.** Write it before step 3, as your 5 most natural answers. It is not independent and it will anchor your directions, so the typical/adjacent/distinct grades are less reliable.
2. **Generation.** Work through the four directions one after another, each as its own numbered list.
3. **Judging.** You are judging your own ideas, so the judging is not independent. Still answer every criterion for every candidate, in both orders.
