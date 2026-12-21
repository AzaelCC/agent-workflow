# Reviewing a pull request

How the Claude PR review (`.github/workflows/claude-review.yml`) reviews a PR, and how anyone can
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

<!-- PORT: Add correctness traps specific to the stack, one bullet each (for example "In React:
effects without cleanup, effects that depend on the wrong values"). Delete this note if none. -->

### The issue and the design

- Match every criterion to results for the reviewed revision. Check what the command actually
  proves and whether later changes invalidate the evidence. Assess risk and verification
  independently of the author's claims. Missing required proof is blocking and rules out
  delegated merging.
- Nothing outside the issue's scope.
- The change does what the design says, the way the design says. A departure the design did not
  cover needs a Proposed ADR in the PR; one that contradicts the design or an ADR is `blocking`.

### The rules in AGENTS.md

Every item under "Rules" in [AGENTS.md](../AGENTS.md). Leave to `{{CHECK_COMMAND}}` what it already
catches (type errors, lint): do not report those.
<!-- ui:begin -->

### The look

For a PR that changes a screen ([DESIGN.md](DESIGN.md)):

- The description shows screenshots in light and dark, on every platform the screen ships on,
  next to the mockup the task cites if it cites one. Missing screenshots are `blocking`: they are
  part of the definition of done.
- Every visible difference from the mockup is fixed or explained in the PR. Where the mockup's exact
  value differs from a token, the token is right.
- DESIGN.md's rules hold.
<!-- ui:end -->

### Architecture

Question the approach, not only the code:

- **Is it in the right place?**
  <!-- PORT: Say where each kind of code belongs in this project (for example "handlers parse and
  dispatch; domain logic lives in `core/`; storage lives behind the repository interfaces"), so
  that code in the wrong layer is easy to name. -->
- **Do the boundaries hold?** Types and details from one layer should not leak into another unless
  the design says so. A module exports what its callers need and no more.
- **Is there one way to do it?** A new helper, store or pattern where the codebase already has
  one is a finding. So is copying a block that should be shared.
- **Is it as simple as the task allows?** Abstractions, options and extension points for needs
  that neither the issue, the design nor [ROADMAP.md](ROADMAP.md) mention are speculative.
<!-- PORT: Add a bullet for each platform or deployment target a change must work on, if there is
more than one. -->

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
- Then one short summary comment: the overall verdict, the count of findings by label, and the
  nits. If there is nothing to flag, say so in one sentence.
- Prefer few findings you are sure of over many you are not. Do not comment on formatting.

## 5. Re-reviews

Every push to a ready PR is reviewed again. Before writing findings, read the earlier reviews and
the replies to them:

- Do not repeat a finding that was fixed.
- Do not raise again a finding the author answered, unless the new commits give new evidence. If
  you disagree with the answer, say so once in the summary and leave it to the maintainer.
- Review the whole PR, but look hardest at what changed since the last review.

## 6. Independent verdict

Assess the actual diff, including direct maintainer requests. In the summary give risk
(`low`, `medium`, `high` or `unknown`), demonstrated verification (`strong`, `partial` or
`weak`) and both outstanding counts, including unresolved findings from earlier rounds.
Keep the inline findings. Escalate disputed findings and unknown risk. Use the highest risk
from the brief, review and policy when deciding who can merge.

### Optional publication by the trusted reviewer

The ordinary PR workflow stops at comments. To publish the same review independently,
run the reviewer under a dedicated App with checks write access and protected instructions
outside PR control. Treat the checkout as data. Never expose the App token to PR code or
the model. The App takes the assessment directly from that review session, never from a
comment, workflow conclusion or author file. Keep manual merges without this separation.

The App snapshots the repository, PR number and both commits from GitHub. Digest the issue
body and material decisions together as `brief_revision`. Pair each evidence URL with a
digest of its content. Store each as the digest, one ASCII space and the full URL
including any fragment. Split only at the first space. Use `sha256:` followed by lowercase hex for both
kinds of digest. Hash evidence bytes as fetched. For the brief, hash a compact UTF-8 JSON
array of the issue body followed by the full body of each issue comment recording a
maintainer decision under AGENTS.md Tracking. Order by creation time, then numeric comment
ID ascending. Use the same serialization on reread.
Here is the check request body with abbreviated revisions. Send it from the App with
`gh api --method POST "repos/$repo/check-runs" --input -` on standard input.

```json
{
  "name": "Independent review",
  "head_sha": "abc",
  "status": "completed",
  "conclusion": "success",
  "output": {
    "title": "Independent review",
    "summary": "Low risk, strong evidence, no open findings.",
    "text": "{\"repository\":\"org/repo\",\"pr_number\":7,\"head_sha\":\"abc\",\"base_sha\":\"def\",\"brief_revision\":\"digest1\",\"evidence_refs\":[\"digest2 https://example.org/test#step:4\"],\"risk\":\"low\",\"verification\":\"strong\",\"open_blocking\":0,\"open_should_fix\":0}"
  }
}
```

Use integer counts ≥ 0. Publish findings too, with a failure conclusion. Consumers read
the check from GitHub in the expected repository. Require the configured App ID from
GitHub metadata, check name and head. Reject missing, superseded, ambiguous, incomplete,
skipped or failed results. Parse `output.text` and compare all six binding fields with
fresh inputs. Any change, missing proof, invalid field or nonzero count prevents delegation.
Even a clean result still needs the port's merge policy and required checks.
