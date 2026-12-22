# ADR 0004: Coordinate bounded runs with a skill

- **Status:** Superseded by [0007](0007-dispatch-with-the-sessions-own-access.md)
- **Date:** 2026-12-20

## Context

In the [first port](https://github.com/AzaelCC/agent-workflow/issues/42), approved work sat idle
between sessions. The dependency graph already records which tasks must wait. The kit ships
instructions and reports and has no service to operate.

## Decision

We give one orchestrator a finite set of issues, a goal, resources and stopping conditions.
A skill directs the orchestrator and its host wakes it. The orchestrator dispatches fresh workers
and chooses the order, model and recovery strategy within those bounds.

## Consequences

A port can start with one supervised run. It must supply a host that stays available for the
run and can stop its workers. A lost session requires reconciliation with GitHub before resuming.
A loop that only observes spending cannot promise a hard cap.

## Alternatives

Always-on dispatch would authorize work the maintainer has yet to see. A scheduler of our own
would add a runtime and maintenance cost before we know which decisions need to be automated.
