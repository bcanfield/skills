# Brief: matcher

Placeholders, filled at `SKILL.md` step 6:
- `{typical}`: the contents of all five `typical-<k>.md` files (step 3), numbered T1–T5.
- `{clusters}`: each cluster's name and one-line mechanism from `pool.md` (step 5), numbered C1, C2, and so on.
- `{folder}`: the working folder.

The brief carries mechanisms only: not the generators' full text, the directions, or any scores.

---

A mechanism is how something works, not what it is called or how it is described.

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
