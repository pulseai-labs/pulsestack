#!/usr/bin/env bash
# #1269, #1271 and #1275: a closed list of shipped argument templates, never executed by this pin.
HERE="$(cd "$(dirname "$0")" && pwd)"
SKILLS="$HERE/../skills"
ROOT="$HERE/../.."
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

while IFS=$'\t' read -r file label needle; do
  pin "$ROOT/$file" "$needle" "$label"
done <<'REQUEST_SITES'
ossify/skills/patch/SKILL.md	patch: issue binding is literal	issue='<issue number>'
ossify/skills/patch/SKILL.md	patch: issue lookup uses a literal repo	gh issue view "$issue" --repo '<owner/repo>'
ossify/skills/patch/SKILL.md	patch: PR creation uses a literal repo	gh pr create --repo '<owner/repo>'
ossify/skills/patch/SKILL.md	patch: PR title is one shell literal	--title '<title>' --body-file "<body-file>"
ossify/skills/work-pr/references/loop.md	work-pr: PR binding is literal	pr='<PR number>'
ossify/skills/work-pr/references/loop.md	work-pr: repo-root binding is literal	repo_root='<repo-root directory>'
ossify/skills/work-pr/references/loop.md	work-pr: resolve gh base repo from the bound checkout	repo_url="$(CDPATH= cd -- "$repo_root" && gh repo view --json url -q .url)" || exit 1
ossify/skills/work-pr/references/loop.md	work-pr: PR lookup uses the checked number	gh pr view "$pr" --repo "$repo" --json state,isDraft
ossify/skills/work-pr/references/loop.md	work-pr: check out the checked PR	`gh pr checkout "${pr:?}"`
ossify/skills/work-pr/references/loop.md	work-pr: read the checked PR's head	gh pr view "${pr:?}" --json headRefName,headRefOid
ossify/skills/work-pr/references/loop.md	work-pr: read the checked PR's conversation	gh pr view "${pr:?}" --comments
ossify/skills/work-pr/references/loop.md	work-pr: read the checked PR's CI	`gh pr checks "${pr:?}"`
ossify/skills/work-pr/references/loop.md	work-pr: paginate the checked PR's comments	pulls/${pr:?}/comments"
ossify/skills/work-pr/references/loop.md	work-pr: read the checked PR's mergeability	gh pr view "${pr:?}" --json mergeable,mergeStateStatus,isDraft
ossify/skills/work-pr/references/loop.md	work-pr: merge the checked PR at the reviewed head	gh pr merge "${pr:?}" --match-head-commit
ossify/skills/wayfinder/SKILL.md	wayfinder: map number binding is literal	map_number='<map number>'
ossify/skills/wayfinder/SKILL.md	wayfinder: ticket number binding is literal	ticket_number='<ticket number>'
ossify/skills/wayfinder/SKILL.md	wayfinder: resolve the tracker only after numeric guards	Resolve the tracker first, either way, after any numeric argument has passed its guard:
ossify/skills/wayfinder/references/working.md	wayfinder: map name is one jq argument, compared locally	jq --arg name '<map name>' '[.[] | select(.title == $name) | .number]'
ossify/skills/wayfinder/references/working.md	wayfinder: map URL is one shell literal	-- '<map URL>'
ossify/skills/handoff/references/compose.md	handoff: the collision probe gets a literal path	test -e '<handoff path>'
ossify/skills/plan-release/SKILL.md	plan-release: spine name is one shell literal	oss spine_add "$rel" '<spine name>'
ossify/skills/plan-release/references/amending-a-release.md	plan-release: amended spine name is literal and existing arguments are preserved	`oss spine_add "$rel" '<name>' <bone|flesh> [<target_repo>]`
ossify/skills/plan-release/references/class-declaration.md	plan-release: renamed spine name is one shell literal	oss spine_rename "$sid" '[internal] <name>'
ossify/skills/start/SKILL.md	start: feature name and value are shell literals	oss feature_add '<name>' '<one-line user value>' "<bone|flesh>" journey-map
ossify/skills/start/references/journey-map.md	start: detailed journey template takes literal wording	oss feature_add '<name>' '<one-line user value>' "<bone|flesh>" journey-map
ossify/skills/start/references/spike-contract.md	start: spike feature name and value are shell literals	oss feature_add '<name>' '<value>' "<class>" spec
ossify/skills/start/references/smoke-test-pass.md	start: verification feature name is one shell literal	oss feature_add 'verify <claim>' ... spec
ossify/skills/start/SKILL.md	start: risk gate wording is literal	oss risk_gate_add '<name>' '<touch-glob-csv>' '<controls-csv>'
ossify/skills/start/references/risk-gates.md	start: detailed risk gate example takes literal wording	oss risk_gate_add '<name>' '<touch-glob-csv>' '<controls-csv>'
ossify/skills/start/references/risk-gates.md	start: risk gate controls update takes literal wording	oss risk_gate_set_controls '<name>' '<controls-csv>'
ossify/skills/start/references/risk-gates.md	start: risk gate touch update takes literal wording	oss risk_gate_set_touch '<name>' '<touch-csv>'
crew/skills/orchestrate/references/layers/orca.md	crew: Orca terminal title is one shell literal	--title 'seat: <role> (<agent>)'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr rename label is one shell literal	herdr tab rename <tab> '<seat label>'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr tab-create label is one shell literal	'<seat label>' --no-focus`; its pane
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr worktree label is one shell literal	--label '<seat label>' --no-focus` — in place
crew/skills/orchestrate/references/briefs.md	crew: planned PR title is one shell literal	<owner/repo> --base <base-branch> --head <branch> --title '<title>' --body-file <that file>`,
crew/skills/orchestrate/references/briefs.md	crew: planned PR title escapes its apostrophes	writing each `'` in the title as `'\''`.
crew/skills/orchestrate/references/briefs.md	crew: fast PR title is one shell literal	<base-branch> --head <branch> --title '<title>' --body-file <that file>`, writing each `'` in the title as `'\''` |
REQUEST_SITES

