# agent-workflow

A way of building software with one maintainer, Claude as planner, and several coding agents working
in parallel, packaged so an agent can install it into your repository.

It was worked out building a cross-platform app with agents doing most of the coding, and is kept
here so other projects can adopt it and pick up its improvements.

## The idea in one paragraph

**One home per question.** Durable thinking (why, how, which decision) lives in the repo, reviewed
as diffs: a roadmap, PRDs, numbered design docs, ADRs, an architecture page. Live state (what is
being done, by whom, what is blocked) lives on GitHub: milestones, feature issues with task
sub-issues, native blocked-by links, and, if you want one, a board that moves itself. Agents start every task cold,
so every task is a self-contained brief that names the design section it implements, its scope,
its acceptance criteria and the command that proves it. Every merge needs CI and a review that
follows the project's rules.

## What you get

| Piece | What it does |
|---|---|
| `AGENTS.md` | The contract every agent reads first: picking up work, tracking, git, done, rules |
| `docs/WORKFLOW.md` | The full process: plan → shape → design → slice → build → review → wrap up |
| `docs/REVIEW.md` | Review by hand or choose `review` for Claude comments on ready PRs and subsequent pushes |
| `/planner` skill | A planner: what agents can start now, dependency waves, the critical path, tracker triage, task sizing, slicing designs into briefs |
| `/progress` skill | Where the project stands, in one screen |
| `/dispatch` skill | Hand a batch of issues to several workers at once; each delivers a reviewed PR |
| [`/ramble-to-prompt`](kit/.agent-workflow/skills/ramble-to-prompt/SKILL.md) skill | Turn rough notes into a short prompt for another agent using your repository's terms |
| Agent merges (optional, off by default) | Agents merge low-risk and well-proven PRs; you get the ones that need judgement |
| Issue forms, PR template | Task briefs in a fixed shape the scripts can check |
| PRD, design and ADR templates | Numbered, status-lined documents tasks can cite by section |
| `.claude/settings.json` | Denies Claude Code agents pushes to `main`, force pushes and, unless you allow them, merges |
| `setup/github.sh` | Labels, squash-only merges, a ruleset that keeps `main` behind green PRs |
| `ui` module (optional) | Mockup rounds with the maintainer before code, `DESIGN.md`, screenshot checks |
| `board` module (optional, off by default) | A GitHub project board that moves itself, with Now and Roadmap views |

## Adopt it

In the repository you want to adopt it, start Claude Code (or another coding agent) and say:

> Adopt the agent workflow from https://github.com/AzaelCC/agent-workflow. Follow its PORTING.md.

The agent surveys your repository, asks you one batch of questions (name, check command, hotspot
files, roadmap phase, whether you have screens), installs and adapts the files, and opens a pull
request. It changes GitHub settings only after you say yes.

To update later:

> Update the agent workflow to the latest version. Follow PORTING.md in
> https://github.com/AzaelCC/agent-workflow.

### Run several issues at once

In a session of your coding agent, say:

> Dispatch #12, #13 and #14.

It starts a worker per issue, each in its own worktree. The workers push, open the PRs and answer the
reviews with the `gh` login you already have. An issue that waits for another starts once
its blocker is merged. The rules are in the
[dispatch skill](kit/.agent-workflow/skills/dispatch/SKILL.md).

You merge the PRs, or let agents merge the ones that do not need you:

| The PR | Who merges it |
|---|---|
| Low risk, or medium risk proved by tests | The agent that wrote it |
| Other low or medium risk | The dispatching session, after checking it |
| High risk, a decision, a change to the checks or the agents' own rules, a dispute | You |

An independent review sets the rating, never the author. This is off until you say yes. The agents use
your login, so these limits are rules they follow, not locks. The full rule is in
[REVIEW.md](kit/docs/REVIEW.md#6-who-merges).

### What it assumes

- **GitHub**, with the `gh` CLI signed in, and you as an admin of the repository.
- **A coding agent that reads `AGENTS.md`**: Claude Code, Codex, OpenCode or another. The slash
  shortcuts are Claude Code's; elsewhere, ask for the skill by name. The optional review uses the Claude
  GitHub App, `claude-code-action` and a `CLAUDE_CODE_OAUTH_TOKEN` secret.
- **Nothing about your stack.** The planning skills run one GraphQL query through `gh` and format
  it with `gh`'s built-in jq. No runtime, package or script is added to your repository, so it
  works for any language or framework.
- **One maintainer who decides.** Several maintainers work too, but the rules say "the maintainer".

## How it is organised

```
kit/            the files a port installs, at the paths they take in the target
manifest.json   each file's class (kit, adapted, project) and module, and the placeholders
PORTING.md      the porting agent's runbook: install and update
setup/          the GitHub side: labels, ruleset, the optional board
examples/       a model task brief
tools/          check-kit.sh checks the kit, or a finished port (--target); test.sh tests the report filters
```

The kit marks what each target fills in: placeholders in double braces, `PORT:` notes for prose only the
project can write, and markers around optional `ui`, `board` and `review` text.

## Versions

Releases are tagged `v<version>` (see `VERSION` and [CHANGELOG.md](CHANGELOG.md)), as
[AGENTS.md](AGENTS.md#releasing) describes. A port records
the version it installed in `.github/agent-workflow.json`, so an update applies only what changed
since, and merges it into the text the project has made its own.

## Contributing

Issues and pull requests are welcome, especially fixes found while porting: a rule that is wrong
for every project, a script bug, a gap in `PORTING.md`. This repository runs on its own kit:
[CONTRIBUTING.md](CONTRIBUTING.md) says how to send a change, and [AGENTS.md](AGENTS.md) holds the
rules, starting with which copy of a file to edit.

## License

[MIT](LICENSE).
