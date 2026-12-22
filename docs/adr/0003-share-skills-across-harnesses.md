# ADR 0003: Share skills across harnesses

- **Status:** Accepted, partly superseded by [0007](0007-dispatch-with-the-sessions-own-access.md)
- **Date:** 2026-12-20

## Context

[Issue #21](https://github.com/AzaelCC/agent-workflow/issues/21) identifies assumptions about
Claude in discovery, permissions and review. Ports want to mix models, subscriptions and API
accounts. A model choice alone says little about how an agent launches or what it can do.

## Decision

We keep one set of instructions per role and describe each harness in a small adapter. Claude
Code, Codex and OpenCode can each coordinate a run or take an assignment. The port supplies the
available harnesses, models and account limits. The coordinator chooses a pairing for each task.

## Consequences

A new harness can join by implementing the same contract. Ports install only the tools they
choose. Each adapter needs tests for its capabilities and limits. When a harness cannot enforce
a permission, the port must provide that boundary elsewhere or decline the assignment.

## Alternatives

Separate copies of the workflow would drift. One required coordinator would make every port
install that vendor's tools even when all its workers use something else.
