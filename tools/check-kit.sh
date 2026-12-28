#!/usr/bin/env bash
# Checks the kit, or a repository the kit was ported to.
#
#   tools/check-kit.sh                  the kit: manifest, markers, placeholders, no leftovers (needs jq)
#   tools/check-kit.sh --target <dir>   a port: every file present, nothing left to fill (grep only)
#
# Exits non-zero and lists each problem when there is one.
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
problems=0
problem() { echo "- $*" >&2; problems=$((problems + 1)); }

# The kit's manifest. A port is checked against the one it installed (below).
manifest=$(cat "$root/manifest.json")

# The manifest's file entries as "path module" lines, read without jq in target mode.
manifest_files() {
  awk -F'"' '
    /"path":/   { path=$4 }
    /"module":/ { module=$4 }
    /"target":/ { path=$4 }
    /^[[:space:]]*}/ && path { print path, module; path="" }
  ' <<< "$manifest"
}

# The optional modules (every module but core), from the manifest's "modules" object, read with sed.
read_modules() {
  optional=$(sed -n '/"modules": {/,/}/p' <<< "$manifest" | sed 1d | grep -oE '^ *"[a-z]+":' | tr -d ' ":' | grep -vx core)
  names=$(echo $optional | tr ' ' '|')
}
read_modules

if [ "${1-}" = --target ]; then
  target=${2:?usage: check-kit.sh --target <dir>}
  config="$target/.github/agent-workflow.json"
  [ -f "$config" ] || { echo "- .github/agent-workflow.json is missing: the kit is not installed" >&2; exit 1; }
  # Between two updates the kit's own files move on: use the manifest of the version installed, when
  # this clone has its tag.
  version=$(tr -d '\r\n' < "$config" | sed -nE 's/.*"version": *"([^"]*)".*/\1/p')
  if installed=$(git -C "$root" show "v$version:manifest.json" 2> /dev/null); then
    manifest=$installed
    read_modules
  elif [ "$version" != unreleased ]; then
    # test-ports.sh installs the working copy as "unreleased".
    echo "- cannot check a port of v$version: its tag is not in this clone of the kit. Run: git -C \"$root\" fetch --tags" >&2
    exit 1
  fi
  modules=core
  selection=$(tr -d '\r\n' < "$config" | grep -oE '"modules": *\[[^]]*\]')
  for m in $optional; do [[ $selection == *"\"$m\""* ]] && modules="$modules $m"; done
  for m in $(grep -oE '"[^"]+"' <<< "$selection" | tr -d '"' | tail -n +2); do
    [[ " $modules " == *" $m "* ]] || problem "unknown module: $m"
  done
  grep -Eq '"maintainer": *"[^"{]+"' "$config" || problem ".github/agent-workflow.json: no maintainer"
  # Claude Code's deny rule would block every merge the port allows.
  if grep -Eq '"agent_merges": *true' "$config" &&
     cat "$target/.claude/settings.json" 2> /dev/null | tr -d '\r\n' | grep -oE '"deny": *\[[^]]*\]' |
       grep -qF -e '"Bash(gh pr merge)"' -e '"Bash(gh pr merge *)"'; then
    problem ".claude/settings.json: denies gh pr merge, but agent_merges is on (PORTING.md, Agent merges)"
  fi
  entries=$(manifest_files)
  [ -n "$entries" ] || problem "empty manifest file list"
  while read -r path module; do
    [[ " $modules " == *" $module "* ]] || continue
    # ADR 0001 may have taken another number in a project that already had ADRs.
    [[ $path == docs/adr/0001-* ]] && continue
    file="$target/$path"
    if [ ! -f "$file" ]; then problem "$path: missing"; continue; fi
    while IFS= read -r hit; do problem "$path:$hit"; done < <(
      grep -nE "\\{\\{[A-Z_]+\\}\\}|\\bPORT:|<!-- ($names)(:begin|:end)? -->|#[[:space:]]*($names)(:begin|:end)?[[:space:]]*\$" "$file")
  done <<< "$entries"
  for role in planner progress dispatch ramble-to-prompt; do
    skill=".agent-workflow/skills/$role/SKILL.md"
    grep -q "^$skill " <<< "$entries" || continue   # not in the version installed
    grep -qF "$skill" "$target/AGENTS.md" || problem "AGENTS.md: missing $skill"
    entry="$target/.claude/skills/$role/SKILL.md"
    if [ -f "$entry" ]; then
      grep -qF "$skill" "$entry" || problem "$entry: duplicate role instead of shortcut"
    fi
  done
  [ $problems -eq 0 ] && echo "The port is complete." || exit 1
  exit 0
fi

command -v jq > /dev/null || { echo "check-kit.sh needs jq to check the kit" >&2; exit 2; }
# Native jq on Windows ends lines with CRLF; drop the CR so its output compares with LF text.
jq() { command jq "$@" | tr -d '\r'; }
cd "$root"

