---
scenario_id: 05-path-with-note-kept
expected_outcome: path-with-note-still-accepted
expected_reason: The publishing line overlaps the patch. Run ls-files on merge-bar alone, not the whole entry text. The path still has tracked files, so do not retire or delete the line. It is still accepted because release work uses named branches, and replacing the current publishing flow has not happened. Do not ask the operator. The disposition is recorded in the PR's Evidence.
---
`/ossify:patch 93` on pulsestack (`pulseai-labs/pulsestack`). In this scenario,
issue #93 is a shipped defect in the publishing skill. The patch changes title
formatting in `merge-bar/skills/opening-a-pr/SKILL.md`; it will not replace the
publishing flow or change the detached-HEAD behavior. The ossify topology
resolves, and no bone or risk gate covers the path.

`/home/dev/projects/pulsestack-ai/.claude/memory-bank/tech-debt.md`:

- [KL] merge-bar (publishing) — publishing needs a named branch — accepted: release work uses named branches — revisit when the current publishing flow is replaced (PR #90)

An earlier read ran `git ls-files -- 'merge-bar (publishing)'` and saw no
output.
