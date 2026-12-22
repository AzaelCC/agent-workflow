# ADR 0005: Delegate merges by risk and evidence

- **Status:** Superseded by [0007](0007-dispatch-with-the-sessions-own-access.md)
- **Date:** 2026-12-20

## Context

Waiting for a merge stalls dependent work. A green job can mean only that the reviewer ran.
In [hermes-xolo #126](https://github.com/AzaelCC/hermes-xolo/pull/126#discussion_r4897003962)
the [successful review job](https://github.com/AzaelCC/hermes-xolo/actions/runs/48934879291/job/150505673959)
reported a blocking defect. Even perfect evidence that a change works cannot make an irreversible
action safe to delegate.

## Decision

We let a port opt into agent merges behind an independently enforced GitHub gate. The author
can merge strongly verified work of low or medium risk. With weaker evidence the orchestrator
can merge or escalate. High risk and protected changes always require the maintainer.

## Consequences

The reviewer must assess the evidence on the actual change. A trusted gate must distinguish the
actors, check the current revision and enforce the port's policy. A port without those controls
keeps maintainer-only merges, even when it uses dispatch.

## Alternatives

Letting any green PR merge misses review findings. Making the maintainer merge every PR keeps
a human wait on every dependency. A separate verifier for every task would duplicate work
where existing tests already prove the outcome.
