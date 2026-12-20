# demo plan

Open issues and PRs from GitHub.

## Can start now (agent-ready, unblocked, no PR)
- #1 Issue 1
  Size S · complexity low · ambiguity low · verification strong · design 0001 §5.2 §5.3 §5.4; design 0002 · 2 criteria, 1 in scope · shared: ARCHITECTURE.md
- #2 Issue 2
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope · shared: NOTICE, ARCHITECTURE.md · device
- #7 Issue 7
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 0 criteria, 1 in scope
- #14 Issue 14
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #15 Issue 15
  Size S · complexity low · ambiguity low · verification strong · design 0001 §6 · 2 criteria, 1 in scope
- Note: #1 and #2 both edit ARCHITECTURE.md

## Waves (each wave can run in parallel once the one before it has merged)
1. #1 (ready), #2 (ready), #6 (draft PR #20), #7 (ready), #8 (not ready), #10 (not ready), #11 (not ready), #12 (not ready), #13 (not ready), #14 (ready), #15 (ready)
2. #3 (blocked), #5 (blocked)
3. #4 (blocked)

## Critical path (3 items)
#1 → #3 → #4

## Triage
- #4: blocked by #3, reason not stated
- #5: `agent-ready` with medium ambiguity
- #5: blocked by #2, reason not stated
- #7: `agent-ready` but the brief has no Goal, Acceptance criteria
- #8: implements docs/design/0001-client.md but is not a sub-issue of a feature
- #9: every sub-issue is closed: if its design is Accepted, slice it; if Implemented, close the feature
- #10: `decision`: the maintainer answered 2 days ago; act on it, then remove the label
- #11: `decision`: waiting for the maintainer for 10 days
- #12: no area label
- #12: no milestone
- #13: no type label (feature, task, bug or spike)
- #14: milestone "Phase 2: Later" differs from its feature #9 ("Phase 1: First release")
- #20: draft PR idle for 19 days
- #21: PR "Tidy the README" closes no issue

## Check against main (SKILL.md: links on main, designs changed since the brief, design status)
- #1 brief of 2026-12-01: docs/design/0001-client.md §5.2, §5.3, §5.4; docs/design/0002-storage.md (whole)
- #2 brief of 2026-12-01: docs/design/0001-client.md §4
- #3 brief of 2026-12-01: docs/design/0001-client.md §4
- #4 brief of 2026-12-01: docs/design/0001-client.md §4
- #5 brief of 2026-12-01: docs/design/0001-client.md §4
- #6 brief of 2026-12-01: docs/design/0001-client.md §4
- #7 brief of 2026-12-01: docs/design/0001-client.md §4
- #14 brief of 2026-12-01: docs/design/0001-client.md §4
- #15 brief of 2026-12-01: docs/design/0001-client.md §6
- feature #9: every sub-issue closed; design docs/design/0003-store.md

## Open work
- #1 Issue 1 [ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §5.2 §5.3 §5.4; design 0002 · 2 criteria, 1 in scope · shared: ARCHITECTURE.md
- #2 Issue 2 [ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope · shared: NOTICE, ARCHITECTURE.md · device
- #3 Issue 3 [blocked]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #4 Issue 4 [blocked]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #5 Issue 5 [blocked]
  Size M · complexity high · ambiguity medium · verification weak · design 0001 §4 · 2 criteria, 1 in scope
- #6 Issue 6 [draft PR #20]
  not assessed · design 0001 §4 · 2 criteria, 1 in scope
- #7 Issue 7 [ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 0 criteria, 1 in scope
- #8 Issue 8 [not ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §3 · 2 criteria, 1 in scope
- #10 Issue 10 [not ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #11 Issue 11 [not ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #12 Issue 12 [not ready]
  not assessed · device
- #13 Issue 13 [not ready]
  not assessed · 0 criteria, 0 in scope
- #14 Issue 14 [ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §4 · 2 criteria, 1 in scope
- #15 Issue 15 [ready]
  Size S · complexity low · ambiguity low · verification strong · design 0001 §6 · 2 criteria, 1 in scope
