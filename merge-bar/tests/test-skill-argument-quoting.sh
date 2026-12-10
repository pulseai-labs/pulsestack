#!/usr/bin/env bash
# #1275: inspect the closed set of shipped templates; never execute them.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/_helpers.sh"

work=skills/working-a-pr/SKILL.md
bind="pr='<PR number>'"
# Read the printf format verbatim, including its backslash.
read -r guard <<'GUARD'
case "$pr" in ''|*[!0123456789]*) printf 'work-pr: invalid PR number: %s\n' "$pr" >&2; exit 1 ;; esac
GUARD
preflight='## 1. Preflight — resolve the target, stop early, stop loudly'
checked_first() {
  BIND="$bind" GUARD="$guard" PREFLIGHT="$preflight" awk '
    $0 == ENVIRON["PREFLIGHT"] { section = 1; next }
    section && /^## / { exit }
    section && $0 == "```bash" {
      if ((getline) > 0 && $0 == ENVIRON["BIND"] &&
          (getline) > 0 && $0 == ENVIRON["GUARD"]) good = 1
      exit
    }
    END { exit !good }
  ' "$1"
}

# Avoid set -e: every failed assertion must still reach the summary.
expect() {
  if [ "$1" -eq "$2" ]; then pass "$3"; else fail "$3" "wanted rc $1, got $2"; fi
}
checked_first "$HERE/../$work"
expect 0 "$?" 'working-a-pr: first preflight fence starts with the literal PR binding and digit guard'
# These fixtures are text, not commands.
# shellcheck disable=SC2016
git_line='origin="$(git -C "$repo_root" remote get-url origin)"'
# shellcheck disable=SC2016
gh_line='repo_url="$(CDPATH= cd -- "$repo_root" && gh repo view --json url -q .url)"'
for first in "$guard" "$git_line" "$gh_line"; do
  expected=1
  [ "$first" != "$guard" ] || expected=0
  printf '%s\n' "$preflight" '```bash' "$bind" "$first" "$guard" '```' | checked_first /dev/stdin
  expect "$expected" "$?" "preflight order control: $first"
done
checked_fixture() {
  local expected="$1"
  shift
  printf '%s\n' "$@" | checked_first /dev/stdin
  expect "$expected" "$?" "preflight fence control: $*"
}
checked_fixture 1 "$preflight" '## Other section' '```bash' "$bind" "$guard" '```'
checked_fixture 1 '## Wrong heading' '```bash' "$bind" "$guard" '```'
checked_fixture 1 "$preflight" '```bash' 'pr="$raw"' "$guard" '```'
checked_fixture 1 "$preflight" '```bash' ':' '```' '```bash' "$bind" "$guard" '```'

literal_hit() {
  [ -n "$2" ] || return 1
  NEEDLE="$2" awk 'BEGIN { n = ENVIRON["NEEDLE"] }
    { s = $0; while ((i = index(s, n)) > 0) { hits++; s = substr(s, i + length(n)) } }
    END { exit !(hits == 1) }
  ' "$1"
}
# Reject an empty needle before opening the input. The invalid path makes a
# missing guard observable without entering awk's zero-length match loop.
empty_result=$(literal_hit "$HERE/_helpers.sh/not-a-file" '' 2>&1)
empty_rc=$?
[ "$empty_rc" -eq 1 ] && [ -z "$empty_result" ]
expect 0 "$?" 'empty literal needle is rejected without reading input'

while IFS=$'\t' read -r file label needle; do
  literal_hit "$HERE/../$file" "$needle"
  expect 0 "$?" "$label"
  printf '%s\n' "$needle" | literal_hit /dev/stdin "$needle"
  expect 0 "$?" "$label: match control"
  printf '%s\n' 'unrelated text' | literal_hit /dev/stdin "$needle"
  expect 1 "$?" "$label: no-match control"
  printf '%s\n' "$needle" "$needle" | literal_hit /dev/stdin "$needle"
  expect 1 "$?" "$label: duplicate-line control"
  printf '%s %s\n' "$needle" "$needle" | literal_hit /dev/stdin "$needle"
  expect 1 "$?" "$label: duplicate-on-one-line control"
