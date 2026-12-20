#!/usr/bin/env bash
# Runs the kit's report filters (plan.jq, progress.jq) on a fixed tracker and compares their
# output with the expected reports. Needs bash and jq (gh runs the same filters with its built-in
# jq). After an intended change to a filter, regenerate with --update and review the diff.
#
#   tools/test.sh [--update]
set -euo pipefail
cd "$(dirname "$0")"
skills=../kit/.claude/skills
export AGENT_WORKFLOW="$(cat fixtures/agent-workflow.json)" AGENT_WORKFLOW_NOW=2026-12-20T00:00:00Z
status=0
check() { # name filter
  local out
  # Native jq on Windows writes CRLF; strip it so diffs and fixtures stay LF.
  out=$(jq -r -f "$2" fixtures/tracker.json | tr -d '\r')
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
exit $status
