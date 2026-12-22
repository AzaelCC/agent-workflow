# Design 0002: Harness portability

- **Status:** Superseded by [ADR 0007](../adr/0007-dispatch-with-the-sessions-own-access.md) (the shared skills stay)
- **Feature issue:** [#44](https://github.com/AzaelCC/agent-workflow/issues/44), spike #21
- **PRD:** n/a
- **Decisions:** [ADR 0003](../adr/0003-share-skills-across-harnesses.md)

## 1. One copy per role

Use **planner**, **orchestrator**, **worker** and **PR reviewer** in shared text.
Implement [design 0001 §3](0001-supervised-autonomy.md#3-one-bounded-run) with ordinary files.
The minimum invocation on any harness is “Read AGENTS.md and follow
`.agent-workflow/skills/planner/SKILL.md`”. Link each installed role from AGENTS.md.
Keep the query and filters beside their current skills, replacing the prefix
`.claude/skills/` with `.agent-workflow/skills/` in all callers, including tools and tests.

Use existing `kit.modules` selections. Add no vendor placeholders.

| Module | Files and behavior |
|---|---|
| core | AGENTS.md, shared skills and reports under `.agent-workflow/skills/` |
| claude | CLAUDE.md importing AGENTS.md, existing settings denies, adapter and Claude shortcuts |
| codex, opencode | Each installs its own adapter. Both read AGENTS.md directly. |
| review | Existing workflow, app and secret setup, independent of the local tools |

Put each adapter at `.agent-workflow/harnesses/<module>.md`. Select one or more installed
harnesses. Default existing installations to Claude and Claude review. Without the review
module, require a port-supplied reviewer with the same check and finding contract or keep
review and merging manual. Never infer a clean verdict from absence.

Preserve Claude's planner and progress shortcuts with tiny files whose only instruction is to
read the corresponding shared skill. Store them under `.agent-workflow/shortcuts/claude/`
in the kit, with the same relative suffix as the destination under `.claude/skills/`.
Give only these manifest entries an explicit `target` path. All others retain their path.
This keeps discoverable skill directories out of kit sources ([#18](https://github.com/AzaelCC/agent-workflow/issues/18)).
Use explicit file invocation on Codex and OpenCode. OpenCode can already see Claude shortcuts
when both are installed. Avoid a second registration under the same name.

## 2. Evidence and handoff

Local version and help probes confirmed the launch flags below. Run from a separate checkout
per task. The host supplies the approved model and brief as separate arguments.

| Harness | Discovery and launch | Permission check |
|---|---|---|
| Claude Code 2.1.337 | [Project skills](https://code.claude.com/docs/en/skills), [memory](https://code.claude.com/docs/en/memory), `claude -p --model MODEL BRIEF` | Inspect effective settings, tool list and permission mode. Keep existing denies. |
| Codex 0.179.0-alpha.5.1 | [AGENTS.md](https://developers.openai.com/codex/guides/agents-md/), [skills](https://developers.openai.com/codex/skills/), `codex exec --model MODEL --json BRIEF` | Check sandbox, approvals and the actual writable root. |
| OpenCode 2.6.5 | [Rules](https://opencode.ai/docs/rules/), [skills](https://opencode.ai/docs/skills/), `opencode run --model PROVIDER/MODEL --format json BRIEF` | Inspect [permissions](https://opencode.ai/docs/permissions/) including shell and external directories. |

Each adapter names the host wake mechanism, fresh launch, job handle, progress source, stop
operation and the mapping to the [attempt fields](0001-supervised-autonomy.md#6-what-the-next-agent-can-learn).
Keep scheduling decisions in the shared skill. Local command filters alone cannot establish
GitHub permissions. Do not pass maintainer credentials to workers.

No model sessions were launched. Before unattended use, test each adapter both ways in a
disposable port. Wake the coordinator twice on one assignment. Confirm a single worker in
the intended checkout, selected model, progress and a readable outcome. Try writing a harmless
marker outside its checkout and verify denial. Stop mid-task, verify all writers are gone and
check that a restart preserves limits. Repeat with a different worker harness. Missing wake,
isolation or confirmed stop precludes unattended handoff. An unsupported permission boundary
requires a different host or declining the task.

### Local guards

Keep Claude's settings denies on main pushes, force pushes and merges. For Codex and
OpenCode install the adapter only. Record all three local guards as unavailable by default.
[Codex rules](https://developers.openai.com/codex/rules/) can forbid command prefixes outside
the sandbox, with no equivalent guarantee for commands inside it. OpenCode v2 can deny
shell patterns through `permissions.shell` but matching depends on rule order and version.
Leave existing user policies intact. Neither control covers every route to GitHub.

In #47 replace unconditional settings claims in AGENTS, WORKFLOW and setup output with
the selected harness's actual protection. For each missing guard require equivalent
host restrictions on writes and credentials or decline the assignment. A ruleset that
only protects main cannot prevent a merge or force pushes to task branches. Test all three
forbidden actions with disposable identities before allowing unattended writes.

## 3. Inventory and migration

Inventory against f2b410c. Reproduce with
`git grep -inE 'claude|anthropic|opus' f2b410c -- kit manifest.json PORTING.md setup`
and `git ls-tree -r --name-only f2b410c kit`. Numbers refer to that revision.

| Change | Locations |
|---|---|
| Wording only | kit/docs/WORKFLOW.md 3,38,40,107,112,144,200,210,219,327,329, kit/docs/adr/0001… 8 (new installs only), kit/AGENTS.md 164, kit/CONTRIBUTING.md 52, planner/SKILL.md 3, PORTING.md 185 |
| Shared paths | planner/SKILL.md 38,40,42, plan.jq 6, tracker.graphql 2, progress/SKILL.md 13,15,18, task.yml 70, WORKFLOW 156, manifest 101–121, PORTING 132–136 |
| Select by reviewer | kit/.github/workflows/claude-review.yml (name, concurrency, self-check, action, OAuth, arguments and model), AGENTS 60,78,210, WORKFLOW 233, REVIEW 3, manifest 162, PORTING 155,173,218, setup/github.sh 104–106 |
| Per-harness equivalent | kit/CLAUDE.md, kit/.claude/settings.json, AGENTS 107, WORKFLOW 241,284,295, manifest 32–35,95, PORTING 53–54,88, setup/github.sh 95 |

Keep the workflow filename and job `review` stable. Renaming would invalidate the self-check
and could strand required checks. Preserve fork and draft exclusions. Retain all installed
adapter and instruction paths in the sensitive-file list.

- **Existing Claude port, including this repo.** First add `claude` and `review` to
  `kit.modules` in `.github/agent-workflow.json`, retaining core and all existing selections,
  before filtering the updated manifest. Document that order in Unreleased and PORTING.
  Compare old paths against the installed tag. Carry local edits to the shared files, merge
  settings, then replace old skill bodies with shortcuts. Remove obsolete report copies only
  after checking callers and comparing both reports. Leave accepted ADRs alone. Update this
  repo through its normal post-release port PR.
- **Fresh Codex port.** Select core and codex, plus the project's reviewer. Install no Claude
  entry or settings. Keep work supervised until host controls are proven.
  Open the planner by path and compare both reports on the same tracker.

In #47 check source coverage, unique selected destinations, valid modules, adapter presence,
shortcut targets and missing or stale references. Test install and update with both examples
and a mixed selection. Make the target check use the destination and retain its grep-only
contract. Verify the root planner remains usable after reading kit files. The live discovery
test for #18 remains open until that layout ships.

## 4. Open questions and task map

#47 owns packaging and the migration above, including tests for a missing selected review
workflow and the discovery check in #18. #48 (Claude Code), #49 (Codex) and #50 (OpenCode)
must supply live evidence for discovery, permissions, wake, stop and checkout isolation.
Which hosts can enforce the missing guards remains open. #53 must exclude unsupported
assignments until the port proves those capabilities.
