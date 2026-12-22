# Example: a task brief

A model brief for the planner (`.agent-workflow/skills/planner/SKILL.md`, Slicing). It is written in the
sections of the task form (`.github/ISSUE_TEMPLATE/task.yml`), which is how an issue created from
the form reads. Once a project has a few good briefs of its own, point `{{EXAMPLE_BRIEF}}` at one of
those instead.

What makes it good: a cold agent can do it without asking anything. Each criterion is checkable
by reading code or running something. The context says only what the design does not. The
assessment names concrete drivers and says where review must look.

---

### Goal

Add rate limiting to the public API, so one client cannot exhaust the server for everyone else.

### Design

[design 0004](../blob/main/docs/design/0004-public-api.md) §5 (rate limits) and §7.2 (error responses).

### Context

- The limiter sits in `server/middleware/`, next to `auth.ts`; requests reach it already
  authenticated, so the key is the client id from `req.client`.
- Not settled by the design: the store. Use the in-memory `TokenBucketStore` behind the
  `RateLimitStore` interface of §5.1; the shared store is #58.
- The clock is injected (`Clock` in `server/time.ts`) so tests use fake time.

### In scope

- `server/middleware/rate-limit.ts`: the middleware and `TokenBucketStore`.
- Wiring it in `server/app.ts` for every route under `/api/`, with the limits of §5.2.
- The `429` response of §7.2, with `Retry-After`.

### Shared files

`docs/ARCHITECTURE.md`: a line under "Request pipeline" (no restructuring).

### Out of scope

- A shared store across instances (#58).
- Per-route limits: §5.2 has one limit for every route.

### Acceptance criteria

- [ ] Exhaust the bucket with 1.2 seconds to refill. Assert `429` and `Retry-After: 2`.
- [ ] Advance the fake clock at the §5.2 rate. Assert one token returns at the refill boundary.
- [ ] Exhaust one client's bucket. Assert another client on the same IP still gets `200`.
- [ ] Verify the exhausted client still reaches the health endpoint outside `/api/`.

### How to verify

```shell
npm test
```

### Assessment

Size S · complexity medium · ambiguity low · verification strong

- Drivers: refill arithmetic at bucket edges; rounding `Retry-After`; one module behind an existing interface.
- Risk: medium. A wrong limit blocks callers across routes. Restore the prior middleware.
- Review focus: the refill computation when the clock jumps, and that the key is the client id, not the IP.
