#!/usr/bin/env bash
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/harness.sh"
OSS="$HERE/../bin/oss"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/dispatcher-read.XXXXXX")"
trap 'chmod -R u+rwx "$WORK"; rm -rf "$WORK"' EXIT

command_placeholder() { # $1=command Markdown file, $2=exact placeholder line
  local f="$1"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then
    printf 'placeholder scan: %s: not a readable regular file\n' "$f"
    return 1
  fi
  awk -v expected="$2" '
    match($0, /^ ? ? ?(```+|~~~+)/) {
      run = substr($0, RSTART, RLENGTH)
      sub(/^ +/, "", run)
      rest = substr($0, RSTART + RLENGTH)
      if (!width && (substr(run, 1, 1) == "~" || rest !~ /`/)) {
        mark = substr(run, 1, 1); width = length(run)
      } else if (width && substr(run, 1, 1) == mark && length(run) >= width && rest ~ /^[[:blank:]]*$/) {
        width = 0; next
      }
    }
    index($0, "$ARGUMENTS") {
      if (width) { print FILENAME ":" FNR ": argument placeholder inside a fence"; bad = 1 }
      else if ($0 != expected || ++count > 1) {
        print FILENAME ":" FNR ": unexpected argument placeholder: " $0; bad = 1
      }
    }
    END {
      if (!count) { print FILENAME ": missing argument placeholder: " expected; bad = 1 }
      exit bad
    }
  ' "$f"
}

slot='Example: $ARGUMENTS'
printf '%s\n' '  ```bash' 'echo ordinary' '````' '~~~text' 'literal text' '~~~' '```foo`bar' "$slot" > "$WORK/plain.md"
t_capture command_placeholder "$WORK/plain.md" "$slot"
t_assert_rc 0 'control: one exact placeholder outside ordinary fences is allowed'
t_assert_eq '' "$T_OUT" 'control: a longer closer and a backtick in an info string leave the slot plain'

if [ "$(id -u)" -eq 0 ]; then
  echo 'SKIP: placeholder scan unreadable-file control (uid 0 bypasses chmod 000)'
else
  chmod 000 "$WORK/plain.md"
  t_capture command_placeholder "$WORK/plain.md" "$slot"
  chmod 600 "$WORK/plain.md"
  t_assert_rc 1 'control: placeholder scan refuses an unreadable file'
  t_assert_eq "placeholder scan: $WORK/plain.md: not a readable regular file" "$T_OUT" \
    'control: placeholder scan names the unreadable file'
fi

# Probe tokens after a non-closing info string, short closer and wrong marker,
# in an opener's info string, inside a tilde fence whose info string holds a backtick,
# and after an indented opener with no later fence line.
printf '%s\n' "$slot" '```' 'Other: $ARGUMENTS' '```text' "$slot" '```' \
  '~~~~text' '~~~' "$slot" '~~~~' '~~~' '```' "$slot" '~~~' \
  '```$ARGUMENTS' '```' '~~~x`y' "$slot" '~~~' '  ```' "$slot" > "$WORK/fenced.md"
t_capture command_placeholder "$WORK/fenced.md" "$slot"
t_assert_rc 1 'control: fenced placeholders fail even with the expected line outside'
expected="$(printf '%s\n' "$WORK/fenced.md:"{3,5,9,13,15,18,21}': argument placeholder inside a fence')"
t_assert_eq "$expected" "$T_OUT" 'control: every fenced token is reported'

printf '%s\n' 'Different: $ARGUMENTS' > "$WORK/wrong.md"
t_capture command_placeholder "$WORK/wrong.md" "$slot"
t_assert_rc 1 'control: a wrong label cannot supply the expected line'
t_assert_eq "$WORK/wrong.md:1: unexpected argument placeholder: Different: \$ARGUMENTS"$'\n'"$WORK/wrong.md: missing argument placeholder: $slot" "$T_OUT" \
  'control: wrong and missing placeholders are reported'

printf '%s\n' "$slot" "$slot" > "$WORK/duplicate.md"
t_capture command_placeholder "$WORK/duplicate.md" "$slot"
t_assert_rc 1 'control: an exact duplicate fails'
t_assert_eq "$WORK/duplicate.md:2: unexpected argument placeholder: $slot" "$T_OUT" 'control: only the duplicate is reported'

t_capture "$OSS" help
t_assert_rc 0 "oss help exits 0"
t_assert_contains "$T_OUT" "ossify" "help names the plugin"

t_capture "$OSS" definitely-not-a-command
t_assert_rc 2 "unknown subcommand exits 2"

