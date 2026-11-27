---
name: creativity
description: Generate creative ideas that aren't the default answer every AI gives. Use whenever the output is worth more for being original or distinctive: brainstorming, naming, taglines, story or product concepts, design directions, marketing angles, or a fresh approach to an open-ended problem. Also use when the user asks for something unique, unexpected or "not generic", or says an answer felt cliché. Skip it when there's a correct or conventional answer the user needs.
disable-model-invocation: true
---

# Creativity

## The problem

When you ask AI for a creative idea, you aren't the only one asking. Millions of people bring the same kinds of questions to the same few models, and those models hand back the same small set of answers. So an idea that feels fresh to you has probably already been given to someone else. If you go with the AI's default answer, your idea may be taken before you've even used it.

## Why it happens

**1. It writes by predicting the likely.** An AI model writes one word at a time, each time picking from probabilities it learned from a huge amount of human writing. After that first round of training, its range is wide, since it has seen the brilliant and the bizarre alike.

**2. Tuning narrows it.** The model is then trained on human ratings to give the answers people like best. This step is called RLHF, short for reinforcement learning from human feedback. People tend to prefer what's familiar, so the model learns to stick to a few safe answers. Researchers call this *mode collapse*, and studies show output diversity measurably drops after this tuning.

**3. Everyone is drawing from the same small pool.** Each model gives very similar answers to everyone who asks, and different models overlap heavily too. That's likely because they're trained on much of the same text and tuned in similar ways. In one study, writers using AI produced better stories that were more alike than stories written without it.

**4. It can't warn you.** The model has no record of what it told anyone else. And because a cliché is by definition a likely thing to say, it looks just as right to the model as a fresh idea does.

**5. More randomness doesn't fix it.** Raising the "temperature" setting makes answers stranger, not more original. Noise isn't the same as a new idea.

The problem isn't quality. Any single AI answer can be good, and GPT-4 outscores most people on standard creativity tests. The problem is that everyone gets the same answer.