#!/usr/bin/env bash
# ossify's copy of merge-bar's PR-body template (ossify 1.13.0), and the repository's own PR
# template (.github/pull_request_template.md), which is the template block itself.
#
# /ossify:patch opens a PR from ossify/skills/work-pr/references/pr-body.md where the
# merge-bar plugin is not installed, and spine close composes a spine PR's seven
# fields from the same file. The copy exists because merge-bar's own file is
# absent exactly when the fallback runs. A drifted copy ships a different merge
# bar than the one merge-bar's working-a-pr judges against - merge-bar's bar has
# already grown from three conditions to four since 0.1.0.
#
# Compare the fenced template blocks and the Evidence item under "Filling each field".
# The rest of the prose is per-copy by design. Repo-root, because a plugin suite
# cannot see its sibling tree.
#
# Usage: bash tests/test-merge-bar-template-parity.sh
# Deps:  bash 3.2+, awk, cmp.

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
THEIRS="$ROOT/merge-bar/skills/opening-a-pr/references/pr-body.md"
OURS="$ROOT/ossify/skills/work-pr/references/pr-body.md"

PASS=0
FAIL=0
pass() { PASS=$((PASS + 1)); printf '  ok  %s\n' "$1"; }
fail() { FAIL=$((FAIL + 1)); printf '  not ok  %s\n' "$1"; }

block() { awk '/^```markdown$/{f=1; next} f && /^```$/{exit} f' "$1"; }

evidence_item() {
  awk '
    /^##? / {
      if (in_fields) exit
      in_fields = ($0 == "## Filling each field")
      next
    }
    in_fields && /^- \*\*/ {
      if (in_item) exit
      in_item = ($0 ~ /^- \*\*Evidence\*\* —([[:blank:]]|$)/)
    }
    in_item {
      sub(/^[[:blank:]]+/, "")
      sub(/[[:blank:]]+$/, "")
      gsub(/[[:blank:]]+/, " ")
      if (length($0)) { printf "%s%s", sep, $0; sep = " " }
    }
    END { if (in_item) print "" }
  ' "$1"
}

evidence_same() { [[ -s "$1" ]] && cmp -s "$1" "$2"; }

printf 'merge-bar template parity\n'

for f in "$THEIRS" "$OURS"; do
  rel="${f#"$ROOT"/}"
  if [[ ! -s "$f" ]]; then fail "$rel exists and is non-empty"; else pass "$rel exists and is non-empty"; fi
done

T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
block "$THEIRS" > "$T/theirs"
block "$OURS"   > "$T/ours" 2>/dev/null || : > "$T/ours"

# Non-empty and shaped FIRST: two empty extractions are byte-identical, and the
# comparison below would certify two gutted copies as in sync.
if grep -qx '## Merge bar' "$T/theirs"; then
  pass "merge-bar's template block extracts and carries '## Merge bar'"
else
  fail "merge-bar's template block extracts and carries '## Merge bar'"
fi
if cmp -s "$T/theirs" "$T/ours"; then
  pass "ossify's template block is byte-identical to merge-bar's"
else
  fail "ossify's template block is byte-identical to merge-bar's - copy merge-bar's block into ossify/skills/work-pr/references/pr-body.md"
fi

# Compare the field instructions separately from the byte-locked template block.
EVIDENCE_RULE="- **Evidence** — what ran in this session, with its result, plus any record the calling skill's own Evidence rule adds. If nothing ran, write \`Not run — <why>\`."
printf '%s\n' "$EVIDENCE_RULE" > "$T/evidence-expected"
evidence_item "$THEIRS" > "$T/evidence-theirs"
evidence_item "$OURS" > "$T/evidence-ours"
if evidence_same "$T/evidence-expected" "$T/evidence-theirs"; then
  pass "merge-bar's Evidence item equals the expected rule"
else
  fail "merge-bar's Evidence item is missing or differs from the expected rule"
fi
if evidence_same "$T/evidence-theirs" "$T/evidence-ours"; then
  pass "ossify's Evidence item equals merge-bar's"
else
  fail "ossify's Evidence item differs from merge-bar's or an item is missing"
fi

printf '%s\n' '## Filling each field' "${EVIDENCE_RULE/this session/any session}" \
  | evidence_item - > "$T/evidence-drift"
if [[ -s "$T/evidence-drift" ]] && ! evidence_same "$T/evidence-expected" "$T/evidence-drift"; then
  pass "Evidence control: rejects a drifted item"
else
  fail "Evidence control: rejects a drifted item"
fi
printf '%s\n' "$EVIDENCE_RULE" '## Filling each field' '## Another section' "$EVIDENCE_RULE" \
  | evidence_item - > "$T/evidence-outside"
if [[ ! -s "$T/evidence-outside" ]]; then
  pass "Evidence control: ignores items outside Filling each field"
else
  fail "Evidence control: ignores items outside Filling each field"
fi
printf '%s\n' '## Filling each field' '- **Closes** — none' | evidence_item - > "$T/evidence-empty"
if [[ ! -s "$T/evidence-empty" ]] && ! evidence_same "$T/evidence-empty" "$T/evidence-empty"; then
  pass "Evidence control: two empty extractions do not compare equal"
else
  fail "Evidence control: two empty extractions do not compare equal"
fi
printf '%s\n' '## Filling each field' "${EVIDENCE_RULE%%, plus *}," \
  "  plus  ${EVIDENCE_RULE#*, plus }" '- **Closes** — none' '  This line belongs to Closes.' \
  | evidence_item - > "$T/evidence-wrapped"
if evidence_same "$T/evidence-expected" "$T/evidence-wrapped"; then
  pass "Evidence control: joins a wrapped item up to the next item"
else
  fail "Evidence control: joins a wrapped item up to the next item"
fi

# spine close hard-codes the bar's lead line, four conditions and stopping line in its fields
# check (#1056): the block cannot read pr-body.md at run time, so the copy is
# pinned here. Extracted first and shaped (six lines), so two empty
# extractions cannot compare equal.
SC="$ROOT/ossify/skills/close/references/spine-close.md"
awk '/^A finding blocks this PR only if it:$/{f=1} f{print} /^Everything else is non-blocking\.$/{if (f) exit}' "$T/theirs" > "$T/bar-theirs"
awk '/^ +[^#]* <<.BAR_EOF.$/{f=1; next} f && /^BAR_EOF$/{exit} f' "$SC" > "$T/bar-sc"
if [[ "$(wc -l < "$T/bar-theirs")" -eq 6 ]] && cmp -s "$T/bar-theirs" "$T/bar-sc"; then
  pass "spine-close.md's hard-coded bar lines equal the template's"
else
  fail "spine-close.md's hard-coded bar lines (BAR_EOF heredoc) differ from the template's bar lines - copy them from merge-bar's pr-body.md"
fi

# The repository's own PR template (repo polish, 2026-11) is the template block itself: a
# contributor's PR starts from the body merge-bar reviews against. The whole file is compared.
GH="$ROOT/.github/pull_request_template.md"
if [[ -s "$GH" ]] && cmp -s "$T/theirs" "$GH"; then
  pass ".github/pull_request_template.md is byte-identical to merge-bar's template block"
else
  fail ".github/pull_request_template.md differs from merge-bar's template block - copy the block from merge-bar/skills/opening-a-pr/references/pr-body.md"
fi

printf '\nPassed: %d  Failed: %d\n' "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