done <<'SITES'
skills/working-a-pr/SKILL.md	working-a-pr: repo-root is one literal	repo_root='<repo-root directory>'
skills/working-a-pr/SKILL.md	working-a-pr: resolve gh base repo from the bound checkout	repo_url="$(CDPATH= cd -- "$repo_root" && gh repo view --json url -q .url)" || exit 1
skills/working-a-pr/SKILL.md	working-a-pr: URL host and repo are checked	compare the supplied URL's host and repository with `repo_url` from `gh repo view --json url`
skills/working-a-pr/SKILL.md	working-a-pr: expand home-relative checkout paths	Expand a leading `~` to the home directory before filling the `--repo-root` path slot.
skills/working-a-pr/SKILL.md	working-a-pr: use gh base repository selection	Run that resolution inside the checkout so `gh` uses the same base repository as a bare `gh pr view`, honoring `gh repo set-default` and an `upstream` remote rather than assuming `origin`.
skills/working-a-pr/SKILL.md	working-a-pr: name the wrong fork default remedy	If a fork checkout resolves to the wrong repo, set its `gh` default to the PR's repository before retrying.
skills/working-a-pr/SKILL.md	working-a-pr: require digits before repo resolution	Refuse an empty number or one containing anything but digits before resolving the repo or making any network call.
skills/working-a-pr/SKILL.md	working-a-pr: strip the leading #	A leading `#` is not part of the number; strip it before filling the slot.
skills/working-a-pr/SKILL.md	working-a-pr: pause a URL run before PR lookup	run the block only through `repo=` first and read the resolved `repo_url`.
skills/working-a-pr/SKILL.md	working-a-pr: reuse only the checked number in later shells	Use only the checked number for every later PR command. In a fresh shell, bind `pr` to that checked number again and rebind the resolved repo and checkout when needed; never fill a later command with the original PR argument.
skills/working-a-pr/SKILL.md	working-a-pr: scope mb via GH_REPO	Scope `mb` with `GH_REPO="$repo"`; its own `--repo` takes `OWNER/REPO` only.
skills/working-a-pr/SKILL.md	working-a-pr: mismatched URL names the route	Refuse a mismatch and tell the operator to pass the checkout of the URL's repository as `--repo-root`
skills/working-a-pr/SKILL.md	working-a-pr: only the checked number reaches lookup	gh pr view "$pr" --repo "$repo" --json state,isDraft
skills/working-a-pr/SKILL.md	working-a-pr: start with preflight	Start with §1 before applying the standing-order or Merge bar rules below.
skills/working-a-pr/SKILL.md	working-a-pr: add a missing bar to the checked PR	to the body (`gh pr edit "${pr:?}" --body-file <file>`)
skills/working-a-pr/SKILL.md	working-a-pr: record known limits on the checked PR	`## Known limits` (`gh pr edit "${pr:?}" --body-file <file>`)
skills/working-a-pr/SKILL.md	working-a-pr: check out the checked PR	`gh pr checkout "${pr:?}"`
skills/working-a-pr/SKILL.md	working-a-pr: read the checked PR's head	gh pr view "${pr:?}" --json headRefName,headRefOid
skills/working-a-pr/SKILL.md	working-a-pr: read the checked PR's conversation	gh pr view "${pr:?}" --comments
skills/working-a-pr/SKILL.md	working-a-pr: read the checked PR's CI	mb checks "${pr:?}"
skills/working-a-pr/SKILL.md	working-a-pr: read the checked PR's threads	mb threads "${pr:?}"
skills/working-a-pr/SKILL.md	working-a-pr: paginate the checked PR's comments	pulls/${pr:?}/comments"
skills/working-a-pr/SKILL.md	working-a-pr: get blockers for the checked PR	mb blockers "${pr:?}"
skills/working-a-pr/SKILL.md	working-a-pr: read the checked PR's mergeability	gh pr view "${pr:?}" --json mergeable,mergeStateStatus,isDraft
skills/working-a-pr/SKILL.md	working-a-pr: merge the checked PR at the reviewed head	gh pr merge "${pr:?}" --match-head-commit
skills/working-a-pr/SKILL.md	working-a-pr: wait on the checked PR	mb wait "${pr:?}" --head
skills/working-a-pr/SKILL.md	working-a-pr: confirm the checked PR merged	gh pr view "${pr:?}" --json state`
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: archive from the literal checkout	git -C '<checkout>' archive HEAD
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: strip # and check digits without widening the grant	Strip a leading `#` or take the number from the PR URL, then refuse an empty number or one containing anything but digits before any lookup.
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: allowed lookup takes one literal PR number	gh pr view '<PR number>' --json body,headRefOid,baseRefName,files,baseRefOid
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: allowed URL lookup uses a literal repo selector	--repo '<host/owner/repo>'
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: run is one literal mktemp operand	mktemp -d '<run>/axis.XXXXXX'
skills/opening-a-pr/SKILL.md	opening-a-pr: fetch takes a literal base after --	git fetch origin -- '<base>'
skills/opening-a-pr/SKILL.md	opening-a-pr: the revision range is one literal	git diff --stat 'origin/<base>...HEAD'
skills/opening-a-pr/SKILL.md	opening-a-pr: PR creation takes a literal base	gh pr create --base '<base>'
skills/opening-a-pr/SKILL.md	opening-a-pr: PR title is one literal	--title '<title>'
skills/reviewing-a-pr/SKILL.md	reviewing-a-pr: expand home-relative review paths	Expand a leading `~` to the home directory before filling a scratch or checkout path slot.
SITES

