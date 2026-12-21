#!/usr/bin/env bash
# Runs the kit's report filters on a fixed tracker and compares their output with the expected
# reports. Checks the example execution records against the PR template. Needs bash and jq.
# Checks harness launch instructions and synthetic outcomes offline.
# Exercises run limits with a fake clock and shared balances.
# Checks offline merge decisions against the risk and verification matrix.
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
if ! jq -nr --rawfile guide ../kit/.agent-workflow/harnesses/claude.md -f fixtures/claude.jq; then
  echo "FAIL: claude adapter" >&2
  status=1
fi
if ! jq -nr -f fixtures/claims.jq; then
  echo "FAIL: claims" >&2
  status=1
fi
if ! jq -L fixtures -nr --rawfile guide ../kit/docs/REVIEW.md -f fixtures/verdict.jq; then
  echo "FAIL: verdict" >&2
  status=1
fi
if ! jq -nr --rawfile guide ../kit/.agent-workflow/harnesses/codex.md -f fixtures/codex.jq; then
  echo "FAIL: codex adapter" >&2
  status=1
fi
# The worked issue and PR double as the execution record fixture.
if jq -e -Rs --rawfile template ../kit/.github/pull_request_template.md \
    -f fixtures/execution.jq ../examples/execution.md >/dev/null; then
  echo "ok: execution records"
else
  echo "FAIL: execution records" >&2
  status=1
fi
if ! jq -L fixtures -r -f fixtures/merge.jq fixtures/merge-cases.json; then
  echo "FAIL: merge decisions" >&2
  status=1
fi
if ! jq -nr --rawfile guide ../kit/.agent-workflow/harnesses/opencode.md -f fixtures/opencode.jq; then
  echo "FAIL: opencode adapter" >&2
  status=1
fi
if ! jq -nr -f fixtures/limits.jq; then
  echo "FAIL: run limits" >&2
  status=1
fi
if ! jq -nc --rawfile skill "$skills/dispatcher/SKILL.md" -f fixtures/dispatch.jq; then
  echo "FAIL: dispatch" >&2
  status=1
fi
exit $status
