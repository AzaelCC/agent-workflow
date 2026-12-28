#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
jq() { command jq "$@" | tr -d '\r'; }
export AGENT_WORKFLOW="$(cat fixtures/agent-workflow.json)" AGENT_WORKFLOW_NOW=2026-12-20T00:00:00Z
check() { jq -r -f "$2" fixtures/tracker.json | diff -u "fixtures/$1.expected.md" -; }
# Exercise the file map in disposable ports. Stand in for project-specific prose.
ports=$(mktemp -d)
trap 'rm -rf "$ports"' EXIT
for selection in core 'core claude' 'core review' 'core claude review'; do
  port="$ports/$selection"
  shared="$port/.agent-workflow/skills"
  mkdir -p "$port/.github"
  if [ "$selection" = 'core claude review' ]; then
    # Upgrade an adapted planner before the shortcut takes its old path.
    mkdir -p "$port/.claude/skills/planner" "$shared/planner"
    echo "local instructions" > "$port/.claude/skills/planner/SKILL.md"
    cp "$port/.claude/skills/planner/SKILL.md" "$port/local"
    echo '{"permissions":{"deny":["local"]}}' > "$port/.claude/settings.json"
  fi
  jq -r --arg s "$selection" '
    ($s | split(" ")) as $modules | .files[] |
    select(.module as $m | $modules | index($m)) | [.path,.target // .path] | @tsv
  ' ../manifest.json | while read -r src dest; do
    if [[ $dest == */* ]]; then mkdir -p "$port/${dest%/*}"; fi
    if [ "$dest" = .claude/settings.json ] && [ -f "$port/$dest" ]; then
      jq -s '.[0].permissions.deny += .[1].permissions.deny | .[0]' "../kit/$src" "$port/$dest" > "$port/merged"
      mv "$port/merged" "$port/$dest"
      continue
    fi
    review_filter='/<!-- review:begin -->/,/<!-- review:end -->/d'
    if [[ $selection == *review* ]]; then review_filter='/<!-- review:(begin|end) -->/d'; fi
    sed -E -e "$review_filter" -e 's/\{\{[A-Z_]+\}\}/example/g; s/PORT:/filled/g; s/<!-- (board|ui)/<!-- filled/g; s/# (board|ui)/# filled/g' "../kit/$src" > "$port/$dest"
  done
  jq --arg s "$selection" '.kit.modules=($s|split(" ")) | .kit.version="unreleased"' ../kit/.github/agent-workflow.json |
    sed 's/{{[A-Z_]*}}/example/g' > "$port/.github/agent-workflow.json"
  if [ -f "$port/local" ]; then
    cat "$port/local" >> "$shared/planner/SKILL.md"
    grep -q 'local instructions' "$shared/planner/SKILL.md"
    grep -q 'local' "$port/.claude/settings.json"
  fi
  ../tools/check-kit.sh --target "$port"
  # Every port links the prompt skill. Claude ports have a second entry point.
  prompt=.agent-workflow/skills/ramble-to-prompt/SKILL.md
  cmp "../kit/$prompt" "$port/$prompt"
  entry="$port/AGENTS.md"
  if [[ $selection == *claude* ]]; then
    entry="$port/.claude/skills/ramble-to-prompt/SKILL.md"
  fi
  cp "$entry" "$port/original"
  sed 's|skills/ramble-to-prompt/|skills/missing/|g' "$port/original" > "$entry"
  if ../tools/check-kit.sh --target "$port" 2>/dev/null; then echo "accepted broken prompt link" >&2; exit 1; fi
  mv "$port/original" "$entry"
  # Agent merges are off as installed. Turned on, the merge deny has to go.
  config="$port/.github/agent-workflow.json"
  grep -qF '"agent_merges": false' "$config"
  cp "$config" "$port/config-off"
  sed 's/"agent_merges": false/"agent_merges": true/' "$port/config-off" > "$config"
  if [[ $selection == *claude* ]]; then
    if out=$(../tools/check-kit.sh --target "$port" 2>&1); then echo "accepted a merge deny with agent merges on" >&2; exit 1; fi
    grep -q 'denies gh pr merge' <<< "$out"
    cp "$port/.claude/settings.json" "$port/settings"
    jq '.permissions.deny |= map(select(. != "Bash(gh pr merge)" and . != "Bash(gh pr merge *)")) + ["Bash(gh pr merge *--admin*)", "Bash(gh pr merge *--auto*)"] |
      .permissions.allow = ["Bash(gh pr merge *)"]' \
      "$port/settings" > "$port/.claude/settings.json"
    ../tools/check-kit.sh --target "$port"
    mv "$port/settings" "$port/.claude/settings.json"
  else
    ../tools/check-kit.sh --target "$port"
  fi
  mv "$port/config-off" "$config"
  cmp ../kit/.agent-workflow/skills/planner/tracker.graphql "$shared/planner/tracker.graphql"
  check plan "$shared/planner/plan.jq"
  check progress "$shared/progress/progress.jq"
  if [[ $selection == *review* ]]; then
    grep -qF 'gh pr checks' "$port/AGENTS.md"
    workflow="$port/.github/workflows/claude-review.yml"
    grep -qE '^ +id-token: write$' "$workflow"
    if grep -qE '^ +github_token:' "$workflow"; then exit 1; fi
    grep -qF 'claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}' "$workflow"
    grep -qF 'pull-requests: write' "$workflow"
    grep -qF 'contents: read' "$workflow"
    grep -qF 'checks: read' "$workflow"
    grep -qF 'Fail when this PR changes this workflow file' "$workflow"
    if grep -Eq 'contents: write|checks: write' "$workflow"; then exit 1; fi
  elif [ -f "$port/.github/workflows/claude-review.yml" ] ||
       grep -E 'claude-review.yml|gh pr checks|Wait for (the review|re-review)' "$port/AGENTS.md" "$port/docs/WORKFLOW.md"; then
    exit 1
  fi
  if [[ $selection == *claude* ]]; then
    grep -qF '.agent-workflow/skills/planner/SKILL.md' "$port/.claude/skills/planner/SKILL.md"
    if [[ $selection != *review* ]]; then
      cp "$shared/planner/SKILL.md" "$port/.claude/skills/planner/SKILL.md"
    else
      mv "$port/.github/workflows/claude-review.yml" "$port/removed"
    fi
  else
    [ ! -e "$port/.claude" ] && [ ! -e "$port/CLAUDE.md" ] || exit 1
    mv "$shared/progress/SKILL.md" "$port/removed"
  fi
  if ../tools/check-kit.sh --target "$port" 2>/dev/null; then echo "accepted incomplete port" >&2; exit 1; fi
done
# A port of a version this clone has no tag for is reported as that, not as a broken port.
sed 's/"unreleased"/"0.0.0"/' "$ports/core/.github/agent-workflow.json" > "$ports/config"
mv "$ports/config" "$ports/core/.github/agent-workflow.json"
if out=$(../tools/check-kit.sh --target "$ports/core" 2>&1); then echo "accepted unknown version" >&2; exit 1; fi
grep -q 'cannot check a port of v0.0.0' <<< "$out"
if grep -q missing <<< "$out"; then exit 1; fi
echo "ok: installed ports"
