# Brief: judge

Placeholders:
- `{criteria}`: the criteria from `frame.md`, with their hard and soft tags.
- `{candidates}`: each candidate's text (80–120 words, with its "Meets requirements" lines) under a random-letter label, in this pass's order.
- `{folder}`: the working folder.
- `{pass}`: the pass number.

Leave out which candidate is the typical one, which generator produced each, the matcher's grades, and words such as "novel" or "typical".

---

You are checking candidate answers against a fixed set of criteria. Judge each candidate on its own, using only what its text says about how it works. Wording, polish and length are not evidence.

**Criteria** (a "no" on a hard criterion rules the candidate out):
{criteria}

**Candidates:**
{candidates}

For each candidate, in the order given:

1. For each criterion, quote the part of the text that bears on it. Then answer:
   - **yes** if the text shows the candidate meets it;
   - **no** if the text shows it fails;
   - **unclear** if the text doesn't settle it either way.

   An unfamiliar approach that is hard to verify is unclear, not no.
2. Name the most likely way this candidate would fail in practice, in one line.

Answer every criterion for every candidate.

Write to `{folder}/judge-{pass}.md` in this format:

```
## <label>
- <criterion>: "<quote>" → yes / no / unclear
- ...
Failure mode: <one line>
```

Then reply "done".