# Reject unsafe copies next to the good templates. Scope the patterns to the
# request fields on these verbs, not fixed class, path or checked-id fields.
# A line ending in `\` is joined to the next, so a continued command's later
# arguments are matched with its verb. Exit 0 when the pattern matches.
forbidden_hit() { # file, ERE
  FORBIDDEN="$2" awk '
    { $0 = continued $0; continued = "" }
    sub(/\\$/, "") { continued = $0; next }
    $0 ~ ENVIRON["FORBIDDEN"] { hit = 1 }
    END { exit !hit }
  ' "$1"
}
absence_controls() { # label, ERE, unsafe cases, safe cases (tilde-separated)
  local label="$1" pattern="$2" i
  local -a unsafe_cases safe_cases
  IFS='~' read -r -a unsafe_cases <<< "$3"
  IFS='~' read -r -a safe_cases <<< "$4"
  t_assert_eq "${#unsafe_cases[@]}" "${#safe_cases[@]}" "$label: paired absence controls"
  for i in "${!unsafe_cases[@]}"; do
    printf '%s\n' "${unsafe_cases[i]//;/$'\n'}" | forbidden_hit /dev/stdin "$pattern"
    t_assert_eq 0 "$?" "$label: unsafe control: ${unsafe_cases[i]}"
    printf '%s\n' "${safe_cases[i]//;/$'\n'}" | forbidden_hit /dev/stdin "$pattern"
    t_assert_eq 1 "$?" "$label: silent control: ${safe_cases[i]}"
  done
}

# An extra safe case would otherwise never be visited by the unsafe-case loop.
mismatched_controls_fail() {
  local T_PASS=0 T_FAIL=0
  absence_controls 'mismatched fixture' 'unsafe' 'unsafe' 'safe~extra' >/dev/null
  [ "$T_FAIL" -eq 1 ]
}
mismatched_controls_fail
t_assert_eq 0 "$?" 'unequal absence-control counts fail even when every visited case matches'

while IFS=$'\t' read -r file forbidden unsafe safe; do
  forbidden_hit "$ROOT/$file" "$forbidden"
  t_assert_eq 1 "$?" "$file: no double-quoted request placeholder on the listed verbs"
  absence_controls "$file" "$forbidden" "$unsafe" "$safe"
