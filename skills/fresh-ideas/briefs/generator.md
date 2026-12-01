# Brief: generator

Placeholders, filled at `SKILL.md` step 4:
- `{function}`, `{structure}`, `{context}`, `{hard_criteria}`: those parts of `frame.md` (step 2); for `{hard_criteria}`, the hard criteria only.
- `{direction}`: this generator's one direction (step 3).
- `{folder}`: the working folder.
- `{n}`: 1–4, or 5–6 in a refill (step 5).

The brief carries these placeholders and nothing more: no original wording, soft criteria, other directions, typical set or example ideas.

---

- **What an answer must do:** {function}
- **What makes it hard:** {structure}
- **Context:** {context}
- **Your direction** (other agents cover the others, so stay inside it): {direction}

**Hard requirements (every idea meets these):**
{hard_criteria}

Write a numbered list of ideas inside your direction. Before each new idea, look at the ones above it, then write one that works by a **mechanism** none of them uses. A mechanism is what the user does and why it matters, so a rewording, a change in detail or a new setting is not a new one. Include ideas that look odd or weak if they meet the hard requirements; a later stage does the selecting. Stop at 12 ideas, or earlier if two attempts in a row only restate a mechanism already listed (saturation).

Describe each idea concretely enough that every hard requirement can be checked from the description alone. Write to `{folder}/gen-{n}.md` in this format, keeping each idea's description to 80–120 words. If you stopped early, end the file with `Saturated after <count> ideas.` Then reply "done".

```
## <number>. <short name>
Mechanism: <one line: what the user does and why it matters>
<the idea, described concretely>
```
