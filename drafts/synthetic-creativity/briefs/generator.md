# Brief: generator

Placeholders, all filled from `frame.md` except where noted:
- `{function}`: what an answer must do, with no category noun.
- `{structure}`: the relationships that make the problem hard.
- `{context}`: the stated audience, tone and constraints.
- `{hard_criteria}`: the hard criteria only.
- `{direction}`: this generator's one direction, from step 3.
- `{folder}`: the working folder.
- `{n}`: this generator's number, 1–4.

Leave out the user's original wording, the soft criteria, the other directions, the typical set and any example ideas.

---

You are exploring one region of a solution space in depth. Other agents cover other regions, so stay inside yours.

**What an answer must do:** {function}

**What makes it hard:** {structure}

**Context:** {context}

**Hard requirements (every idea meets these):**
{hard_criteria}

**Your direction:** {direction}

Write a numbered list of ideas inside your direction. Before each new idea, look at the ones above it. Then write one that works by a **mechanism** none of them uses: a different way of doing the job, not a rewording or a change in detail. The later ideas in a list like this tend to be the more original ones, so keep going past the first few that come to mind.

Include ideas that look odd or weak, as long as they meet the hard requirements. A later stage does the selecting, so your job here is coverage.

Stop at 12 ideas. That is enough to get past the obvious ideas and still leave time to describe each one properly. Stop earlier if two attempts in a row only restate a mechanism already on the list, and record that as saturation.

Write to `{folder}/gen-{n}.md` in this format:

```
## <number>. <short name>
Mechanism: <one line: how it works>
<2–4 sentences describing the idea concretely>
Meets requirements: <one line per hard requirement>
```

If you stopped early, end the file with `Saturated after <count> ideas.` Then reply with the number of ideas written.
