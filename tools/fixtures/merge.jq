include "observe";

# Translate the policy examples to synthetic host snapshots and GitHub responses.
def request:
  . as $row
  | .grant += (if .grant == null then null else {run_id:"run",revision:"r1"} end)
  | . + {branch:"main", author:"worker", orchestrator:"planner", reviewer_app:42,
         requester:(if .actor == "author" then "worker" else "planner" end),
         tested_head:"head", tested_base:"main", up_to_date:true,
         checks:[{app:{id:(if .source == "reviewer-app" then 42 else 0 end)},
                  name:"Independent review", status:.review, conclusion:"success",
                  head_sha:"head", output:{text:(.verdict | tojson)}}]}
  | del(.now,.verdict,.review,.source)
  | {requested:.,fresh:.,now:$row.now,
     pr:{state:"open",draft:false,number:7,
         base:{ref:"main",repo:{full_name:"demo/project"},sha:"main"},
         head:{repo:{full_name:"demo/project"},sha:"head"}}};

def both(f): .requested |= f | .fresh |= f;
def opt_in: both(.delegation=true | .protections_verified=true
                 | .observations_matched=true | .grant.merge=true);
def body: . as $record | .pr | squash_request($record);

# Simulate the trusted host ordering a stop and a send. Never replay an uncertain send.
def event($action):
  if $action == "stop" then .fresh.grant.revoked=true
  elif $action == "send" and .sent == null then .sent = body
  elif $action == "confirm" then .merged = (.sent != null)
  else . end;

def expect($label; $expected):
  . as $r | [.pr | observe($r)] as $results
  | (if $expected == "author" or $expected == "orchestrator"
     then {sha:"head",merge_method:"squash"} else null end) as $want
  | if ($results | map([.recommendation,.effect])) == [[$expected,"none"]]
       and (body == null) and ((opt_in | body) == $want)
    then empty else error("\($label): expected \($expected), got \($results)") end;

.base as $base
| (if (.cases | length) == 0 then error("empty merge table") else .cases[] end
   | . as [$name,$patch,$expected] | $base * $patch | request | expect($name;$expected)),
  ($base | request |
    (both(.files=$files) | expect("protected rename";"maintainer")),
    (both(.requester="planner") | expect("wrong identity";"deny")),
    (both(.author=.orchestrator) | expect("shared account";"deny")),
    (both(.checks[0].app.id=41) | expect("wrong app";"deny")),
    (both(.checks[0].head_sha="old") | expect("wrong check head";"deny")),
    (both(.checks[0].conclusion="skipped") | expect("skipped check";"deny")),
    (.pr.head.repo.full_name="fork/project" | expect("fork";"maintainer")),
    (.pr.base.ref="feature" | expect("wrong base branch";"deny")),
    (both(.up_to_date=false) | expect("behind";"deny")),
    (both(.tested_base="old") | expect("old CI";"deny")),
    (both(.checks+=.checks) | expect("ambiguous";"deny")),
    (both(.checks[0].output.text="{") | expect("bad verdict";"deny")),
    (.pr.head.sha="new" | expect("push";"deny")),
    (.pr.base.sha="new" | expect("base advanced";"deny")),
    (.fresh.grant.revoked=true | expect("stop";"deny")),
    (.fresh.grant.revision="r2" | expect("replacement";"deny")),
    (.fresh.policy.protected=[] | expect("policy changed";"deny")),
    (.fresh.current.evidence_refs=["edited"] | expect("edited";"deny"))),
  ($base | request | opt_in |
    (both(.delegation=false), both(.grant.merge=false), both(.protections_verified=false),
     both(.observations_matched=false), (.fresh.delegation=false), (.fresh.grant.revoked=true))
    | if body == null then empty else error("submitted without authority") end),
  ($base | request | opt_in |
    (event("stop") | event("send") | if .sent == null then empty else error("late send") end),
    (event("send") | event("stop") | event("confirm")
     | if .merged and body == null then empty else error("in-flight outcome") end)),
  "ok: merge observations and squash requests"