# Join continued lines and soft wraps before matching shell templates. Every
# negative and silent control exercises the exact ERE used against its file.
forbidden_hit() {
  FORBIDDEN="$2" awk '
    { line = line $0; if (sub(/\\$/, "", line)) next; line = line " " }
    END { exit !(line ~ ENVIRON["FORBIDDEN"]) }
  ' "$1"
}
absence_controls() { # ERE, unsafe cases, safe cases (tilde-separated)
  local pattern="$1" i
  local -a unsafe_cases safe_cases
  IFS='~' read -r -a unsafe_cases <<< "$2"
  IFS='~' read -r -a safe_cases <<< "$3"
  expect "${#unsafe_cases[@]}" "${#safe_cases[@]}" "paired absence controls for $pattern"
  for i in "${!unsafe_cases[@]}"; do
    printf '%s\n' "${unsafe_cases[i]//;/$'\n'}" | forbidden_hit /dev/stdin "$pattern"
    expect 0 "$?" "absence control detects ${unsafe_cases[i]}"
    printf '%s\n' "${safe_cases[i]//;/$'\n'}" | forbidden_hit /dev/stdin "$pattern"
    expect 1 "$?" "absence control ignores ${safe_cases[i]}"
  done
}

# An extra safe case would otherwise never be visited by the unsafe-case loop.
mismatched_controls_fail() {
  local PASS=0 FAIL=0
  absence_controls 'unsafe' 'unsafe' 'safe~extra' >/dev/null
  [ "$FAIL" -eq 1 ]
}
mismatched_controls_fail
expect 0 "$?" 'unequal absence-control counts fail even when every visited case matches'

while IFS=$'\t' read -r file pattern unsafe safe; do
  forbidden_hit "$HERE/../$file" "$pattern"
  expect 1 "$?" "$file: no unsafe $unsafe template"
  absence_controls "$pattern" "$unsafe" "$safe"
