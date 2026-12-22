# Reviewing a pull request

How the configured reviewer checks a PR, and how anyone can
review one by hand. The rules a change must follow are in [AGENTS.md](../AGENTS.md); this file says
how to check them and what else to look for.

## 1. Read before you judge

In this order:

1. The PR: its title, body and diff.
2. The issue it closes (`Closes #N`): the goal, the scope, the acceptance criteria.
3. The design section the issue names, in [docs/design/](design/), and the ADRs that section
   links, in [docs/adr/](adr/).
4. The code around the change: the rest of each touched file, its callers, and the module next to
   it that does something similar. Most duplication and inconsistency is only visible from there.
5. Earlier reviews on this PR and the replies to them (see [§5](#5-re-reviews)).

Check even a direct maintainer request against the design, ADRs and security requirements.
If there is no issue, use the stated goal and call out missing context or contradictions.

## 2. What to look for

In order of importance.

### Correctness

- Bugs: wrong results, unhandled cases, off-by-one, wrong error mapping.
- Async and lifecycle: races, missing cancellation, promises neither awaited nor handled,
  listeners, timers and connections that are never cleaned up, state that goes stale after a
  reconnect or a restart.
- Error paths: every failure the design names is handled; nothing is swallowed; errors carry what
  the caller needs and no secret.

- In jq filters: they run on `gh`'s built-in jq (gojq) in a port, so no feature only jq has;
  `null` from a missing field must not turn into a wrong count or a crash; dates compared as
  dates, with "now" from `AGENT_WORKFLOW_NOW` when it is set.
- In `tracker.graphql`: a connection read with `first:` silently truncates; a new field must
  exist for every repository, or be read so its absence is handled.
- In bash: `set -euo pipefail` and its traps (`grep` with no match ends a pipeline, an unset
  variable); GNU-only flags of `sed`, `grep` or `find` that break on macOS; paths and line endings
  in Git Bash on Windows.
- In kit text: cutting the `ui` lines and blocks must leave every list, table and sentence
  reading well; a new placeholder is defined in `manifest.json`.

### The issue and the design

- Every acceptance criterion is met, and the PR shows the result that proves it. Check what the
  command actually proves instead of taking the author's word. Missing proof is `blocking`.
- Nothing outside the issue's scope.
- The change does what the design says, the way the design says. A departure the design did not
  cover needs a Proposed ADR in the PR; one that contradicts the design or an ADR is `blocking`.

### The rules in AGENTS.md

Every item under "Rules" in [AGENTS.md](../AGENTS.md). Leave to `tools/test.sh && tools/check-kit.sh && tools/check-kit.sh --target .` what it already
catches (the manifest, markers, placeholders, the fixtures): do not report those.

### Architecture

Question the approach, not only the code:

- **Is it in the right place?**
  The process lives in `kit/docs/WORKFLOW.md`, and the short version agents read in
  `kit/AGENTS.md`; how a port is done lives in `PORTING.md`, and what each file is in
  `manifest.json`. The data a report reads lives in `tracker.graphql`, how it is shown in the
  `.jq` filters, when and why it is run in the skills' `SKILL.md`. A rule written in a second
  place is a finding, and so is a hand edit of the root port (AGENTS.md, top).
- **Do the boundaries hold?** Types and details from one layer should not leak into another unless
  the design says so. A module exports what its callers need and no more.
- **Is there one way to do it?** A new helper, store or pattern where the codebase already has
  one is a finding. So is copying a block that should be shared.
- **Is it as simple as the task allows?** Abstractions, options and extension points for needs
  that neither the issue, the design nor [ROADMAP.md](ROADMAP.md) mention are speculative.
- **Does it work everywhere a port runs?** What a port runs works with `gh` on Linux, macOS and
  Git Bash on Windows; `setup/` and `tools/` work with bash and jq on the same three.

### Clean code

- Types model the domain: a discriminated union over a set of booleans or optional fields that
  only make sense together; no casts or `any` to paper over a gap.
- Names say what a thing is in the domain's words, the ones the design uses.
- A function or module does one thing; a long function mixing levels of detail is worth splitting.
- Comments say why, not what. Code ported from elsewhere names its source.
- No dead code, leftover debugging or commented-out code.

### Tests

- New logic has tests, and they test behaviour through the public interface, not internals.
- Edge cases and failure paths are covered, not just the happy path.
- Tests are deterministic: fake timers, no real sleeps, no order dependence.

### Docs

- [ARCHITECTURE.md](ARCHITECTURE.md) is updated if the change alters how the system works.
- A Proposed ADR has its line in [docs/adr/README.md](adr/README.md).

## 3. Severity

Every finding carries one label, first thing in the comment:

| Label | Means | The author |
|---|---|---|
| `blocking` | A bug, a broken rule, an unmet acceptance criterion, a contradiction of the design or an ADR | Fixes it |
| `should-fix` | A design or clean-code problem with a concrete cost: harder to change, test or read, or likely to cause a bug later | Fixes it, or replies saying why not |
| `nit` | A small improvement that costs little either way | Fixes it if it is cheap and in scope; otherwise names it, with the reason, in one comment on the PR |

Report a `should-fix` only when you can say what it costs. A preference you cannot justify is not
a finding.

## 4. Writing findings

- `blocking` and `should-fix` go in inline comments on the line they concern. Each says what is
  wrong, why it matters here, and what to do instead, and cites the rule, design section or ADR
  it rests on when there is one.
- `nit`s go in the summary only, as a short list, never inline.
- Then one short summary comment: the overall verdict, the risk of merging it (low, medium or high,
  and why), the count of findings by label, and the nits. If there is nothing to flag, say so in one sentence.
- Prefer few findings you are sure of over many you are not. Do not comment on formatting.

## 5. Re-reviews

Every push to a ready PR is reviewed again. Before writing findings, read the earlier reviews and
the replies to them:

- Do not repeat a finding that was fixed.
- Do not raise again a finding the author answered, unless the new commits give new evidence. If
  you disagree with the answer, say so once in the summary and leave it to the maintainer.
- Review the whole PR, but look hardest at what changed since the last review.