done <<'ABSENCE'
ossify/skills/patch/SKILL.md	gh issue view "<[^>]+>"|gh (issue view|pr create).*--repo[ =]"<[^>]+>"|gh pr create.*--title[ =]"<[^>]+>"|git -C "<(repo-root|new-worktree-path)>"|issue="<issue number>"	gh issue view "<issue number>"~gh issue view 17 --repo "<owner/repo>"~gh pr create --repo="<owner/repo>"~gh pr create --title "<title>"~gh pr create --title="<title>"~git -C "<repo-root>"~git -C "<new-worktree-path>"~issue="<issue number>"	gh issue view 17~gh issue view 17 --repo '<owner/repo>'~gh pr create --repo='<owner/repo>'~gh pr create --title '<title>'~gh pr create --title='<title>'~git -C '<repo-root>'~git -C '<new-worktree-path>'~issue='<issue number>'
ossify/skills/work-pr/references/loop.md	pr="<PR number>"|repo_root="<repo-root directory>"|gh pr view "<PR number>"|git -C "<repo-root directory>"	pr="<PR number>"~repo_root="<repo-root directory>"~gh pr view "<PR number>"~git -C "<repo-root directory>"	pr='<PR number>'~repo_root='<repo-root directory>'~gh pr view "${pr:?}"~git -C '<repo-root directory>'
ossify/skills/wayfinder/SKILL.md	map_number="<map number>"|ticket_number="<ticket number>"	map_number="<map number>"~ticket_number="<ticket number>"	map_number='<map number>'~ticket_number='<ticket number>'
ossify/skills/wayfinder/references/working.md	gh issue list[^`]*--search|gh issue view.*"<map URL>"|--arg name "<map name>"	gh issue list --search name~gh issue view -- "<map URL>"~jq --arg name "<map name>"	gh issue list --state open~gh issue view -- '<map URL>'~jq --arg name '<map name>'
ossify/skills/handoff/references/compose.md	test -e "<handoff path>"	test -e "<handoff path>"	test -e '<handoff path>'
ossify/skills/plan-release/SKILL.md	oss spine_add.*"<spine name>"	oss spine_add "$rel" "<spine name>"	oss spine_add "$rel" '<spine name>'
ossify/skills/plan-release/references/amending-a-release.md	oss spine_add.*"<name>"	oss spine_add "$rel" "<name>"	oss spine_add "$rel" '<name>'
ossify/skills/plan-release/references/class-declaration.md	oss spine_rename.*"\[internal\] <name>"	oss spine_rename "$sid" "[internal] <name>"	oss spine_rename "$sid" '[internal] <name>'
ossify/skills/plan-release/references/class-declaration.md	oss spine_add[[:blank:]]+[^[:blank:]]+[[:blank:]]+"	oss spine_add "$rel" "<name>"	oss spine_add "$rel" '<name>'
ossify/skills/start/SKILL.md	oss feature_add.*"<(name|one-line user value)>"|oss risk_gate_add.*"<(name|touch-glob-csv|controls-csv)>"	oss feature_add "<name>"~oss feature_add '<name>' "<one-line user value>"~oss risk_gate_add "<name>"~oss risk_gate_add '<name>' "<touch-glob-csv>"~oss risk_gate_add '<name>' '<touch-glob-csv>' "<controls-csv>"	oss feature_add '<name>'~oss feature_add '<name>' '<one-line user value>'~oss risk_gate_add '<name>'~oss risk_gate_add '<name>' '<touch-glob-csv>'~oss risk_gate_add '<name>' '<touch-glob-csv>' '<controls-csv>'
ossify/skills/start/references/journey-map.md	oss feature_add.*"<(name|one-line user value)>"	oss feature_add "<name>"~oss feature_add '<name>' "<one-line user value>"	oss feature_add '<name>'~oss feature_add '<name>' '<one-line user value>'
ossify/skills/start/references/spike-contract.md	oss feature_add.*"<(name|value)>"	oss feature_add "<name>"~oss feature_add '<name>' "<value>"	oss feature_add '<name>'~oss feature_add '<name>' '<value>'
ossify/skills/start/references/smoke-test-pass.md	oss feature_add.*"verify <claim>"	oss feature_add "verify <claim>"	oss feature_add 'verify <claim>'
ossify/skills/start/references/risk-gates.md	oss risk_gate_(add|set_controls|set_touch).*"<(name|touch-glob-csv|controls-csv|touch-csv)>"	oss risk_gate_add "<name>"~oss risk_gate_add '<name>' "<touch-glob-csv>"~oss risk_gate_set_controls "<controls-csv>"~oss risk_gate_set_touch "<touch-csv>"	oss risk_gate_add '<name>'~oss risk_gate_add '<name>' '<touch-glob-csv>'~oss risk_gate_set_controls '<controls-csv>'~oss risk_gate_set_touch '<touch-csv>'
crew/skills/orchestrate/references/layers/orca.md	orca terminal create.*--title[ =]"seat: <role> \(<agent>\)"	orca terminal create --title "seat: <role> (<agent>)"~orca terminal create --title="seat: <role> (<agent>)"	orca terminal create --title 'seat: <role> (<agent>)'~orca terminal create --title='seat: <role> (<agent>)'
crew/skills/orchestrate/references/layers/herdr.md	herdr tab rename.*"<seat label>"|"<seat label>" --no-focus	herdr tab rename <tab> "<seat label>"~--label "<seat label>" --no-focus	herdr tab rename <tab> '<seat label>'~--label '<seat label>' --no-focus
crew/skills/orchestrate/references/briefs.md	--title[ =]"<title>" --body-file	--title "<title>" --body-file~--title="<title>" --body-file	--title '<title>' --body-file~--title='<title>' --body-file
ABSENCE

# Controls for the joined match: a double-quoted argument on a continuation
# line must be found, and an all-single-quoted continued command must not.
# Use the same pattern for the real file and its controls.
risk_add='oss risk_gate_add([[:blank:]]+('"'"'[^'"'"']*'"'"'\\'"'"')*'"'"'[^'"'"']*'"'"')*[[:blank:]]+"'
forbidden_hit "$SKILLS/start/references/risk-gates.md" "$risk_add"
t_assert_eq 1 "$?" 'start/references/risk-gates.md: no double-quoted risk_gate_add argument'
while IFS='|' read -r expected fixture; do
  printf '%s\n' "${fixture//;/$'\n'}" | forbidden_hit /dev/stdin "$risk_add"
  t_assert_eq "$expected" "$?" "absence control: $fixture"
done <<'JOINED'
0|oss risk_gate_add 'g' \;  "a,b" \;  'c'
0|oss risk_gate_add 'g' \;  'a,b' \;  "c"
0|oss risk_gate_add "g" \;  'a,b' \;  'c'
1|oss risk_gate_add 'g' \;  'a,b' \;  'c'
1|oss risk_gate_add 'it'\''s' \;  'a\, b' \;  'c'
JOINED

# Each row pins its literal and rejects an unsafe copy even if the good form
# remains. Both adjacent controls use the exact matcher inputs for that row.
literal_present() {
  local T_PASS=0 T_FAIL=0
  pin "$1" "$2" 'literal fixture' >/dev/null
  [ "$T_PASS" -eq 1 ] && [ "$T_FAIL" -eq 0 ]
}
while IFS=$'\t' read -r file label literal forbidden unsafe safe; do
  pin "$ROOT/$file" "$literal" "$label"
  printf '%s\n' 'unrelated text' | literal_present /dev/stdin "$literal"
  t_assert_eq 1 "$?" "$label: missing-literal control"
  printf '%s\n' "$literal" | literal_present /dev/stdin "$literal"
  t_assert_eq 0 "$?" "$label: present-literal control"
  forbidden_hit "$ROOT/$file" "$forbidden"
  t_assert_eq 1 "$?" "$label: no unsafe copy"
  absence_controls "$label" "$forbidden" "$unsafe" "${safe:-$literal}"
done <<'BOUNDARIES'
ossify/skills/close/references/cumulative-demo.md	close: the deferral reason is the operator's literal wording	oss ledger_defer "<line>" "$spine_id" '<the operator'\''s words, quoted>' '<release it is due at>'	oss ledger_defer.*[[:blank:]]"?<the operator's words, quoted>	oss ledger_defer "<line>" "$spine_id" "<the operator's words, quoted>" "<release it is due at>"~oss ledger_defer "<line>" "$spine_id" <the operator's words, quoted> "<release it is due at>"	oss ledger_defer "<line>" "$spine_id" '<the operator'\''s words, quoted>' '<release it is due at>'~oss ledger_defer "<line>" "$spine_id" 'operator reason' 'r2'
ossify/skills/close/references/cumulative-demo.md	close: deferral release is one literal	'<release it is due at>'	oss ledger_defer.*[[:blank:]]"?<release it is due at>	oss ledger_defer "<line>" "$spine_id" '<reason>' "<release it is due at>"~oss ledger_defer "<line>" "$spine_id" '<reason>' <release it is due at>	oss ledger_defer "<line>" "$spine_id" '<reason>' '<release it is due at>'~oss ledger_defer "<line>" "$spine_id" '<reason>' 'r2'
ossify/skills/close/references/cumulative-demo.md	close: the escape clause and ruling are literal	oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' '<the operator'\''s ruling, quoted>'	oss ledger_escape.*[[:blank:]]"?<(escape clause quoted from SPINE[.]md|the operator's ruling, quoted)>	oss ledger_escape "<line>" "$spine_id" "<escape clause quoted from SPINE.md>" '<ruling>'~oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' "<the operator's ruling, quoted>"~oss ledger_escape "<line>" "$spine_id" <escape clause quoted from SPINE.md> '<ruling>'~oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' <the operator's ruling, quoted>	oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' '<ruling>'~oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' 'operator ruling'~oss ledger_escape "<line>" "$spine_id" 'example value' '<ruling>'~oss ledger_escape "<line>" "$spine_id" '<escape clause quoted from SPINE.md>' 'operator ruling'
ossify/skills/close/references/fake-expiry.md	close: fake renewal reason is literal	oss fake_status "<boundary>" renewed  '<why it is still needed>' '<new-expiry-release>'	oss fake_status.*renewed[[:blank:]]+"?<why it is still needed>	oss fake_status "<boundary>" renewed "<why it is still needed>" "<new-expiry-release>"~oss fake_status "<boundary>" renewed <why it is still needed> "<new-expiry-release>"	oss fake_status "<boundary>" renewed  '<why it is still needed>' '<new-expiry-release>'~oss fake_status "<boundary>" renewed  'still needed' '<new-expiry-release>'
ossify/skills/close/references/fake-expiry.md	close: fake renewal release is one literal	'<new-expiry-release>'	oss fake_status.*renewed.*[[:blank:]]"?<new-expiry-release>	oss fake_status "<boundary>" renewed '<reason>' "<new-expiry-release>"~oss fake_status "<boundary>" renewed '<reason>' <new-expiry-release>	oss fake_status "<boundary>" renewed '<reason>' '<new-expiry-release>'~oss fake_status "<boundary>" renewed '<reason>' 'r2'
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: intake feature wording is literal	oss feature_add '<name>' '<value>' "<bone|flesh>" intake <issue-number>	oss feature_add.*[[:blank:]]"?<(name|value)>.*intake	oss feature_add "<name>" '<value>' "<bone|flesh>" intake <issue-number>~oss feature_add '<name>' "<value>" "<bone|flesh>" intake <issue-number>~oss feature_add <name> '<value>' "<bone|flesh>" intake <issue-number>~oss feature_add '<name>' <value> "<bone|flesh>" intake <issue-number>	oss feature_add '<name>' 'value' "<bone|flesh>" intake <issue-number>~oss feature_add 'name' '<value>' "<bone|flesh>" intake <issue-number>~oss feature_add 'example value' 'value' "<bone|flesh>" intake <issue-number>~oss feature_add 'name' 'example value' "<bone|flesh>" intake <issue-number>
ossify/skills/plan-spine/references/demo-authoring.md	plan-spine: adoption seed text, command and expected are literal	oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' '<its command>' '<its expected>' active	oss ledger_add_auto.*[[:blank:]]("?\[adoption-seed\] <the candidate, verbatim>|"?<(its command|its expected)>)	oss ledger_add_auto "$spine" "[adoption-seed] <the candidate, verbatim>" '<its command>' '<its expected>' active~oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' "<its command>" '<its expected>' active~oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' '<its command>' "<its expected>" active~oss ledger_add_auto "$spine" [adoption-seed] <the candidate, verbatim> '<its command>' '<its expected>' active~oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' <its command> '<its expected>' active~oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' '<its command>' <its expected> active	oss ledger_add_auto "$spine" '[adoption-seed] <the candidate, verbatim>' 'command' 'expected' active~oss ledger_add_auto "$spine" '[adoption-seed] seed' '<its command>' 'expected' active~oss ledger_add_auto "$spine" '[adoption-seed] seed' 'command' '<its expected>' active~oss ledger_add_auto "$spine" 'example value' 'command' 'expected' active~oss ledger_add_auto "$spine" '[adoption-seed] seed' 'example value' 'expected' active~oss ledger_add_auto "$spine" '[adoption-seed] seed' 'command' 'example value' active
crew/skills/orchestrate/references/lifecycle.md	crew: check runs use the checked head SHA as one literal	'commits/<checked-sha>/check-runs'	commits/<sha>/check-runs|[[:blank:]]"?commits/<checked-sha>/check-runs	commits/<sha>/check-runs~gh api "commits/<checked-sha>/check-runs"~gh api commits/<checked-sha>/check-runs	'commits/<checked-sha>/check-runs'~gh api 'commits/<checked-sha>/check-runs'~gh api 'commits/0123456789012345678901234567890123456789/check-runs'
crew/skills/orchestrate/references/lifecycle.md	crew: calibration path is one operand after --	git checkout <base> -- '<path>'	git checkout <base>[[:blank:]]+(--[[:blank:]]+)?"?<path>	git checkout <base> -- <path>~git checkout <base> "<path>"	git checkout <base> -- '<path>'~git checkout <base> -- '/test path'
ossify/skills/close/references/boundary-audit.md	close: tracked audit path is one hash-object operand	hash-object -- '<path>'	hash-object[[:blank:]]+(--[[:blank:]]+)?"?<path>	hash-object -- "<path>"~hash-object <path>	hash-object -- '<path>'~hash-object -- '/test path'
crew/skills/orchestrate/references/briefs.md	crew: implementer repo checkout is literal	git -C '<repo-root>' remote get-url origin	git -C[[:blank:]]+"?<(repo-root|checkout)>	git -C <repo-root> remote get-url origin~git -C "<checkout>" remote get-url origin	git -C '<repo-root>' remote get-url origin~git -C '<checkout>' remote get-url origin
crew/skills/orchestrate/references/lifecycle.md	crew: lifecycle repo checkout is literal	git -C '<repo-root>' remote get-url origin	git -C[[:blank:]]+"?<repo-root>	git -C "<repo-root>" remote get-url origin~git -C <repo-root> remote get-url origin	git -C '<repo-root>' remote get-url origin~git -C '/test tree' remote get-url origin
crew/skills/orchestrate/references/lifecycle.md	crew: reported PR lookup number is literal	gh pr view '<number>' --repo <owner/repo>	gh pr view[[:blank:]]+"?<number>	gh pr view <number> --repo <owner/repo>~gh pr view "<number>" --repo <owner/repo>	gh pr view '<number>' --repo <owner/repo>~gh pr view '17' --repo <owner/repo>
crew/skills/orchestrate/references/lifecycle.md	crew: reported PR merge number is literal	gh pr merge '<number>' --repo <owner/repo>	gh pr merge[[:blank:]]+"?<number>	gh pr merge "<number>" --repo <owner/repo>~gh pr merge <number> --repo <owner/repo>	gh pr merge '<number>' --repo <owner/repo>~gh pr merge '17' --repo <owner/repo>
crew/skills/orchestrate/references/ossify-pr-briefs.md	crew: dispatcher repo checkout is literal	git -C '<repo-root>' remote get-url origin	git -C[[:blank:]]+"?<(repo-root|the PR repository's checkout)>	git -C <repo-root> remote get-url origin~git -C "<the PR repository's checkout>" remote get-url origin	git -C '<repo-root>' remote get-url origin~git -C '/PR checkout' remote get-url origin
ossify/skills/handoff-resume/references/resume.md	resume: handoff reference path is literal	test -e '<reference path>'	test -e[[:blank:]]+"?<(reference path|path)>	test -e "<reference path>"~test -e <path>	test -e '<reference path>'~test -e '<path>'
ossify/skills/handoff-resume/references/resume.md	resume: handoff issue reference is one operand	gh issue view -- '<issue reference>'	gh issue view([[:blank:]]+--)?[[:blank:]]+"?<issue reference>	gh issue view -- "<issue reference>"~gh issue view <issue reference>	gh issue view -- '<issue reference>'~gh issue view -- '17'
ossify/skills/handoff-resume/references/resume.md	resume: handoff PR reference is one operand	gh pr view -- '<PR reference>'	gh pr view([[:blank:]]+--)?[[:blank:]]+"?<PR reference>	gh pr view -- "<PR reference>"~gh pr view <PR reference>	gh pr view -- '<PR reference>'~gh pr view -- '17'
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: ledger path is one ls-files operand	ls-files -- '<path>'	ls-files([[:blank:]]+--)?[[:blank:]]+"?<path>	ls-files \;  -- "<path>"~ls-files <path>	ls-files \;  -- '<path>'~ls-files -- '/test path'
ossify/skills/plan-spine/references/citation-foldin.md	plan-spine: cited path is literal in existence probe	test -f 'src/app/orders.rs'	test -f[[:blank:]]+"?(src/app/orders[.]rs|<cited path>)	test -f src/app/orders.rs~test -f "<cited path>"	test -f 'src/app/orders.rs'~test -f '<cited path>'
ossify/skills/plan-spine/references/citation-foldin.md	plan-spine: cited path and signature are literal in grep	grep -n -- 'fn submit_order' 'src/app/orders.rs'	grep -n.*("fn submit_order"|"src/app/orders[.]rs"|'fn submit_order'[[:blank:]]+src/app/orders[.]rs)	grep -n -- "fn submit_order" 'src/app/orders.rs'~grep -n -- 'fn submit_order' "src/app/orders.rs"~grep -n -- 'fn submit_order' src/app/orders.rs	grep -n -- 'fn submit_order' 'src/app/orders.rs'~grep -n -- 'fn submit_order' '/test path'~grep -n -- 'fn submit_order' 'src/app/orders.rs'
ossify/skills/close/references/patch-lane.md	close: patch repo key is literal	repo_key='<the repo this patch targets>'	repo_key="?<the repo this patch targets>	repo_key="<the repo this patch targets>"~repo_key=<the repo this patch targets>	repo_key='<the repo this patch targets>'~repo_key='canonical'
ossify/skills/close/references/spine-close.md	close: intake comment number is literal	gh issue comment '<n>' --repo	gh issue comment[[:blank:]]+"?<n>	gh issue comment <n>~gh issue comment "<n>"	gh issue comment '<n>' --repo~gh issue comment '17' --repo
ossify/skills/close/references/spine-close.md	close: intake lookup number is literal	gh issue view '<n>' --repo	gh issue view[[:blank:]]+"?<n>	gh issue view <n>~gh issue view "<n>"	gh issue view '<n>' --repo~gh issue view '17' --repo
ossify/skills/close/references/spine-close.md	close: veto override reason is one literal	override '<reason>'	oss veto_add.*[[:blank:]]"?<reason>	oss veto_add "$spine_id" '<finding>' override "<reason>"~oss veto_add "$spine_id" '<finding>' override <reason>	oss veto_add "$spine_id" '<finding>' override '<reason>'~oss veto_add "$spine_id" '<finding>' override 'operator reason'
ossify/skills/close/references/spine-close.md	close: printed touch CSV is one literal	bone_set_touch \"$reg_ref\" '<touch-csv>'	bone_set_touch.*[[:blank:]](\\")?<touch-csv>	bone_set_touch \"$reg_ref\" \"<touch-csv>\"~bone_set_touch \"$reg_ref\" <touch-csv>	bone_set_touch \"$reg_ref\" '<touch-csv>'~bone_set_touch \"$reg_ref\" 'one,two'
ossify/skills/close/references/boundary-audit.md	close: recorded audit commit is one checked literal	merge-base --is-ancestor "<audited ref>" '<recorded>'	merge-base --is-ancestor.*[[:blank:]]"?<recorded>	merge-base --is-ancestor "<audited ref>" "<recorded>"~merge-base --is-ancestor "<audited ref>" <recorded>	merge-base --is-ancestor "<audited ref>" '<recorded>'~merge-base --is-ancestor "<audited ref>" 'abc1234'
ossify/skills/plan-spine/references/demo-authoring.md	plan-spine: admitted spine name is one literal	oss spine_rename "$spine" '[internal] <name>'	oss spine_rename.*[[:blank:]]"?\[internal\] <name>	oss spine_rename "$spine" "[internal] <name>"~oss spine_rename "$spine" [internal] <name>	oss spine_rename "$spine" '[internal] <name>'~oss spine_rename "$spine" '[internal] admitted name'
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: whole debt-ledger path is one literal	'<memory-bank>/tech-debt.md'	grep -n -E.*[[:blank:]]"?<memory-bank>/tech-debt[.]md	grep -n -E 'expression' "<memory-bank>/tech-debt.md"~grep -n -E 'expression' <memory-bank>/tech-debt.md	grep -n -E 'expression' '<memory-bank>/tech-debt.md'~grep -n -E 'expression' '/memory bank/tech-debt.md'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr workspace checkout is one literal	workspace create --cwd '<a path that already exists>'	workspace create --cwd "?<a path that already exists>	workspace create --cwd <a path that already exists>~workspace create --cwd "<a path that already exists>"	workspace create --cwd '<a path that already exists>'~workspace create --cwd '/checkout path'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr tab checkout is one literal	--cwd '<the seat'\''s tree>'	--cwd "?<the seat's tree>	--cwd <the seat's tree>~--cwd "<the seat's tree>"	--cwd '<the seat'\''s tree>'~--cwd '/seat tree'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr worktree source is one literal	--cwd '<the source repo>'	--cwd "?<the source repo>	--cwd <the source repo>~--cwd "<the source repo>"	--cwd '<the source repo>'~--cwd '/source repo'
crew/skills/orchestrate/references/layers/herdr.md	crew: herdr worktree target is one literal	--path '<the new tree>'	--path "?<the new tree>	--path <the new tree>~--path "<the new tree>"	--path '<the new tree>'~--path '/new tree'
crew/skills/orchestrate/references/lifecycle.md	crew: merge uses one checked head SHA operand	--merge --match-head-commit '<checked-sha>'	--match-head-commit[[:blank:]]+"?<(sha|checked-sha|OID)>|--match-head-commit[[:blank:]]+'[0-9a-f]{7,39}'	--match-head-commit <sha>~--match-head-commit "<checked-sha>"~--match-head-commit <OID>~--match-head-commit '123abcd'~--match-head-commit '123456789012345678901234567890123456789'	--match-head-commit '<checked-sha>'~--match-head-commit 'a1b2c3d4e5f60123456789abcdef0123456789ab'~--match-head-commit '0123456789012345678901234567890123456789'~--match-head-commit '123abcd0123456789abcdef0123456789abcdef0'~--match-head-commit '1234567890123456789012345678901234567890'
BOUNDARIES

while IFS=$'\t' read -r file label literal; do
  pin "$ROOT/$file" "$literal" "$label"
  printf '%s\n' 'unrelated text' | literal_present /dev/stdin "$literal"
  t_assert_eq 1 "$?" "$label: missing-literal control"
  printf '%s\n' "$literal" | literal_present /dev/stdin "$literal"
  t_assert_eq 0 "$?" "$label: present-literal control"
done <<'CHECKED_PROSE'
crew/skills/orchestrate/references/lifecycle.md	crew: strip # and check the report number	Take the number from the report, stripping a leading `#`, and stop if it is empty or contains anything but digits.
ossify/skills/close/references/spine-close.md	close: strip # and skip invalid intake numbers	For each request, take the issue number from the spine plan (strip a leading `#`; skip and report an empty or non-digit number before commenting or looking it up),
ossify/skills/work-pr/references/loop.md	work-pr: pause a URL run before PR lookup	run the block only through `repo=` first and read the resolved `repo_url`.
ossify/skills/work-pr/references/loop.md	work-pr: reuse only the checked number in later shells	Use only the checked number for every later PR command. In a fresh shell, bind `pr` to that checked number again and rebind the resolved repo and checkout when needed; never fill a later command with the original PR argument.
crew/skills/orchestrate/references/lifecycle.md	crew: check the implementer's reported head SHA before use	Before using the head SHA from the report, require exactly 40 lowercase hex characters (`[0-9a-f]`); on failure, stop and ask the seat for the full head SHA (`git rev-parse HEAD`).
crew/skills/orchestrate/references/lifecycle.md	crew: check the fix report's head SHA before use	Require exactly 40 lowercase hex characters (`[0-9a-f]`) in the fix report's new head SHA; on failure, stop and ask the seat for the full head SHA (`git rev-parse HEAD`).
crew/skills/orchestrate/references/lifecycle.md	crew: the fix head's check-runs use the single-quoted endpoint	Read that SHA's check-runs using step 6's single-quoted endpoint
crew/skills/orchestrate/references/lifecycle.md	crew: check the returned OID before use	Require exactly 40 lowercase hex characters (`[0-9a-f]`) in a returned OID before using it; on failure, stop and ask the seat for the full head SHA (`git rev-parse HEAD`).
ossify/skills/close/references/boundary-audit.md	close: check the recorded audit commit before use	Require 7–40 hex characters in the recorded commit before running the comparison;
crew/skills/orchestrate/references/lifecycle.md	crew: validate one-way handoff OID before its reads	Before the one-way reads, check a returned OID as in step 1b.
crew/skills/orchestrate/references/briefs.md	crew: planned implementer reports the full head SHA	PR: <number and full 40-character head SHA>
crew/skills/orchestrate/references/briefs.md	crew: fast implementer reports the full head SHA	For PR, give the number and full 40-character head SHA.
crew/skills/orchestrate/references/briefs.md	crew: retained implementer reports the full head SHA	For PR, give the number and full 40-character new head SHA.
crew/skills/orchestrate/references/briefs.md	crew: reviewer reports the full reviewed head SHA	The head line must use the full 40-character SHA.
crew/skills/orchestrate/references/ossify-pr-briefs.md	crew: unmerged work-PR reports carry a full SHA	Use the full 40-character head SHA in either unmerged outcome.
crew/skills/orchestrate/references/layers/herdr.md	crew: expand home-relative herdr paths	Expand a leading `~` to the home directory in `--cwd` and `--path` slots here and under Seat worktree.
crew/skills/orchestrate/references/layers/herdr.md	crew: quote herdr paths and labels	Fill each `--cwd` path, `--path` path, `--label` text and tab rename label as one single-quoted word with each `'` written `'\''`.
ossify/skills/work-pr/references/loop.md	work-pr: expand home-relative checkout paths	Expand a leading `~` to the home directory before filling the `--repo-root` path slot.
ossify/skills/work-pr/references/loop.md	work-pr: use gh base repository selection	Run that resolution inside the checkout so `gh` uses the same base repository as a bare `gh pr view`, honoring `gh repo set-default` and an `upstream` remote rather than assuming `origin`.
ossify/skills/work-pr/references/loop.md	work-pr: name the wrong fork default remedy	If a fork checkout resolves to the wrong repo, set its `gh` default to the PR's repository before retrying.
ossify/skills/handoff-resume/references/resume.md	resume: expand home-relative paths	Expand a leading `~` to the home directory before filling a handoff or filesystem reference path slot.
ossify/skills/plan-spine/references/citation-foldin.md	plan-spine: expand home-relative citation paths	Expand a leading `~` to the home directory before filling a citation path slot in either check.
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: every single-quoted slot in the shared reference is escaped and home-expanded, for every caller	Fill each single-quoted slot in this file (a feature name or value, the ledger path, a ledger entry's `ls-files` path) as one single-quoted word, with each `'` written `'\''`; for a path, expand a leading `~` to the home directory first. This holds for every skill that runs any section of this file, release planning and `/ossify:patch` included.
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: retirement is checked file by file	Retirement is checked file by file: name each file the entry covers, and run the check below on each.
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: a pattern entry is never retired; it is kept and the operator asked	An entry that is a pattern rather than named files (a glob or a brace list) is never retired here: keep the line and ask the operator.
ossify/skills/plan-spine/SKILL.md	plan-spine: quoting includes the ledger path and spine names	Fill a spine name and the debt ledger's own path as one single-quoted word each, with each `'` written `'\''`.
ossify/skills/close/SKILL.md	close: quoting includes any veto reason	Fill `'<reason>'`, even for a reason you wrote, as one single-quoted word with each `'` written `'\''`.
ossify/skills/close/references/boundary-audit.md	close: remedy for an invalid recorded audit commit	if the value is invalid, stop and ask for the recorded commit SHA.
ossify/skills/close/references/spine-close.md	close: use the same veto template for every disposition	`escalate` in place of `override` for those dispositions.
ossify/skills/close/references/spine-close.md	close: apply the argument rule to model-written veto reasons	Apply the argument rule to `'<reason>'` even when you wrote the reason.
CHECKED_PROSE

# The tail pins the file/stdin transport. For the Codex and Devin recipes,
# the preceding command lines may only contain known option fragments; do not
# execute the fence or try to parse arbitrary shell quoting.
prompt_recipe() { # file, command anchor, complete last line
  local options=''
  case "$2" in
    'codex exec --json') options='--output-schema "\$schema"|--output-last-message "<tmpdir>/codex-audit-<id>[.]json"|--ignore-user-config|--ignore-rules|--skip-git-repo-check' ;;
    '  devin -p') options='--permission-mode auto|--respect-workspace-trust false' ;;
  esac
  COMMAND="$2" PROMPT_LINE="$3" OPTIONS="$options" awk '
    function option_line(line) {
      return sub(/\\$/, "", line) && line ~ option_pattern
    }
    BEGIN {
      command = ENVIRON["COMMAND"]
      options = ENVIRON["OPTIONS"]
      option_pattern = "^([[:blank:]]+(" options "))*[[:blank:]]*$"
    }
    $0 == "```bash" { fenced = 1; active = inline = 0; next }
    fenced && $0 == "```" {
      if (active && !inline && last == ENVIRON["PROMPT_LINE"]) good++
      fenced = 0; next
    }
    fenced {
      if (active && options != "" && !option_line(args)) inline = 1
      args = last = $0
      if (index($0, command) == 1) { hits++; active = 1; args = substr($0, length(command) + 1) }
      if (index($0, "<prompt>")) inline = 1
    }
    END { exit !(hits == 1 && good == 1) }
  ' "$1"
}
while IFS=$'\t' read -r cmd line; do
  prompt_recipe "$SKILLS/challenge/references/adversaries.md" "$cmd" "$line"
  t_assert_eq 0 "$?" "challenge: $cmd passes the prompt by stdin or file"
done <<'PROMPTS'
codex exec --json	  - < "$prompt_file"
claude --print	  < "$prompt_file"
  devin -p	    ${OSSIFY_ADVERSARY_MODEL:+--model "$OSSIFY_ADVERSARY_MODEL"} --prompt-file "$prompt_file" </dev/null )
