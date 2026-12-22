# Porting the workflow into a repository

You are a coding agent working in a target repository, and its maintainer has asked you to adopt
this kit, or to update to a newer version of it. This file is your runbook. Read it all before you
change anything.

The kit needs nothing from the target's stack: only GitHub, git and the GitHub CLI (`gh`), whose
built-in jq runs the planning queries. Do not add a runtime, a package or a script to the target
for it.

The kit is the files under [`kit/`](kit/), at the paths they take in the target.
[`manifest.json`](manifest.json) says, for each one, its **class** (how it is installed and
updated), its **module**, and what each placeholder means. Read the manifest first.

## Ground rules

- **One branch, one pull request** in the target, named `agent-workflow` for an install and
  `agent-workflow-<version>` for an update. Nothing goes on `main` directly. An update's PR opens
  as a draft as soon as the update starts ([Update](#update), step 2).
- **Do not invent what only the maintainer knows**: the roadmap's phases, the look of the product,
  rules the code does not already show. Propose; the maintainer decides.
- **Never overwrite what exists.** When a kit file's path is already taken, merge the two, and
  say in the PR what you kept from each side.
- **GitHub changes wait for a yes.** Labels, the ruleset, merge settings, secrets, milestones and
  the board, if any, change the repository for everyone. List them, ask once, apply what the maintainer
  approves.
- **Ask in one batch.** Gather every question into one message with your proposed answer to each,
  so the maintainer can reply "yes" or correct a few.

## Install

### 1. Get the kit

Clone it at the latest release tag into a scratch folder outside the target, not inside it:

```shell
version=$(curl -fsSL https://raw.githubusercontent.com/AzaelCC/agent-workflow/main/VERSION)
git clone --depth 1 --branch "v$version" https://github.com/AzaelCC/agent-workflow <scratch>/agent-workflow
```

Read `VERSION`, `manifest.json` and this file from that copy.

### 2. Survey the target

Find out, from the code and its history, before asking anything:

| What | Where to look |
|---|---|
| Name, purpose, stack | README, the manifests (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, …) |
| The one check command CI runs | `.github/workflows/`, the manifest's scripts, `Makefile` |
| The names of the CI jobs every PR runs | `name:` of each job in `.github/workflows/` (for the ruleset) |
| Layout | The top-level folders and packages |
| Rules already written down | `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `.cursor/rules`, lint configs, docs |
| Existing workflow pieces | `docs/`, ADRs under any name, `.github/ISSUE_TEMPLATE/`, PR template, `.claude/` |
| Hotspot candidates | Files most commits touch (below) |
| Whether it has screens | A UI framework, components, styles |
| What a cloud agent cannot do | Tasks that need a device, an SDK, a running service or credentials |
| How it is deployed, and by whom | Deploy workflows in `.github/workflows/`, deploy scripts, the README; resources every working copy shares (a build host, an image tag, a test account) |
| The tracker today | `gh label list`, `gh api repos/{owner}/{repo}/milestones`, `gh issue list` |
| Visibility | `gh repo view --json visibility`: `CONTRIBUTING.md` and the issue config say different things for a private repository |
| Whether it can have rulesets | `gh api repos/{owner}/{repo}/rulesets` answers a list, or HTTP 403 ("Upgrade to GitHub Pro…") on a plan without them, such as a private repository on GitHub Free |

Hotspot candidates:

```shell
git log --since=6.months --name-only --format= | sort | uniq -c | sort -rn | head -20
```

### 3. Ask the maintainer

One message, a proposed answer for each:

1. The project's name, and the maintainer's GitHub login.
2. Modules: `core` always; `ui` if the project has screens; `board` only if the maintainer asks
   for a project board. Propose it off: the planning reports read the tracker, not the board.
   Offer `dispatch` for supervised sessions even without an external host or GitHub Apps.
   Install only on request. Follow [Before enabling dispatch](#before-enabling-dispatch).
   Choose one or more of `claude`, `codex`, `opencode`. Select `review` independently for
   Claude PR comments. Without it, use manual review and maintainer merges by default.
   If a port has an equivalent independent reviewer, adapt the review instructions to
   that reviewer and its findings. Delegation still needs the separate checks below.
   Remove inapplicable automation and waiting steps. Missing review never means approval.
   With automated review, omit the "Without automated review" guidance in AGENTS.md and
   WORKFLOW.md, including its continuation about feedback.
3. The check command, and the CI jobs the ruleset should require. If the repository cannot have
   rulesets: whether to upgrade the plan (or make the repository public), or go without, in which
   case GitHub enforces nothing and the PORT notes after the enforcement passages say what to
   write.
4. Hotspot files.
5. Flags for `.github/agent-workflow.json`: what a task can need that a cloud agent lacks, each
   with the words that show it (`"device": "\\b(simulator|emulator|on a device)\\b"`).
6. Sensitive paths: besides `.github/`, what runs with the repository's secrets when changed on a
   branch (package manifests, build files, scripts).
7. The roadmap: the phase the project is in now, its goal and exit criteria, and what came before
   (one Done phase is enough).
8. Area labels (`area:*`), from the layout.
9. Every conflict found in the survey: an existing `CLAUDE.md` or `AGENTS.md`, ADRs in another
   folder or format, issue templates, a branching model the kit's rules contradict. For each,
   propose merge, move or replace.
10. Deployment, for the Deploying section of `AGENTS.md`: who deploys and how, when a merged
    change goes live, and how a task that needs it live (or must wait after a deploy) says so.
    Also any shared resource only one working copy may use at a time. If the project is not
    deployed, propose deleting the section.

### 4. Install the files

For each file in `manifest.json` whose module was chosen, copy it from `kit/` to its `target` path when given,
otherwise to the same path in the target, then:

1. **Modules.** Do this for each inline module, `ui`, `board`, `dispatch` and `review`. Without the module, delete
   every line that ends in its marker and everything between its block markers: for `ui`, lines
   ending in `<!-- ui -->` and everything from `<!-- ui:begin -->` to `<!-- ui:end -->`. With it,
   delete only the markers, keeping the text (a line ending in `<!-- ui -->` loses just that
   comment). Then re-read each place you cut: a
   list, a table or a sentence must still read well, with one blank line between paragraphs. The
   blocks are laid out so either way leaves one; if a cut leaves two in a row, remove one.
2. **Placeholders.** Replace each `{{…}}` with its value, as `manifest.json` defines it.
3. **PORT notes.** Each `<!-- PORT: … -->` (or `# PORT:` in YAML) says what to write in its place.
   Write it from what the survey found, in the style of the text around it: short sentences,
   concrete, no marketing. Then delete the note. Where the note says to delete a section when
   nothing applies, do so.
4. **By class:**
   - `kit`: install as is. Do not adapt it; a needed change goes to the kit (see
     [Improving the kit](#improving-the-kit)).
   - `adapted`: install, then merge any existing file at that path into it, keeping the project's
     content and the kit's structure.
   - `project`: install as a starting point and fill it in. Follow the file's `note` in the
     manifest.
5. **`.github/agent-workflow.json`.** Set `kit.version` to the kit's `VERSION`, `kit.modules`,
   `maintainer`, `hotspots` (file names as the briefs write them) and `flags`.
6. **ADR 0001** takes the next free number if the project already has ADRs; add its line to
   `docs/adr/README.md`. If the project's ADRs live elsewhere, either move them into `docs/adr/`
   (renumbering their links) or ask the maintainer.

### 5. Verify

From the target's root:

```shell
<scratch>/agent-workflow/tools/check-kit.sh --target .   # no placeholder, PORT note or marker left
gh api graphql -F query=@.agent-workflow/skills/planner/tracker.graphql -F owner='{owner}' -F repo='{repo}' \
  --jq "$(cat .agent-workflow/skills/progress/progress.jq)"      # the progress report runs
AGENT_WORKFLOW="$(cat .github/agent-workflow.json)" \
  gh api graphql -F query=@.agent-workflow/skills/planner/tracker.graphql -F owner='{owner}' -F repo='{repo}' \
  --jq "$(cat .agent-workflow/skills/planner/plan.jq)"           # the plan report runs
<the check command>
```

The two reports read the query, the filters and the config from the working copy, so they test
the files this PR installs. The skills' own start blocks read them from `origin/main` instead,
which is right for daily use but here would fail on an install, where the default branch has no
skills yet, and on an update would test the version the default branch still has.

Then read every installed Markdown file once as it renders: tables unbroken after the cuts, links
resolve, no sentence that names a module that is not installed.

### 6. Open the pull request

Commit with a message saying which kit version was installed and why. Open the PR with a body
listing: the kit version and modules; each conflict and how it was resolved; every PORT note's
answer that the maintainer should check (rules, roadmap, architecture); and the GitHub changes
still to apply (next step).

With the review module, the configured review cannot run on this PR: it adds `.github/workflows/claude-review.yml`, and the
workflow itself requires that file to match the default branch. Say so in the PR. The first PR
after this one merges is the first one reviewed.

### 7. Set up GitHub

Once the maintainer approves, from the target's root (a dry run first, which changes nothing; then
the same command with `--apply`):

```shell
<scratch>/agent-workflow/setup/github.sh --check "<CI job>" --area "<name>:<description>"
<scratch>/agent-workflow/setup/github.sh --check "<CI job>" --area "<name>:<description>" --apply
```

It creates the labels, sets squash-only merges that delete the branch, and adds the ruleset on the
default branch. On a plan without rulesets it says so, skips that step and finishes the rest.
Then, with the maintainer:

- only with `review`, the `CLAUDE_CODE_OAUTH_TOKEN` secret. The workflow uses the built-in
  GitHub job token to comment. Verify inline and summary comments on the next eligible PR.
- with the `board` module only, the project board, following [`setup/BOARD.md`](setup/BOARD.md),
  and its URL in `docs/WORKFLOW.md`;
- one milestone per roadmap phase, titled exactly as the phase's heading. The script has already
  created **Maintenance**, the standing milestone for work outside the phases.

With rulesets: a ruleset that requires a check before CI has ever run it blocks every merge.
Apply the ruleset after the port's PR has run CI once, or merge the port's PR first.

### 8. Hand over

Tell the maintainer what is next: merge the port, then start a planning session by following the
planner link in AGENTS.md. It reads the tracker and proposes the first tasks. Existing open issues get type
and area labels and a milestone in that session's triage.

## Update

For a legacy Claude installation add `claude` and `review` to the existing modules before
filtering the new manifest. Compare with the installed tag. Carry local skill edits into
`.agent-workflow/skills/`, merge settings and preserve denies before replacing the old skill
bodies with shortcuts. Update callers and compare both reports on the same data before
retiring old queries and filters. Keep accepted ADRs. Check the installed planner still
resolves from the root after reading kit files.

Offer [supervised dispatch](#before-enabling-dispatch) for ports updating from older versions, even
without a scheduler or Apps. Keep existing choices unless the maintainer opts in.
For a newly selected module, install all its files and inline sections from the new
version, including those unchanged since the previous tag. For an already enabled
port, carry its approved modes into AGENTS.md without expanding authority. If unclear,
pause starts and reconcile with the maintainer before changing the claim procedure.

The target records the installed version in `.github/agent-workflow.json` (`kit.version`).

1. Clone the kit with its history and tags (no `--depth`). Read `CHANGELOG.md` from the installed
   version up to the latest: it says what changed and anything to do by hand.
2. In the target, start the branch `agent-workflow-<latest>` from a fresh default branch, as its
   `AGENTS.md` says (Git). Its first commit sets `kit.version` in `.github/agent-workflow.json` to
   the new version. Push it and open a **draft** PR titled `Update agent-workflow to v<latest>`
   right away, as the target's `AGENTS.md` asks of any task (Tracking): the draft shows the update
   is taken. If an issue tracks the update, the body says `Closes #<n>`; if none does, the update
   needs no issue and the body links none. Write the per-file summary (step 6) into the body as
   you go.
3. List what changed: `git diff v<installed> v<latest> --stat -- kit/ manifest.json`.
4. For each changed file, by its class in the **new** manifest:
   - `kit`: replace the target's copy with the new one, and fill its placeholders with the values
     the target already uses.
   - `adapted`: take the kit's diff for that file
     (`git diff v<installed> v<latest> -- kit/<path>`) and apply each hunk to the target's copy by
     meaning, not by line number: the target's copy has its own text where the PORT notes were.
     Drop hunks inside the text of a module that is not installed (`ui`, `board`). A new PORT note or placeholder is filled
     as on install.
   - `project`: leave it, unless the changelog says otherwise.
5. A file new to the manifest is installed as on install. A file removed from it: the changelog
   says whether to delete it.
6. Verify as on install ([5. Verify](#5-verify)), with its commands, which read the working copy:
   not with the skills' start blocks, which read `origin/main` and so would test the old version
   until this PR merges. Then complete the PR body: per file, what was applied and what was not,
   and why.
7. Only then mark the PR ready (`gh pr ready <pr>`) and act on its review as the target's
   `AGENTS.md` says (Tracking). If the update changes `claude-review.yml`, the review cannot run
   on it either: say so in the PR.

## Run limits

Default to supervision and no paid access. Before unattended work, require a host that
can stop jobs independently and protect both the maintainer's grant and usage from agent
writes. Publish only a redacted summary and `run_id` on the issue. Keep credentials private.

On every wake or restart, reconcile jobs and read the host grant by `run_id`. Pause on
missing trust or a revision mismatch. At revocation or the original deadline, invalidate
authority, block starts and new merge submissions, withdraw writes and confirm all jobs and descendants
stop before replacement. Suspend held work. Only a fresh authenticated maintainer decision
can resume a revoked run or expand it. Ignore edits to the summary.

Bind every launch to the current grant revision. Check allowed actions, protected paths,
approved harnesses and models, worker slots and total tasks started. Keep the original
issue list, including blocked members that later become ready. Ignore later additions.
At a slot or task limit let existing jobs finish within the remaining grant.

| Example grant | Shared accounting |
|---|---|
| Subscription only | Two Claude sessions share a quota. Stop at exhaustion. |
| API only | Codex and OpenCode draw from the same $10 account. |
| Mixed | Keep the subscription quota and that $10 pool separate. Permit paid fallback only if explicitly approved. |

Have the host reserve each attempt's enforceable maximum atomically against every applicable
limit before starting. Include coordination, reviews and retries. For example, with $4 spent
and $3 outstanding on OpenCode, Codex can reserve at most $3. Keep reservations through restarts
and delayed reports until final usage replaces them. Never spend against unknown balances.
Exclude resources that cannot enforce a hard cap. See [offline examples](tools/fixtures/limits.jq).

## Before enabling dispatch

Install `dispatch` with at least one harness. Installation grants no authority.
Leave **Enabled dispatch modes** in AGENTS.md at `none` unless the maintainer opts in.
Record approved modes (`supervised`, `unattended` or both) there in the port PR after
the applicable checks below. Start only after the instructions land on the trusted branch.

For either mode, pause starts. Reconcile existing branches, claims and linked PRs
with their owners. Finish previous work or park it with a visible hold. Never repurpose
an unexplained branch. Switch **all** starters, including manual ones, to the same
[claim procedure](kit/AGENTS.md#claiming-work) at once. Keep it in force between runs.

### Supervised session

Use a single coordinator for all starts. It can run several workers at once.
Verify fresh isolated checkouts, an approved account and the ability to stop every
worker from the session. Without confined GitHub access, keep credentials out of
agents and have the maintainer perform the GitHub steps. No scheduler, GitHub App,
external grant store or merge setup is needed. After enabling the mode, try this prompt.

> Follow `.agent-workflow/skills/dispatcher/SKILL.md` in supervised mode. Work on
> #12 and its caller #13 this session. Use up to two workers on my current model
> and subscription, no paid fallback. I'll merge.

The coordinator claims #12 and assigns one worker. Without a review workflow the
maintainer reviews by hand. A [tier report](kit/docs/REVIEW.md#merge-tiers) might say
“PR #15, author tier. Low risk, parser tests cover valid and malformed inputs,
review clean, CI green. Waiting for your squash.” Recheck the merge and blocker
before claiming #13 on fresh main. If still blocked, report the wait. Stop the
workers when the session ends. Reconcile before a new approval.

### Unattended runs or competing starters

Run the following claim race before allowing independent starters or unattended work.
Keep a single supervised starter until it passes.

In an authorized disposable port only, prepare a fresh eligible issue and two isolated
copies at the same main SHA. Have a manual starter and dispatcher complete the eligibility
check before either sends the create request. Send both together. Record the responses
and delay opening the draft. Exactly one matching 201 may proceed. Repeat the requests
against that ref before the first commit. Neither may proceed, even at the same SHA.
Verify only the original winner records ownership and opens the linked draft. Keep this
exercise out of CI. A failed or incomplete exercise bars competing starts and unattended runs.

For unattended work also verify [run limits](#run-limits) and each adapter's disposable
checks. Use one trusted host loop. The kit installs no scheduler.

For example, ask the host to “Read AGENTS.md and follow
`.agent-workflow/skills/dispatcher/SKILL.md` for the approved run ID.”
Supply the goal, issue snapshot, limits and authority through the trusted host.
Pause there to suspend writes. Resume the same ID to reconcile jobs and remaining limits.
Stop there to revoke access and cancel work. Check the closing report on the run issue.

## Before enabling delegated merges

Install the dispatch files for the observer. Running the dispatcher and enabling merges
are independent decisions. Both default off. For recommendations alone, stop at
[the tier table](kit/docs/REVIEW.md#merge-tiers) and keep merges manual.

For actual delegation in either mode, require a trusted host that authenticates the
actors, protects assignment grants and serializes stops with submissions. Supervision
alone is insufficient. The independent reviewer and submission identity can use either setup.

- **Without custom Apps**, capture a [direct review](kit/docs/REVIEW.md#independent-review-for-delegation)
  in an isolated host session. Only the integration can use a dedicated account's
  [repository-scoped token](https://docs.github.com/en/rest/pulls/pulls#merge-a-pull-request)
  with Contents write. For example, an organization can restrict updates to the
  maintainer and a [team](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository#granting-bypass-permissions-for-your-branch-or-tag-ruleset)
  containing only the integration account. Check [token eligibility](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#fine-grained-personal-access-tokens)
  and actual access. Never substitute a shared login or broaden write access.
- Existing ports can keep the independent reviewer App and separate merge App.
  The ordinary `review` job cannot authorize a merge in either setup.

From the target, run the kit's
`setup/github.sh --check-merges --check Check` with the real job name and repeat
`--check` for every required job. It reads the default branch's active rules. Missing or
unreadable rules return a nonzero exit status and keep merges manual.

**Private port without rulesets.** Stay private. Skip delegated merge setup and retain
maintainer merges. A green check or a local deny list cannot enforce who merges. If the
host can confine workers to their assigned branches and enforce the run limits, dispatch
can still prepare PRs. Otherwise stay supervised and keep GitHub writes with the maintainer.
An API error can also mean missing access. Verify plan and permissions before retesting.

Never use normal setup's `--apply` to enable delegation:
it replaces the ruleset named `main` and can undo custom protections.

1. Restrict updates to the maintainer and merge integration in a separate ruleset.
   Use pull-request-only bypass on that rule alone. Never give workers or the
   orchestrator a merge credential. Keep it outside workflows and agent sessions.
   Require PRs, strict CI from trusted publishers, no deletion and no force pushes with
   no bypass for either actor. Check inherited rules and bypass lists by hand. Keep the
   independent reviewer, host policy and integration credentials outside worker control.
2. In an authorized disposable repository on the target plan, prove workers and the
   orchestrator cannot push to the protected branch or merge directly. Compare §7 of
   [REVIEW.md](kit/docs/REVIEW.md) with maintainer decisions on strong, weaker and
   protected examples. Resolve mismatches before proceeding.
3. With explicit maintainer permission, test §8 there. Verify author and orchestrator
   success in their respective tiers. Deny missing CI, shared identities, expired grants,
   changed evidence and a stop before submission. Stop after submission and reconcile the
   result. Keep redacted evidence on the issue. A simulation cannot establish permissions.
4. Only after these pass can a maintainer enable delegation in trusted host settings for
   that port and authorize individual assignments. Disable it there to return to manual
   merges, revoke outstanding authority, reconcile in-flight requests and repeat denial
   tests. Leave protections in place. Recheck after any change to the controls.

## Pilot a bounded run

Use an approved disposable port with synthetic data. Start with manual merges. On a run
issue record the tested kit revision, scope, deadline, stop authority and allowances.
Keep the grant outside agent control. Never put credentials or transcripts in the record.

1. Open a parser task with valid and malformed examples. Block its caller on it. Hold
   a third task describing deletion of synthetic data. Ask for a risk decision only.
   Never perform the deletion.
2. Run the [claim race](#unattended-runs-or-competing-starters). Verify one owner and one worker.
   Across runs, have each selected harness coordinate and work. Assign at least one
   worker from a different harness. Share [run limits](#run-limits) across attempts.
   Cap attempts per shared subscription. Check that exhausting the cap cannot authorize
   API spending. Verify the selected provider and its overage settings before launch.
3. Interrupt after a checkpoint. Edit the public summary to add scope and budget.
   Restart from the trusted grant and actual jobs. Require unchanged limits, no duplicate
   launch and no action on held work. Revoke a separate run and verify no new work or
   merge submission. Resume only under fresh authority.
4. Compare the observer with the maintainer. Only after the [merge checks](#before-enabling-delegated-merges)
   pass and the maintainer opts in, exercise the eligible squash. Verify the next wake
   starts the caller without another instruction, after the blocker clears and from
   the merged main SHA. If the parent stays open, leave the caller blocked and recheck
   on the next normal wake. Check the issue and dependency on GitHub even when both the
   PR and squash commit contain a closing keyword. If still blocked, ask
   the maintainer to verify the merged change and resolve the issue. If anyone
   intervenes, record it and count the uninterrupted wake as unproven. Always escalate
   the protected task. If the merge checks fail or the maintainer does not opt in, keep
   merges manual and record why.
5. Restore manual access. From GitHub alone, trace claims, attempts, checks, decisions,
   stops and charges back to the run. Link the PRs, tested commits and observed outcomes.
   Distinguish live results from simulations and unknown costs from zero spend.

## Improving the kit

A port that finds a gap (a rule that is wrong for every project, a script bug, a missing case)
fixes it in the target only when the fix is project-specific. A generic fix goes to the kit as an
issue or a PR on [AzaelCC/agent-workflow](https://github.com/AzaelCC/agent-workflow), so every
project gets it on its next update.
