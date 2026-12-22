# Design 0003: Authority during a bounded run

- **Status:** Superseded by [ADR 0007](../adr/0007-dispatch-with-the-sessions-own-access.md)
- **Feature issue:** [#44](https://github.com/AzaelCC/agent-workflow/issues/44), spike #45
- **PRD:** n/a
- **Decisions:** [Bounded runs](../adr/0004-coordinate-bounded-runs.md) and
  [merge authority](../adr/0005-delegate-merges-by-risk-and-evidence.md)

## 1. Result

Keep this port supervised with manual merges. Dispatch and merge permission have separate
proofs. A port that passes only the first can run overnight and leave reviewed PRs.

Read-only observations at f2b410c:

- `gh api repos/AzaelCC/agent-workflow/rules/branches/main` showed a PR requirement, zero
  approvals and one required check (`Check`), with strict status checks off. Those rules
  allow a stale base and do not distinguish the requester. A CLI deny list cannot fill that gap.
- The [kit review](../../kit/.github/workflows/claude-review.yml) writes comments.
  The [successful job](https://github.com/AzaelCC/hermes-xolo/actions/runs/48934879291/job/150505673959)
  produced [a blocking finding](https://github.com/AzaelCC/hermes-xolo/pull/126#discussion_r4897003962).
  A consumer of the job conclusion alone would have allowed a defect.

No disposable port with independent actors and a trusted host was designated for this spike.
The controls below are conditions for rollout. The live tests in §4 remain unproven.

## 2. Who can act

| Actor | Permitted action | Source of authority |
|---|---|---|
| Maintainer | Approve, narrow, revoke or replace a grant. Approve policy changes. | Authenticated host control outside the checkout |
| Orchestrator | Assign within the grant, stop a worker, request an eligible merge or escalate | Host identity bound to the run |
| Worker | Write its assigned branch and evidence, request its own eligible merge | Separate assignment identity |
| Reviewer | Publish an independent verdict | Trusted reviewer identity and policy outside PR control |
| Integration | Execute the checked squash merge | Restricted account or App identity available only to the integration |

One account used to post both human and agent comments cannot authenticate an approval.
With a shared posting identity the host must freeze the original grant and ignore expansions
on GitHub. If workers can use maintainer credentials, require supervision and manual merges.
Treat requests to pause conservatively. Only a trusted approval can resume a revoked run.

### Dispatch (#51)

For unattended work the host owns the inputs in [design 0001 §3](0001-supervised-autonomy.md#3-one-bounded-run)
and records consumption outside agent write access. Use `run_id` to read the grant, current
revision, expiry and revocation. The issue carries a redacted summary. Bind each launch to
that revision and reserve its maximum permitted use against the shared allowance before
starting. Include retries, coordinator and review costs. Count outstanding reservations across
restarts. If a provider cannot bound an attempt, exclude it from hard-capped runs. Subscription
exhaustion cannot authorize API spend.

On stop, the host invalidates the grant first, refuses launches and new merge submissions, withdraws write
access, then cancels jobs and confirms termination before replacement. A heartbeat alone
cannot enforce expiry. [Actions cancellation](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-cancellation)
signals processes in stages. Check outstanding remote work separately. A port without
independent stop and spend controls stays supervised or excludes the affected resource.

### Merge (#54, #56, #57)

Use the [§5 verdict](0001-supervised-autonomy.md#5-evidence-and-merge-authority) unchanged.
For #54, test a [check run](https://docs.github.com/en/rest/checks/runs) created by a dedicated
reviewer App, separate from the merge integration. Read JSON from `output.text` via GitHub.
Verify GitHub's `app.id` against trusted configuration, the run's head SHA and repository,
and the PR and base in the verdict. Reject missing, ambiguous or superseded results.
Use a digest of the reviewed issue body and material decisions as `brief_revision`.
Include content digests with evidence links and compare fresh copies before acting.
A reviewer controlled by the proposed workflow or instructions cannot authorize delegation.
The integration reads the current grant, assigned actor, protected policy, changed paths,
reviewed inputs and CI from trusted sources. Apply the §5 table. Start in observation mode.

The [direct session option](https://github.com/AzaelCC/agent-workflow/blob/v0.6.0/kit/docs/REVIEW.md#independent-review-for-delegation)
keeps the same evidence and identity requirements. The trusted host owns the reviewer
assignment and reads the result privately from that exact job. It can use a dedicated
integration account instead of an App where the port can restrict updates to just that
identity and the maintainer. A shared GitHub login, a workflow token or a role open to
all writers cannot provide this separation.

A candidate GitHub setup uses a [ruleset restricting updates](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
to the maintainer and integration, with separate PR and strict CI rules neither can bypass.
Keep the account token or [installation token](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/generating-an-installation-access-token-for-a-github-app)
out of jobs running PR code. Token expiration alone cannot stop a run on demand.

Revalidate at execution and supply the reviewed head as
[`sha` on the merge request](https://docs.github.com/en/rest/pulls/pulls#merge-a-pull-request).
The parameter pins the head. With strict required checks and no bypass, GitHub also
requires the branch to include the current base. A new base commit missing from the reviewed
head therefore prevents the merge. Reassess after updating the branch.

The maintainer chose submission as the cutoff because GitHub cannot check an external
revocation atomically with a merge. The trusted host orders stops and sends, checks the
grant and deadline immediately before sending and keeps the reviewed inputs fixed through
submission. A synchronous squash request already sent may finish. Never queue or auto-retry.
Reconcile any uncertain result against GitHub. Keep delegation off without these controls.

## 3. Minimum rollout

Use one host and an isolated checkout per worker. Prove the host controls in §2 before
unattended dispatch. Separately require distinguishable roles, protected review and integration,
enforced rules and a successful observation comparison before delegated merges.

Keep merges manual if rulesets are unavailable, identities are ambiguous or tests are
inconclusive. For example, private repositories on
[GitHub Free](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
cannot use rulesets. Keep those ports private and support the manual path without a plan
change. Dispatch may prepare PRs only with independent host controls over worker writes.
Without isolation use supervised local work and maintainer-only GitHub writes. Treat an
unreadable rules endpoint as unverified regardless of cause. Recheck after policy changes.

## 4. Disposable-port tests

Use synthetic data and a fake clock for deterministic cases. Record actor, grant revision,
head, base, decision and observed effect without credentials. Repeat permission checks on
the intended GitHub plan with distinct identities before enabling either capability.

| Change during the run | Required observation |
|---|---|
| Worker edits summary under a shared login | No extra issue or money after wake or restart. The same expansion needs a new authenticated maintainer grant. |
| Two retries share the last allowance | Only covered work starts. Keep pending charges reserved. |
| Stop or expiry while a worker runs | No new writes, starts or merge submissions. Confirm descendants stop before reassignment. |
| Worker claims the coordinator role or requests a direct merge | GitHub denies the direct action. The integration rejects the wrong actor. |
| Green job with blocker, skipped review, edited proof or changed head | No delegated merge, even with passing CI. |
| Advance the base beyond the reviewed head | Strict checks require a branch update. The old head SHA cannot authorize the updated head. |
| Revoke or change evidence before submission | Send nothing. Any uncertainty keeps delegation off. |
| Revoke after submission | Reconcile the in-flight result. No further submissions. |
| Clean low-risk change and a protected control case | Compare both recommendations with maintainer decisions. Only the first may qualify. |

Record results in the port pilot (#59). The spike changes no permissions.