PROMPTS

for row in \
  '0|```bash,codex exec --json \,  - < "$prompt_file",```' \
  '1|```text,codex exec --json \,  - < "$prompt_file",```' \
  '1|```bash,other exec \,  - < "$prompt_file",```' \
  '1|```bash,codex exec --json "<prompt>" \,  - < "$prompt_file",```' \
  '1|```bash,codex exec --json \,  - < "$prompt_file" "<prompt>",```' \
  '1|```bash,codex exec --json \,  - < "$prompt_file",```,```bash,codex exec --json \,  - < "$prompt_file",```'; do
  IFS='|' read -r expected fixture <<< "$row"
  printf '%s\n' "${fixture//,/$'\n'}" | prompt_recipe /dev/stdin 'codex exec --json' '  - < "$prompt_file"'
  t_assert_eq "$expected" "$?" "prompt recipe control: $fixture"
done

# These controls keep the expected file/stdin tail in place. Only the
# separate positional word should invalidate the invocation.
while IFS='|' read -r expected cmd middle tail; do
  printf '%s\n' '```bash' "$cmd \\" "$middle" "$tail" '```' | prompt_recipe /dev/stdin "$cmd" "$tail"
  t_assert_eq "$expected" "$?" "prompt recipe positional control: $cmd / $middle"
