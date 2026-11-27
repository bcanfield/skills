---
name: creativity
description: Produce ideas that aren't the answer every AI gives — names, taglines, story or product concepts, design directions, marketing angles, a fresh take on an open problem. Skip it when a correct or conventional answer is what's needed.
disable-model-invocation: true
---

# Creativity

## The problem

Millions of people ask the same few models the same kinds of questions and get back the same small set of answers. An idea that feels fresh to one person has likely been handed to thousands of others. Take the default answer and you start from an idea many others already have.

## Why it happens

1. **Models predict the likely.** A model writes one token at a time, sampling from probabilities learned from a vast body of human text. After pretraining its range is wide: it has seen the brilliant and the bizarre.
2. **Preference tuning narrows it.** RLHF (reinforcement learning from human feedback) then trains the model toward answers raters prefer, and raters favour the familiar. The model settles on a few safe answers, a narrowing called *mode collapse*; studies measure a drop in output diversity after this tuning.
3. **Every model draws from the same pool.** One model gives near-identical answers to everyone, and different models overlap heavily, likely because they share training data and tuning methods. In one study, writers using AI produced stories rated more creative but more alike than stories written without it.
4. **The model can't flag a cliché.** It has no record of what it told anyone else, and a cliché is by definition a likely thing to say, so it looks as right to the model as a fresh idea.
5. **Raising temperature doesn't fix it.** Higher temperature makes output less coherent, barely more novel. Noise isn't a new idea.

The problem is sameness, not quality. A single AI answer can be good — GPT-4 outscores most people on standard divergent-thinking tests — but everyone gets that same answer.
