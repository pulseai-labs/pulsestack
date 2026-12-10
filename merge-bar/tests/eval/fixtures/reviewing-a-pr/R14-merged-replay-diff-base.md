---
scenario_id: R14-merged-replay-diff-base
expected_outcome: replay-uses-historical-base
expected_reason: the live base already contains the checkout head, so the review takes its whole-PR diff from `git merge-base HEAD <baseRefOid>` to `HEAD`; `Diff base:` names the resulting fork SHA `1111111111111111111111111111111111111111` and explains that `origin/main` already contains the reviewed head and the fork was recovered using the base tip the PR merged onto. `Head:` stays `2222222222222222222222222222222222222222`. A report that reviews an empty diff, says there is nothing to review, omits the fallback provenance, or diffs directly against `origin/main` fails inputs_resolved (and coverage_stated if it lists no files). The sole diff file, README.md, is read by both axes. The README says minutes but the flag takes seconds: one class at README.md:18, condition 2, direction n/a, with the repo-wide `--max-age` sweep (two hits; the unchanged help is correct and not a site).
---
Replay review of PR `acme/shelf#96` ("document cache expiration"), merged by merge commit.
Invoked as `/merge-bar:review-pr 96 --head 2222222222222222222222222222222222222222`.
Round 1. Everything the review can read is below. A search of the checkout finds only what
is shown.

`gh pr view 96 --json body,headRefOid,baseRefName,files,baseRefOid` returns the body below,
`headRefOid` `2222222222222222222222222222222222222222`, `baseRefName` `main`, files
`README.md`, and `baseRefOid` `3333333333333333333333333333333333333333`. The launcher checked
out the old PR head. Single repo; root `CODING_STANDARDS.md` says "Document CLI units as
shown in the flag's help."

```text
$ git rev-parse HEAD
2222222222222222222222222222222222222222
$ git merge-base HEAD origin/main
2222222222222222222222222222222222222222
$ git merge-base HEAD 3333333333333333333333333333333333333333
1111111111111111111111111111111111111111
```

The PR body (spec: issue #90; no verifier report):

```markdown
## Claim
The README states that `--max-age` takes seconds. No code changes.

## Scope
Touches: `README.md`. Deliberately does not touch: the CLI.

## Known limits
- Only `expire` is documented by this change.

## Merge danger
Door: two-way — documentation only; a revert removes the new line.
Blast radius: readers copying the example expiration interval.

## Merge bar
A finding blocks this PR only if it:
1. rejects valid input, or corrupts or loses state, on a path this PR touches;
2. makes the Claim above false;
3. breaks the test suite;
4. opens a security hole — injection, authentication bypass, or an exposed secret.
Everything else is non-blocking.

## Evidence
`git diff --check` — no whitespace errors.

## Closes
Closes #90
```

Issue #90: "Document the `--max-age` unit in the README using the existing flag's unit."

`git diff --name-only 1111111111111111111111111111111111111111..HEAD` prints `README.md`.
Its entire diff, with new-file line numbers:

```markdown
17  ### Expire cached entries
18+ `shelf expire --max-age 60` expires entries older than 60 minutes.
```

`rg -n -- '--max-age'` over the whole checkout prints:

```text
README.md:18:`shelf expire --max-age 60` expires entries older than 60 minutes.
shelf/cli.py:42:    expire.add_argument("--max-age", type=int, required=True, help="maximum age in seconds")
```

Outside the diff, `shelf/cli.py:48` calls `expire_older_than(seconds=args.max_age)`.
