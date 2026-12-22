# ADR 0008: Agents merge what does not need the maintainer

- **Status:** Accepted
- **Date:** 2026-12-22

Supersedes the part of [ADR 0007](0007-dispatch-with-the-sessions-own-access.md) that leaves every
merge to the maintainer.

## Context

With ADR 0007 a batch runs without setup, but each blocked issue waits for the maintainer to merge its
blocker, and most of those merges need no judgement.
[ADR 0005](0005-delegate-merges-by-risk-and-evidence.md) had the right split, by risk and proof, behind a gate that needed separate identities and a host. No
port could run it.

## Decision

We let a port turn on agent merges with one setting, off by default. The rating line of a review the
author did not write picks who merges: the author for low risk or for medium risk with strong proof, the
dispatch coordinator for other low or medium risk once it has checked the doubt, and the maintainer for
high risk, decisions, disputes and changes to the checks or the agents' own rules. `docs/REVIEW.md` §6 holds the rule.
There is no gate, host or separate account.

## Consequences

- A batch can work through a chain of dependent issues, and the maintainer sees only what needs them.
- The limits are written rules. Agents share the maintainer's login, so GitHub enforces only the PR and
  its green CI, and a merge by an agent looks like the maintainer's. A comment on each PR records who
  merged and why.
- A wrong low rating reaches `main` unseen. What limits the damage is that low and medium risk can be
  undone by a revert, that anything uncertain counts as high, and that a red `main` stops agent
  merges, except a clean revert.
- With Claude Code, a port that turns this on gives up its deny rule on `gh pr merge`.
- Without an automatic review, only a coordinator can merge, after reviewing the PR itself.

## Alternatives

- **Keep every merge with the maintainer** (ADR 0007): dependent work waits on merges nobody needs to
  think about.
- **Bring back the gate of ADR 0005**: real enforcement, but it needs accounts and a service to run. It
  can be added under the same rule if a port needs a lock.
- **Merge anything green**: a green review job can still carry a blocking finding.
- **On by default**: an update would hand out merge rights nobody agreed to.
