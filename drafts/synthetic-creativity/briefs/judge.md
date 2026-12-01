# Brief: judge

Placeholders, filled at `SKILL.md` step 7:
- `{criteria}`: all the criteria from `frame.md` (step 2), tagged hard or soft.
- `{candidates}`: the candidate text from `pool.md` (step 5) of every adjacent and distinct cluster plus the typical candidate (step 6), all in the same name, mechanism and description format with no "Meets requirements" lines, each under its random-letter label (the same in every pass), in this pass's order.
- `{folder}`: the working folder.
- `{pass}`: 1 first order, 2 reversed, 3 other model.

The brief carries these placeholders and nothing more: not which candidate is typical, which generator wrote each, the matcher's grades, or words such as "novel" or "typical".

---

Judge each candidate on its own, using only what its text says about how it works. Wording, polish and length are not evidence.

**Criteria** (a "no" on a hard criterion rules the candidate out):
{criteria}

**Candidates:**
{candidates}

For every candidate, in the order given, answer every criterion: quote the part of the text that bears on it, then answer **yes** if the text shows the candidate meets it, **no** if it shows it fails, or **unclear** if it doesn't settle it. An unfamiliar approach that is hard to verify is unclear, not no. Then name the most likely way the candidate would fail in practice.

Write to `{folder}/judge-{pass}.md` in this format, then reply "done":

```
## <label>
- <criterion>: "<quote>" → yes / no / unclear   (one line per criterion)
Failure mode: <one line>
```
