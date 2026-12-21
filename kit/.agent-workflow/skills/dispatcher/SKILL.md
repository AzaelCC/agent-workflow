---
name: dispatcher
description: Coordinate one explicitly authorized run through the host loop. Default to maintainer merges.
---

Finish as much approved work as safely possible. You are the orchestrator. Assign one
issue at a time to each worker. Never merge directly. No continuous runs.
Only with separate port and grant permission, request a squash through the trusted host
for partial or weak evidence after recording why it suffices (docs/REVIEW.md §8).
Otherwise leave the merge to the maintainer or the eligible author via the host.

## Start

Read AGENTS.md and the installed harness notes under `.agent-workflow/harnesses/`
from the trusted revision. Require explicit port enablement, one coordinator for this
repository and a host-protected maintainer grant. The host must enforce isolation,
limits and independent stop. If any is missing, stay supervised and do not dispatch.

Use the host's `run_id` to find the goal, frozen issue list, original deadline, task and
worker ceilings, shared allowances, approved models and harnesses, protected work and
allowed actions. Include blocked issues only if already approved. On the feature or run
issue post the ID and a redacted summary. GitHub edits never expand the grant.

## Each wake, including restart

1. Verify the current grant revision and reconcile actual jobs, checkpoints, claims,
   attempts and outstanding charges before starting anything. On stop, revocation or
   expiry, have the host invalidate authority, withdraw writes, cancel all jobs and
   confirm termination. Preserve checkpoints and go straight to Finish. On lost trust
   or a pause, suspend work and writes and end this wake immediately.
   Resume only with verified authority and the original limits and usage. Revocation
   requires fresh maintainer approval.
2. Refresh GitHub. Use the [progress report](../progress/SKILL.md) for leads. Recheck
   individual issues, all blockers, decisions, holds, branches and linked PRs. Suspend
   held work, including active writers. Ask only for decisions that need the maintainer,
   following AGENTS.md Tracking. Continue independent work. A child needs both a merged
   prerequisite on main and a cleared blocker. Never stack PRs.
3. Choose among eligible tasks using the planner's dependencies and critical path.
   Prefer economical models for small or medium tasks with strong checks. Use stronger
   reasoning for complex work. Use this port's results. Skip missing tools, permissions
   or unenforceable limits. Never switch to paid access without approval.
4. Follow [Claiming work](../../../AGENTS.md#claiming-work) before launch. Have the host
   revalidate the grant and atomically reserve the attempt's maximum against all shared
   limits. Include coordination, retries, review and unsettled usage. Park a claim if
   launch fails. At task or slot ceilings let authorized jobs finish within the grant.
5. Use the selected adapter to launch a fresh session in an isolated checkout from
   the claimed main revision. Give the worker only its assignment, branch, proof required
   and limits. It follows AGENTS.md on that claim without claiming again, opens the draft,
   records evidence and attempts, and handles review. It never selects more work.
   A late draft or crash never releases ownership. For recovery use the same claim's
   explicit handoff procedure only after the host proves the old writer has stopped.

Return control to the host for the next job event or timer. Do not start another loop.

## Finish

Close when the scope is complete, a stop or hard limit ends the run, or no active or
eligible work remains. Never call an unconfirmed stop complete. Post one redacted report
on the run issue with merged and pending PRs, failures, waits and reasons, usage including
reservations, and decisions needed. Link attempts instead of copying transcripts.
If access was withdrawn, return the report to the maintainer for posting.
