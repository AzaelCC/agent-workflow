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
| `dispatch` (optional) | Coordinate workers in the current session and recommend who should act on each PR |
| Issue forms, PR template | Task briefs in a fixed shape the scripts can check |
| PRD, design and ADR templates | Numbered, status-lined documents tasks can cite by section |
| `.claude/settings.json` | Denies Claude Code agents pushes to `main`, force pushes and merges |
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

### Dispatch a batch

Ask the porting agent to install `dispatch` and [enable supervised runs](PORTING.md#before-enabling-dispatch).
Then try “Dispatch #12 and #13 in this session with up to two workers. Use my current
subscription only. Leave merges to me.” The session needs isolated workers you can stop.

No scheduler or GitHub App installation is required. The [merge tiers](kit/docs/REVIEW.md#merge-tiers)
show who can recommend a squash and when to escalate. [Unattended work](PORTING.md#run-limits)
and [delegated merges](PORTING.md#before-enabling-delegated-merges) each require separate
controls. Either can stay off.

### What it assumes

- **GitHub**, with the `gh` CLI signed in, and you as an admin of the repository.
- **Claude Code, Codex or OpenCode** for planning. Follow the skill links in AGENTS.md.
  Claude Code also provides slash shortcuts. The optional review uses the GitHub job
  token, `claude-code-action` and a `CLAUDE_CODE_OAUTH_TOKEN` secret.
- **Nothing about your stack.** The planning skills run one GraphQL query through `gh` and format
  it with `gh`'s built-in jq. No runtime, package or script is added to your repository, so it
  works for any language or framework.
- **One maintainer who merges.** Several maintainers work too, but the rules say "the maintainer".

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
project can write, and markers around optional `ui`, `board`, `dispatch` and `review` text.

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
