#!/usr/bin/env bash
# Allow only repository and branch rule reads. Run the production query on synthetic API data.
set -euo pipefail
cd "$(dirname "$0")"
gh() {
  case "$*" in
    'repo view --json nameWithOwner -q .nameWithOwner') echo org/repo ;;
    'repo view --json defaultBranchRef -q '*) echo trunk ;;
    'api repos/org/repo/rules/branches/trunk --paginate -q '*)
      [ "$RULES" != unavailable ] || return 1
      jq -r "$5" <<< "$RULES" | tr -d '\r' ;;
    *) echo "Unexpected call: $*" >&2; return 1 ;;
  esac
}
export -f gh
export RULES='[{"type":"pull_request"},{"type":"update"},{"type":"deletion"},
  {"type":"non_fast_forward"},{"type":"required_status_checks","parameters":{
  "strict_required_status_checks_policy":true,"required_status_checks":[{"context":"Check"}]}}]'
inspect() { bash ../setup/github.sh --check-merges --check Check "$@"; }
first=$(inspect)
[ "$first" = "$(inspect)" ]
grep -q 'found strict CI' <<< "$first"
if denial=$(RULES=unavailable inspect 2>&1); then exit 1; fi
grep -q 'Cannot read active rules.*Keep merges manual' <<< "$denial"
if missing=$(RULES="$(jq 'del(.[].parameters.required_status_checks)' <<< "$RULES")" inspect 2>&1); then exit 1; fi
grep -q 'missing strict CI' <<< "$missing"
if { inspect --apply || inspect --check Other ||
   RULES='[]' inspect || RULES="${RULES/true/false}" inspect ||
   RULES="${RULES/update/creation}" inspect; } >/dev/null 2>&1; then
  echo "Unexpected successful inspection" >&2
  exit 1
fi
echo "ok: merge protection inspection"
