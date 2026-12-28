# Changelog

Each release says what changed under `kit/` and what a port must do about it beyond applying the
diff (PORTING.md, Update). Versions follow semver: a major version changes the process itself
(labels, the brief's sections, the config's shape), and an update across it asks more of the
maintainer.

## Unreleased

- **Agents suggest improvements to the kit.** `AGENTS.md` has a new section, "Improving the
  workflow": agents notice friction as they work and, at the end of a session, suggest issues for the
  kit's repository. The maintainer decides whether to open them. `progress`, `planner` and
  `dispatch` point to it, and the `dispatch` coordinator keeps its notes in a temporary
  `DISPATCH.md`, which it deletes at the end of the batch and never commits. Nothing to do beyond applying the diff, unless the project already
  has a `DISPATCH.md` at its root: rename that one first.
- **Turn rough notes into a prompt for another agent** (#106). Install the new
  `ramble` skill and keep its link when merging `AGENTS.md`. With the `claude` module,
  install the `/ramble` shortcut too. No configuration changes.

## 0.8.0 (2026-12-22)

- **Agents can merge what does not need the maintainer** (#98, ADR 0008). `docs/REVIEW.md` §6 says who
  merges each PR: its author when it is low risk or well proven, the dispatch coordinator for other
  low or medium risk, the maintainer for the rest. It is off until `agent_merges` is `true` in
  `.github/agent-workflow.json`, and a config without the key means off. Ask the maintainer, then
  follow [Agent merges](PORTING.md#agent-merges). Either way the review summary now ends with a
  rating line.
- **The review posts as the Claude App again** (#100). Before merging the update, check that the
  [Claude GitHub App](https://github.com/apps/claude) is installed on the repository: without it the
  `review` job fails. A port that cannot install it keeps the job token, as the comment in
  `claude-review.yml` says. Check any filter on the author `github-actions[bot]`, now `claude[bot]`.
  The review cannot run on the update PR, which changes that file. The file is now `adapted`, so later
  updates keep the token and the review model a port chose.
- **Authors say where to look hardest** (#100). The PR template asks for it, and `docs/REVIEW.md` §1
  has the reviewer start there without skipping the rest.

## 0.7.0 (2026-12-22)

Dispatch now takes work off the maintainer (#94, ADR 0007). One skill replaces the supervised and
unattended modes, the claim procedure, the merge tiers and delegated merges.

- **`dispatch` is a core skill with nothing to enable.** Workers push, open PRs and answer reviews
  with the session's own `gh` login, as agents started by hand do. The maintainer names the issues
  and merges. Install `.agent-workflow/skills/dispatch/SKILL.md` and, with `claude`, its shortcut.
- **The `dispatch`, `codex` and `opencode` modules are gone.** Remove them from `kit.modules`. Delete
  `.agent-workflow/harnesses/`, `.agent-workflow/observe.jq` and
  `.agent-workflow/skills/dispatcher/`. The rule to decline work when a harness lacks push or merge
  guards is gone too: in Codex and OpenCode it ruled out every task.
- **In `AGENTS.md`**, delete "Enabled dispatch modes" and "Claiming work". Every start uses a
  `<issue>-<slug>` branch and a draft PR, after a check that nobody has the issue. An existing
  `<issue>-work` branch can be finished as it is.
- **`docs/REVIEW.md` ends at §5.** Delete §6 to §8. The review summary now rates the risk of merging.
  `claude-review.yml` changes with it, so the review cannot run on the update PR.
- **The PR template's Execution JSON becomes one "Built with" line**, and the retrospective is a
  short note on the feature issue. No backfill.
- **A port that gave a merge identity, a reviewer App or a host access for delegated merges** should
  revoke that access. The kit no longer uses it, and `setup/github.sh --check-merges` is gone.

## 0.6.0 (2026-12-22)

- **Comment with the GitHub job token** (#90). With `review`, keep `CLAUDE_CODE_OAUTH_TOKEN`.
  No Claude App installation is needed. Check any filters for the new `github-actions[bot]`
  author and verify comments after the workflow update merges. Leave other App uses intact.

- **Dispatch in a supervised session** (#90). Offer `dispatch` with one or more
  harnesses, even without GitHub Apps. Carry any approved modes into the new
  **Enabled dispatch modes** line in AGENTS.md. Keep existing merge settings.
  Follow [Before enabling dispatch](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#before-enabling-dispatch) to opt in.
  Existing review Apps keep working. Changing the trusted review source or merge
  identity requires repeating the [delegation checks](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#before-enabling-delegated-merges).

## 0.5.0 (2026-12-21)

- **Check delegated merge protections** (#57). Keep merges manual unless the trusted
  host passes [the separate rollout checks](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#before-enabling-delegated-merges).
  Ports without rulesets keep manual merges. Installing dispatch grants no merge permission.

- **Claim work before dispatch** (#52). Manual ports keep their current branch and push.
  Before opting in, reconcile existing branches and test both starters as described in
  [PORTING.md](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#before-enabling-dispatch).

- **Coordinate with Claude Code** (#48). Keep local denies and verify the installed
  skill path, host stop and model before unattended use.

- **Dispatch one bounded run** (#53). No action by default. To opt in, install `dispatch`
  and follow [Before enabling dispatch](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#before-enabling-dispatch). Merges stay manual.

- **Keep run limits across restarts** (#51). Stay supervised until the host can protect
  the grant, stop jobs and enforce [shared limits](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/PORTING.md#run-limits). No configuration change by default.

- **Launch fresh Codex sessions** (#49). Verify the actual checkout, sandbox and host
  cancellation before unattended use. Never resume a prior assignment.

- **Observe squash requests** (#56). Dispatch ports may log recommendations using
  `docs/REVIEW.md` §7. Keep merges manual. No credentials or settings change.

- **Record proof and attempts** (#46). Keep existing assessment lines. When a brief next changes,
  add the risk level and expected proof per criterion. Carry the Execution array into custom PR
  templates and keep earlier attempt links on handoff. No backfill or merge permission change.

- **Pin OpenCode assignments** (#50). Verify the provider, billing account and model
  before launch. Do not rely on defaults when a grant expires.

- **Publish an independent review verdict** (#54). Keep manual merges by default. For
  observation, configure a separate trusted reviewer App as described in REVIEW §6.
  Never add its credentials to the PR workflow.

- **Review verification gaps** (#58). Use the manual retrospective at the next feature wrap-up.
  No setup or backfill is needed.

- **Share planning skills** (#47). Before filtering the manifest add `claude` and `review`
  to existing Claude ports. Follow PORTING.md Update to migrate edits and compare reports.

## 0.4.0 (2026-12-20)

### Changed

- **The project board is an optional module, `board`, off by default** (#31). The planning reports
  never read it, so a project now gets one only if the maintainer asks. Kit text reads without a
  board; board text is marked `<!-- board -->` or between `<!-- board:begin -->` and
  `<!-- board:end -->`, like `ui`. A port that keeps its board adds `"board"` to `kit.modules` in
  `.github/agent-workflow.json` and keeps the marked text; a port that drops it removes that text
  and may delete the project. Either way it takes the reworded core lines in `AGENTS.md`
  (Tracking), `docs/WORKFLOW.md` (Who does what, The agent's loop, Review and merge, Where to look), ADR 0001's
  Decision and the planner and progress skills.

## 0.3.0 (2026-12-19)

### Added

- **A Deploying section in `AGENTS.md`** (#4), holding only a PORT note: who deploys and how, when
  a merged change goes live, how a brief says a task needs it live or must wait after a deploy,
  and how an agent checks. Deployment stays each project's own business; the kit adds no gate or
  tooling for it. The Git section's PORT note now also asks for resources every working copy
  shares (a build host, an image tag, a test account), to be used one agent at a time. A port
  fills in the new section, or deletes it if the project is not deployed, and reviews its Git
  note.
- **A standing "Maintenance" milestone** (#7) for tooling, CI and upkeep that no roadmap phase
  needs. `setup/github.sh` creates it; the progress report never takes it for the current phase
  and shows its open count on a line of its own; triage accepts it. A port runs
  `setup/github.sh` again, or creates the milestone by hand, titled exactly `Maintenance`.
- **Reasons for blocked-by links** (#6). The task form's Context and the spike form ask for a line
  `#N: why` for each blocked-by link, the planner writes it when slicing, and the plan report
  flags an open blocker whose number the brief does not mention. A port's existing briefs may show
  these findings until their reasons are added.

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
- **The check command's row in `AGENTS.md`** (#12) described every check as "Type-check, lint and
  unit tests". Its description is now a PORT note. A port checks that its row says what its own
  check command does.
- **Two blank lines left by a cut `ui` block** (#10). The blocks in `docs/WORKFLOW.md`,
  `docs/REVIEW.md` and `.claude/skills/planner/SKILL.md` now hold their own blank line, so a port
  with or without `ui` keeps one, and `tools/check-kit.sh` checks it. A port without `ui` collapses
  the two blank lines an earlier install left at those places: in `docs/REVIEW.md` above
  Architecture, in `docs/WORKFLOW.md` above "4. Slice it into tasks", and in the planner skill
  above "It is the first sub-issue".
- **The start commands read `origin/main`** (#5). The planner and progress skills read the query,
  the filters and `.github/agent-workflow.json` with `git show origin/main:…` after fetching,
  instead of from the working tree, and the planner skill has an "On Windows" note for Git Bash.
  Both skills are adapted: apply the hunks to the port's copies.
- **Spikes in the plan report** (#14). A spike's `flags` now come from its Question, How to find
  out and Output, and its line no longer shows "0 criteria, 0 in scope". A port applies the diff;
  nothing else to do.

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