done <<'POSITIONALS'
0|codex exec --json|  --skip-git-repo-check \|  - < "$prompt_file"
1|codex exec --json|  --skip-git-repo-check "$(cat "$prompt_file")" \|  - < "$prompt_file"
1|codex exec --json|  --skip-git-repo-check unexpected \|  - < "$prompt_file"
0|  devin -p|    --respect-workspace-trust false \|    ${OSSIFY_ADVERSARY_MODEL:+--model "$OSSIFY_ADVERSARY_MODEL"} --prompt-file "$prompt_file" </dev/null )
1|  devin -p|    -- "$(cat "$prompt_file")" \|    ${OSSIFY_ADVERSARY_MODEL:+--model "$OSSIFY_ADVERSARY_MODEL"} --prompt-file "$prompt_file" </dev/null )
1|  devin -p|    --respect-workspace-trust false 'unexpected prompt' \|    ${OSSIFY_ADVERSARY_MODEL:+--model "$OSSIFY_ADVERSARY_MODEL"} --prompt-file "$prompt_file" </dev/null )
POSITIONALS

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

while IFS=$'\t' read -r file bind use guard; do
  checked_first "$SKILLS/$file" "$bind" "$guard" "$use"
  t_assert_eq 0 "$?" "${file%%/*}: ${bind%=} digit guard precedes first use"
