# agent-workflow architecture

agent-workflow is a kit of process files (agent instructions, a workflow, review rules, issue
forms, shared skills and optional review) that a coding agent installs into another
repository and later updates. This document describes the kit as it is built today and the
principles it rests on. Individual decisions and their reasons are ADRs in [adr/](adr/); how each
feature is built is in [design/](design/); where the project is going is in
[ROADMAP.md](ROADMAP.md). Update this file in the same PR as the change that alters what it
describes.

## Goals

- A project adopts the whole process by asking an agent to, and gets the kit's improvements later
  the same way, without losing what it has made its own.
- Nothing about the target's stack is assumed or added.

## What agent-workflow depends on

- **GitHub**: issues, sub-issues, blocked-by links, milestones, Projects, rulesets.
- **The GitHub CLI**, whose built-in jq formats the planning reports in a port.
- **A coding agent that reads `AGENTS.md`**, such as Claude Code, Codex or OpenCode. Claude Code also
  gets slash shortcuts. The optional review uses the Claude
  GitHub App, `claude-code-action` and a `CLAUDE_CODE_OAUTH_TOKEN` secret.
- **bash and jq**, only for the scripts in `setup/` and `tools/`, which run from a clone of the
  kit and are never installed.

## Repository layout

Listed in [AGENTS.md](../AGENTS.md#layout).

## Components

- **The kit** (`kit/`): source files selected by module. Project-specific
  parts are `{{…}}` placeholders and PORT notes; `ui`, `board` and `review` have inline markers.
- **The manifest** (`manifest.json`): for each kit file, its class, which says how it is installed
  and updated (`kit` replaced, `adapted` merged hunk by hunk, `project` left alone), and its
  module. The optional `target` maps Claude shortcuts to `.claude/skills/`. Other paths
  stay the same. The manifest also defines the placeholders.
- **The runbook** (`PORTING.md`): what the porting agent does, install and update. An update is
  driven by the changelog and `git diff` between two release tags.
- **The planning reports**: `tracker.graphql` reads the tracker in one request; `plan.jq` and
  `progress.jq` format it. They run through `gh api graphql --jq`, so a port needs nothing else.
- **The skills**: `progress` reports, `planner` plans and slices, `dispatch` runs a batch, and
  `ramble` turns rough notes into a prompt for another agent. Each skill has one shared
  file any coding agent can follow. The `claude` module adds slash shortcuts to them.
- **The GitHub setup** (`setup/`): labels, merge settings and the ruleset (`github.sh`), and the
  board for ports with the `board` module (`BOARD.md`).
- **This repository's own port**: the root `AGENTS.md`, `docs/`, `.claude/` and `.github/` are an
  install of the kit, updated from it by the rule in AGENTS.md (Releasing, step 4).
- **Releases**: `VERSION` and `CHANGELOG.md`. Merging a change to `VERSION` on `main` tags it
  `v<version>` (`.github/workflows/tag-release.yml`), the tag a port installs.

## Dispatch

A maintainer names a batch of issues in a live session. That session starts one worker per issue, in
separate worktrees, and each worker follows the port's `AGENTS.md` from branch to reviewed PR with the
`gh` login the session has. The coordinator checks the PRs, passes questions on and starts blocked
issues once their blockers are merged. The work has no state beyond the
issues, branches and PRs on GitHub, so an interrupted batch is picked up from there
([ADR 0007](adr/0007-dispatch-with-the-sessions-own-access.md)). The coordinator also keeps notes on
workflow friction in `DISPATCH.md`, a temporary file that is never committed, to suggest kit issues
when the batch ends.

The maintainer merges, unless the port sets `agent_merges` in `.github/agent-workflow.json`. Then the
rating at the end of the independent review decides between the author, the coordinator and the
maintainer (`docs/REVIEW.md` §6). It is a written rule: the agents share the maintainer's login, so
GitHub enforces only the PR and its green CI
([ADR 0008](adr/0008-agents-merge-what-does-not-need-the-maintainer.md)).

## Principles

- **One home per question.** Durable thinking in the repo, live state on GitHub
  ([ADR 0001](adr/0001-plan-in-the-repo-track-on-github.md)).
- **Generic, or a placeholder.** Kit text names no project; what differs is filled in on install.
- **Updates are diffs.** A port records its version, and an update applies only what changed
  since, by meaning, into text the project has made its own.

## Testing

- `tools/test.sh` runs the report filters on a fixed tracker (`tools/fixtures/`) and compares the
  output with the expected reports.
- `tools/check-kit.sh` checks the kit: the manifest matches `kit/`, destinations are unique,
  skills and shortcuts link up, markers of each inline module are balanced and leave no doubled or missing blank line when cut, every
  placeholder is defined, and nothing names the project the kit came from. With
  `--target .` it checks this repository's port against the manifest of the version it installed: every file present and
  nothing left to fill.
- CI runs both, and `bash -n` on the scripts, on every PR.
- `tools/test-ports.sh` installs each selection of modules into a disposable port, one of them over
  existing files, and runs both reports. This repository's own port exercises the full runbook. It is updated at least every third release, and sooner when a
  release changes what is used here day to day (AGENTS.md, Releasing), so the update flow runs
  often, across one to three versions at a time, as a port's update would.
