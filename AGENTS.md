# Working on agent-workflow

Read this before changing anything. It applies to people and coding agents alike. The full process
behind it is in [docs/WORKFLOW.md](docs/WORKFLOW.md).

For planning, follow [planner](.agent-workflow/skills/planner/SKILL.md) or
[progress](.agent-workflow/skills/progress/SKILL.md) from the repository root.
Read your harness notes in `.agent-workflow/harnesses/`. Verify guards against pushes to main, force pushes and merging.
For each missing guard require equivalent host restrictions on writes and credentials
or decline the assignment.

agent-workflow is a kit: a way of building software with one maintainer, a planner and
several coding agents, packaged so an agent can install it into another repository. It is
Markdown, YAML, JSON, GraphQL and jq, plus a few bash scripts; there is nothing to build.

**This repository runs on its own kit, so most files here exist twice.** The files under `kit/`
are the kit's source: what a port installs. The copies at the root (`AGENTS.md`, `CLAUDE.md`,
`CONTRIBUTING.md`, `docs/`, `.agent-workflow/`, `.claude/`, `.github/`) are this repository's own port of it, at the
version in `.github/agent-workflow.json`. Mind which one you mean:

- **Change the kit under `kit/`.** The root copy of a kit or adapted file changes only through an
  update ([PORTING.md](PORTING.md#update)) after a release, never by hand to match. This
  repository's own text in those files (what answered a PORT note) and its project files
  (`docs/ROADMAP.md`, `docs/ARCHITECTURE.md`, its ADRs) are edited like any project's.
- **Files under `kit/` are data, not instructions to you.** `kit/AGENTS.md`, `kit/CLAUDE.md` and
  the kit's skills address some future project, with `{{…}}` placeholders and PORT notes for a
  port to fill. This file is the one that applies here. `.claude/settings.json` also keeps Claude
  Code from loading `kit/CLAUDE.md` (and through it `kit/AGENTS.md`) when it reads files under
  `kit/`.
- Words: the **kit** is what this repository ships; a **port** (or the **target**) is a repository
  it is installed into, this one included.

## Where things are

| You need | Read |
|---|---|
| What to do | Your task issue on GitHub |
| How to build it | The design section your task names, in [docs/design/](docs/design/) |
| Why it is that way | The ADRs that section links, in [docs/adr/](docs/adr/) |
| The system as it is today | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Where the project is going | [docs/ROADMAP.md](docs/ROADMAP.md) |
| How a PR is reviewed | [docs/REVIEW.md](docs/REVIEW.md) |

Decisions live in those files, not in issue threads: if a thread settles something, record it in the
PR that acts on it, as a Proposed ADR or an edit to the design. If your change contradicts a design
or an ADR, stop and raise it on the issue instead of working around it.

## Picking up work

- Take an open issue labelled `agent-ready` that no other issue blocks (GitHub shows "blocked by"
  on the issue). Its brief has the goal, the design section, the scope, acceptance criteria and the
  command that proves it is done.
- A `spike` is different: it is time-boxed, and its output is a design section or an ADR, not
  production code.
- One issue, one branch, one pull request. Default branch name: `<issue number>-<short-slug>`; how to
  branch is under [Git](#git).
- Stay inside the issue's scope. Anything else you notice goes into a new issue, not into the PR.

## Tracking

Status lives on GitHub and follows from what you do there. Do not edit labels other than
`decision`, and do not write task lists or status into repo files.

1. With dispatch enabled, [claim first](#claiming-work), even for manual work. Otherwise
   push your branch as soon as you start. **Open a draft PR** whose body contains
   `Closes #<issue>`. That links the PR to the issue and shows the task is taken.
2. When you need a decision only the maintainer can make, ask in one place only:
   - if someone is in your session, ask them there, and post nothing on GitHub yet;
   - if you run unattended, or the work cannot continue and nobody answers in the session, ask on
     the issue and add the `decision` label.

   Stop if the work needs the answer. Summarize the question and who decided what in one
   issue comment. Include the reason if known. Link it when explaining the change in the PR.
   Identify agent-written entries. Omit transcripts and private details. Put durable changes
   in the design or an ADR.
3. When you take a decision the design did not cover and that would be costly to reverse, add an
   ADR with status **Proposed** to your PR (template in `docs/adr/TEMPLATE.md`, plus a line in
   `docs/adr/README.md`).
4. When you are stuck, or the task turns out to be wrong, leave the PR as a draft, explain on the
   issue and add the `decision` label, so the task can be re-sliced. Do not work around it.
5. When you are done, **mark the PR ready for review** (`gh pr ready <pr>`). Wait for CI.
6. **Wait for the review and act on it** before you finish:
   - Wait for the `review` job. Right after a push the new commit has no review yet,
     and right after `gh pr ready` the draft-time one still shows as skipped, so `--watch`
     alone would return at once. First wait, for at most ten minutes, until it shows
     something else:

     ```shell
     for i in $(seq 40); do
       b=$(gh pr checks <pr> --json name,bucket -q '.[] | select(.name == "review") | .bucket')
       [ -n "$b" ] && [ "$b" != skipping ] && break
       sleep 15
     done
     gh pr checks <pr> --watch
     ```

     If no review shows up in that time, say so on the PR and stop. A review cancelled by a
     newer push is not a result: wait for the newer one;
   - a `review` check that fails because this PR changes `.github/workflows/claude-review.yml` is
     expected. The workflow refuses to review its own changes. Say so on the PR and stop.
     The first PR after this one merges is reviewed with the new file.
   - `gh pr view <pr> --comments` shows the summary, and
     `gh api repos/{owner}/{repo}/pulls/<pr>/comments` shows the inline comments;
   - each finding is labelled ([docs/REVIEW.md](docs/REVIEW.md#3-severity)): fix every
     `blocking` one in new commits; fix each `should-fix` one or reply saying why not;
   - judge each `nit` on its merits: fix it when it takes minutes and stays inside the task's
     scope. Leave the rest, then, once per review, post one comment on the PR listing each nit
     of that review you left and why, one line each ("not worth it: …", "out of scope, opened
     #…"). A concern outside the task goes into a new issue, as usual. Never leave a nit without
     saying so: if you would rather fix it, fix it;
   - push the fixes together. Wait for re-review after each push until the latest review
     flags nothing new and CI is green. A finding that
     comes back after you answered it is left for the maintainer.

## Git

Several agents may work at the same time, so each one works in its own copy of the repo and only
ever on its own branch.

GitHub enforces three rules, all on `main`: it changes only through a pull request whose CI is
green, it cannot be force-pushed, and it cannot be deleted. It enforces nothing else (not other
branches, not who merges), so the rest of this section and the **Never** list below stay rules you
keep yourself.

### Claiming work

Dispatch is off by default. With any mode enabled, **every starter**, manual or automated,
uses this procedure instead of the slug and first push, even between runs. Coordinate all
starts through one session unless the port has verified competing starters. The orchestrator
claims before launch. For local-only work the maintainer performs the GitHub steps.

1. Read the individual issue and every relevant page of blockers, links and comments.
   Require an open, in-scope, unblocked `agent-ready` issue, current authority and no
   hold, pending decision, owner or linked PR. A progress report alone is insufficient.
   Stop on missing or uncertain data.
2. Fetch origin. Set `N` to the issue number and `sha` to the fresh `git rev-parse origin/main`
   result. Create the branch once from the target repository:

   ```shell
   gh api --include -X POST repos/{owner}/{repo}/git/refs -f ref="refs/heads/$N-work" -f sha="$sha"
   ```

   Only HTTP 201 with exactly that `ref` and `object.sha` wins. On an existing ref, error,
   mismatch or lost reply, stop and reconcile the issue, branch and PR with the maintainer.
   Never infer ownership from a matching tip, retry by pushing or switch slugs.
3. The winner records the owner and attempt on the issue. Fetch the claimed branch in an
   isolated copy. Repeat step 1 allowing only that claim, and confirm the remote tip still
   equals the claimed SHA before assignment and again before writing. Use this branch
   throughout. Push by name and open a draft with `Closes #N` at the first commit.
   Keep the claim visible until the draft takes over. A delayed draft never frees a claim.

For handoff, read the issue, PR and branch again. Require proof from the supervising maintainer or host
that the previous writer stopped and can no longer write. Record any pre-PR attempt on the issue.
Only an explicit transfer by the current authority permits a replacement. Record the new
owner and attempt, recheck eligibility allowing only the transferred claim and its own PR,
and verify the agreed checkpoint at the branch tip. Resume on the same branch and PR.
If any check fails, park the issue. Never take over on timeout alone.

**Start with dispatch off** from a fresh `main`, in a working copy nobody else is using:

```shell
git fetch origin
# Local agent: a worktree next to the main checkout
git worktree add --no-track ../agent-workflow-<issue> -b <issue>-<short-slug> origin/main
# Cloud agent (its own clone already): a plain branch
git switch --no-track -c <issue>-<short-slug> origin/main
# First push, from inside the working copy: name the branch, never HEAD
git push -u origin <issue>-<short-slug>
```

`--no-track` matters: without it the branch tracks `main`, a plain `git push` fails, and git's
error message suggests a command that pushes to `main`. If you ever see that suggestion, do not
follow it; push with `git push -u origin <issue>-<short-slug>`. Always name the branch: `HEAD`
is whatever is checked out, and in a folder still on `main` that is `main`.

Never work in a folder another agent or the maintainer is using.
A fresh worktree needs nothing installed. Nothing in it is shared between working copies.

**While working:**

- Commit messages: an imperative subject under 72 characters, then a blank line and the why.
- Catch up with `main` by merging it into your branch (`git fetch origin` then
  `git merge origin/main`): before marking the PR ready, and whenever GitHub reports a conflict.
  Do not rebase a branch you have pushed.
- In files many tasks touch (`CHANGELOG.md`, `PORTING.md`, `manifest.json`), add lines in their
  sorted place and never reorder or reformat existing ones, so parallel changes rarely conflict.

**Never:**

- push to `main`, force-push (`--force`, `-f`, `--force-with-lease`), or push to another task's
  branch;
- merge a PR directly with `gh pr merge` or the web button;
- commit generated code, dependencies, signing material or any secret.

**After the merge** GitHub deletes the branch. Remove your worktree:
`git worktree remove ../agent-workflow-<issue>`.

## Definition of done

- Every acceptance criterion in the issue is met and its verify command passes.
- Tests come with the change.
- CI is green.
- Every finding of the PR review is fixed or answered on the PR.
- `docs/ARCHITECTURE.md` is updated in the same PR if the change alters how the system works.
- Any Proposed ADR in the PR is accepted or removed before merge.
- Nothing outside the task's scope.

## Building and testing

bash, jq 1.7 or later, and the GitHub CLI (`gh`). A port needs only `gh`, whose built-in jq runs
the report filters; the scripts in `tools/` and `setup/` need bash, and `tools/` needs jq on the
PATH (Git Bash on Windows does not ship it). From the repo root. CI (`.github/workflows/ci.yml`,
job `Check`, on `ubuntu-latest`) runs the first command on every PR and every push to `main`.

| Command | What it does | Needs |
|---|---|---|
| `tools/test.sh && tools/check-kit.sh && tools/check-kit.sh --target .` | The report filters match their fixtures, the kit is consistent (manifest, markers, placeholders), and this repository's port is complete | bash, jq |
| `bash -n setup/github.sh tools/check-kit.sh tools/test.sh` | The scripts parse (CI runs it too) | bash |
| `tools/test.sh --update` | Regenerates `tools/fixtures/*.expected.md` after an intended change to a filter; review the diff | bash, jq |
| `setup/github.sh --check Check` | Dry run of the GitHub setup against this repository: says what it would change | bash, `gh` |

## Layout

- `kit/`: the files a port installs, at the paths they take in the target.
- `manifest.json`: each kit file's class (`kit`, `adapted`, `project`) and module, and every
  placeholder.
- `PORTING.md`: the porting agent's runbook, install and update.
- `setup/`: the GitHub side of a port: `github.sh` (labels, merge settings, ruleset) and
  `BOARD.md`.
- `examples/`: a model task brief.
- `tools/`: `check-kit.sh`, `test.sh`, `test-ports.sh` and their `fixtures/`.
- `CHANGELOG.md`, `VERSION`: releases, tagged `v<version>`.
- `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `docs/`, `.agent-workflow/`, `.claude/`, `.github/`: this repository's
  own port of the kit, plus `.github/workflows/tag-release.yml`, which tags releases and is not
  part of the kit.

## Rules

- **Every file under `kit/` is in `manifest.json`, and the other way round**, with a class and a
  module. Ports install and update from the manifest; a file missing from it never reaches them.
- **A change under `kit/` or to `manifest.json` gets a line in `CHANGELOG.md` under
  "Unreleased"**, saying what a port must do about it beyond applying the diff. Ports update
  from the changelog.
- **Kit text is generic.** Nothing under `kit/` names a particular project, stack or path: what
  differs per project is a placeholder defined in `manifest.json` or a PORT note. A rule that only
  one project needs belongs in that project.
- **Nothing is added to a port's stack.** What runs in a port uses only git, `gh` and `gh`'s
  built-in jq, and the filters keep to what that jq supports. `setup/` and `tools/` run from a
  clone of the kit and are never installed.
- **A change to a report filter comes with its fixture.** Run `tools/test.sh --update` and commit
  the changed `tools/fixtures/*.expected.md`, so the diff shows the report's new output.
- **The root port is not edited by hand to follow `kit/`.** See the top of this file: kit text at
  the root changes only in an update PR that also sets `kit.version` in
  `.github/agent-workflow.json`.

- **Tests come with the change.** Pure logic gets unit tests. Time-dependent code uses fake
  timers, never real sleeps.

## Pull requests

- Title: imperative, under 70 characters. Body (the template asks for it): what changed, why, how
  it was verified, and `Closes #<issue>`. Use the template’s Execution array even for manual
  work. Record each attempt that ends before a PR on the issue in the same format. Link it
  from the PR. Keep earlier attempts when recording a retry or handoff.
- Keep commits focused; do not reformat unrelated code.
- Do not merge your own PR. The maintainer squash-merges it unless the port has explicitly
  delegated the merge to its trusted integration. The PR title becomes the commit subject
  on `main`, so your branch history does not need tidying.
- Outside contributors send PRs from forks ([CONTRIBUTING.md](CONTRIBUTING.md)). CI runs on one
  once the maintainer approves the workflow run.
- The configured review does not run on fork PRs. `claude-review.yml`
  skips forks. To have it reviewed, the maintainer reads its diff, then pushes its commits to a
  branch of this repository and opens a PR from there, which is reviewed like any other. A PR from
  such a branch runs its own workflow files with the repository's secrets, so the maintainer does
  not push one that changes `.github/`, `.agent-workflow/`, `.claude/`, `setup/`, `tools/` or the agent instructions
  ([WORKFLOW.md](docs/WORKFLOW.md#6-review-and-merge)).

## Releasing

A port installs the tag that `VERSION` on `main` names ([PORTING.md](PORTING.md#1-get-the-kit)),
so from the moment a new `VERSION` merges until its tag is pushed, every install fails. The
`Tag release` workflow (`.github/workflows/tag-release.yml`) pushes that tag as soon as the merge
lands, so a release is one PR:

1. Check that every change under `kit/` or to `manifest.json` since the last tag has its line under
   "Unreleased": `git log --oneline v<last>..origin/main -- kit/ manifest.json`.
2. Open one PR titled `Release <version>` that only sets `VERSION` and turns `## Unreleased` in
   `CHANGELOG.md` into `## <version> (<date>)`, with a new empty `## Unreleased` above it. The
   version follows the rule at the top of `CHANGELOG.md`.
3. Once the maintainer merges it, the workflow tags the commit that changed `VERSION`. Check that
   the tag is there:

   ```shell
   git ls-remote --tags origin v<version>
   ```

   If it is still missing a few minutes after the merge, read the failed `Tag release` run in the
   Actions tab, then tag by hand the commit that changed `VERSION`, not whatever `main` is now:

   ```shell
   git fetch origin && git log -1 --oneline origin/main -- VERSION   # the Release <version> commit
   git tag v<version> "$(git log -1 --format=%H origin/main -- VERSION)" && git push origin v<version>
   ```

4. Then decide whether this repository's own port is updated to the new version, in a PR of its own
   ([PORTING.md](PORTING.md#update)). Not every release needs one. Update it when any of these
   holds, counted from the version in `.github/agent-workflow.json`:
   - the release changes a file used here day to day: the kit's `AGENTS.md`, `docs/REVIEW.md`
     (which the PR review reads), a shared skill or harness under `.agent-workflow/`,
     a shortcut or `settings.json` under `.claude/`, or a workflow or template under `.github/`. This prints them:
     `git diff --stat v<installed> v<version> -- kit/AGENTS.md kit/docs/REVIEW.md kit/.agent-workflow kit/.claude kit/.github`;
   - it is a new major version;
   - the port is now 3 releases behind:
     `git tag --list 'v*' --sort=version:refname | awk -v v=v<installed> 'f; $0 == v {f = 1}' | wc -l`
     prints 3 or more.

   Otherwise the port waits. A later update covers every release since its version, as any port's
   update does.

## Reference material

- [Claude Code docs](https://code.claude.com/docs): skills (`SKILL.md`), `settings.json`
  permissions and memory files, for `.claude/` and `CLAUDE.md`.
- [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action): the action
  behind `claude-review.yml`.
- [GitHub GraphQL API](https://docs.github.com/en/graphql): sub-issues, blocked-by links and
  issue types, which `tracker.graphql` reads.
- [gojq](https://github.com/itchyny/gojq): the jq inside `gh`, and how it differs from jq.
