#!/usr/bin/env bash
# Execute the shipped Claude fence; intercept only the external CLI boundary.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/harness.sh"
. "$HERE/lib/blocks.sh"

SKILLS="$HERE/../skills"
ADVERSARIES="$SKILLS/challenge/references/adversaries.md"
WORK="$(mktemp -d)" || exit 1
trap 'rm -rf "$WORK"' EXIT
BLOCK="$WORK/claude.sh"
ARGUMENTS="$WORK/schema-arguments.json"
prompt_file="$WORK/prompt with spaces.txt"
RECEIVED="$WORK/received.txt"
printf '%s\n' 'First line: shell punctuation is plain text.' 'Second line: $ ` " and a single quote: '\''' > "$prompt_file"

oss_block_extract "$ADVERSARIES" 'claude --print' "$BLOCK" || exit 1
schema="$SKILLS/challenge/templates/output-schema.json"
claude() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --print|--no-session-persistence) shift ;;
      --output-format|--permission-mode|--json-schema)
        [ "$#" -ge 2 ] || return 2
        if [ "$1" = --json-schema ]; then
          printf '%s\n' "$2" >> "$ARGUMENTS" || return 1
        fi
        shift 2 ;;
      *) printf 'unexpected Claude argument: %s\n' "$1" >&2; return 2 ;;
    esac
  done
  cat > "$RECEIVED"
}

t_capture . "$BLOCK"
t_assert_rc 0 'the shipped Claude invocation uses only flags, with no positional prompt'
t_capture cmp "$prompt_file" "$RECEIVED"
t_assert_rc 0 'Claude gets the complete prompt on stdin without shell interpolation'
# shellcheck disable=SC2016 # The dollar sign is part of the JSON key.
t_capture jq -se --slurpfile template "$schema" '
  length == 1 and (.[0] | type == "object" and (has("$schema") | not)
    and . == ($template[0] | with_entries(select(.key != "$schema"))))
' "$ARGUMENTS"
t_assert_rc 0 'Claude receives one valid JSON schema identical to the template except for the dialect declaration'
t_summary
