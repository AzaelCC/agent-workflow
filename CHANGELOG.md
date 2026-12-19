# Changelog

Each release says what changed under `kit/` and what a port must do about it beyond applying the
diff (PORTING.md, Update). Versions follow semver: a major version changes the process itself
(labels, the brief's sections, the config's shape), and an update across it asks more of the
maintainer.

## Unreleased

## 0.1.0 (2026-12-18)

First release, extracted from the project where the workflow was developed.

- The `core` module: `AGENTS.md`, `WORKFLOW.md`, `REVIEW.md`, the `/plan` and `/progress` skills,
  issue forms, PR template, PRD, design and ADR templates, ADR 0001, the Claude review workflow,
  and the Claude Code deny rules.
- The `ui` module: mockup rounds, `DESIGN.md`, screenshot checks.
- The planning reports need only `gh`: one GraphQL query (`tracker.graphql`) formatted by `gh`'s
  built-in jq (`plan.jq`, `progress.jq`). Hotspots, flags and the maintainer come from
  `.github/agent-workflow.json`. The checks that need git (links on `main`, designs changed since a
  brief) are commands in the plan skill. Nothing is added to the target's stack.
