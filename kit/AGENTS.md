# Working on {{PROJECT}}

Read this before changing anything. It applies to people and coding agents alike. The full process
behind it is in [docs/WORKFLOW.md](docs/WORKFLOW.md).

Any coding agent can use these skills. Read the file and follow it from the repository root.

- [progress](.agent-workflow/skills/progress/SKILL.md): where the project stands.
- [planner](.agent-workflow/skills/planner/SKILL.md): decide what comes next, write and slice the
  work.
- [dispatch](.agent-workflow/skills/dispatch/SKILL.md): run a batch of ready issues with several
  workers at once.
- [ramble](.agent-workflow/skills/ramble/SKILL.md): turn rough notes into a
  short prompt for another agent using this repository's terms.

<!-- PORT: One short paragraph: what the project is, what it is built with, and the ADR that chose
the stack if there is one. Add any naming rule agents keep getting wrong (two things with the same
name, a product name spelled a certain way). -->

## Where things are

| You need | Read |
|---|---|
| What to do | Your task issue on GitHub |
| How to build it | The design section your task names, in [docs/design/](docs/design/) |
| Why it is that way | The ADRs that section links, in [docs/adr/](docs/adr/) |
| The system as it is today | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| How a screen should look, and how to check it | [docs/DESIGN.md](docs/DESIGN.md) | <!-- ui -->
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
- One issue, one branch, one pull request. Branch name: `<issue number>-<short-slug>`; how to
  branch is under [Git](#git).
- Check that nobody has it: no open PR linked to the issue, and nothing printed by
  `git ls-remote --heads origin "<issue>-*"`. If there is something, leave it alone unless you were
  asked to continue it.
- Stay inside the issue's scope. Anything else you notice goes into a new issue, not into the PR.

## Tracking

Status lives on GitHub and follows from what you do there. Do not edit labels other than
`decision`, and do not write task lists or status into repo files.
The project board moves itself too: do not move its cards. <!-- board -->

1. As soon as you start, push your branch and **open a draft PR** whose body contains
   `Closes #<issue>`. That links the PR to the issue and shows the task is taken.
   On the board, the card moves to In Progress. <!-- board -->
2. When you need a decision only the maintainer can make, ask in one place only:
   - if someone is in your session, ask them there, and post nothing on GitHub yet;
   - if you run unattended, or the work cannot continue and nobody answers in the session, ask on
     the issue and add the `decision` label.

   Stop if the work cannot continue without the answer. Once you have it, record it in one comment
   on the issue: the question, the answer and the reason, without private details. Any design edit
   or ADR the answer calls for goes in your PR, as usual.
3. When you take a decision the design did not cover and that would be costly to reverse, add an
   ADR with status **Proposed** to your PR (template in `docs/adr/TEMPLATE.md`, plus a line in
   `docs/adr/README.md`).
4. When you are stuck, or the task turns out to be wrong, leave the PR as a draft, explain on the
   issue and add the `decision` label, so the task can be re-sliced. Do not work around it.
5. When you are done, **mark the PR ready for review** (`gh pr ready <pr>`) and wait
   for CI to pass. Treat any feedback by severity ([REVIEW.md](docs/REVIEW.md#3-severity)).
<!-- review:begin -->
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
<!-- review:end -->

**Then see who merges it**, in [REVIEW.md](docs/REVIEW.md#6-who-merges). If that is you, merge it the
way that section says. If not, stop there and say who it waits for.

## Git

Several agents may work at the same time, so each one works in its own copy of the repo and only
ever on its own branch.

GitHub enforces three rules, all on `main`: it changes only through a pull request whose CI is
green, it cannot be force-pushed, and it cannot be deleted. It enforces nothing else (not other
branches, not who merges), so the rest of this section and the **Never** list below stay rules you
keep yourself.
<!-- PORT: Keep the paragraph above when setup/github.sh applied the ruleset. If the repository
cannot have rulesets (PORTING.md §2), replace it with: "GitHub enforces nothing on this
repository: its plan has no rulesets. The rest of this section and the **Never** list below are
rules you keep yourself. Always push with the branch named." Then delete this note. -->

**Start** from a fresh `main`, in a working copy nobody else is using:

```shell
git fetch origin
# Local agent: a worktree next to the main checkout
git worktree add --no-track ../{{REPO}}-<issue> -b <issue>-<short-slug> origin/main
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
<!-- PORT: What a fresh worktree needs before it works (for example "run `npm install` in it
first"), and anything else that must not be shared between working copies (a dev server port, a
database, a build cache). Name any resource every working copy shares, such as a remote build
host, an image tag or a test account, and say that only one agent may use it at a time. Delete
this note if nothing applies. -->

**While working:**

- Commit messages: an imperative subject under 72 characters, then a blank line and the why.
- Catch up with `main` by merging it into your branch (`git fetch origin` then
  `git merge origin/main`): before marking the PR ready, and whenever GitHub reports a conflict.
  Do not rebase a branch you have pushed.
- In files many tasks touch ({{HOTSPOTS}}), add lines in their sorted place and never reorder or
  reformat existing ones, so parallel changes rarely conflict.
<!-- PORT: If the project has a lockfile, keep a rule like this one and name it:
- Never merge `<lockfile>` by hand. On a conflict, take `main`'s copy
  (`git checkout origin/main -- <lockfile>`) and run `<install command>` to regenerate it.
-->

**Never:**

- push to `main`, force-push (`--force`, `-f`, `--force-with-lease`), or push to another task's
  branch;
- merge a PR that [REVIEW.md](docs/REVIEW.md#6-who-merges) does not give to you, or merge in any
  other way than the one it describes;
- commit generated code, dependencies, signing material or any secret.

**After the merge** GitHub deletes the branch. Remove your worktree:
`git worktree remove ../{{REPO}}-<issue>`.

## Definition of done

- Every acceptance criterion in the issue is met and its verify command passes.
- Tests come with the change.
- CI is green.
- Every finding of the PR review is fixed or answered on the PR.
- `docs/ARCHITECTURE.md` is updated in the same PR if the change alters how the system works.
- Any Proposed ADR in the PR is accepted or removed before merge.
- Nothing outside the task's scope.

## Improving the workflow

The process itself (this file, the skills, the templates, the docs behind them) comes from a kit,
the `kit.source` repository in `.github/agent-workflow.json`, and improves through use. While you
work, notice where it got in the way: a bug, a gap, an unclear instruction, a step that could be
easier next time, or something the maintainer says about how the work is run. Do not stop the task
for it.

At the end of the session, suggest each one worth an issue in that repository in a few lines: what
happened, what it cost, and a possible improvement. Suggest only what you ran into, and if there is
nothing, say nothing. The maintainer decides whether to open it: never open one there without their
yes, and leave out private details of this project. If a coordinator started you, put it in your
report to them instead; if nobody is in your session, in a comment on your PR. What
only this project needs is an ordinary issue here.

## Building and testing

<!-- PORT: The toolchain versions, then a table of every command an agent needs, run from the repo
root. The command that CI runs on every PR ({{CHECK_COMMAND}}) comes first, saying what it
checks in its own row. Say what CI runs and on which platforms, and how to run anything CI does
not run by default. -->

| Command | What it does | Needs |
|---|---|---|
| `{{CHECK_COMMAND}}` | <!-- PORT: What this command checks, for example "type-check, lint and unit tests". --> | |

## Deploying

<!-- PORT: How the project is deployed, from the survey: who deploys and how; when a merged change
goes live; how a brief says that a task needs a change running live, or must wait some time after
a deploy (a line in its Context naming the change and the wait); and how an agent checks that
before it starts. Delete this section if the project is not deployed. -->

## Layout

<!-- PORT: The top-level folders or packages, one line each: path, name, what lives there. -->

## Rules

<!-- PORT: The rules a change must keep, each as a bold one-line rule and a sentence or two of why.
Take them from the codebase and its existing docs: dependency direction between modules, where
secrets may and may not go, error handling, platform rules, files that must never be edited by
hand, how dependencies are added. REVIEW.md checks every rule here, so each must be checkable by
reading a diff. Keep the rule below. -->

- **Tests come with the change.** Pure logic gets unit tests. Time-dependent code uses fake
  timers, never real sleeps.

## Pull requests

- Title: imperative, under 70 characters. Body (the template asks for it): what changed, why, how
  it was verified, and `Closes #<issue>`.
- Keep commits focused; do not reformat unrelated code.
- PRs are squash-merged by whoever [REVIEW.md](docs/REVIEW.md#6-who-merges) names. The PR title
  becomes the commit subject on `main`, and your branch history does not need tidying.
- Outside contributors send PRs from forks ([CONTRIBUTING.md](CONTRIBUTING.md)). CI runs on one
  once the maintainer approves the workflow run.
<!-- review:begin -->
- The configured review does not run on fork PRs. `claude-review.yml`
  skips forks. To have it reviewed, the maintainer reads its diff, then pushes its commits to a
  branch of this repository and opens a PR from there, which is reviewed like any other. A PR from
  such a branch runs its own workflow files with the repository's secrets, so the maintainer does
  not push one that changes `.github/`, `.agent-workflow/`, `.claude/`, {{SENSITIVE_PATHS}} or the agent instructions
  ([WORKFLOW.md](docs/WORKFLOW.md#6-review-and-merge)).
<!-- review:end -->

## Reference material

<!-- PORT: Upstream sources, specs, prototypes or sibling projects agents should read to
understand behaviour, each with what it is good for. Delete the section if there are none. -->
