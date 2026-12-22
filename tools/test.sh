#!/usr/bin/env bash
# Runs the kit's report filters on a fixed tracker and compares their output with the expected
# reports, then installs the kit into disposable ports (test-ports.sh). Needs bash and jq.
# After an intended change to a filter, regenerate with --update and review the diff.
#
#   tools/test.sh [--update]
set -euo pipefail
cd "$(dirname "$0")"
skills=../kit/.agent-workflow/skills
export AGENT_WORKFLOW="$(cat fixtures/agent-workflow.json)" AGENT_WORKFLOW_NOW=2026-12-20T00:00:00Z
status=0
# Native jq on Windows ends lines with CRLF; drop the CR so output compares with, and is written
# as, LF like the fixtures.
jq() { command jq "$@" | tr -d '\r'; }
check() { # name filter
  local out
  out=$(jq -r -f "$2" fixtures/tracker.json)
  if [ "$update" = true ]; then
    printf '%s\n' "$out" > "fixtures/$1.expected.md"
  elif ! diff -u "fixtures/$1.expected.md" <(printf '%s\n' "$out"); then
    echo "FAIL: $1 report differs from fixtures/$1.expected.md" >&2
    status=1
  else
    echo "ok: $1 report"
  fi
}
update=false
[ "${1-}" = --update ] && update=true
check plan "$skills/planner/plan.jq"
check progress "$skills/progress/progress.jq"
bash test-ports.sh
exit $status
