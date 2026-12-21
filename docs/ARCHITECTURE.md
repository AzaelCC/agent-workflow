# agent-workflow architecture

agent-workflow is a kit of process files (agent instructions, a workflow, review rules, issue
forms, two shared skills and optional review) that a coding agent installs into another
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
- **Claude Code, Codex or OpenCode** for planning. Follow the skill links in AGENTS.md.
  Claude Code also provides slash shortcuts. The optional review uses the Claude GitHub
  app, `claude-code-action` and a `CLAUDE_CODE_OAUTH_TOKEN` secret.
- **bash and jq**, only for the scripts in `setup/` and `tools/`, which run from a clone of the
  kit and are never installed.

## Repository layout

Listed in [AGENTS.md](../AGENTS.md#layout).

## Components

- **The kit** (`kit/`): source files selected by module. Project-specific
  parts are `{{…}}` placeholders and PORT notes; `ui`, `board`, `dispatch` and `review` have inline markers.
  Select `claude`, `codex` or `opencode` entry points separately from the review workflow.
- **The manifest** (`manifest.json`): for each kit file, its class, which says how it is installed
  and updated (`kit` replaced, `adapted` merged hunk by hunk, `project` left alone), and its
  module. The optional `target` maps Claude shortcuts to `.claude/skills/`. Other paths
  stay the same. The manifest also defines the placeholders.
- **The runbook** (`PORTING.md`): what the porting agent does, install and update. An update is
  driven by the changelog and `git diff` between two release tags.
- **The planning reports**: `tracker.graphql` reads the tracker in one request; `plan.jq` and
  `progress.jq` format it. They run through `gh api graphql --jq`, so a port needs nothing else.
- **The optional dispatcher** uses the host loop, existing claims and installed harness
  adapters for one approved run. The host enforces limits and stops jobs. Merges default to manual.
  The trusted host uses `observe.jq` to compare requests with fresh inputs and the PR.
  After separate enablement it can build a SHA-bound squash body for the integration.
  Only the integration sends it. The kit ships no runtime.
- **The GitHub setup** (`setup/`): labels, merge settings and the ruleset (`github.sh`), and the
  board for ports with the `board` module (`BOARD.md`). Use `--check-merges` for a read-only inspection.
- **This repository's own port**: the root `AGENTS.md`, `docs/`, `.claude/` and `.github/` are an
  install of the kit, updated from it by the rule in AGENTS.md (Releasing, step 4).
- **Releases**: `VERSION` and `CHANGELOG.md`. Merging a change to `VERSION` on `main` tags it
  `v<version>` (`.github/workflows/tag-release.yml`), the tag a port installs.

## Principles

- **One home per question.** Durable thinking in the repo, live state on GitHub
  ([ADR 0001](adr/0001-plan-in-the-repo-track-on-github.md)).
- **Generic, or a placeholder.** Kit text names no project; what differs is filled in on install.
- **Updates are diffs.** A port records its version, and an update applies only what changed
  since, by meaning, into text the project has made its own.

## Testing

- `tools/test.sh` runs the report filters on a fixed tracker (`tools/fixtures/`) and compares the
  output with the expected reports. It also checks example execution records and tests merge
  decisions offline against synthetic requests. These tests have no merge authority.
- `tools/check-kit.sh` checks the kit: the manifest matches `kit/`, destinations are unique,
  adapters and shortcut links exist, markers of each inline module are balanced and leave no doubled or missing blank line when cut, every
  placeholder is defined, and nothing names the project the kit came from. With
  `--target .` it checks this repository's port: every file present and nothing left to fill.
- CI runs both, and `bash -n` on the scripts, on every PR.
- `tools/test-ports.sh` checks a clean install, a simulated update and a mixed selection
  with both reports. This repository's own port exercises the full runbook. It is updated at least every third release, and sooner when a
  release changes what is used here day to day (AGENTS.md, Releasing), so the update flow runs
  often, across one to three versions at a time, as a port's update would.
