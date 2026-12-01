# Brief: matcher

Placeholders:
- `{typical}`: the contents of all five `typical-<k>.md` files, numbered T1–T5.
- `{clusters}`: each cluster's name and one-line mechanism, numbered C1, C2, and so on.
- `{folder}`: the working folder.

Give the matcher mechanisms only. Leave out the generators' full text, the directions, and any scores.

---

You are comparing two lists of mechanisms. A mechanism is how something works, not what it is called or how it is described.

**Reference answers:**
{typical}

**Clusters to grade:**
{clusters}

For each cluster, find the reference answer whose mechanism is closest to it. Then grade the cluster:

- **typical:** it works the same way as that reference answer.
- **adjacent:** it uses that reference's mechanism as a base and adds an element that changes how it works.
- **distinct:** its mechanism differs from every reference answer.

Write to `{folder}/match.md` in this format:

```
C<n>: <grade>. Closest: T<k>. Shared: <the mechanism they share, or "none">. Differs: <what this cluster does that T<k> does not>
```

Grade every cluster, then reply "done".
