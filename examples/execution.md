# Example issue and PR

Synthetic records for the [rate limit task](task-brief.md). The issue comment and PR below
would be separate on GitHub.

## Issue 12

**Agent note.** The maintainer chose whole seconds for Retry-After so clients can use the
value directly.

**Agent report.** Worker 1 stopped before opening a PR. The host did not report usage.

```json
[{"run_id":"demo","issue_number":12,"role":"worker","attempt":1,"harness":"example-cli","harness_version":"1","model":"small","effort":null,"outcome":"interrupted","elapsed_seconds":null,"input_tokens":null,"output_tokens":null,"cost_usd":null}]
```

## Pull request

**Agent report.** Closes #12 in this example. [First attempt](#issue-12).
Rounded Retry-After up to whole seconds per the [maintainer decision](#issue-12).

### How it was verified

At `abc1234`, `npm test` passed all four middleware checks.

| Criterion | Observed result |
|---|---|
| Exhausted bucket | 429 with Retry-After rounded up from 1.2 to 2 seconds |
| Refill | Fake time restored one token exactly at the boundary |
| Isolation | The second client on the same IP still received 200 |
| Other routes | The same exhausted client reached the health endpoint |

### Execution

```json
[{"run_id":"demo","issue_number":12,"role":"worker","attempt":2,"harness":"example-cli","harness_version":"1","model":"large","effort":null,"outcome":"completed","elapsed_seconds":120,"input_tokens":4000,"output_tokens":800,"cost_usd":0.08}]
```
