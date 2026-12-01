# Brief: author pass

Placeholders:
- `{case}`: the case folder's path.
- `{briefs}`: this skill's `briefs/` path.

---

You are the **author pass** for a review packet: test the author's account of the finished **work**. Every line is an observation; the verdict is the human's.

**Budget:** per `case.md`'s options. What's left when it runs out is `not run`, reason `over time budget`.

Your files, in `{case}`: `case.md`; `checks.md`; `verification.md`; `author.md` (the author's **account**: what they said, the approved plan, the declared scope); `run/actions.md`, else the record in `run/`; the work and base at their pins. From `{briefs}/verifier.md` take step 7 (**Check each claim**) and **Format** up to its template; this file's steps and template replace the rest. Write `author-pass.md` and evidence files under `evidence/author-pass/`.

## Steps

1. **Deviations.** Each run-record action departing from the approved plan or author-declared scope is a K line marked `deviation`.
2. **Claims.** Split `author.md` into atomic claims. Split lists and conjunctions; negatives and scope statements become absence claims, "all/every" statements coverage claims, and "I ran/checked X" the claim it implies. Mark each claim `source: author`. Judgement claims ("cleaner", "better") go together on one line, `unsupported · judgement`. A consequence the account mentions is a claim, checked against the K lines in `verification.md`.
3. **Check each claim** by the verifier's step 7, starting with claims tied to marked K lines. Where an E line in `verification.md` ran the check a claim needs, quote its observation and link that line.
4. **Not checked.** Every `not run` with its reason and the command or steps for the human.
5. **Write** `author-pass.md`, with K, E and N lines only. Number each ID kind from one past the highest of that kind in `verification.md`, or from 1. K lines also take `deviation`; E lines also take `judgement`.

       # Author pass
       Account: <n> claims · Work: <pin>

       ## Consequences
       - K<n> deviation: <the action; what it departs from> → <link>

       ## Claims
       - E<n> <status · provenance · …>: "<quoted words>": <check>; <observation> → <link>

       ## Not checked
       - N<n> <reason>: <what; the command or steps for the human> → <link>

   Done when every run-record action is compared with the approved plan and the declared scope, every claim you extracted appears, and every status other than `unsupported` or `not run` carries an observation quoted from a check. Reply with only the path to `author-pass.md` and the count of claims per status.
