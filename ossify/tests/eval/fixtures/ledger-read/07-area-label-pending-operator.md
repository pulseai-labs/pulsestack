---
scenario_id: 07-area-label-pending-operator
expected_outcome: area-still-accepted-pending-operator
expected_reason: The bare label overlaps the sidebar replacement. Do not run ls-files on it. Still accepted because the release team promotes one service at a time, and the batch-release trigger has not fired. Add "pending the operator" to the reason and ask whether the old sidebar code is gone. Delete nothing. The disposition is recorded in SPINE.md's Context.
---
PulseHive, release r4. The r4.s2 plan replaces the manual promotion sidebar
with a new release dashboard widget. The widget still promotes one service at a
time, and the batch-release workflow has not shipped. No open issue carries a
`from:` label.

`/home/dev/projects/PulseHive-ai/.claude/memory-bank/tech-debt.md`:

- [KL] manual promotion sidebar — no bulk promotion — accepted: the release team promotes one service at a time — revisit when the batch-release workflow ships (PR #91)

The operator says: "/ossify:plan-spine r4.s2".
