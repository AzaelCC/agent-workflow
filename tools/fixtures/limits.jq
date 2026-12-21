# Synthetic host snapshot. A reservation stays outstanding until final usage arrives.
def eligible($issue; $resource; $max):
  .grant as $g | .accounts[$resource] as $a |
  .trusted == true and .can_stop == true and $g.revoked == false
  and .run_id == $g.run_id and .revision == $g.revision
  and .now < $g.deadline and ($g.issues | index($issue) != null)
  and (.ready | index($issue) != null)
  and .active < $g.slots and .started < $g.tasks
  and $a.bounded == true and ($g.allowed | index($resource) != null)
  and (.usage[$a.pool] | type == "number" and . >= 0)
  and (.pending[$a.pool] | type == "number" and . >= 0)
  and (.usage[$a.pool] + .pending[$a.pool] + $max <= $g.limits[$a.pool]);

def check($name; $want):
  if eligible(2; "codex"; 3) == $want then empty else error($name) end;

{run_id: "night", revision: 1, trusted: true, can_stop: true,
 grant: {run_id: "night", revision: 1, issues: [1,2], deadline: 8,
         slots: 2, tasks: 4, revoked: false, allowed: ["claude","codex","opencode"],
         limits: {subscription: 2, api: 10}},
 accounts: {claude: {pool:"subscription", bounded:true},
            codex: {pool:"api", bounded:true}, opencode: {pool:"api", bounded:true}},
 now: 6, ready: [1,3], active: 1, started: 2,
 usage: {subscription:2, api: (2 + 1 + 1)}, # worker, coordinator, review
 pending: {subscription:0, api:3}}          # OpenCode, still running
| check("blocked"; false),
  (.ready += [2]
   | .summary = {issues:[1,2,3], deadline:12, api:100}
   | (tojson | fromjson) # restart from host state after a public edit
   | check("newly unblocked, exact fit"; true),
     (if eligible(3;"codex";1) or eligible(2;"claude";1) then error("scope or quota") else empty end),
     (.pending[.accounts.codex.pool] += 3 | .active = 0
      | if eligible(2;"opencode";1) then error("retry before settlement") else empty end),
     (.now = 8 | check("original expiry"; false)),
     (.grant.revoked = true | check("revoked"; false)),
     (.revision = 2 | check("stale"; false)),
     (.trusted = false | check("untrusted"; false)),
     (.can_stop = false | check("cannot stop"; false)),
     (.active = 2 | check("slots"; false)),
     (.started = 4 | check("task limit"; false)),
     (.accounts.codex.bounded = false | check("unenforceable"; false)),
     (.usage.api = null | check("unknown"; false)),
     (.grant.allowed = ["claude"] | check("no paid fallback"; false))),
  "ok: run limits"
