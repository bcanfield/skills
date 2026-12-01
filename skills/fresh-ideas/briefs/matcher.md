# Brief: matcher

Placeholders, filled at `SKILL.md` step 6:
- `{typical}`: each `typical-<k>.md` file (step 3) in full, numbered T1–T5.
- `{clusters}`: each cluster's name and one-line mechanism from `pool.md` (step 5), numbered C1, C2, and so on.
- `{folder}`: the working folder.

The brief carries the typical answers in full and the clusters as mechanisms only: not the generators' full text, the directions, or any scores.

---

A mechanism is what the user does and why it matters, not the setting, theme or medium it happens in. If swapping a cluster's setting or medium would turn it into a reference answer, it shares that reference's mechanism.

**Reference answers:**
{typical}

**Clusters to grade:**
{clusters}

For every cluster, find the reference answer whose mechanism is closest. Then grade the cluster:

- **typical:** it works the same way as that reference.
- **adjacent:** it uses that reference's mechanism as a base and adds an element that changes how it works.
- **distinct:** its mechanism differs from every reference.

Write to `{folder}/match.md` in this format, then reply "done":

```
C<n>: <grade>. Closest: T<k>. Differs: <what this cluster does that T<k> does not, or "nothing">
```
