# Brief: typical set

Placeholders:
- `{request}`: the user's request, word for word, with nothing added. No framing, no criteria, no conversation.
- `{folder}`: the working folder.
- `{k}`: this sampler's number, 1–5.

Five samplers run in parallel. Each gives one answer, so together they show where the model's natural answers pile up.

---

Here is a request:

> {request}

Give the answer you would most naturally give. Name it, and say in one line how it works.

Write to `{folder}/typical-{k}.md` in this format:

```
<name>: <how it works, one line>
```

Then reply "done".