jq empty manifest.json || problem "manifest.json: not valid JSON"
listed=$(jq -r '.files[].path' manifest.json | sort)
present=$(cd kit && find . -type f | sed 's|^\./||' | sort)
while read -r path; do [ -n "$path" ] && problem "$path: in kit/ but not in manifest.json"; done < <(comm -23 <(echo "$present") <(echo "$listed"))
while read -r path; do [ -n "$path" ] && problem "$path: in manifest.json but not in kit/"; done < <(comm -13 <(echo "$present") <(echo "$listed"))
while read -r bad; do problem "$bad"; done < <(jq -r '. as $m | .files[]
  | (select($m.classes[.class] == null) | "\(.path): unknown class \(.class)"),
    (select($m.modules[.module] == null) | "\(.path): unknown module \(.module)")' manifest.json)

# Every entry point leads to the same installed role and report files.
while read -r duplicate; do problem "$duplicate: duplicate destination"; done < <(
  jq -r '.files[] | .target // .path' manifest.json | sort | uniq -d)
for role in planner progress dispatch ramble-to-prompt; do
  skill=".agent-workflow/skills/$role/SKILL.md"
  shortcut=".agent-workflow/shortcuts/claude/$role/SKILL.md"
  jq -e --arg s "$skill" --arg c "$shortcut" --arg t ".claude/skills/$role/SKILL.md" '
    any(.files[]; .path == $s and .module == "core" and .target == null) and
    any(.files[]; .path == $c and .module == "claude" and .target == $t)' manifest.json >/dev/null ||
    problem "$role: missing shared skill or shortcut"
  for f in kit/AGENTS.md "kit/$shortcut"; do
    grep -qF "$skill" "$f" || problem "$f: missing $skill"
  done
done
if grep -rEn '\.claude/skills/|kit/\.agent-workflow/skills/' kit; then problem "stale skill path"; fi

# Module markers: blocks balanced and not nested, in the files a port installs.
for m in $optional; do
while IFS= read -r file; do
  while read -r bad; do problem "$file: $bad"; done < <(awk -v m="$m" '
    $0 ~ "<!-- " m ":begin -->|#[[:space:]]*" m ":begin" { if (open) print "line " NR ": " m ":begin inside the block opened on line " open; open = NR; next }
    $0 ~ "<!-- " m ":end -->|#[[:space:]]*" m ":end" { if (!open) print "line " NR ": " m ":end without " m ":begin"; open = 0 }
    END { if (open) print "line " open ": " m ":begin is never closed" }' "$file")
done < <(find kit -type f)
done

# Module markers in Markdown: installing without a module (blocks cut) or with it (markers deleted) leaves no
# two blank lines in a row, and joins no two paragraphs where lines were removed. A block between
# paragraphs starts right after the paragraph above, with its own blank line inside:
# `<!-- ui:begin -->`, a blank line, the text, `<!-- ui:end -->`, then the blank line below.
# Lists, headings, tables, comments and fences may meet without a blank line, so only two plain
# text lines count as a join.
# Each module is checked on its own, with the other modules' markers deleted and their text kept;
# then the default install, without any optional module (m = "$names", all cut at once).
for m in $optional "$names"; do
while IFS= read -r file; do
  for mode in without with; do
    [ "$m" = "$names" ] && [ $mode = with ] && continue
    while read -r bad; do problem "$file: $bad"; done < <(awk -v mode="$mode" -v m="$m" -v names="$names" '
      function text(line) {
        return line !~ /^[[:space:]]*$/ && line !~ /^[[:space:]]*([-*+][[:space:]]|[0-9]+\.[[:space:]]|#|\||<!--|```)/
      }
      $0 ~ "<!-- (" m "):begin -->" { inside = 1; removed = 1; next }
      $0 ~ "<!-- (" m "):end -->" { inside = 0; removed = 1; next }
      # Another module, installed: its block markers go, its text stays.
      $0 ~ "^[[:space:]]*<!-- (" names "):(begin|end) -->[[:space:]]*$" { removed = 1; next }
      inside && mode == "without" { next }
      # A line ending in its marker sits inside its own paragraph or list: removing it joins nothing.
      $0 ~ "<!-- (" m ") -->[[:space:]]*$" && mode == "without" { next }
      { blank = ($0 ~ /^[[:space:]]*$/)
        if (blank && previous) print "line " NR ": two blank lines in a row once installed " mode " " m
        if (removed && text($0) && text(last)) print "line " NR ": joins the paragraph above once installed " mode " " m
        previous = blank; last = $0; removed = 0 }' "$file")
  done
done < <(find kit -name '*.md' -type f)
done

# Every placeholder used is defined; nothing names the project the kit came from.
defined=$(jq -r '.placeholders | keys[]' manifest.json)
scanned=$(find kit examples setup -type f; echo README.md; echo PORTING.md; echo CHANGELOG.md)
while IFS=: read -r file line placeholder; do
  grep -qxF "$placeholder" <<< "$defined" || problem "$file:$line: undefined placeholder $placeholder"
done < <(grep -noE '\{\{[A-Z_]+\}\}' $scanned)
while IFS= read -r hit; do problem "names the source project: $hit"; done < <(
  grep -niE '\b(xolo|hermes|pnpm|expo|electron|conduit)\b|AzaelCC/[a-z]' $scanned | grep -v 'AzaelCC/agent-workflow')

while IFS= read -r file; do jq empty "$file" 2> /dev/null || problem "$file: not valid JSON"; done < <(find kit tools -name '*.json')

[ $problems -eq 0 ] && echo "The kit is consistent." || exit 1
