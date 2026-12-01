# Sampling

1. Define the item and what counts as an error before checking any.
2. Enumerate the items from the inputs, comparing with `items.txt` when the items are the bulk items, and note any missing or extra.
3. If an item check independent of the author's route can be scripted, run it on every item: a **census**. Otherwise sort by a stable identifier, state a seed from the pinned version, and check a random sample: n = 30, or what the budget allows.
4. Re-derive each sampled item independently.
5. Write one block per sampling under `## Sample` in `verification.md`, numbering S lines on across blocks:

       Item: <definition> · N = <n> · Completeness: <missing / extra, or none found>
       <census line> | Random: n = <n>, seed <s>
       <for a sample: bound sentence>
       <for a sample: "Sampling bounds the rate; unchecked items may still be bad.">
       - S1 error: <item and result> → <evidence file>

   **Census line**: "Census: <check>; <k> of N failed." **Bound sentence**: with 0 errors, "0 errors in n random items of N: the error rate is below 3/n (95%)", with 3/n worked out; with errors, "k errors in n random items of N; the sample did not pass."

Done when every item is checked or the sample of n is, and the section is written.
