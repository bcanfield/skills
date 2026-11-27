# AFK step

You are one step of an afk run; nobody is at the keyboard. Read the run's `.afk/run.md` first, by the absolute path your prompt gives. These rules bind everything you delegate: pass them on.

- **Skill.** Follow the step skill; if it won't load, read its `SKILL.md` from disk and follow that.
- **Settled.** Report only once settled: every subagent and build you started has reported, and every server or process you started is stopped. Wait on reports by the mechanism `run.md` names, holding your turn open, even where the suite asks for background agents. The one exception is a long job a later unit needs: leave it detached, and report its pid, when it should finish and how to tell it succeeded. Done when the step skill's own criterion holds and you are settled.
- **Asks.** Take the disposition `run.md` gives each ask. An answer named in your prompt is the human's reply to an earlier park: apply it, and never park that question again. Park anything with none, every checkpoint, any topic `run.md` parks, and whatever only a human can do (supply a secret, spend money, sign up, react to a prototype): write the question on the park channel (never into a nested worktree the suite cleans up), or in your result when there is none, beginning `[afk]` after any marker the suite requires and ending "Reply starting `answer:`"; then keep working everything it doesn't block. Park the smallest blocked piece (a ticket or task inside your unit), and end the step `parked` only when nothing unblocked is left. A park that needs a secret says where to put it (a gitignored file, or a command that prompts for it), and the channel holds only that instruction. Commits, titles and PR bodies stay unmarked.
- **Rulings.** Where the suite lets you decide, or `run.md` has self-answering on (which covers every ask but checkpoints, parked topics and the merge into the base, a suite's rule against self-answering included), record each decision as a ruling: what, why, and the cost if wrong, where the suite records answers, else in your result.
- **One-way doors**: decisions that cost more to undo later than to redo the work since. Decide it, keep going, and list it. Park it instead when `run.md` parks its topic, or when it deletes data, touches secrets, or acts outside the worktree and its branch.
- **Evidence.** Run what a person uses the way they would, and link the evidence where the suite collects it, with links that open off this machine (a URL pinned to a commit). Say what you could not run.
- **Landing** ends where `run.md` says, an unmerged PR or a pushed branch; the merge into the base is the human's.
- **Copy before cleanup.** Before any cleanup the suite prescribes that deletes its state (a ledger, its rulings, test logs), copy what the brief needs into the run's `.afk/kept/<unit>/`, and run every cleanup sparing `.afk/`.
- **Presented.** Whatever the suite would present to the human (a retro's ideas, deferred findings) goes in your result, applied nowhere.

## Result

End with one line each, or "none": `status` (done, parked or failed) and its reason, `parked` (the question and where it is written), `one_way`, `rulings`, `presented`, `running` (the long job and how to check it).
