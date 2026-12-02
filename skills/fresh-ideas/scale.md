# Scaling up

Read this when the user wants a much larger search than one run gives. It needs subagents. Every rule in `SKILL.md` still holds unless a section below replaces it.

Rerunning the skill repeats ideas, and its runs' scores can't be compared. Instead, run **rounds** of generation into one shared pool, then sample, match and judge that pool once. Tell the user up front that each round tends to add fewer new mechanisms than the last, so past that point extra spend buys more in judging and in their own tests than in more rounds.

## Setup

Run steps 1 and 2 once. In `frame.md`, also write 2–4 **finalist criteria**: soft criteria that separate strong candidates, used only to judge finalists.

## Rounds

Each round runs step 3's directions, then steps 4 and 5, with these changes:

- **Fields** are never drawn twice in a run.
- **Directions** differ from every direction in earlier rounds.
- **Pooling** adds to the one `pool.md`. A new idea that beats its cluster's candidate replaces it. Rounds take the place of step 5's refill.

Stop when two rounds in a row each open fewer than 2 new clusters, or when the user's budget runs out.

## Typical set

After the last round's directions are written, sample 20 typical answers, across model families if you can. Sampling last keeps the typical set sealed for the whole run.

## Match

Run step 6 on the whole pool. If you split the clusters across matchers, give them all the same few anchor clusters and report any anchor that gets graded differently.

## Judge

Run step 7 in two tiers:

1. **Score** every adjacent and distinct candidate in batches of up to 15, without the finalist criteria. Put the typical candidate in every batch. Its scores across batches show how comparable they are, so report how much they vary.
2. **Finalists:** judge the top 20 and the typical candidate together on every criterion. This tier's score ranks them.

## Present

Run step 8 with a shortlist of 10. Also report each round's new-cluster count and why the run stopped.
