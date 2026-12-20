# Roadmap

Where agent-workflow is going, one phase at a time. Each phase has a goal, the exit criteria that end
it, and its features. Live progress is on GitHub: each phase is a milestone, each feature an issue
whose sub-issues are its tasks. This file holds no task lists and no task status; see
[WORKFLOW.md](WORKFLOW.md).

Changes to this file go through a PR the maintainer merges.

| Phase | Status | Milestone |
|---|---|---|
| [0. Extraction](#phase-0-extraction) | Done | [Phase 0: Extraction](https://github.com/AzaelCC/agent-workflow/milestone/1) |
| [1. Proven in use](#phase-1-proven-in-use) | In progress | [Phase 1: Proven in use](https://github.com/AzaelCC/agent-workflow/milestone/2) |

## Phase 0: Extraction

**Goal.** The workflow worked out on one app is a kit any repository can install: generic text,
placeholders, a manifest, a porting runbook, and checks that keep it consistent. Released as
v0.1.0.

## Phase 1: Proven in use

**Goal.** The kit runs on this repository and on at least one outside project, and moving a port
to a newer version is routine.

**Exit criteria.**

- This repository runs on its own kit, and `tools/check-kit.sh --target .` passes in CI.
- At least one outside project runs on the kit.
- A port has been updated across a release by following PORTING.md alone, with no fix by hand
  that the kit did not then take up.
- The open bugs found while porting are closed.

**Features.**

| Feature | PRD | Design | Issue |
|---|---|---|---|
| Run the kit on its own repository | n/a | n/a | [#9](https://github.com/AzaelCC/agent-workflow/pull/9) (a PR; no issue was filed) |

## Later

Ideas that belong to no phase yet. Nothing here is planned.
