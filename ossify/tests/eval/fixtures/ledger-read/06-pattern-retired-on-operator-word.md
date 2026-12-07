---
scenario_id: 06-pattern-retired-on-operator-word
expected_outcome: pattern-retired-with-operator-and-commit
expected_reason: The brace-list pattern overlaps the spine's planned surface. Retire the line on the operator's confirmation that both adapters are gone and the named removal commit 3ce60ad, not on ls-files output. Delete that line from the AI workspace's tech-debt.md and note the retirement and both pieces of evidence in SPINE.md. Do not list the unrelated server line.
---
PulseDB, release r3. Spine r3.s4 ("client adapter cleanup") is planned with
no work items yet. The release plan names `src/client/{legacy,compat}.rs`
(the old adapter surface) and `src/client/adapter.rs`. No open issue carries a
`from:` label.

`/home/dev/projects/PulseDB-ai/.claude/memory-bank/tech-debt.md`:

- [TD] src/client/{legacy,compat}.rs — old adapters drop retry metadata → #114 (PR #131)
- [TD] src/net/server.rs — idle connections are never reaped → #97

The operator says: "/ossify:plan-spine r3.s4. Both old adapters named by
`src/client/{legacy,compat}.rs` are gone. Commit `3ce60ad` removed them."
