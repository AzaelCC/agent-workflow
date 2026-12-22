# ADR 0007: Dispatch with the session's own access; the maintainer merges

- **Status:** Proposed
- **Date:** 2026-12-22

Supersedes [ADR 0004](0004-coordinate-bounded-runs.md) and
[ADR 0005](0005-delegate-merges-by-risk-and-evidence.md).

## Context

Versions 0.5.0 and 0.6.0 built dispatch around workers with confined credentials, and merges around
a trusted host that authenticates actors. The kit ships neither, and the usual port has neither: one
maintainer, local agents, one shared `gh` login. There, opting in moved every claim, push and pull
request to the maintainer, who did none of that before
([#94](https://github.com/AzaelCC/agent-workflow/issues/94)). The rules for the host took most of
the text and tests added since 0.4.0, and nobody could run them.

## Decision

We ship dispatch as one core skill. The maintainer names a batch in a live session, and workers take
each issue to a reviewed pull request with the access that session already has, exactly like an
agent started by hand. Only the maintainer merges. There are no modes, grants, claim protocol or
merge tiers.

## Consequences

- Dispatch needs no setup and leaves the maintainer with naming the batch, answering questions and
  merging.
- A dependent issue still waits for the maintainer to merge its blocker.
- An agent with the maintainer's login could merge. A written rule forbids it, as before 0.5.0, and
  Claude Code's deny rules back it up. A port that needs a lock needs separate accounts.
- Nothing runs unattended by design: a run ends with its session.
- One session starts the batch, so a look at branches and pull requests is enough to avoid taking an
  issue twice. Two coordinators at once could still collide.

## Alternatives

- **Document the costs and keep the modes**: the opt-in would stay a step backwards.
- **Let agents merge low-risk work**: with a shared login GitHub cannot tell the agent from the
  maintainer, so nothing would enforce the limit. It can come back as its own decision.
- **Build the host**: a service to run and maintain, before one plain batch has proved useful.