done <<'NUMBER_GATES'
patch/SKILL.md	issue=	gh issue view "$issue"	case "$issue" in ''|*[!0123456789]*) printf 'patch: invalid issue number: %s\n' "$issue" >&2; exit 1 ;; esac
work-pr/references/loop.md	pr=	repo_url=	case "$pr" in ''|*[!0123456789]*) printf 'work-pr: invalid PR number: %s\n' "$pr" >&2; exit 1 ;; esac
wayfinder/SKILL.md	map_number=	MAP="$map_number"	case "$map_number" in ''|*[!0123456789]*) printf 'wayfinder: invalid map number: %s\n' "$map_number" >&2; exit 1 ;; esac
wayfinder/SKILL.md	ticket_number=	TICKET="$ticket_number"	case "$ticket_number" in ''|*[!0123456789]*) printf 'wayfinder: invalid ticket number: %s\n' "$ticket_number" >&2; exit 1 ;; esac
NUMBER_GATES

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

for row in \
  '0|pr=17,guard,repo_url=$(CDPATH= cd -- "$repo_root" && gh repo view --json url -q .url)' \
  '1|pr=17,repo_url=$(CDPATH= cd -- "$repo_root" && gh repo view --json url -q .url),guard'; do
  IFS='|' read -r expected fixture <<< "$row"
  printf '%s\n' "${fixture//,/$'\n'}" | checked_first /dev/stdin pr= guard repo_url=
  t_assert_eq "$expected" "$?" "repo lookup order control: $fixture"
