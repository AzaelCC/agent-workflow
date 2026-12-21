#!/usr/bin/env bash
# Sets up the GitHub side of the agent workflow for the repository the current directory belongs
# to: labels, squash-only merges, branch deletion after merge, the standing Maintenance milestone,
# and a ruleset on the default branch (changes only through a PR whose required checks pass, no
# force-push, no deletion).
#
#   setup/github.sh --check "<CI job name>" [--check "<another>"] [--area "name:description"]... [--apply]
#   setup/github.sh --check-merges --check "<CI job name>" (read only)
#
# Without --apply it prints what it would do and changes nothing. Run it from inside the target
# repository's checkout, signed in with `gh` as an admin of that repository. Needs bash and gh only. Safe to run again:
# labels and the ruleset are updated in place, and the Maintenance milestone is created only once.
set -euo pipefail

inspect=false
apply=false
checks=()
areas=()
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) apply=true ;;
    --check-merges) inspect=true ;;
    --check) checks+=("$2"); shift ;;
    --area) areas+=("$2"); shift ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo "Repository: $repo"
if [ "$inspect" = true ]; then
  if [ "$apply" = true ] || [ ${#checks[@]} -eq 0 ] || [ ${#areas[@]} -gt 0 ]; then
    echo "--check-merges requires --check and cannot apply setup or set areas" >&2
    exit 2
  fi
  echo "Read only. Keep manual merges until the host and actor tests in PORTING.md pass."
  branch=$(gh repo view --json defaultBranchRef -q '.defaultBranchRef.name | select(length > 0) | @uri')
  [ -n "$branch" ] || { echo "Missing default branch" >&2; exit 1; }
  missing=false
  for check in "${checks[@]}"; do
    [ -n "$check" ] || { echo "Empty check name" >&2; exit 2; }
    if ! rules=$(CHECK_NAME="$check" gh api "repos/$repo/rules/branches/$branch" --paginate -q '
      .[] | if .type == "required_status_checks" then
        select(.parameters.strict_required_status_checks_policy == true)
        | select(any((.parameters.required_status_checks // [])[]; .context == $ENV.CHECK_NAME))
        | "strict CI"
      elif .type == "pull_request" or .type == "update" or .type == "deletion"
        or .type == "non_fast_forward" then .type else empty end'); then
      echo "Cannot read active rules. Check plan and access. Keep merges manual." >&2
      exit 1
    fi
    echo "Default branch $branch, check $check"
    for rule in pull_request update deletion non_fast_forward "strict CI"; do
      if grep -qxF "$rule" <<< "$rules"; then
        echo "  found $rule"
      else
        echo "  missing $rule"
        missing=true
      fi
    done
  done
  echo "Verify bypass actors and CI publishers separately. This check never enables merges."
  if [ "$missing" = true ]; then exit 1; fi
  exit 0
fi
[ "$apply" = true ] || echo "Dry run: nothing changes. Add --apply to make these changes."
if [ ${#checks[@]} -eq 0 ]; then
  echo "No --check given: the ruleset will not require CI to pass. Name the CI job(s) every PR runs." >&2
fi

do_or_say() { if [ "$apply" = true ]; then "$@"; else printf '  would run:'; printf ' %q' "$@"; echo; fi; }

echo "== Labels"
label() { # name color description
  if gh label list --limit 200 --json name -q '.[].name' | grep -qxF "$1"; then
    do_or_say gh label edit "$1" --color "$2" --description "$3"
  else
    do_or_say gh label create "$1" --color "$2" --description "$3"
  fi
}
label feature 5319e7 "A slice of the product: parent of task sub-issues, linked to a PRD and design"
label task 1d76db "One PR's worth of work"
label bug d73a4a "Something does not work as it should"
label spike fbca04 "Time-boxed investigation; output is a doc, not production code"
label agent-ready 0e8a16 "Brief is complete; anyone or any agent can start without questions"
label decision fbca04 "Needs a decision from the maintainer before work can continue"
label area:docs c5def5 "Roadmap, PRDs, designs, ADRs, workflow"
for area in "${areas[@]+"${areas[@]}"}"; do
  label "area:${area%%:*}" c5def5 "${area#*:}"
done

echo "== Merge settings: squash only, PR title as the commit subject, delete branches after merge"
do_or_say gh api -X PATCH "repos/$repo" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -F delete_branch_on_merge=true -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY

echo "== Milestone \"Maintenance\": work outside the roadmap's phases, never closed"
milestones=$(gh api "repos/$repo/milestones?state=all" --paginate -q '.[].title')
if grep -qxF Maintenance <<< "$milestones"; then
  echo "  exists"
else
  do_or_say gh api "repos/$repo/milestones" -f title=Maintenance \
    -f description="Work that belongs to no roadmap phase: tooling, CI, kit upkeep. Never closed."
fi

echo "== Ruleset \"main\" on the default branch"
json_string() { local v=${1//\\/\\\\}; v=${v//\"/\\\"}; printf '"%s"' "$v"; }
status_checks=""
for check in "${checks[@]+"${checks[@]}"}"; do
  status_checks+="${status_checks:+,}{\"context\":$(json_string "$check")}"
done
required=""
if [ -n "$status_checks" ]; then
  required=',{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":false,"do_not_enforce_on_create":false,"required_status_checks":['"$status_checks"']}}'
fi
ruleset='{"name":"main","target":"branch","enforcement":"active","bypass_actors":[],"conditions":{"ref_name":{"include":["~DEFAULT_BRANCH"],"exclude":[]}},"rules":[{"type":"deletion"},{"type":"non_fast_forward"},{"type":"pull_request","parameters":{"allowed_merge_methods":["squash"],"dismiss_stale_reviews_on_push":false,"require_code_owner_review":false,"require_last_push_approval":false,"required_approving_review_count":0,"required_review_thread_resolution":false}}'"$required"']}'
file=$(mktemp)
err=$(mktemp)
trap 'rm -f "$file" "$err"' EXIT
if existing=$(gh api "repos/$repo/rulesets" -q '.[] | select(.name == "main") | .id' 2> "$err"); then
  echo "$ruleset" > "$file"
  if [ -n "$existing" ]; then
    do_or_say gh api -X PUT "repos/$repo/rulesets/$existing" --input "$file"
  else
    do_or_say gh api -X POST "repos/$repo/rulesets" --input "$file"
  fi
  [ "$apply" = true ] || echo "  ruleset: $ruleset"
elif grep -q 'HTTP 403' "$err" && grep -qi 'upgrade to GitHub Pro' "$err"; then
  # A private repository on GitHub Free: no rulesets, and no classic branch protection either.
  echo "  skipped: this repository's plan has no rulesets (GitHub: $(head -n 1 "$err" | sed 's/^gh: //'))."
  echo "  GitHub enforces nothing on the default branch here: check AGENTS.md and"
  echo "  the selected harness and host guards. See the PORT notes after the enforcement passages."
else
  cat "$err" >&2
  exit 1
fi

cat <<'STEPS'

Not done by this script (GitHub offers no API for some of it); do these by hand:
  1. Only with the review module: the CLAUDE_CODE_OAUTH_TOKEN secret, for the review: run `claude setup-token`, then
     `gh secret set CLAUDE_CODE_OAUTH_TOKEN`. Install the Claude GitHub app on the repository
     (https://github.com/apps/claude).
  2. The project board, only with the board module: see setup/BOARD.md in the agent-workflow kit.
  3. Milestones, one per phase of docs/ROADMAP.md, titled exactly as the phase's heading
     (Maintenance, for work outside the phases, was created above):
     `gh api repos/{owner}/{repo}/milestones -f title="Phase 1: <name>"`.
STEPS
