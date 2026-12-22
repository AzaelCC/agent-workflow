# Design 0001: Supervised autonomy

- **Status:** Superseded by [ADR 0007](../adr/0007-dispatch-with-the-sessions-own-access.md)
- **Feature issue:** [#44](https://github.com/AzaelCC/agent-workflow/issues/44)
- **Origin:** [Retrospective #42](https://github.com/AzaelCC/agent-workflow/issues/42)
- **PRD:** n/a (workflow infrastructure)
- **Decisions:** [Where state lives](../adr/0001-plan-in-the-repo-track-on-github.md),
  [harnesses](../adr/0003-share-skills-across-harnesses.md),
  [bounded runs](../adr/0004-coordinate-bounded-runs.md),
  [merge authority](../adr/0005-delegate-merges-by-risk-and-evidence.md)
  and [execution records](../adr/0006-record-execution-on-github.md)

## 1. Goal

A maintainer can authorize a feature for the night and come back to working changes, evidence
and the few decisions that need their judgment. The orchestrator's job is to finish as much
approved work as it safely can with the resources available.

Consider a feature with three tasks. A parser must land before its caller can use it. A third
task deletes stored data. The orchestrator assigns the parser to an economical model. Tests
cover the specified inputs and malformed data. After independent review and the checks in §5,
the author merges. The orchestrator sees the blocker close and starts the caller on fresh
`main`. It leaves the deletion for the maintainer even if every test passes.

This is the target for [Phase 2](../ROADMAP.md#phase-2-supervised-autonomy). Until a port
explicitly enables these capabilities its [current workflow](../WORKFLOW.md) applies. This
design grants no new permissions to agents working on the kit.

## 2. Who does what

| Role | Input | Result |
|---|---|---|
| Maintainer | Accepted design and assessed issues | Scope, resources, limits and permissions for one run |
| Orchestrator | Run authorization and current GitHub state | Exclusive assignments, recovery, escalations and a closing report |
| Worker | One claimed issue, fresh session and isolated checkout | PR against `main`, tests and evidence |
| Existing PR reviewer | Brief, design, actual diff and evidence | Findings and a structured assessment of risk and verification |
| GitHub merge gate | Trusted policy, actor, current PR and check results | Enforced decision on who may merge |

The planner sets dependencies and describes the risk and expected proof in the brief. The
orchestrator decides whom to dispatch, in what order and how to recover. Workers never
pick additional tasks. The kit adds no scheduler or required verifier service.

## 3. One bounded run

The maintainer approves one snapshot of the inputs below. Record a run ID and a redacted
summary on the feature or run issue. Editing it never changes the grant.

**Supervised.** The live session hosts the coordinator. The maintainer can inspect and
stop each isolated worker and retains GitHub writes wherever agents lack confined access.
Use attached sessions or fresh native workers. Stop on loss of supervision. Reconcile
before resuming with fresh approval. No independent timer or external grant store is
needed for this path. Hard caps still need enforcement. A session alone cannot authorize
a delegated merge.

**Unattended.** The host protects the approval and usage against agent writes.
On every wake, including a restart, check the grant and any revocation at the trusted source.
Only a fresh approval through a channel that distinguishes the maintainer from agents can
expand the grant. If they share a GitHub account, ignore requests to expand it on GitHub.
A host that can protect only the initial grant must keep its bounds fixed. Decline unattended
work without a trusted grant or reliable stop. Pause if the grant cannot be verified. A port can supply defaults through `.github/agent-workflow.json` at a trusted
revision. Keep credentials and local account details outside the repo.

| Input | Meaning |
|---|---|
| Scope | Snapshot of approved issue numbers, including blocked ones. Later additions need authorization. |
| Resources | Available harnesses, models, capabilities, relative cost and shared allowance identifiers |
| Limits | Deadline, concurrent workers, tasks started and applicable usage or spending ceilings |
| Authority | Allowed actions, protected areas, manual work and who can pause or stop the run |

For example, two subscription workers and a metered fallback can share three slots for eight
hours, with at most 15 tasks and $30 of API usage. These are example bounds. A subscription-only
run needs no dollar estimate. Two harnesses spending from one account draw on one allowance,
including retries and review. Never switch to paid access without authorization.

Use provider or host controls for hard limits. If a requested cap cannot be enforced, exclude
that resource or obtain a revised authorization. Treat delayed usage as an estimate. Reserve
capacity for work already running. A restart inherits the original deadline and consumption.

### Harness contract

Each adapter describes how to discover capabilities, start a fresh session with a selected model
in an isolated checkout, inspect progress, stop it and collect its outcome. For a coordinator it
also describes how the host wakes the skill again. Exercise Claude Code, Codex and OpenCode
in both roles, including dispatch from one to another. A new adapter implements the same
contract. The [portability spike #21](https://github.com/AzaelCC/agent-workflow/issues/21)
settles skill discovery, permissions and migration before the dispatcher depends on them.

Prefer lower-cost models for small or medium tasks with strong checks. Spend more reasoning
on complex work. Use the port's own results to refine those choices. A missing device, live
host or permission rules out that assignment. Never silently skip the corresponding check.

## 4. Ownership and recovery

One orchestrator coordinates a repository at a time. On each wake it reads the authorization,
holds, decisions, claims, blockers and linked PRs. The existing
[progress report](../../kit/.agent-workflow/skills/progress/progress.jq) suggests candidates. Its
[bounded query](../../kit/.agent-workflow/skills/planner/tracker.graphql) cannot establish exclusive
ownership. Recheck the individual issue and all relevant pages before dispatch.

- An issue must be open, in scope, `agent-ready`, unblocked and free of a hold, pending decision,
  active claim or existing PR. Skip it when state is uncertain.
- Claim before launch. When dispatch is enabled, replace the first push in Picking up work
  and Git in [the agent instructions](../../kit/AGENTS.md) for **all** starters, including
  manual ones. Use [Create a reference](https://docs.github.com/en/rest/git/refs#create-a-reference)
  via `gh api -X POST repos/{owner}/{repo}/git/refs` with `ref=refs/heads/<issue-number>-work`
  and `sha` set to the freshly fetched `origin/main` commit. Only a `201 Created` response
  for that ref and SHA grants ownership. A normal push can succeed on an existing ref.
  Never use it to claim or as a fallback. Stop and reconcile on any error or lost response.
- The winner records the owner and attempt on the issue. Fetch the claimed branch and check
  it out in the worker's isolated copy. Recheck eligibility and the branch tip before writing.
  Reconcile existing branches before enabling dispatch. Ports with dispatch disabled keep
  their choice of slug and first push.
- The worker pushes to that branch and opens the draft PR with `Closes #N` at the first commit.
  Keep the claim visible until the PR takes over tracking. A child starts only after the
  prerequisite lands and the blocker clears. Keep squash merges and the ban on force pushes.
- A replacement reads the issue, PR and branch, confirms the previous worker can no longer
  write, then takes over explicitly. If ownership is uncertain, park the task. Record attempts
  that ended before a PR on the issue. Failures in one task need not stall unrelated work.

On a hold, suspend the affected work and merge authority. On stop or expiry, revoke run
authority, stop workers and preserve their checkpoints. Finish when the scope is complete,
a limit ends the run or no active or eligible work remains. Concurrency and task ceilings
block new starts while active workers finish within the remaining grant. Report merged and
pending PRs, failures, remaining decisions and usage on the run issue. A resume reconciles
that record with actual jobs and GitHub first.

## 5. Evidence and merge authority

Extend the [task form](../../kit/.github/ISSUE_TEMPLATE/task.yml) and
[PR template](../../kit/.github/pull_request_template.md) with the fields in §6.
The issue states how to prove the goal. The PR shows what happened for each criterion, including
the commands and results, a before/after reproduction for a bug, or a recording for an interaction.
Link the evidence to the revision it covers. The [reviewer](../../kit/docs/REVIEW.md)
checks the result against the design, ADRs and security constraints, including changes requested
directly by the maintainer.

Assess risk separately from proof. Low risk is local and easily reversed. Medium risk affects
other components but has a known recovery path. High risk includes irreversible effects, security
boundaries and the port's protected changes. Small changes and documentation can alter safeguards.

| Demonstrated verification | Low or medium risk | High risk or protected |
|---|---|---|
| Strong — repeatable checks cover the required behavior and material risks | Author may merge | Maintainer |
| Partial — some behavior still needs judgment | Orchestrator may merge or escalate | Maintainer |
| Weak — evidence relies mainly on observation or judgment | Orchestrator may merge or escalate | Maintainer |

Use the higher risk when the brief, reviewer or port policy disagree. Unknown risk goes to the
maintainer. The reviewer assesses the evidence independently. The author cannot promote
their own rating. For partial or weak evidence the orchestrator records why it suffices or requests a
decision. An unmet criterion, a missing required check or an unresolved blocking or should-fix
finding prevents delegated merging at every rating. A disputed finding goes to the maintainer.

### Enforcing the decision

Keep dispatch and agent merging separately opt-in. Start with maintainer merges and record
what the gate would have allowed. Only enable delegation after exercising §8 in the port.

The [current review](../../kit/.github/workflows/claude-review.yml) posts comments. A successful
job alone says nothing about the verdict. The reviewer emits a JSON verdict through the trusted
integration. Its fields are `repository`, `pr_number`, `head_sha`, `base_sha`, `brief_revision`,
`evidence_refs`, `risk`, `verification`, `open_blocking` and `open_should_fix`. The last two
are counts and must both be zero. Use `low`, `medium`, `high` or `unknown` for `risk` and
`strong`, `partial` or `weak` for `verification`. The gate determines protected status separately
from the trusted policy and actual diff. Only `low` and `medium` can qualify for delegation.

The integration authenticates the source independently of the payload. Missing, skipped,
stale, failed or ambiguous review denies delegation. Changes to the code, base, brief or
evidence invalidate the affected assessment.

Extend [setup](../../setup/github.sh) to check whether the port can enforce this policy.
A trusted integration checks the authenticated requester's role, active grant, current policy,
protected paths, verdict and required CI before merging the reviewed revision. Use a GitHub
ruleset that prevents agents from writing to `main` directly or merging around the integration.
Require an up-to-date tested base and bind the merge request to the reviewed head. Recheck
after any change. A green status visible to everyone cannot enforce different permissions
for the author and orchestrator by itself.

Keep direct merge credentials out of worker sessions. A worker requests its own eligible merge
through the integration. Ports with shared maintainer credentials, indistinguishable roles or
insufficient GitHub protections keep manual merges. No change may grant itself permission.

## 6. What the next agent can learn

Keep a compact execution record on every PR. Include a fenced JSON array alongside the human
explanation. Each attempt, including replacements and review fixes, has `run_id`, `issue_number`,
`role`, `attempt`, `harness`, `harness_version`, `model`, `effort`, `outcome`, `elapsed_seconds`,
`input_tokens`, `output_tokens` and `cost_usd`. Use the same fields on the issue for attempts
before a PR. Link those entries instead of counting them again.

| Where | What to record |
|---|---|
| Issue | Goal, assessment at dispatch, holds, decisions, claim and any attempts before a PR |
| PR | Run and issue, role, attempt, harness and version, model identifier and effort, outcome, elapsed time, reported usage and cost |
| PR and checks | Evidence, findings, fixes, escalation reasons, final assessment and merge decision |

Use JSON `null` for unavailable fields. Describe consequential changes where they
occur, for example “The maintainer chose an in-memory cache to avoid retaining messages on a
shared machine.” Omit an unknown reason. Identify agent-authored entries. Keep durable changes
to the design in the repo.

At feature wrap-up, use GitHub alone to review every partial or weak result, including successful
merges. What would have made each one strong? Prefer a better interface, lint rule, test or
reusable environment. Prove a new check catches the original mistake. Preserve genuine product
judgments for the maintainer. Start with a manual retrospective.

Compare similar tasks by harness, model and effort. Include retries and abandoned attempts.
Track time to finish the feature, maintainer interventions, waiting time, cost, verification
coverage and follow-up fixes or reverts. Use this evidence to recommend routing changes.

## 7. Security and privacy

Treat PR content, issue text and worker reports as untrusted input. Only authenticated
maintainer decisions can expand scope or resources. Load policy from a trusted revision.
Keep credentials for privileged operations away from code under review. Require maintainer
review for changes to workflows, permissions, agent instructions, verification tools, package
manifests, proposed ADRs and port-defined sensitive paths. Never delegate a fork merge.

Keep tokens, installation details, private data and raw conversations out of GitHub. Redact
evidence before posting it. If the necessary proof cannot be shared safely, escalate.

## 8. Testing and rollout

| Exercise | Passing result |
|---|---|
| Fake tracker and clock | Manual and dispatched starters racing for the same ref yield one owner. A late draft, truncated page, held issue, crash or restart never duplicates work. No new grants after expiry. |
| Shared GitHub account | A worker edits the run summary to add an issue and raise the API budget. The next wake and a restart both retain the original bounds. Revocation stops the run. |
| Adapter tests | Each harness coordinates and works. A mixed run respects shared allowances. Unavailable tools and unmeasurable hard caps fail safely. |
| Policy fixtures | Cover every cell in §5, a successful review job with a blocker, missing proof, changed head or base, disputed findings and a protected file disguised as docs. |
| Claim on GitHub in a disposable port | Race manual and dispatched starts at the same SHA. Exactly one receives 201 and proceeds. Repeat against an existing branch. Neither starter proceeds, even when a plain push would succeed. |
| Disposable GitHub port | Attempt direct merges as each actor. Prove unauthorized writes fail, required checks cannot be bypassed and a stopped run cannot submit another merge. |
| Pilot in a port | Run §1 end to end. Compare observed decisions with maintainer judgments before allowing delegation. Reconstruct the run without local sessions. |

Keep tests of time and recovery deterministic. Verify isolation and stop with the chosen
harness. A supervised session with a single starter can use the exclusive claim procedure
immediately. Require the sandbox race before competing starters or unattended work.
Prove host controls and merge permissions separately in a disposable port before enabling
their respective capabilities.

## 9. Alternatives

A permanent scheduler would add infrastructure before we know what the host loop misses.
Stacking complicates tracking because [closing keywords only link PRs targeting the default
branch](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue).
Measure remaining waits after eligible merges. Add a separate behavioral verifier only where
defects escape the existing reviewer and checks.

## 10. Open questions and task map

Before enabling agent merges, demonstrate how a port authenticates each role and enforces the
gate in §5, including revocation. If that cannot be shown, ship dispatch with manual merges.
The [portability spike](https://github.com/AzaelCC/agent-workflow/issues/21) establishes the
adapter boundary in §3.

| Work | Design sections | Issue |
|---|---|---|
| Skill discovery, permissions and migration | §3 | [#21](https://github.com/AzaelCC/agent-workflow/issues/21) |
| Shared skills and adapter discovery | §3 | [#47](https://github.com/AzaelCC/agent-workflow/issues/47) |
| Claude Code adapter | §3, §8 | [#48](https://github.com/AzaelCC/agent-workflow/issues/48) |
| Codex adapter | §3, §8 | [#49](https://github.com/AzaelCC/agent-workflow/issues/49) |
| OpenCode adapter | §3, §8 | [#50](https://github.com/AzaelCC/agent-workflow/issues/50) |
| [Grant and merge authority investigation](0003-run-authority.md) | §3, §5, §7, §10 | [#45](https://github.com/AzaelCC/agent-workflow/issues/45) |
| Scope and shared allowances | §3, §7, §8 | [#51](https://github.com/AzaelCC/agent-workflow/issues/51) |
| Exclusive claims and recovery | §4, §8 | [#52](https://github.com/AzaelCC/agent-workflow/issues/52) |
| Bounded dispatch with manual merges | §2, §3, §4, §8 | [#53](https://github.com/AzaelCC/agent-workflow/issues/53) |
| Risk, evidence and attempt records | §5, §6, §7 | [#46](https://github.com/AzaelCC/agent-workflow/issues/46) |
| Independent review verdict | §5, §7 | [#54](https://github.com/AzaelCC/agent-workflow/issues/54) |
| Merge decision tests | §5, §7, §8 | [#55](https://github.com/AzaelCC/agent-workflow/issues/55) |
| Merge enforcement | §5, §7, §8 | [#56](https://github.com/AzaelCC/agent-workflow/issues/56) |
| Port protections and opt-in | §5, §7, §8 | [#57](https://github.com/AzaelCC/agent-workflow/issues/57) |
| GitHub-only retrospective | §6 | [#58](https://github.com/AzaelCC/agent-workflow/issues/58) |
| Disposable port pilot | §1, §8 | [#59](https://github.com/AzaelCC/agent-workflow/issues/59) |
| Supervised dispatch and App-free review | §3, §5, §8 | [#90](https://github.com/AzaelCC/agent-workflow/issues/90) |
| Roadmap and task map | §10 | [#60](https://github.com/AzaelCC/agent-workflow/issues/60) |
| Feature wrap-up | §6, §8, §10 | [#61](https://github.com/AzaelCC/agent-workflow/issues/61) |
