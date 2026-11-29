#!/usr/bin/env bash
# #1269: a closed list of shipped argument templates, never executed by this pin.
HERE="$(cd "$(dirname "$0")" && pwd)"
SKILLS="$HERE/../skills"
. "$HERE/harness.sh"
. "$HERE/lib/pin.sh"

while IFS=$'\t' read -r file label needle; do
  pin "$SKILLS/$file" "$needle" "$label"
done <<'SITES'
close/SKILL.md	close: raw id is one shell literal	id='<the id from the invocation or request>'
close/references/work-item-close.md	close: routed work-item id is one shell literal	wi='<work-item id>'
plan-spine/SKILL.md	plan-spine: raw id is one shell literal	spine='<spine-id from the invocation or request>'
run-spine/SKILL.md	run-spine: raw id is one shell literal	spine_id='<spine-id from the invocation or request>'
doctor/SKILL.md	doctor: surface is one shell literal	surface='<the requested surface token, lowercased; empty if none>'
start/SKILL.md	start: project name is one shell literal	oss init '<project-name>'
adopt/SKILL.md	adopt: project name is one shell literal	oss init '<project-name>'
work-item/references/round-orchestration.md	round: plan lookup binds the validated spine as a literal	spine_id='<spine-id>' # plan lookup
plan-release/SKILL.md	plan-release: name is one shell literal	oss release_add '<name>'
plan-release/SKILL.md	plan-release: goal is one shell literal	'<goal phrased as what a user can do at close>'
work-item/references/round-orchestration.md	round: route probe binds the validated spine as a literal	spine_id='<spine-id>' # routing probe
work-item/references/round-orchestration.md	round: fresh cut binds the validated spine as a literal	spine_id='<spine-id>' # fresh cut
work-item/references/round-orchestration.md	round: hosting repositories use the checked binding	get '[.work_items[] | select(.spine=="'"$spine_id"'" and .status != "abandoned")
work-item/references/round-orchestration.md	round: execution-evidence read uses the checked binding	get '[.work_items[] | select(.spine=="'"$spine_id"'")
work-item/references/round-orchestration.md	round: fresh cut uses the checked binding	get '.work_items[] | select(.spine=="'"$spine_id"'" and .status != "abandoned")
SITES

# Pin the no-id directive as prose before the Bash fence that binds the id.
while IFS=$'\t' read -r file bind instruction; do
  BIND="$bind" INSTRUCTION="$instruction" awk '
    fenced && /^```$/ { fenced = bash_fence = 0; next }
    !fenced && /^```/ { fenced = 1; bash_fence = ($0 == "```bash"); next }
    bash_fence && index($0, ENVIRON["BIND"]) == 1 { found = 1; exit }
    !fenced { prose = prose " " $0 }
    END {
      gsub(/[[:space:]]+/, " ", prose)
      exit !(found && index(prose, ENVIRON["INSTRUCTION"]))
    }
  ' "$SKILLS/$file"
  t_assert_eq 0 "$?" "${file%/*}: the no-id directive precedes its guard fence"
done <<'NO_IDS'
close/SKILL.md	id=	With no id, do not run this block: if the request is a change to a declared repo that belongs to no open spine or work item, route it to the patch lane as described below; otherwise, refuse in one line, list what is open using both reads in `references/routing.md` §4, ask for the id, and stop.
run-spine/SKILL.md	spine_id=	With no spine id, do not run this block: refuse rather than guess — `/run-spine <spine-id>` needs the id (`r1.s2`), and stop.
plan-spine/SKILL.md	spine=	With no id, do not run this block: list planned spines (`oss spine_list`) and ask which one (§10).
NO_IDS

# Match the complete guard on consecutive lines. The bound id may not be
# referenced on the assignment line or before the guard (comments excepted).
checked_first() { # file, binding prefix, tab-separated guard lines, first use
  BIND="$2" VAR="${2%=}" GUARD="$3" USE="$4" awk '
    BEGIN {
      n = split(ENVIRON["GUARD"], lines, "\t")
      var = ENVIRON["VAR"]
      ref = "[$](" var "|[{]" var ")([^[:alnum:]_]|$)"
    }
    $0 ~ /^[[:space:]]*#/ { next }
    index($0, ENVIRON["BIND"]) == 1 { bindings++; bind = NR }
    $0 == lines[1] { guards++; guard = NR; matched = 1 }
    guard && matched < n && NR == guard + matched && $0 == lines[matched + 1] { matched++ }
    bind && !guard && $0 ~ ref { early_use = 1 }
    index($0, ENVIRON["USE"]) == 1 && !use { use = NR }
    END {
      exit !(bindings == 1 && guards == 1 && bind < guard && matched == n && guard + n <= use && !early_use)
    }
  ' "$1"
}

while IFS=$'\t' read -r file bind use guard; do
  checked_first "$SKILLS/$file" "$bind" "$guard" "$use"
  t_assert_eq 0 "$?" "${file%/*}: correct scope guard follows assignment and precedes first use"
done <<'GATES'
close/SKILL.md	id=	scope=	parts="$(oss id_parse "$id")" || { printf 'close: %s is not an ossify id. Work item r1.s2.w3, spine r1.s2, release r1.\n' "$id" >&2; exit 1; }
plan-spine/SKILL.md	spine=	class="$(oss get	if ! parts="$(oss id_parse "$spine")" || [ "${parts%% *}" != spine ]; then	  printf 'plan-spine: %s is not an ossify spine id (expected r1.s2)\n' "$spine" >&2	  exit 1	fi
run-spine/SKILL.md	spine_id=	Now load the lane contract	if ! parts="$(oss id_parse "$spine_id")" || [ "${parts%% *}" != spine ]; then	  printf 'run-spine: %s is not an ossify spine id (expected r1.s2)\n' "$spine_id" >&2	  exit 1	fi
GATES

# Fixture controls are silent on success; each row supplies its expected guard.
for row in \
  '0|guard|id=literal,guard,use' \
  '1|guard|id=literal,guard || true,use' \
  '1|guard|id=literal,id=other,guard,use' \
  '0|guard|id=literal,echo id=other,guard,use' \
  '1|guard|id=literal,use' \
  '1|guard|id=literal,use,guard' \
  '1|guard|id=literal,use,guard,use after guard' \
  '1|guard|id=literal,guard,guard,use' \
  '1|guard|id=literal,#guard,use' \
  '1|guard|id=literal,guard' \
  '1|guard|guard,id=literal,use' \
  $'1|guard\tprintf\t  exit 1\tfi|id=literal,guard,printf,fi,use' \
  $'1|guard\tprintf\t  exit 1\tfi|id=literal,guard,printf,  :,fi,use' \
  $'1|guard\tprintf\t  exit 1\tfi|id=literal,guard,printf,  :,  exit 1,fi,use' \
  $'0|guard\tprintf\t  exit 1\tfi|id=literal,guard,printf,  exit 1,fi,use' \
  $'1|guard\tprintf\t  exit 1\tfi|id=literal,guard,printf,  exit 1 || true,fi,use' \
  $'1|guard\tuse guard-end|id=literal,guard,use guard-end' \
  '1|guard|id=literal,consume $id,guard,use' \
  '1|guard|id=literal,consume ${id},guard,use' \
  '0|guard|id=literal,# consume $id,consume $id_suffix,guard,use'; do
  IFS='|' read -r expected guard fixture <<< "$row"
  printf '%s\n' "${fixture//,/$'\n'}" | checked_first /dev/stdin id= "$guard" use
  t_assert_eq "$expected" "$?" "order control: $fixture"
done

t_summary
