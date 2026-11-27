# afk concerns: the fixed list every ownership map uses

Each row of a map answers, for one suite: who owns this concern — the **suite**, the **harness** (Claude Code here; facts in [harness-research.md](harness-research.md)), the **human's workflow** (their settings, tracker, notifier, branch protection), or nobody (so **afk** must) — with evidence (file and section), and the natural-language guidance afk must give a harness to adapt it ("none" when the owner already covers it).

1. **Keep going unattended**: the run continues across turns with nobody typing, and ends only on purpose.
2. **Fresh context per step**.
3. **Choose the next unit of work** from the suite's state.
4. **Progress and state**: where it lives, durable or deleted at the end.
5. **Done test**: per unit and overall.
6. **Front gate**: design or plan approval by a live human.
7. **Mid-run human gates**: questions, approvals, steps only a human can take (credentials, money, reacting to a prototype).
8. **Parking and answers**: where a question goes, how the human's answer is recognised apart from agent edits.
9. **Checkpoints**: stops the human declares in advance.
10. **Self-answering**: the agent taking the human's side of a gate.
11. **One-way doors and destructive acts**.
12. **Evidence of behaviour** linked where the human reads it.
13. **Landing**: final review, PR or branch, never an unauthorised merge.
14. **Isolation**: own branch and worktree, away from the human's checkout.
15. **Git identity** preflight.
16. **Nothing left running** after a step; long jobs a later step needs.
17. **Waiting for background work** before a headless turn ends.
18. **Budget and deadline caps**.
19. **Notifying the human**, including when the run dies.
20. **The brief** the human returns to.
21. **Environment improvement** (retro, lint rules, steering files; chief-of-staff's strategic track).
22. **Delegation discipline**: context pointers, sparse communication, rules passed on to subagents.
23. **Stuck detection**.
24. **Controls**: status, stop, answer, change a setting, resume.
