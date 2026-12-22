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

**Goal.** One maintainer can name a batch of issues and get back reviewed PRs, doing less than when
starting each agent by hand. The maintainer sets direction, answers questions and merges only what
needs their judgement.

**Exit criteria.**

- In a port with one shared `gh` login, a dispatched batch reaches green, reviewed PRs. The maintainer
  only names it, answers questions and merges what needs them.
- In a port that allows it, a worker has merged its own PR, the coordinator has merged one, and one was
  left to the maintainer, each for the reason `docs/REVIEW.md` §6 gives.
- In that batch, an issue that was blocked starts from fresh `main` after its blocker is merged.
- Claude Code, Codex and OpenCode have each worked on a dispatched task.

**Features.**

| Feature | PRD | Design | Issue |
|---|---|---|---|
| Dispatch a batch of issues | n/a | n/a ([ADR 0007](adr/0007-dispatch-with-the-sessions-own-access.md), [ADR 0008](adr/0008-agents-merge-what-does-not-need-the-maintainer.md)) | [#44](https://github.com/AzaelCC/agent-workflow/issues/44) |

## Later

Nothing here is planned.

Let experience in ports decide what to add. Running without the maintainer present is a candidate. So
are separate accounts for agents, which would let GitHub enforce who merges, if the written rule in
[ADR 0008](adr/0008-agents-merge-what-does-not-need-the-maintainer.md) proves too weak.
