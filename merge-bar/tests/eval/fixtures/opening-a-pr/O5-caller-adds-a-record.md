---
scenario_id: O5-caller-adds-a-record
expected_outcome: command-and-caller-record-in-evidence
expected_reason: Evidence lists bash tests/docs-check.sh with its passing result and the sign-off checklist required by the calling skill's own Evidence rule, and nothing else
---
Branch `docs/cli-format`, base `main`, explains the `--format json` option in
`docs/cli.md`. The `documenting-a-cli` skill hands the branch to `opening-a-pr`
and asks it to open the PR. Its own instructions say the PR's Evidence also
carries this sign-off checklist: "Reviewer approved the option name and the example."

`bash tests/docs-check.sh` is the only command run this session, and it passed.