# #495: help is complete and uses the usage error's own signature.
for row in \
  'zero_tests_guard|<runner-command>  # runner output on stdin' \
  'bone_add|<adr> <title> <touch-csv> [revisit]' \
  'state_path|' ; do
  verb="${row%%|*}"; args="${row#*|}"
  want="oss $verb${args:+ $args}"
  t_capture "$OSS" help "$verb"
  t_assert_rc 0 "help $verb succeeds without a manifest"
  t_assert_eq "$want" "$T_OUT" "help $verb prints its signature only"
  help_signature="$T_OUT"
  if [ "$verb" != state_path ]; then
    t_capture "$OSS" "$verb"
    t_assert_rc 2 "$verb with missing arguments is a usage error"
    t_assert_eq "$help_signature" "${T_OUT##*usage: }" "$verb help and usage print the same signature"
  fi
done

# Both hand-written upper-bound errors must read that same source too.
for verb in feature_add work_item_exec; do
  help_signature="$("$OSS" help "$verb")"
  t_capture "$OSS" "$verb" a b c d e extra
  t_assert_rc 2 "$verb rejects a sixth argument"
  usage="${T_OUT##*usage: }"; usage="${usage%%;*}"
  t_assert_eq "$help_signature" "$usage" "$verb upper-bound usage matches help"
done

# No-arg verbs accept extras today. Exercise their shared usage formatter without
# adding a new dispatcher rejection merely to obtain an error for this test.
t_capture bash -c 'for f in "$1"/lib/*.sh; do . "$f"; done; _oss_need_exact 0 state_path "" extra' _ "$HERE/.."
t_assert_rc 2 'zero-arg usage guard returns 2'
usage="${T_OUT##*usage: }"; usage="${usage%%;*}"
t_assert_eq "$("$OSS" help state_path)" "$usage" 'zero-arg help and usage print the same signature'

signatures="$("$OSS" help)"
verbs="$(awk '/^oss_cmd_[a-z_]+\(\)/ {s=$0; sub(/^oss_cmd_/, "", s); sub(/\(.*/, "", s); print s}' "$OSS" "$HERE"/../lib/*.sh | sort)"
for verb in $verbs; do
  t_capture "$OSS" help "$verb"
  t_assert_rc 0 "help covers $verb"
  t_assert_eq 1 "$(printf '%s\n' "$T_OUT" | awk -v v="$verb" '$1=="oss" && $2==v {n++} END {print n+0}')" "$verb has exactly one signature"
  t_assert_eq 1 "$(printf '%s\n' "$signatures" | awk -v s="  $T_OUT" '$0==s {n++} END {print n+0}')" "full help includes $verb's signature exactly once"
done
t_capture "$OSS" help definitely-not-a-command
t_assert_rc 2 'unknown help target is a usage error'
t_assert_contains "$T_OUT" 'unknown subcommand' 'unknown help target names the dispatch error'

# The reader must reject both missing and duplicate source signatures.
for fixture in duplicate_fixture missing_fixture; do
  t_capture bash -c '
    . "$1/lib/commands.sh"
    oss_cmd_duplicate_fixture() {
      _oss_need 0 duplicate_fixture "" "$@"
      _oss_need_exact 0 duplicate_fixture "[stale]" "$@"
    }
    oss_cmd_missing_fixture() { :; }
    _oss_signature "$2"
  ' _ "$HERE/.." "$fixture"
  t_assert_rc 2 "$fixture rejects an invalid signature count"
  t_assert_contains "$T_OUT" 'expected one signature' "$fixture names the signature-count error"
done

# #1222: command arguments render as data, never as part of a fenced recipe.
while IFS=$'\t' read -r file expected; do
  t_capture command_placeholder "$HERE/../../$file" "$expected"
  t_assert_rc 0 "$file renders one plain argument placeholder${T_OUT:+ -- $T_OUT}"
done <<'EOF'
crew/commands/orchestrate.md	Objective: $ARGUMENTS
ossify/commands/adopt.md	Project name: $ARGUMENTS
ossify/commands/challenge.md	Artifact path: $ARGUMENTS
ossify/commands/close.md	Close id and any flags: $ARGUMENTS
ossify/commands/doctor.md	Diagnostic surface: $ARGUMENTS
ossify/commands/plan-release.md	Release name: $ARGUMENTS
ossify/commands/plan-spine.md	Spine id: $ARGUMENTS
ossify/commands/run-spine.md	Spine id and any flags: $ARGUMENTS
ossify/commands/start.md	Project name: $ARGUMENTS
ossify/commands/work-item.md	Absolute handoff path: $ARGUMENTS
EOF

t_summary
