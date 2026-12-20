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

# The manifest's file entries as "path module" lines, read with grep so a port needs no jq.
manifest_files() {
  tr -d '\n' < "$root/manifest.json" |
    grep -oE '"path": *"[^"]*", *"class": *"[^"]*", *"module": *"[^"]*"' |
    sed -E 's/"path": *"([^"]*)".*"module": *"([^"]*)"/\1 \2/'
}

if [ "${1-}" = --target ]; then
  target=${2:?usage: check-kit.sh --target <dir>}
  config="$target/.github/agent-workflow.json"
  [ -f "$config" ] || { echo "- .github/agent-workflow.json is missing: the kit is not installed" >&2; exit 1; }
  modules=core
  grep -q '"ui"' "$config" && modules="core ui"
  grep -Eq '"maintainer": *"[^"{]+"' "$config" || problem ".github/agent-workflow.json: no maintainer"
  while read -r path module; do
    [[ " $modules " == *" $module "* ]] || continue
    # ADR 0001 may have taken another number in a project that already had ADRs.
    [[ $path == docs/adr/0001-* ]] && continue
    file="$target/$path"
    if [ ! -f "$file" ]; then problem "$path: missing"; continue; fi
    while IFS= read -r hit; do problem "$path:$hit"; done < <(
      grep -nE '\{\{[A-Z_]+\}\}|\bPORT:|<!-- ui(:begin|:end)? -->|#[[:space:]]*ui(:begin|:end)?[[:space:]]*$' "$file")
  done < <(manifest_files)
  [ $problems -eq 0 ] && echo "The port is complete." || exit 1
  exit 0
fi

command -v jq > /dev/null || { echo "check-kit.sh needs jq to check the kit" >&2; exit 2; }
cd "$root"

jq empty manifest.json || problem "manifest.json: not valid JSON"
listed=$(jq -r '.files[].path' manifest.json | sort)
present=$(cd kit && find . -type f | sed 's|^\./||' | sort)
while read -r path; do [ -n "$path" ] && problem "$path: in kit/ but not in manifest.json"; done < <(comm -23 <(echo "$present") <(echo "$listed"))
while read -r path; do [ -n "$path" ] && problem "$path: in manifest.json but not in kit/"; done < <(comm -13 <(echo "$present") <(echo "$listed"))
while read -r bad; do problem "$bad"; done < <(jq -r '. as $m | .files[]
  | (select($m.classes[.class] == null) | "\(.path): unknown class \(.class)"),
    (select($m.modules[.module] == null) | "\(.path): unknown module \(.module)")' manifest.json)

# ui markers: blocks balanced and not nested, in the files a port installs.
while IFS= read -r file; do
  while read -r bad; do problem "$file: $bad"; done < <(awk '
    /<!-- ui:begin -->|#[[:space:]]*ui:begin/ { if (open) print "line " NR ": ui:begin inside the block opened on line " open; open = NR; next }
    /<!-- ui:end -->|#[[:space:]]*ui:end/ { if (!open) print "line " NR ": ui:end without ui:begin"; open = 0 }
    END { if (open) print "line " open ": ui:begin is never closed" }' "$file")
done < <(find kit -type f)

# ui markers in Markdown: installing without ui (blocks cut) or with it (markers deleted) leaves no
# two blank lines in a row, and joins no two paragraphs where lines were removed. A block between
# paragraphs starts right after the paragraph above, with its own blank line inside:
# `<!-- ui:begin -->`, a blank line, the text, `<!-- ui:end -->`, then the blank line below.
# Lists, headings, tables, comments and fences may meet without a blank line, so only two plain
# text lines count as a join.
while IFS= read -r file; do
  for mode in without with; do
    while read -r bad; do problem "$file: $bad"; done < <(awk -v mode="$mode" '
      function text(line) {
        return line !~ /^[[:space:]]*$/ && line !~ /^[[:space:]]*([-*+][[:space:]]|[0-9]+\.[[:space:]]|#|\||<!--|```)/
      }
      /<!-- ui:begin -->/ { inside = 1; removed = 1; next }
      /<!-- ui:end -->/ { inside = 0; removed = 1; next }
      inside && mode == "without" { next }
      # A line ending in <!-- ui --> sits inside its own paragraph or list: removing it joins nothing.
      /<!-- ui -->[[:space:]]*$/ && mode == "without" { next }
      { blank = ($0 ~ /^[[:space:]]*$/)
        if (blank && previous) print "line " NR ": two blank lines in a row once installed " mode " ui"
        if (removed && text($0) && text(last)) print "line " NR ": joins the paragraph above once installed " mode " ui"
        previous = blank; last = $0; removed = 0 }' "$file")
  done
done < <(find kit -name '*.md' -type f)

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
