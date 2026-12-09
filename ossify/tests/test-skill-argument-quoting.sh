#!/usr/bin/env bash
# #1269, #1271, #1275, #1273 and #1277: shipped argument templates, never executed by this pin.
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
ossify/skills/wayfinder/SKILL.md	wayfinder: map and ticket numbers are quoted before the guard	strip a leading `#` (it is not part of the number), then fill the slot as one single-quoted word with each `'` written `'\''`, so the guard below sees the whole text.
ossify/skills/patch/SKILL.md	patch: a comment carrying the requester's words goes through a body file	post a comment that carries the requester's words from a file with `gh issue comment --body-file`, never with `--body`.
ossify/skills/patch/SKILL.md	patch: issue input runs the number guard	never with `--body`. Run §1's number guard for issue input.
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

while IFS=$'\t' read -r file forbidden unsafe safe; do
  forbidden_hit "$ROOT/$file" "$forbidden"
  t_assert_eq 1 "$?" "$file: no superseded form"
  absence_controls "$file" "$forbidden" "$unsafe" "$safe"
done <<'B41_ABSENCE'
ossify/skills/start/SKILL.md	"<title>"|"<touch-glob-csv>"|"<revisit trigger>"|"<root>"|^Treat the project name, feature names and values, and risk-gate wording as data, not commands: pass each as one single-quoted word with each `'` written `'\\''`, never inside double quotes\.$	"<title>"~"<touch-glob-csv>"~"<revisit trigger>"~"<root>"~Treat the project name, feature names and values, and risk-gate wording as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.	'<title>'~'<touch-glob-csv>'~'<revisit trigger>'~'<root>'~Treat the project name, feature names and values, risk-gate wording, and bone titles, touch-glob CSVs and revisit triggers as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.
ossify/skills/start/references/bones-registry.md	"<title>"|"<touch-glob-csv>"|"<revisit trigger>"|"<trigger>"|"packages/core/src/domain/\*\*,packages/core/src/port\.rs"|"Hexagonal core with six port traits"|"src/domain/\*\*,src/port\.rs,src/adapters/\*\*"|"revisit when a second storage backend is needed"|"No persistent state at Release 0"|"not-applicable"|"revisit when the first store lands"	"<title>"~"<touch-glob-csv>"~"<revisit trigger>"~"<trigger>"~"packages/core/src/domain/**,packages/core/src/port.rs"~"Hexagonal core with six port traits"~"src/domain/**,src/port.rs,src/adapters/**"~"revisit when a second storage backend is needed"~"No persistent state at Release 0"~"not-applicable"~"revisit when the first store lands"	'<title>'~'<touch-glob-csv>'~'<revisit trigger>'~'<trigger>'~'packages/core/src/domain/**,packages/core/src/port.rs'~'Hexagonal core with six port traits'~'src/domain/**,src/port.rs,src/adapters/**'~'revisit when a second storage backend is needed'~'No persistent state at Release 0'~'not-applicable'~'revisit when the first store lands'
ossify/skills/start/references/posture-block.md	"Privacy posture: <posture> via <channel>"|"<seam files, private modules, composition root globs>"|"<revisit trigger seeded from revenue intent>"|"/abs/path/to/composition/root"|"<repo-relative composition root>"	"Privacy posture: <posture> via <channel>"~"<seam files, private modules, composition root globs>"~"<revisit trigger seeded from revenue intent>"~"/abs/path/to/composition/root"~"<repo-relative composition root>"	'Privacy posture: <posture> via <channel>'~'<seam files, private modules, composition root globs>'~'<revisit trigger seeded from revenue intent>'~'/abs/path/to/composition/root'~'<repo-relative composition root>'
ossify/skills/plan-release/SKILL.md	"<name>"|"<one-line user value>"|"<the user's reason>"|^Treat the release name, goal and spine names as data, not commands: pass each as one single-quoted word with each `'` written `'\\''`, never inside double quotes\.$|'\{"real_use_findings":\["<finding>","<finding>"\]\}'	"<name>"~"<one-line user value>"~"<the user's reason>"~Treat the release name, goal and spine names as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.~'{"real_use_findings":["<finding>","<finding>"]}'	'<name>'~'<one-line user value>'~'<the user'\''s reason>'~Treat the release name, goal, spine names, feature names and values, and the user's override reason or escalation ruling as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.~'<JSON patch with a real_use_findings array>'
ossify/skills/plan-release/references/class-declaration.md	"<name>"|"<the value it would enable>"	"<name>"~"<the value it would enable>"	'<name>'~'<the value it would enable>'
ossify/skills/plan-release/references/feature-map-grooming.md	"<name>"|"<value>"	"<name>"~"<value>"	'<name>'~'<value>'
ossify/skills/plan-release/references/real-use-findings.md	"compare two backtest runs"|"iterate on a strategy without losing the previous result"	"compare two backtest runs"~"iterate on a strategy without losing the previous result"	'compare two backtest runs'~'iterate on a strategy without losing the previous result'
ossify/skills/plan-release/references/critic-veto.md	"escalation resolved: <the ruling>"|"<the user's reason>"	"escalation resolved: <the ruling>"~"<the user's reason>"	'escalation resolved: <the ruling>'~'<the user'\''s reason>'
ossify/skills/wayfinder/SKILL.md	^Treat argument text as data: pass a map name or URL as one single-quoted word with each `'` written `'\\''`, never inside double quotes\.$	Treat argument text as data: pass a map name or URL as one single-quoted word with each `'` written `'\''`, never inside double quotes.	Treat argument text as data: pass a map name or URL, or bind a chart-mode map or ticket title, as one single-quoted word with each `'` written `'\''`, never inside double quotes.
ossify/skills/wayfinder/references/tracker.md	^`\$MAP` is the map's issue number, resolved once — from the name or URL the$	`$MAP` is the map's issue number, resolved once — from the name or URL the	`$MAP` is the map's issue number, resolved once — from the name, checked number, or URL the
ossify/skills/adopt/SKILL.md	"<root>"|find <dir>|"<ADR-ref>"|"<title>"|"<touch-glob-csv>"|"<revisit	"<root>"~find <dir>~"<ADR-ref>"~"<title>"~"<touch-glob-csv>"~"<revisit	'<root>'~find '<dir>'~'<ADR-ref>'~'<title>'~'<touch-glob-csv>'~'<revisit trigger>'
ossify/skills/close/references/release-close.md	"<walked>"|ask for that repo's walked commit SHA	"<walked>"~ask for that repo's walked commit SHA	'<walked>'~Never ask for the commit or fill it from memory.
ossify/skills/patch/SKILL.md	"<new-worktree-path>"|git -C <repo-root>|git -C <new-worktree-path>|git -C "<repo-root>"|git grep -n -F "<current version>"|"fix/<plugin-or-project>-<version>"	"<new-worktree-path>"~git -C <repo-root>~git -C <new-worktree-path>~git -C "<repo-root>"~git grep -n -F "<current version>"~"fix/<plugin-or-project>-<version>"	'<new-worktree-path>'~git -C '<repo-root>'~git -C '<new-worktree-path>'~git -C '<repo-root>'~git grep -n -F -- '<current version>'~'fix/<plugin-or-project>-<version>'
ossify/skills/close/references/work-item-close.md	report="<report_path from the complete return>"	report="<report_path from the complete return>"	report='<report_path from the complete return>'
ossify/skills/handoff/SKILL.md	if the derived handoff path needs a shell check, pass that path	if the derived handoff path needs a shell check, pass that path	if the derived handoff path needs a shell check, first expand the home directory
ossify/skills/plan-spine/references/citation-foldin.md	grep -n -- 'fn submit_order'	grep -n -- 'fn submit_order'	grep -n -F -- 'fn submit_order'
ossify/agents/implementer-agent.md	"<abs spec path>"|"<worktree-abs>"|"<command>"|"<expectation>"	"<abs spec path>"~"<worktree-abs>"~"<command>"~"<expectation>"	'<abs spec path>'~'<worktree-abs>'~'<command>'~'<expectation>'
ossify/skills/work-item/SKILL.md	"<abs spec path>"|"<worktree-abs>"|"<command>"|"<expectation>"	"<abs spec path>"~"<worktree-abs>"~"<command>"~"<expectation>"	'<abs spec path>'~'<worktree-abs>'~'<command>'~'<expectation>'
ossify/skills/work-item/references/pre-flight.md	"<abs spec path>"|"<worktree-abs>"	"<abs spec path>"~"<worktree-abs>"	'<abs spec path>'~'<worktree-abs>'
ossify/skills/work-item/references/handoff-contract.md	"<abs spec path>"|"<worktree-abs>"|"<command>"|"<expectation>"	"<abs spec path>"~"<worktree-abs>"~"<command>"~"<expectation>"	'<abs spec path>'~'<worktree-abs>'~'<command>'~'<expectation>'
ossify/skills/work-item/references/tdd-loop.md	"<worktree-abs>"|"pytest tests/test_slugify\.py::test_ascii_slug"|"exit 0"|"python -m tocgen sample\.md"|"output contains - \[Install\]\(#install\)"|oss zero_tests_guard "pytest tests/"	"<worktree-abs>"~"pytest tests/test_slugify.py::test_ascii_slug"~"exit 0"~"python -m tocgen sample.md"~"output contains - [Install](#install)"~oss zero_tests_guard "pytest tests/"	'<worktree-abs>'~'pytest tests/test_slugify.py::test_ascii_slug'~'exit 0'~'python -m tocgen sample.md'~'output contains - [Install](#install)'~oss zero_tests_guard 'pytest tests/'
ossify/skills/work-item/references/debugging.md	"<worktree-abs>"	"<worktree-abs>"	'<worktree-abs>'
ossify/skills/work-item/references/report-contract.md	"<abs report path>"|"<abs spec path>"	"<abs report path>"~"<abs spec path>"	'<abs report path>'~'<abs spec path>'
ossify/skills/doctor/SKILL.md	never pass the raw token to another shell template[.]$	never pass the raw token to another shell template.	never pass the raw token to another shell template. For the interop move,
ossify/skills/doctor/references/interop-check.md	"<ai_workspace\.root>"|"<path>"|"<ai_workspace\.root>/AGENTS\.md"	"<ai_workspace.root>"~"<path>"~"<ai_workspace.root>/AGENTS.md"	'<ai_workspace.root>'~'<path>'~'<ai_workspace.root>/AGENTS.md'
ossify/skills/close/SKILL.md	"<walked>"	"<walked>"	'<walked>'
ossify/skills/handoff/references/compose.md	test -e <handoff path>|test -e "<handoff path>"	test -e <handoff path>~test -e "<handoff path>"	test -e '<handoff path>'~test -e '<handoff path>'
ossify/skills/wayfinder/references/charting.md	MAP_TITLE="<map title>"|MAP_TITLE=<map title>|TICKET_TITLE="<ticket title>"|TICKET_TITLE=<ticket title>	MAP_TITLE="<map title>"~MAP_TITLE=<map title>~TICKET_TITLE="<ticket title>"~TICKET_TITLE=<ticket title>	MAP_TITLE='<map title>'~MAP_TITLE='<map title>'~TICKET_TITLE='<ticket title>'~TICKET_TITLE='<ticket title>'
ossify/skills/wayfinder/SKILL.md	with a quoted-delimiter heredoc|via `\$\(cat …\)`	Bind it with a quoted-delimiter heredoc~Bind `X` via `$(cat …)` with	never through a heredoc~Bind `X` as one single-quoted word
ossify/skills/wayfinder/references/charting.md	with a quoted-delimiter heredoc|via `\$\(cat …\)`	Bind it with a quoted-delimiter heredoc~Bind `X` via `$(cat …)` with	never through a heredoc~Bind `X` as one single-quoted word
ossify/skills/wayfinder/references/working.md	with a quoted-delimiter heredoc|via `\$\(cat …\)`	Bind it with a quoted-delimiter heredoc~Bind `X` via `$(cat …)` with	never through a heredoc~Bind `X` as one single-quoted word
ossify/skills/plan-spine/references/intake-and-ledger.md	record \*\*still accepted\*\* with the reason	For a pattern or named area, record **still accepted** with the reason "pending the operator".	When asking, record it **still accepted** with "pending the operator" added to its reason.
ossify/skills/plan-spine/references/intake-and-ledger.md	run `ls-files` on its text|[Aa]rea.*retire.*(when it prints nothing|on empty output)	For a named area, run `ls-files` on its text.~For a named area, retire the line on empty output.~For a named area, retire the line when it prints nothing.	Never run `ls-files` on pattern or area text.~For a named area, the operator's word and removal commit are required to retire the line.~For a named area, retire the line only on the operator's word and the removal commit.
ossify/skills/plan-spine/references/intake-and-ledger.md	keep the line,? and ask the operator[.]	A pattern is never retired here: keep the line and ask the operator.~A pattern is never retired here: keep the line, and ask the operator.	Keep the line still accepted.~A pattern stays: keep the line, and ask the operator whether its trigger fired.
ossify/skills/plan-spine/references/intake-and-ledger.md	only write (this|the) section makes	This is the only write this section makes.~this is the only write this section makes~That is the only write this section makes.~It is the only write the section makes.	Deleting a retired line is the only ledger write.~Record each disposition in Context.~The only ledger write, in the AI workspace, is deleting a retired line.~Never write the ledger into the product repository.
B41_ABSENCE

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
ossify/skills/plan-spine/references/citation-foldin.md	plan-spine: cited path and signature are literal in grep	grep -n -F -- 'fn submit_order' 'src/app/orders.rs'	grep -n.*("fn submit_order"|"src/app/orders[.]rs"|'fn submit_order'[[:blank:]]+src/app/orders[.]rs)	grep -n -F -- "fn submit_order" 'src/app/orders.rs'~grep -n -F -- 'fn submit_order' "src/app/orders.rs"~grep -n -F -- 'fn submit_order' src/app/orders.rs	grep -n -F -- 'fn submit_order' 'src/app/orders.rs'~grep -n -F -- 'fn submit_order' '/test path'~grep -n -F -- 'fn submit_order' 'src/app/orders.rs'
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
ossify/skills/plan-spine/references/intake-and-ledger.md	plan-spine: every single-quoted slot in the shared reference is escaped and home-expanded, for every caller	Fill each single-quoted slot in this file (a feature name or value, the ledger path, a ledger entry's `ls-files` or `git log` path) as one single-quoted word, with each `'` written `'\''`; for a path, expand a leading `~` to the home directory first. This holds for every skill that runs any section of this file, release planning and `/ossify:patch` included.
ossify/skills/plan-spine/SKILL.md	plan-spine: quoting includes the ledger path and spine names	Fill a spine name and the debt ledger's own path as one single-quoted word each, with each `'` written `'\''`.
ossify/skills/close/SKILL.md	close: quoting includes any veto reason	Fill `'<reason>'`, even for a reason you wrote, as one single-quoted word with each `'` written `'\''`.
ossify/skills/close/references/boundary-audit.md	close: remedy for an invalid recorded audit commit	if the value is invalid, stop and ask for the recorded commit SHA.
ossify/skills/close/references/spine-close.md	close: use the same veto template for every disposition	`escalate` in place of `override` for those dispositions.
ossify/skills/close/references/spine-close.md	close: apply the argument rule to model-written veto reasons	Apply the argument rule to `'<reason>'` even when you wrote the reason.
ossify/skills/start/SKILL.md	start/SKILL.md:214: corrected form	oss bone_add "<ADR-ref>" '<title>' '<touch-glob-csv>' '<revisit trigger>'
ossify/skills/start/SKILL.md	start/SKILL.md:345: corrected form	and the root is unambiguous (then `oss composition_set '<root>'`).
ossify/skills/start/SKILL.md	start: name the data-overlay seam in the argument rule	Treat the project name, feature names and values, risk-gate wording, the data-overlay seam, and bone titles, touch-glob CSVs and revisit triggers as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.
ossify/skills/start/SKILL.md	start/SKILL.md:442: local rule or binding	Expand a leading `~` to the home directory before filling a composition-root path as one single-quoted word with each `'` written `'\''`.
ossify/skills/start/references/bones-registry.md	start/references/bones-registry.md:75: corrected form	oss bone_add "<ADR-ref>" '<title>' '<touch-glob-csv>' '<revisit trigger>'
ossify/skills/start/references/bones-registry.md	bones-registry: first worked title is literal	oss bone_add "ADR-0002" 'Hexagonal core with six port traits' \
ossify/skills/start/references/bones-registry.md	bones-registry: first worked touch CSV is literal	  'src/domain/**,src/port.rs,src/adapters/**' \
ossify/skills/start/references/bones-registry.md	bones-registry: first worked revisit trigger is literal	  'revisit when a second storage backend is needed'
ossify/skills/start/references/bones-registry.md	bones-registry: second worked title is literal	oss bone_add "ADR-0005" 'No persistent state at Release 0' \
ossify/skills/start/references/bones-registry.md	bones-registry: second worked touch CSV is literal	  'not-applicable' \
ossify/skills/start/references/bones-registry.md	bones-registry: second worked revisit trigger is literal	  'revisit when the first store lands'
ossify/skills/start/references/bones-registry.md	start/references/bones-registry.md:134: corrected form	append (1.22.0, #305): `oss bone_set_title "<adr>" '<title>'` and
ossify/skills/start/references/bones-registry.md	start/references/bones-registry.md:135: corrected form	`oss bone_set_revisit "<adr>" '<trigger>'`, where an empty trigger clears it.
ossify/skills/start/references/bones-registry.md	start/references/bones-registry.md:105: corrected form	oss bone_set_touch "ADR-0002" 'packages/core/src/domain/**,packages/core/src/port.rs'
ossify/skills/start/references/bones-registry.md	start/references/bones-registry.md:5: local rule or binding	In the `start` and `adopt` bones flows, fill each bone title, touch-glob CSV or revisit trigger as one single-quoted word with each `'` written `'\''`.
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:163: corrected form	oss bone_add "<ADR-ref>" 'Privacy posture: <posture> via <channel>' \
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:164: corrected form	'<seam files, private modules, composition root globs>' \
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:165: corrected form	'<revisit trigger seeded from revenue intent>'
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:350: corrected form	oss composition_set '/abs/path/to/composition/root'   # N>1: required, absolute
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:351: corrected form	oss composition_set '<repo-relative composition root>' # exactly one repo: optional
ossify/skills/start/references/posture-block.md	posture-block: quote the data-overlay seam with the other posture slots	For `start` and `adopt`, fill the whole posture title, touch-glob CSV, revisit trigger and data-overlay seam as one single-quoted word each with each `'` written `'\''`.
ossify/skills/start/references/posture-block.md	start/references/posture-block.md:1: local rule or binding	Before filling a composition-root path, expand a leading `~` to the home directory, then quote it the same way.
ossify/skills/plan-release/SKILL.md	plan-release/SKILL.md:150: corrected form	oss feature_add '<name>' '<one-line user value>' "<bone|flesh>" real-use
ossify/skills/plan-release/references/real-use-findings.md	real-use-findings: worked feature name and value are literal	oss feature_add 'compare two backtest runs' 'iterate on a strategy without losing the previous result' flesh real-use
ossify/skills/plan-release/SKILL.md	plan-release/SKILL.md:360: corrected form	| **User explicitly overrides** an auto-bone back to flesh | `override` | `oss class_set <spine> flesh '<the user'\''s reason>'` + `oss veto_add <spine> "<finding>" override '<the user'\''s reason>'` — recorded, never silent |
ossify/skills/plan-release/SKILL.md	plan-release/SKILL.md:433: corrected form	Treat the release name, goal, spine names, feature names and values, and the user's override reason or escalation ruling as data, not commands: pass each as one single-quoted word with each `'` written `'\''`, never inside double quotes.
ossify/skills/plan-release/SKILL.md	plan-release/SKILL.md:140: corrected form	oss release_set_meta "<release-id>" '<JSON patch with a real_use_findings array>'
ossify/skills/plan-release/SKILL.md	plan-release: JSON-encode every metadata patch's string values	For every `release_set_meta` patch, JSON-encode each string value (including exit criteria, the next sketch's goal and candidates, and real-use findings), then pass the whole patch as one single-quoted word with each `'` written `'\''`.
ossify/skills/close/references/release-close.md	release-close: encode the next sketch before quoting the patch	For the `release_set_meta` patch below, JSON-encode each string value (the next sketch's goal and each candidate), then pass the whole patch as one single-quoted word with each `'` written `'\''`.
ossify/skills/plan-release/references/amending-a-release.md	amending-a-release: encode existing and new criteria before quoting the patch	for `release_set_meta`, JSON-encode each existing and new exit criterion as a string value, then pass the whole patch as one single-quoted word with each `'` written `'\''`.
ossify/skills/plan-release/references/class-declaration.md	plan-release/references/class-declaration.md:201: corrected form	oss feature_add '<name>' '<the value it would enable>' bone feature-map-return
ossify/skills/plan-release/references/feature-map-grooming.md	plan-release/references/feature-map-grooming.md:26: corrected form	oss feature_add '<name>' '<value>' "<bone|flesh>" "<source>" [<intake-issue>]
ossify/skills/plan-release/references/critic-veto.md	plan-release/references/critic-veto.md:197: corrected form	| "yes, it is a bone" | `oss class_set "<spine>" bone 'escalation resolved: <the ruling>'` | the original `escalate` record stands |
ossify/skills/plan-release/references/critic-veto.md	plan-release/references/critic-veto.md:198: corrected form	| "no, it stays flesh" | `oss class_set "<spine>" flesh '<the user'\''s reason>'` | `oss veto_add "<spine>" "<finding>" override '<the user'\''s reason>'` — §5's shape, because the user is reversing a fail-closed default |
ossify/skills/plan-release/references/critic-veto.md	plan-release/references/critic-veto.md:224: corrected form	oss veto_add  "<spine>" "<the original finding>" override '<the user'\''s reason>'
ossify/skills/plan-release/references/critic-veto.md	critic-veto: both callers quote operator wording and document text	For every skill that runs this file (`plan-release`, `plan-spine`, `close`), fill operator wording and document text (including the user's escalation ruling and override reason) as one single-quoted word per argument with each `'` written `'\''`; this rule does not cover model-written critic findings.
ossify/skills/wayfinder/SKILL.md	wayfinder: name and bind titles, bodies, resolution and entry in the argument rule	Bind the map and ticket bodies (`MAP_BODY` and `TICKET_BODY`), `RESOLUTION` and the one-line `ENTRY` as one single-quoted word each with the same escaping, newlines kept inside the quotes; never through a heredoc: inside `$(…)`, bash ends a heredoc early at a body line that starts with its delimiter, and the rest runs as commands.
ossify/skills/wayfinder/references/charting.md	wayfinder/references/charting.md:188: local rule or binding	In each create command's shell, bind `MAP_TITLE` or `TICKET_TITLE` using the operator's wording as one single-quoted word with each `'` written `'\''`, as shown below.
ossify/skills/wayfinder/references/charting.md	wayfinder/references/charting.md:195: local rule or binding	MAP_TITLE='<map title>'
ossify/skills/wayfinder/references/charting.md	wayfinder/references/charting.md:207: local rule or binding	TICKET_TITLE='<ticket title>'
ossify/skills/wayfinder/references/charting.md	wayfinder charting: bind both Markdown bodies literally	Bind `MAP_BODY` and `TICKET_BODY` in those same shells as one single-quoted word each with each `'` written `'\''`, newlines kept inside the quotes; never through a heredoc: inside `$(…)`, bash ends a heredoc early at a body line that starts with its delimiter, and the rest runs as commands.
ossify/skills/wayfinder/references/working.md	wayfinder working: bind the Markdown resolution literally	Bind `RESOLUTION` as one single-quoted word with each `'` written `'\''`, newlines kept inside the quotes; never through a heredoc: inside `$(…)`, bash ends a heredoc early at a body line that starts with its delimiter, and the rest runs as commands.
ossify/skills/wayfinder/references/working.md	wayfinder working: bind the one-line Markdown entry literally	Bind `ENTRY` as one single-quoted word with each `'` written `'\''`; keep it to one Markdown line.
ossify/skills/wayfinder/references/tracker.md	wayfinder/references/tracker.md:328: corrected form	`$MAP` is the map's issue number, resolved once — from the name, checked number, or URL the
ossify/skills/adopt/SKILL.md	adopt/SKILL.md:92: corrected form	`git -C '<root>' rev-parse --show-toplevel` (resolve symlinks on both sides).
ossify/skills/adopt/SKILL.md	adopt/SKILL.md:95: corrected form	`git -C '<root>' status --porcelain --untracked-files=all -- .`, and name the nesting
ossify/skills/adopt/SKILL.md	adopt/SKILL.md:118: corrected form	Then `find '<dir>' -mindepth 1 -maxdepth 1` per repo. Count only a directory that holds an entry:
ossify/skills/adopt/SKILL.md	adopt/SKILL.md:229: corrected form	3. Mint each: `oss bone_add '<ADR-ref>' '<title>' '<touch-glob-csv>' '<revisit trigger>'` — touch surfaces from the paths the decision actually governs,
ossify/skills/adopt/SKILL.md	adopt: quote imported ADR fields and slot classes in start's reused templates	Fill imported ADR references, titles, touch-glob CSVs and revisit triggers, feature names and values, risk-gate wording, posture titles and the data-overlay seam as one single-quoted word each with each `'` written `'\''`, including in the `start` templates and references you run.
ossify/skills/adopt/SKILL.md	adopt: expand tilde for the root, probe directory and composition root	Expand a leading `~` to the home directory before filling an AI workspace root, worktree probe directory or composition-root path as one single-quoted word with each `'` written `'\''`.
ossify/skills/close/SKILL.md	close: use only the checked commit recorded in the retrospective	Before filling release close's walked commit slot, require the retrospective to record 7–40 lowercase hex characters for that repo and single-quote only the checked value (`references/release-close.md` §8).
ossify/skills/close/SKILL.md	close: names the report path and the JSON metadata patch	tracked file paths and the work item's report path (a leading `~` expanded first) as one single-quoted word each
ossify/skills/close/SKILL.md	close: JSON-encodes a metadata patch before quoting it	JSON-encode each string value of a `release_set_meta` patch, then single-quote the whole patch the same way.
ossify/skills/close/references/release-close.md	release-close: check the recorded SHA for each repo	Before running the comparison below, require each repo's walked commit recorded in the retrospective to be 7–40 lowercase hex characters (`[0-9a-f]`).
ossify/skills/close/references/release-close.md	release-close: stop and re-walk without a valid recorded SHA	A missing or invalid recorded walked commit is no equivalence: stop the comparison and re-walk. Never ask for the commit or fill it from memory.
ossify/skills/close/references/release-close.md	close/references/release-close.md:472: corrected form	`git -C "<root>" diff --name-only --no-renames '<walked>' "<closing ref>"`), together with every
ossify/skills/patch/SKILL.md	patch: worktree creation takes the literal branch name	git -C '<repo-root>' worktree add -b 'fix/<plugin-or-project>-<version>' '<new-worktree-path>' "origin/<default-branch>"
ossify/skills/patch/SKILL.md	patch: version search takes the literal current version after the option terminator	git grep -n -F -- '<current version>'
ossify/skills/patch/SKILL.md	patch: push takes the literal branch name	git -C '<new-worktree-path>' push -u origin 'fix/<plugin-or-project>-<version>'
ossify/skills/patch/SKILL.md	patch: PR creation takes the literal branch name	gh pr create --repo '<owner/repo>' --base "<default-branch>" --head 'fix/<plugin-or-project>-<version>' --title '<title>' --body-file "<body-file>"
ossify/skills/patch/SKILL.md	patch: quote the current version and branch name	Treat argument text as data: fill each issue number, repository selector, PR title, current version and branch name as one single-quoted word with each `'` written `'\''`, never inside double quotes;
ossify/skills/patch/SKILL.md	patch/SKILL.md:208: local rule or binding	In `'<repo-root>'` and `'<new-worktree-path>'` slots, expand a leading `~` to the home directory first, then fill each as one single-quoted word with each `'` written `'\''`.
ossify/skills/close/references/work-item-close.md	close: bind the complete return's report path literally	report='<report_path from the complete return>'
ossify/skills/close/references/work-item-close.md	close: expand the report path's leading tilde before binding it	Expand a leading `~` in `report_path` to the home directory, then fill the path as one single-quoted word with each `'` written `'\''`.
ossify/skills/handoff/SKILL.md	handoff/SKILL.md:8: corrected form	Treat the topic as data, not a command: if the derived handoff path needs a shell check, expand a leading `~` to the home directory and pass that path as one single-quoted word with each `'` written `'\''`, never inside double quotes.
ossify/skills/handoff/references/compose.md	handoff/references/compose.md:70: local rule or binding	For `/ossify:handoff`'s `'<handoff path>'` check, expand a leading `~` to the home directory and fill the path as one single-quoted word with each `'` written `'\''`.
ossify/skills/plan-spine/references/citation-foldin.md	plan-spine/references/citation-foldin.md:42: corrected form	grep -n -F -- 'fn submit_order' 'src/app/orders.rs' || true  # the signature is still there
ossify/agents/implementer-agent.md	implementer-agent: spec path is literal	oss verify_acs '<abs spec path>'
ossify/agents/implementer-agent.md	implementer-agent: status worktree is literal	git -C '<worktree-abs>' status --porcelain
ossify/agents/implementer-agent.md	implementer-agent: branch probe worktree is literal	git -C '<worktree-abs>' rev-parse --abbrev-ref HEAD
ossify/agents/implementer-agent.md	implementer-agent: stage worktree is literal	git -C '<worktree-abs>' add -A
ossify/agents/implementer-agent.md	implementer-agent: RED gate transports three literal arguments	oss redgate '<worktree-abs>' '<command>' '<expectation>'
ossify/agents/implementer-agent.md	implementer-agent: paths expand tilde before literal quoting	For spec or worktree paths used in a shell command, expand a leading `~` to the home directory first and fill each as one single-quoted word with each `'` written `'\''`.
ossify/agents/implementer-agent.md	implementer-agent: execute the repository spec command as written	The test command comes from the repository's own spec and runs as written.
ossify/agents/implementer-agent.md	implementer-agent: quote transport, not command syntax	Pass the complete command and expectation to `oss redgate` or `oss verify_step` as separate single-quoted words with each `'` written `'\''`; this quotes the transport, not the command's syntax when `oss` runs it.
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:125: corrected form	oss verify_acs '<abs spec path>'      # TSV: label <tab> command <tab> expectation
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:142: corrected form	git -C '<worktree-abs>' status --porcelain      # MUST be empty
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:143: corrected form	git -C '<worktree-abs>' rev-parse --abbrev-ref HEAD   # MUST equal the declared branch
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:228: corrected form	use `git -C '<worktree-abs>' …`; other commands use
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:229: corrected form	`cd '<worktree-abs>' && <cmd>` in a single invocation (each Bash call is a fresh
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:308: corrected form	git -C '<worktree-abs>' add -A
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:313: corrected form	- **`all_staged`** — the add succeeded, `git -C '<worktree-abs>' diff --cached`
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:314: corrected form	is non-empty, **and** `git -C '<worktree-abs>' status --porcelain` shows no
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:178: corrected form	oss redgate '<worktree-abs>' '<command>' '<expectation>'
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:263: corrected form	oss verify_step '<worktree-abs>' '<command>' '<expectation>'   # 0 pass | 1 fail | 2 malformed
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:269: corrected form	`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 oss verify_step '<worktree-abs>' '<command>' '<expectation>'`.
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:402: local rule or binding	For spec, worktree or report paths used in a shell command, expand a leading `~` to the home directory first and fill each as one single-quoted word with each `'` written `'\''`.
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:175: local rule or binding	The test command comes from the repository's own spec and runs as written.
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:175: local rule or binding	Pass the complete command and expectation to `oss redgate` or `oss verify_step` as separate single-quoted words with each `'` written `'\''`; this quotes the transport, not the command's syntax when `oss` runs it.
ossify/skills/work-item/SKILL.md	work-item/SKILL.md:260: local rule or binding	Preserve each handoff verification command as written, using §4's command and expectation quoting for transport.
ossify/skills/work-item/references/pre-flight.md	work-item/references/pre-flight.md:80: corrected form	acs_rc=0; acs="$(oss verify_acs '<abs spec path>')" || acs_rc=$?
ossify/skills/work-item/references/pre-flight.md	work-item/references/pre-flight.md:115: corrected form	git -C '<worktree-abs>' status --porcelain          # MUST print nothing
ossify/skills/work-item/references/pre-flight.md	work-item/references/pre-flight.md:116: corrected form	git -C '<worktree-abs>' rev-parse --abbrev-ref HEAD # MUST equal the declared branch
ossify/skills/work-item/references/pre-flight.md	work-item/references/pre-flight.md:46: local rule or binding	Expand a leading `~` to the home directory and fill each spec or worktree path as one single-quoted word with each `'` written `'\''`.
ossify/skills/work-item/references/handoff-contract.md	work-item/references/handoff-contract.md:101: corrected form	`oss verify_acs '<abs spec path>'` against it and the whole TDD loop works the
ossify/skills/work-item/references/handoff-contract.md	work-item/references/handoff-contract.md:166: corrected form	oss verify_step '<worktree-abs>' '<command>' '<expectation>'
ossify/skills/work-item/references/handoff-contract.md	work-item/references/handoff-contract.md:186: corrected form	the worker's tool-call log. It stages with `git -C '<worktree-abs>' add -A` and
ossify/skills/work-item/references/tdd-loop.md	tdd-loop: RED pytest command and expectation are literal	oss redgate '<worktree-abs>' 'pytest tests/test_slugify.py::test_ascii_slug' 'exit 0'
ossify/skills/work-item/references/tdd-loop.md	tdd-loop: RED tocgen command and expectation are literal	oss redgate '<worktree-abs>' 'python -m tocgen sample.md' 'output contains - [Install](#install)'
ossify/skills/work-item/references/tdd-loop.md	work-item/references/tdd-loop.md:52: corrected form	cd '<worktree-abs>' && pytest tests/test_slugify.py::test_ascii_slug
ossify/skills/work-item/references/tdd-loop.md	work-item/references/tdd-loop.md:81: corrected form	cd '<worktree-abs>' && python -m tocgen sample.md | grep -F -- "- [Install](#install)"
ossify/skills/work-item/references/tdd-loop.md	tdd-loop: zero-tests guard gets literal command text	cd '<worktree-abs>' && pytest tests/ 2>&1 | oss zero_tests_guard 'pytest tests/'
ossify/skills/work-item/references/tdd-loop.md	work-item/references/tdd-loop.md:168: corrected form	`cd '<worktree-abs>' && …` in a single invocation. Your cwd is the caller's, and
ossify/skills/work-item/references/tdd-loop.md	work-item/references/tdd-loop.md:6: local rule or binding	For `work-item` and `patch`, expand a leading `~` to the home directory and fill the worktree path as one single-quoted word with each `'` written `'\''`.
ossify/skills/work-item/references/debugging.md	work-item/references/debugging.md:65: corrected form	cd '<worktree-abs>' && rc=0; pytest tests/test_orders.py::test_submit || rc=$?; echo "rc=$rc"
ossify/skills/work-item/references/debugging.md	work-item/references/debugging.md:112: corrected form	cd '<worktree-abs>' && pytest tests/test_orders.py::test_submit 2>&1 | tail -20
ossify/skills/work-item/references/debugging.md	work-item/references/debugging.md:140: corrected form	cd '<worktree-abs>' && rc=0; pytest tests/test_orders.py::test_submit_rejects_stale_id || rc=$?; echo "rc=$rc"
ossify/skills/work-item/references/debugging.md	work-item/references/debugging.md:12: local rule or binding	For `work-item` and `patch`, expand a leading `~` to the home directory and fill the worktree path as one single-quoted word with each `'` written `'\''`.
ossify/skills/work-item/references/report-contract.md	work-item/references/report-contract.md:62: corrected form	oss report_cross_check '<abs report path>' '<abs spec path>'
ossify/skills/work-item/references/report-contract.md	report-contract: name callers and quote the cross-check paths	For `work-item` and `close`, expand a leading `~` to the home directory before filling the orchestrator's report and spec paths for the cross-check; fill each as one single-quoted word with each `'` written `'\''`.
ossify/skills/doctor/SKILL.md	doctor/SKILL.md:455: corrected form	Treat the token as data: fill it as one single-quoted word with each `'` written `'\''` and compare it literally against §2's table before routing; never pass the raw token to another shell template. For the interop move, expand a leading `~` to the home directory and fill the workspace root, source path and destination path as one single-quoted word each with each `'` written `'\''`.
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:418: corrected form	- **Tracked** (`git -C '<ai_workspace.root>' ls-files --error-unmatch '<path>'`
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:419: corrected form	succeeds): `git -C '<ai_workspace.root>' mv '<path>' '<ai_workspace.root>/AGENTS.md'`.
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:424: corrected form	`mv '<path>' '<ai_workspace.root>/AGENTS.md'`.
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:430: corrected form	if git -C '<ai_workspace.root>' ls-files --error-unmatch '<path>' >/dev/null 2>&1; then
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:437: corrected form	Absolute paths throughout, and `-C '<ai_workspace.root>'` on every `git` call
ossify/skills/doctor/references/interop-check.md	doctor/references/interop-check.md:412: local rule or binding	Before filling the workspace root, source path or destination path, expand a leading `~` to the home directory and pass each as one single-quoted word with each `'` written `'\''`.
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' remote get-url origin)" --json nameWithOwner
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' remote` lists no `origin`
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' remote get-url origin)" --json url
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' remote get-url --push --all origin
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<new-worktree-path>' push -u origin
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' tag --sort=-creatordate
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' tag -a
ossify/skills/patch/SKILL.md	patch/SKILL.md: quoted operand retained	git -C '<repo-root>' push origin
ossify/skills/wayfinder/references/charting.md	wayfinder/references/charting.md: quoted operand retained	--title "$MAP_TITLE" --body-file -
ossify/skills/wayfinder/references/charting.md	wayfinder/references/charting.md: quoted operand retained	--title "$TICKET_TITLE" --parent "$MAP"
ossify/skills/work-item/SKILL.md	work-item: argument section names the command and expectation transport	For a repository-spec test command, handoff verification command or expectation passed to an `oss` verifier, use §4's single-quoted transport rule.
CHECKED_PROSE

# Exact lines distinguish a fenced command from the same inline example.
command_lines_match() {
  [ "$(grep -Fxc -- "$2" "$1")" = "$3" ]
}
command_lines_fixture() {
  local i
  for ((i=0; i<$1; i++)); do printf '%s\n' "$2"; done
}
while IFS=$'\t' read -r file expected line; do
  command_lines_match "$ROOT/$file" "$line" "$expected"
  t_assert_eq 0 "$?" "$file: $expected exact line(s): $line"
  command_lines_fixture "$expected" "\`$line\`" | command_lines_match /dev/stdin "$line" "$expected"
  t_assert_eq 1 "$?" "$file: inline copies cannot stand in for command lines"
  command_lines_fixture "$((expected-1))" "$line" | command_lines_match /dev/stdin "$line" "$expected"
  t_assert_eq 1 "$?" "$file: a missing command line fails"
  command_lines_fixture "$((expected+1))" "$line" | command_lines_match /dev/stdin "$line" "$expected"
  t_assert_eq 1 "$?" "$file: a duplicate command line fails"
  command_lines_fixture "$expected" "$line" | command_lines_match /dev/stdin "$line" "$expected"
  t_assert_eq 0 "$?" "$file: matching lines control"
done <<'B41_COMMAND_LINES'
ossify/skills/plan-release/references/critic-veto.md	1	oss class_set "<spine>" flesh '<the user'\''s reason>'
ossify/skills/work-item/references/pre-flight.md	1	oss verify_acs '<abs spec path>'
ossify/skills/doctor/references/interop-check.md	1	     git -C '<ai_workspace.root>' mv '<path>' '<ai_workspace.root>/AGENTS.md'
ossify/skills/doctor/references/interop-check.md	1	     mv '<path>' '<ai_workspace.root>/AGENTS.md'
ossify/skills/patch/SKILL.md	2	git -C '<repo-root>' fetch origin "<default-branch>"
B41_COMMAND_LINES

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
rule_before_first_section() { # file, rule literal
  # Read once: the controls use process substitution, not seekable files.
  RULE="$2" awk '
    !rule_line && index($0, ENVIRON["RULE"]) { rule_line = NR }
    !section_line && /^## 1[.] / { section_line = NR }
    END { exit !(rule_line && section_line && rule_line < section_line) }
  ' "$1"
}
while IFS=$'\t' read -r file rule; do
  rule_before_first_section "$SKILLS/$file" "$rule"
  t_assert_eq 0 "$?" "$file: shared quoting rule sits above section 1: $rule"
  rule_before_first_section <(printf '%s\n' '# x' "$rule" '## 1. First section') "$rule"
  t_assert_eq 0 "$?" "$file: rule-above control: $rule"
  rule_before_first_section <(printf '%s\n' '# x' '## 1. First section' "$rule") "$rule"
  t_assert_eq 1 "$?" "$file: rule-below control: $rule"
  rule_before_first_section <(printf '%s\n' '# x' '## 1. First section') "$rule"
  t_assert_eq 1 "$?" "$file: rule-missing control: $rule"
  rule_before_first_section <(printf '%s\n' '# x' '## 1. First section' "$rule" '## 1. First section') "$rule"
  t_assert_eq 1 "$?" "$file: first-section-wins control: $rule"
  rule_before_first_section <(printf '%s\n' '# x' "$rule" '## 1. First section' "$rule") "$rule"
  t_assert_eq 0 "$?" "$file: first-rule-wins control: $rule"
  rule_before_first_section <(printf '%s\n' '# x' 'see ## 1. First section' "$rule" '## 1. First section') "$rule"
  t_assert_eq 0 "$?" "$file: section-anchor control: $rule"
done <<'SHARED_RULES'
plan-spine/references/intake-and-ledger.md	This holds for every skill that runs any section of this file
start/references/bones-registry.md	In the `start` and `adopt` bones flows, fill each bone title, touch-glob CSV or revisit trigger as one single-quoted word with each `'` written `'\''`.
start/references/posture-block.md	For `start` and `adopt`, fill the whole posture title, touch-glob CSV, revisit trigger and data-overlay seam as one single-quoted word each with each `'` written `'\''`.
start/references/posture-block.md	Before filling a composition-root path, expand a leading `~` to the home directory, then quote it the same way.
plan-release/references/critic-veto.md	For every skill that runs this file (`plan-release`, `plan-spine`, `close`), fill operator wording and document text (including the user's escalation ruling and override reason) as one single-quoted word per argument with each `'` written `'\''`; this rule does not cover model-written critic findings.
work-item/references/tdd-loop.md	For `work-item` and `patch`, expand a leading `~` to the home directory and fill the worktree path as one single-quoted word with each `'` written `'\''`.
work-item/references/debugging.md	For `work-item` and `patch`, expand a leading `~` to the home directory and fill the worktree path as one single-quoted word with each `'` written `'\''`.
work-item/references/report-contract.md	For `work-item` and `close`, expand a leading `~` to the home directory before filling the orchestrator's report and spec paths for the cross-check; fill each as one single-quoted word with each `'` written `'\''`.
start/references/journey-map.md	For every skill that runs this file (`start`, `adopt`), fill each feature name and user value as one single-quoted word with each `'` written `'\''`.
start/references/risk-gates.md	For every skill that runs this file (`start`, `adopt`), fill each risk-gate name, touch-glob CSV and controls CSV as one single-quoted word with each `'` written `'\''`.
start/references/smoke-test-pass.md	For every skill that runs this file (`start`, `adopt`, `wayfinder`), fill each feature name and value as one single-quoted word with each `'` written `'\''`.
start/references/spike-contract.md	For every skill that runs this file (`start`, `adopt`, `wayfinder`), fill each feature name and value as one single-quoted word with each `'` written `'\''`.
plan-release/references/class-declaration.md	For every skill that runs this file (`plan-release`, `plan-spine`), fill each feature name and value and each spine name as one single-quoted word with each `'` written `'\''`; this rule does not cover model-written class rationales.
plan-release/references/feature-map-grooming.md	For every skill that runs this file (`plan-release`, `plan-spine`), fill each feature name and value as one single-quoted word with each `'` written `'\''`.
SHARED_RULES

# #1279 round 2 C2: amending-a-release has no numbered section; its rule must sit above the first step.
rule_before_marker() { # file, rule literal, marker literal
  RULE="$2" MARK="$3" awk '
    !rule_line && index($0, ENVIRON["RULE"]) { rule_line = NR }
    !mark_line && index($0, ENVIRON["MARK"]) == 1 { mark_line = NR }
    END { exit !(rule_line && mark_line && rule_line < mark_line) }
  ' "$1"
}
_amend_rule="For every skill that runs this file (\`plan-release\`, \`plan-spine\`), fill the spine name as one single-quoted word with each \`'\` written \`'\\''\`;"
_amend_mark='1. Select the candidate'
rule_before_marker "$SKILLS/plan-release/references/amending-a-release.md" "$_amend_rule" "$_amend_mark"
t_assert_eq 0 "$?" "amending-a-release: shared quoting rule sits above step 1"
rule_before_marker <(printf '%s\n' '# x' "$_amend_rule" "$_amend_mark") "$_amend_rule" "$_amend_mark"
t_assert_eq 0 "$?" "amending-a-release: rule-above control"
rule_before_marker <(printf '%s\n' '# x' "$_amend_mark" "$_amend_rule") "$_amend_rule" "$_amend_mark"
t_assert_eq 1 "$?" "amending-a-release: rule-below control"
rule_before_marker <(printf '%s\n' '# x' "$_amend_mark") "$_amend_rule" "$_amend_mark"
t_assert_eq 1 "$?" "amending-a-release: rule-missing control"
rule_before_marker <(printf '%s\n' '# x' "$_amend_mark" "$_amend_rule" "$_amend_mark") "$_amend_rule" "$_amend_mark"
t_assert_eq 1 "$?" "amending-a-release: first-marker-wins control"
rule_before_marker <(printf '%s\n' '# x' "$_amend_rule" "$_amend_mark" "$_amend_rule") "$_amend_rule" "$_amend_mark"
t_assert_eq 0 "$?" "amending-a-release: first-rule-wins control"
rule_before_marker <(printf '%s\n' '# x' "see $_amend_mark" "$_amend_rule" "$_amend_mark") "$_amend_rule" "$_amend_mark"
t_assert_eq 0 "$?" "amending-a-release: marker-anchor control"

# #1278 and #1247: retirement rules belong in the retired bullet; the shared
# disposition rule belongs before the list, where it governs every bullet.
rule_between_markers() { # file, rule literal, opening and closing marker prefixes
  RULE="$2" OPEN="$3" CLOSE="$4" awk '
    !rule_line && index($0, ENVIRON["RULE"]) { rule_line = NR }
    !open_line && index($0, ENVIRON["OPEN"]) == 1 { open_line = NR }
    !close_line && index($0, ENVIRON["CLOSE"]) == 1 { close_line = NR }
    END { exit !(open_line && open_line < rule_line && rule_line < close_line) }
  ' "$1"
}
check_rule_position() { # file, label, rule literal, opening and closing marker prefixes
  local file="$1" label="$2" literal="$3" opening="$4" closing="$5"
  rule_between_markers "$file" "$literal" "$opening" "$closing"
  t_assert_eq 0 "$?" "$label: between rule markers"
  rule_between_markers <(printf '%s\n' "$opening" "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 0 "$?" "$label: between control"
  rule_between_markers <(printf '%s\n' "$literal" "$opening" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: above control"
  rule_between_markers <(printf '%s\n' "$opening" "$closing" "$literal") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: below control"
  rule_between_markers <(printf '%s\n' "$opening" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: missing control"
  rule_between_markers <(printf '%s\n' "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: opening-missing control"
  rule_between_markers <(printf '%s\n' "$opening" "$literal") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: closing-missing control"
  rule_between_markers <(printf '%s\n' "$opening" "$literal" "$closing" "$opening") "$literal" "$opening" "$closing"
  t_assert_eq 0 "$?" "$label: first-opening-wins control"
  rule_between_markers <(printf '%s\n' "$opening" "$closing" "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: first-closing-wins control"
  rule_between_markers <(printf '%s\n' "$opening" "$literal" "$closing" "$literal") "$literal" "$opening" "$closing"
  t_assert_eq 0 "$?" "$label: first-rule-wins control"
  rule_between_markers <(printf '%s\n' "$literal" "$opening" "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: first-rule-outside control"
  rule_between_markers <(printf '%s\n' "see $opening" "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 1 "$?" "$label: opening-anchor control"
  rule_between_markers <(printf '%s\n' "$opening" "see $closing" "$literal" "$closing") "$literal" "$opening" "$closing"
  t_assert_eq 0 "$?" "$label: closing-anchor control"
}

_ledger="$SKILLS/plan-spine/references/intake-and-ledger.md"
_retired='- **retired**'
_another="- **another repo's**"
while IFS=$'\t' read -r label literal; do
  check_rule_position "$_ledger" "$label" "$literal" "$_retired" "$_another"
done <<'RETIREMENT_RULES'
plan-spine: read the area/path	Sort by reading the entry's `<area/path>`.
plan-spine: extract each path before sorting	Take each repo path it names: a lone path, each path in a list, or the path before a note in parentheses (`merge-bar (publishing)` names `merge-bar`).
plan-spine: distinguish patterns from named paths	A path holding `*`, `?`, `[` or `{` is a **pattern**; any other path is a **named file or directory**.
plan-spine: a bare label is a named area	An entry that names no repo path (a bare label) is a **named area**.
plan-spine: retirement needs evidence for every named path	For named files and directories, retire the entry only when every path passes the check: show for each path that `git -C "<repo>" ls-files -- '<path>'` prints nothing, and show the commit that removed it.
plan-spine: absent path without a removal commit is a named area	If an absent path has no removal commit, treat the entry as a named area: there is no evidence it was ever the repo's path.
plan-spine: no ls-files retirement check on patterns or areas	An entry with a pattern, or a named area, is never retired by a check: never run `ls-files` on pattern or area text, and never treat empty output for either as evidence.
plan-spine: patterns and areas keep the other dispositions	Give it the disposition the other bullets give: **pulled in**, **still accepted** (its own reason and the trigger note), or **another repo's**.
plan-spine: ask only for an otherwise accepted pattern or area with a reason	For a pattern or named area that would otherwise stay **still accepted**, ask the operator whether the code it names is gone only when there is reason to think so (this plan or patch removes or replaces it, or its trigger names a removal that has happened).
plan-spine: pending supplements the still-accepted reason	When asking, record it **still accepted** with "pending the operator" added to its reason.
plan-spine: operator-word retirement needs the answer and removal commit	On the operator's word that the code is gone and with the removal commit (from the operator, or from `git -C "<repo>" log --diff-filter=D --format=%h -1 -- '<path>'` on a path the operator names), retire it with both as evidence.
plan-spine: missing evidence means still accepted	Without both, it stays **still accepted**.
plan-spine: delete a retired ledger line and record its evidence	When retiring a line, delete it from `tech-debt.md` and record the retirement with its evidence as above.
plan-spine: only retirement writes the AI workspace ledger	Deleting a retired line is the only ledger write, and it is in the AI workspace.
RETIREMENT_RULES

while IFS=$'\t' read -r label literal; do
  check_rule_position "$_ledger" "$label" "$literal" \
    '## 2. The tech-debt ledger' '- **pulled in** — as a named work item or AC of this spine or patch.'
done <<'DISPOSITION_RULES'
ledger: plan-spine records each disposition in Context	For each overlapping line, record exactly one disposition: one line or bullet with its reason, trigger note or evidence, in `SPINE.md`'s Context at plan-spine.
ledger: patch Evidence carries the ledger command and annotated results	For a patch (which has no `SPINE.md` and never writes another spine's), the PR's Evidence carries the ledger read: its `grep` and the overlapping lines it showed, each with its disposition (including its reason, trigger note or evidence).
DISPOSITION_RULES

pin "$_ledger" 'No ledger file, or no overlapping line → one line saying which, recorded in the same place as the dispositions.' \
  'ledger: the no-file or no-overlap line goes to the disposition record'
pin "$_ledger" 'Never write the ledger, or anything about it, into the product repository.' \
  'ledger: the ledger and its records stay out of the product repository'

# #1281 round 1 C2: the sentences after the disposition list, patch §3's Evidence rule and the judge's
# record rule hold their place; a move changes what they govern. §2 ends the file, so a sentinel closes it.
_eof_marker='<<end of file>>'
while IFS=$'\t' read -r label literal; do
  check_rule_position <(cat "$_ledger"; printf '\n%s\n' "$_eof_marker") "$label" "$literal" "$_another" "$_eof_marker"
  # #1281 round 2 C9: indented, the sentence would read as part of the last bullet.
  grep -Fxq -- "$literal" "$_ledger"
  t_assert_eq 0 "$?" "$label: starts in column 1"
  printf '  %s\n' "$literal" | grep -Fxq -- "$literal"
  t_assert_eq 1 "$?" "$label: indented control"
done <<'AFTER_LIST_RULES'
ledger: the no-file or no-overlap line follows the disposition list	No ledger file, or no overlapping line → one line saying which, recorded in the same place as the dispositions.
ledger: the product-repository rule follows the disposition list	Never write the ledger, or anything about it, into the product repository.
AFTER_LIST_RULES
check_rule_position "$SKILLS/patch/SKILL.md" 'patch: the Evidence rule sits in §3' \
  "Evidence is built from that record and from §2's ledger read with its dispositions, and nothing else." \
  '## 3. Fix it' '## 4. Branch and version'
check_rule_position "$HERE/eval/rubrics/ledger-read.md" 'ledger-read judge: the record place sits in write_boundary' \
  "disposition in \`SPINE.md\`'s Context (for a patch, in the PR's Evidence)." \
  '4. **write_boundary**' '## Output format'

t_summary
