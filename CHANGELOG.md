# Changelog

Each release says what changed under `kit/` and what a port must do about it beyond applying the
diff (PORTING.md, Update). Versions follow semver: a major version changes the process itself
(labels, the brief's sections, the config's shape), and an update across it asks more of the
maintainer.

## Unreleased

### Fixed

- **Private repositories** (#2). `CONTRIBUTING.md` and `.github/ISSUE_TEMPLATE/config.yml` assumed
  a public repository. They now carry PORT notes for who the guide is for, where to report a
  vulnerability, and the commit-email paragraph. A public port deletes the new notes and keeps its
  text; a private port fills them in as on install. Every port drops "See SECURITY.md." from the
  contact link's `about` unless it has a `SECURITY.md`.
- **Repositories without rulesets** (#1), such as a private repository on GitHub Free.
  `setup/github.sh` no longer stops at the ruleset step there: it says the plan has no rulesets,
  skips the step and finishes. `AGENTS.md` (Git) and `docs/WORKFLOW.md` (Running agents in
  parallel) have a PORT note after the passages that say what GitHub enforces. A port with the
  ruleset deletes the notes; a port without one replaces the passages as the notes say.

## 0.2.0 (2026-12-19)

### Changed

- **Breaking: the `plan` skill is now `planner`** (`.claude/skills/planner/`, invoked as
  `/planner`). Claude Code's built-in `/plan` enters plan mode, so the two shared a name and one
  of them was hard to reach. A port must:
  - move `.claude/skills/plan/` to `.claude/skills/planner/` with `git mv`, keeping its own text in
    `SKILL.md` (adapted), then apply this version's diff to it: `name: planner` and the paths
    inside it;
  - replace `.claude/skills/plan/` with `.claude/skills/planner/` everywhere else it appears
    (`progress/SKILL.md`, `.github/ISSUE_TEMPLATE/task.yml`, `docs/WORKFLOW.md`, and any of the
    project's own docs), and `/plan` with `/planner` where it means the skill;
  - delete the empty `.claude/skills/plan/` directory.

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