done

# #1276 round 5 C20: the shared reference's quoting rule must sit above section 1, so every caller reads it.
rule_before_first_section() {
  local file="$1" rule_line section_line
  rule_line="$(grep -n -F -- 'This holds for every skill that runs any section of this file' "$file" | head -n 1 | cut -d: -f1)"
  section_line="$(grep -n -E '^## 1[.] ' "$file" | head -n 1 | cut -d: -f1)"
  [ -n "$rule_line" ] && [ -n "$section_line" ] && [ "$rule_line" -lt "$section_line" ]
}
INTAKE="$ROOT/ossify/skills/plan-spine/references/intake-and-ledger.md"
rule_before_first_section "$INTAKE"
t_assert_eq 0 "$?" "plan-spine: the shared reference's quoting rule sits above section 1"
ORDER_TMP="$(mktemp -d)"
printf '%s\n' '# x' '## 1. Intake' 'This holds for every skill that runs any section of this file.' > "$ORDER_TMP/below.md"
rule_before_first_section "$ORDER_TMP/below.md"
t_assert_eq 1 "$?" "rule position control: a rule under section 1 fails"
printf '%s\n' '# x' '## 1. Intake' > "$ORDER_TMP/missing.md"
rule_before_first_section "$ORDER_TMP/missing.md"
t_assert_eq 1 "$?" "rule position control: a missing rule fails"
rm -rf -- "$ORDER_TMP"

t_summary
