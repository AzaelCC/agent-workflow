# Contributing to {{PROJECT}}

Bug reports and pull requests from outside the project are welcome. A small, focused change is
easier to take than a large one.
<!-- PORT: Keep the paragraph above for a public repository. For a private one (PORTING.md §2,
Visibility), nobody outside can see it: say instead that this guide is for the repository's
collaborators. Then delete this note. -->

To report a security vulnerability, do not open an issue: use
[GitHub's private reporting](https://github.com/{{OWNER}}/{{REPO}}/security/advisories/new).
<!-- PORT: Keep the paragraph above for a public repository. GitHub's private reporting exists
only on public repositories: for a private one, say how to reach the maintainer privately, or
delete the paragraph. Then delete this note. -->

## Report a bug

Open an issue with the [Bug form](https://github.com/{{OWNER}}/{{REPO}}/issues/new?template=bug.yml).
It asks what happened, how to reproduce it, and the versions involved. Remove tokens, passwords and
anything else you do not want to share before you paste logs.

The Task, Feature and Spike forms are the maintainer's and the coding agents'; use the Bug form
for anything you want to raise. A typo or a broken link in the docs is a bug too.

## Send a pull request

1. **Read [AGENTS.md](AGENTS.md) first.** It is the contributor guide, written for people and for
   coding agents alike: the rules a change keeps and every command.
   [docs/WORKFLOW.md](docs/WORKFLOW.md) is the longer story of how work happens here, and
   [docs/REVIEW.md](docs/REVIEW.md) is what a review checks.
2. **One issue per pull request.** Find the issue, or file it with the Bug form, and say in a
   comment that you would like to work on it before you start. That keeps two people from doing
   the same work, and lets the maintainer say early if a change does not fit the
   [roadmap](docs/ROADMAP.md) or contradicts a [design](docs/design/) or an [ADR](docs/adr/). Name
   the issue in the pull request with `Closes #<issue>`. Keep the change inside the issue's scope;
   put anything else you notice in a new issue.
3. **Build and test.** From the repo root, `{{CHECK_COMMAND}}` must pass: CI runs it.
4. **Open the pull request** from a branch of your fork, against `main`, using the template. The
   title is imperative and under 70 characters; the body says what changed, why, and how you
   verified it.

Commits carry the name and email address from your Git config, and the repository is public. If
you would rather not publish your own address, use the `noreply` address GitHub gives you
(Settings, then Emails).
<!-- PORT: Keep the paragraph above for a public repository; delete it for a private one. Then
delete this note. -->

## What happens to a pull request

- **CI.** GitHub holds the workflow runs of a pull request from an outside contributor until the
  maintainer approves them, so CI starts once they have; a later push may need approving again. It
  must be green to merge.
- **Review.** The maintainer reviews your changes.
<!-- review:begin -->
  The automated review runs only for branches of this repository: it uses a
  secret that a fork's pull request must never reach. So the maintainer pushes your commits to a
  branch of the repository to have them reviewed, and passes the findings on to you. Each finding
  is labelled `blocking`, `should-fix` or `nit`, as described in
  [docs/REVIEW.md](docs/REVIEW.md#3-severity); push fixes to your pull request. The maintainer
  also reviews it. A change to anything under `.github/`, `.agent-workflow/`, `.claude/`, {{SENSITIVE_PATHS}} or the agent
  instructions is not pushed that way, because a branch of the repository runs its own workflow
  files with its secrets: the maintainer reviews such a change by hand.
<!-- review:end -->
- **Merge.** Only the maintainer merges, with a squash merge: your pull request becomes one commit
  on `main`, titled with the pull request's title, and you remain its author.

<!-- PORT: Name the project's license, linked, if it has one. -->