done <<'ABSENCE'
skills/working-a-pr/SKILL.md	pr=("<PR number>"|<PR number>)	pr="<PR number>"~pr=<PR number>	pr='<PR number>'~pr=17
skills/working-a-pr/SKILL.md	repo_root=("<repo-root directory>"|<repo-root directory>)	repo_root="<repo-root directory>"~repo_root=<repo-root directory>	repo_root='<repo-root directory>'~repo_root='/a path'
skills/working-a-pr/SKILL.md	git -C[[:blank:]]+"?<(dir|repo-root|repo-root directory)>	git -C <dir>~git -C "<repo-root>"~git -C <repo-root directory>	git -C "$repo_root"~git -C '<repo-root>'~git -C '<repo-root directory>'
skills/working-a-pr/SKILL.md	gh pr (view|edit|checkout|checks|merge)[[:blank:]]+["']?<(PR|PR number|PR URL)>	gh pr view <PR URL> --comments~gh pr edit "<PR>"~gh pr checkout <PR>~gh pr;checks '<PR number>'~gh pr merge <PR>	gh pr view "${pr:?}" --comments~gh pr edit "${pr:?}"~gh pr checkout "${pr:?}"~gh pr;checks "${pr:?}"~gh pr merge "${pr:?}"
skills/working-a-pr/SKILL.md	mb (checks|threads|blockers|wait)[[:blank:]]+["']?<(PR|PR number)>	mb checks <PR>~mb threads "<PR number>"~mb blockers '<PR>'~mb wait <PR>	mb checks "${pr:?}"~mb threads "${pr:?}"~mb blockers "${pr:?}"~mb wait "${pr:?}"
skills/working-a-pr/SKILL.md	pulls/<(PR|PR number|PR URL)>/comments	repos/{owner}/{repo}/pulls/<PR>/comments~repos/{owner}/{repo}/pulls/<PR number>/comments~repos/{owner}/{repo}/pulls/<PR URL>/comments	repos/{owner}/{repo}/pulls/${pr:?}/comments~repos/{owner}/{repo}/pulls/17/comments~repos/{owner}/{repo}/pulls/23/comments
skills/reviewing-a-pr/SKILL.md	gh pr view[[:blank:]]+"?<(PR|PR number|PR URL)>	gh pr view <PR>~gh pr view "<PR number>"~gh pr view <PR URL>	gh pr view 17~gh pr view '<PR number>'~gh pr view '<PR number>' --repo '<host/owner/repo>'
skills/reviewing-a-pr/SKILL.md	gh pr view[[:blank:]]+'<(PR|PR URL)>'	gh pr view '<PR>'~gh pr view '<PR URL>'	gh pr view '<PR number>'~gh pr view '<PR number>' --repo '<host/owner/repo>'
skills/reviewing-a-pr/SKILL.md	--repo[ =]"?<host/owner/repo>	--repo "<host/owner/repo>"~--repo=<host/owner/repo>	--repo '<host/owner/repo>'~--repo='<host/owner/repo>'
skills/reviewing-a-pr/SKILL.md	mktemp -d[[:blank:]]+"?<run>/axis[.]XXXXXX	mktemp -d "<run>/axis.XXXXXX"~mktemp -d <run>/axis.XXXXXX	mktemp -d '<run>/axis.XXXXXX'~mktemp -d '/tmp/review/axis.XXXXXX'
skills/reviewing-a-pr/SKILL.md	git -C[[:blank:]]+"?<checkout>	git -C "<checkout>" archive HEAD~git -C <checkout> archive HEAD	git -C '<checkout>' archive HEAD~git -C '/test tree' archive HEAD
skills/opening-a-pr/SKILL.md	git fetch origin[[:blank:]]+(--[[:blank:]]+)?"?<base>	git fetch origin <base>~git fetch origin -- "<base>"	git fetch origin -- '<base>'~git fetch origin -- 'main'
skills/opening-a-pr/SKILL.md	git fetch origin[[:blank:]]+'<base>'	git fetch origin '<base>'	git fetch origin -- '<base>'
skills/opening-a-pr/SKILL.md	git diff --stat[[:blank:]]+"?origin/<base>[.][.][.]HEAD	git diff --stat origin/<base>...HEAD~git diff --stat "origin/<base>...HEAD"	git diff --stat 'origin/<base>...HEAD'~git diff --stat 'origin/main...HEAD'
skills/opening-a-pr/SKILL.md	gh pr create[[:blank:]]+--base[ =]"?<base>	gh pr create \;  --base "<base>"~gh pr create;--base=<base>	gh pr create \;  --base '<base>'~gh pr create;--base='<base>'
skills/opening-a-pr/SKILL.md	--title[ =]"?<title>	--title "<title>"~--title=<title>	--title '<title>'~--title='<title>'
ABSENCE

report
