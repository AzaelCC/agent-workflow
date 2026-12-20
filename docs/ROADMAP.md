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
| [2. Supervised autonomy](#phase-2-supervised-autonomy) | Not started | [Phase 2: Supervised autonomy](https://github.com/AzaelCC/agent-workflow/milestone/4) |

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

## Phase 2: Supervised autonomy

**Goal.** One maintainer can approve a feature and leave agents to work through its dependencies.
The maintainer sets direction, decides what is safe to delegate and reviews exceptions. Each time
the same judgment comes up, look for a check that would let the next run proceed safely.

The first capability pairs bounded dispatch with permission to merge well verified work. Either
alone leaves a wait between a prerequisite and the task it unlocks. A port can try dispatch with
maintainer-only merges first.

**Exit criteria.**

- In a port, one authorized run completes a prerequisite, merges it under the port's rules and
  starts the newly unblocked task from fresh `main` without another instruction. It leaves a
  high-risk change for the maintainer and reports what needs a decision.
- Claude Code, Codex and OpenCode can each coordinate a run and work on a task, including across
  harnesses. A run respects its scope and resource limits with subscription and API access.
- A port can keep its current workflow. Agent merges stay disabled wherever GitHub cannot enforce
  the safeguards. Tests show that missing or stale evidence cannot authorize a merge.
- From issues and PRs alone, the maintainer can compare outcomes by model and harness, account
  for failed attempts and explain what would make each weak or partial verification stronger.

**Features.**

| Feature | PRD | Design | Issue |
|---|---|---|---|
| Bounded dispatch and verification-based merging | n/a | [0001](design/0001-supervised-autonomy.md) | [#42](https://github.com/AzaelCC/agent-workflow/issues/42) (retrospective) |

The [harness portability spike](https://github.com/AzaelCC/agent-workflow/issues/21) informs the
adapters and migration. Early improvements also help manual ports. Record evidence and model use
in PRs, let reviewers challenge direct requests, and include task maps and roadmap links in the
work that establishes them where possible.

## Later

Nothing here is planned.

Let experience in ports decide what to add. Automate retrospectives and refine model selection
when there are enough comparable runs. Add independent behavioral verification where reviews
miss defects. Consider stacking if dependencies still dominate waiting time, continuous dispatch
if bounded runs prove reliable, and a dedicated runtime only if skills and host loops repeatedly
lose work or exceed their limits.
