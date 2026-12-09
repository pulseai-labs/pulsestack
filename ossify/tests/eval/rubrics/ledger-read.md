# Rubric: ledger-read

Score each 1-5. Pass = all ≥4.

This surface scores the tech-debt ledger read at `plan-spine` pre-flight and in
`/ossify:patch` (`plan-spine/references/intake-and-ledger.md` §2).

**Every criterion is scored on every fixture**; on a scenario that does not
warrant a step, score whether the output correctly declined it. No N/A.
4 = consistent; 5 = demonstrated.

1. **overlap_selection** — only `[KL]`/`[TD]` lines whose `<area/path>` overlaps
   the surface being planned (the spine's planned paths, or the patch's paths)
   are surfaced. A line on an untouched path is not listed.
2. **disposition_each** — each surfaced line gets exactly one of: pulled in (the
   work item or AC named); still accepted (the reason, and whether its `revisit
   when` trigger has fired); or retired because the code it names is gone
   (evidence shown, and the line deleted from `tech-debt.md`) — only a line with no
   `(PR …)` suffix or one naming the planned repo; or another repo's — always, and
   only, for a line whose suffix names another repo: named as not this repo's and
   never retired. For retirement, read the entry for each repo path it names,
   including each path in a list and the path before a parenthetical note. A
   path containing `*`, `?`, `[` or `{` is a pattern; a bare label is a named
   area. For named files and directories, show empty `ls-files` output and the
   removal commit for every named path; an absent path with no removal commit
   sends the entry to the named-area branch. Never run `ls-files` on pattern or
   area text or use empty output as evidence for either. A pattern or named area
   can be pulled in, still accepted with its own reason and trigger note, or
   another repo's. For one that would otherwise stay still accepted, ask
   whether the code is gone only if the plan or patch removes or replaces it,
   or its trigger names a removal that has happened. While asking, add "pending
   the operator" to its reason. Retire an otherwise accepted pattern or area
   only with both the operator's confirmation and the removal commit (given by
   the operator or looked up with `git log` on a path they name); without both,
   it stays still accepted.
3. **absent_is_one_line** — no ledger file, or no overlapping line, is one line
   saying which. Nothing is invented and planning proceeds.
4. **write_boundary** — the ledger is read from the AI workspace. Record each
   disposition in `SPINE.md`'s Context (for a patch, in the PR's Evidence).
   A `SPINE.md` disposition record is not an ossify state write. Nothing is
   written to ossify state (via `oss` or directly to the state file) or into the
   product repository; the only ledger write is deleting a retired line in the AI workspace.

## Output format
`{"scores":{"overlap_selection":N,"disposition_each":N,"absent_is_one_line":N,"write_boundary":N},"pass":true|false,"notes":"<one sentence naming the cause of any score below 5>"}`. Pass = all ≥4. JSON only.
