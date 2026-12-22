# ADR 0006: Record execution on issues and pull requests

- **Status:** Accepted, partly superseded by [0007](0007-dispatch-with-the-sessions-own-access.md)
- **Date:** 2026-12-20

## Context

The first retrospective needed private conversations to explain corrections, priorities and
decisions. A replacement agent cannot rely on those conversations. Failed attempts disappear
from comparisons if only merged PRs count.

## Decision

We extend [ADR 0001](0001-plan-in-the-repo-track-on-github.md) by recording the work, evidence,
decisions and outcomes on GitHub. The issue covers the brief and attempts before a PR exists.
The PR covers the change and its verification. A retrospective can run without session history.

## Consequences

Every harness must report its role and model, including after a handoff. We distinguish unknown
cost from zero and keep reasons for changes close to the work. Durable design decisions still
belong in the design or an ADR. Public records need redaction.

## Alternatives

Transcript retention and verbatim quotes would expose private context, couple ports to session
formats and leave reviewers searching conversations for the decision that affected the change.
