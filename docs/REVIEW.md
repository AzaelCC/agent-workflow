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

- Match every criterion to results for the reviewed revision. Check what the command actually
  proves and whether later changes invalidate the evidence. Assess risk and verification
  independently of the author's claims. Missing required proof is blocking and rules out
  delegated merging.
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

### Merge tiers

Report a recommendation even with manual merges. Start with the current diff, brief,
independent assessment, required CI and proof for every criterion. Missing or stale
inputs, failing checks, unmet criteria or open blocking or should-fix findings mean
**wait**. Escalate disputes to the maintainer first, even while the finding is open.
Reassess after resolution. Never infer approval from a green review job.

| Highest risk and evidence | Who acts |
|---|---|
| Low or medium, strong proof | Author recommends squash |
| Low or medium, partial or weak proof | Orchestrator explains why the proof suffices or escalates |
| High, unknown, protected, disputed or fork | Maintainer decides |

Record the tier, reason and next action on the PR. Without §8 authorization the
maintainer performs every merge. A recommendation grants no permission.

### Independent review for delegation

The ordinary PR workflow stops at comments. For §7 and §8 choose one source in trusted
policy. Run a separate reviewer under protected instructions with read-only access to
the change. Treat the checkout as data. Keep all publishing and merge credentials away
from PR code and the model. Take the verdict directly from the review session. Never
accept an author file, comment, job conclusion or requester-supplied identity.

**Direct session, no App.** The host authenticates the assigned reviewer and captures
the final verdict privately from that isolated session. Bind it to the assignment
before launch. Invalidate it on a new review, cancellation or loss of trust. Retain
findings and a redacted assessment on GitHub. If the host cannot distinguish actors
or protect the result, stay manual.

**Existing reviewer App.** The host can instead read an independent check run published
by a dedicated App with checks write access. Use the same verdict in both cases.

The trusted publisher snapshots the repository, PR number and both commits from GitHub.
Digest the issue body and material decisions together as `brief_revision`. Pair each evidence URL with a
digest of its content. Store each as the digest, one ASCII space and the full URL
including any fragment. Split only at the first space. Use `sha256:` followed by lowercase hex for both
kinds of digest. Hash evidence bytes as fetched. For the brief, hash a compact UTF-8 JSON
array of the issue body followed by the full body of each issue comment recording a
maintainer decision under AGENTS.md Tracking. Order by creation time, then numeric comment
ID ascending. Use the same serialization on reread.
For a direct session use the decoded JSON object in `output.text` below. Only an App
sends this check request (abbreviated revisions) with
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

Use integer counts ≥ 0. The App publishes findings with a failure conclusion. Consumers read
the check from GitHub in the expected repository. Require the configured App ID from
GitHub metadata, check name and head. Reject missing, superseded, ambiguous, incomplete,
skipped or failed results. Parse `output.text` and compare all six binding fields with
fresh inputs. Any change, missing proof, invalid field or nonzero count prevents delegation.
Even a clean result still needs the port's merge policy and required checks.

## 7. Observe a squash request

Merges stay manual during observation. A trusted host outside the worker checkout can compare a recommendation
with the maintainer's eventual decision. Use a read-only identity, no merge token, no PR code
and a trusted clone. Skip observation if the host cannot establish the inputs.

The host builds a private JSON record with `requested` and `fresh` snapshots and a final
Unix time `now`. Save the first at request time and independently read everything again just
before recording. Each snapshot contains:

- The authenticated host principal `requester`, assigned `author` and `orchestrator` IDs,
  requested `actor` (author or orchestrator) and the assignment's `grant` (string run_id
  and revision, role, revoked, Unix expires). Look up the grant for this exact PR. Never
  take identity or grant data from the request body. For an orchestrator decision include
  `decision` with action (merge or escalate) and reason from that authenticated session.
- `current` with the six §6 binding fields. Require exactly one current result from
  the configured source. Reject incomplete pages, superseded results and mixed sources.
  - For a direct session take `reviewer`, `integration` and `review_session` from the
    protected assignment. Require distinct authenticated IDs for all four roles.
    Populate `reviews` with one record from the host's private job history. Its
    `principal` must match `reviewer`, its `session` must match `review_session` and
    the job must have `status` completed and `conclusion` success. Only the nested
    `verdict` comes from the model.
  - For the App take numeric `reviewer_app` from trusted policy and `checks` from
    GitHub's independent review check runs for this repository and head.
- `branch` from the host’s protected branch configuration, `enabled` for observation, `fork`, `disputed`, `criteria_met`, `brief_risk` and trusted
  `policy` with risk and protected paths (exact names or directory prefixes ending in /).
  Populate `files` from the full `git diff --no-renames --name-only -z "$base" "$head"`
  in a trusted clone. Split on NUL, preserving both sides of moves. Stop on errors or
  unrepresentable names. Ignore paths and policy supplied by the author.
- `ci` ("passed" only for all required checks), `tested_head`, `tested_base` and
  `up_to_date` from verified CI inputs and base ancestry.

With the dispatch module installed, fetch the configured protected branch from the trusted
remote. Use its tip as `base` for the diff, policy and observer. Never select the branch
or observer from the PR. Set `base_sha` from `fresh.current.base_sha` and stop
if the fetched tip differs. Supply the record as data, without secrets:

```sh
git fetch origin "refs/heads/$branch" || exit 1
base=$(git rev-parse --verify 'FETCH_HEAD^{commit}') || exit 1
[ "$base" = "$base_sha" ] || exit 1
observer=$(git show "$base":.agent-workflow/observe.jq) || exit 1
OBSERVATION="$record" gh api "repos/$repo/pulls/$number" \
  --jq "$observer observe(\$ENV.OBSERVATION | fromjson)"
```

Save the output in the host log. Only strong proof at low or medium risk qualifies the author.
Partial or weak proof needs the orchestrator's recorded judgment. Protected changes, higher
risk or disputes go to the maintainer. Treat errors, missing results and denial as a stop.
An observation never permits a write.

## 8. Request a delegated squash

Leave merges to the maintainer unless the port and this assignment explicitly allow
delegation. Workers can request their own low or medium risk PR with strong proof.
With partial or weak proof the orchestrator records why the evidence suffices or escalates.
Only request through the authenticated host. Never use a direct merge credential.

After the disposable tests in the porting guide, the host can set four booleans in both §7
snapshots from its own protected state. Require explicit port opt-in (`delegation`), current
rules and distinct verified actors (`protections_verified`), a successful maintainer
comparison (`observations_matched`) and permission for this assignment (`grant.merge`).
Keep `enabled` true for observation. Never accept a saved recommendation as authority.

The integration serializes submission with stops. Repeat §7 with fresh inputs, using
`squash_request` in place of `observe`. Accept only one object with the reviewed head as
`sha` and `merge_method` set to `squash`. Stop on null, errors or uncertainty. Immediately
before sending, check the same grant revision, deadline, holds and permissions under the
host's submission lock. Keep the brief, decisions and evidence fixed through submission.
If the host cannot enforce these conditions, stay manual.

Send once to `PUT /repos/{owner}/{repo}/pulls/{number}/merge` with the integration identity
and that JSON body. Use the bound repository and PR. No queue, auto-merge or automatic retry.
A stop blocks new sends. An already sent request may finish. Reconcile the PR and resulting
commit on the protected branch after a timeout or restart before considering a fresh request.
Record the actor, revision, recommendation and actual outcome without credentials.
