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
# Exercise the same verdict and negative cases through both trusted transports.
def direct:
  both(.checks[0] as $check
    | .reviewer="assessor" | .integration="submitter" | .review_session="job-9"
    | .reviews=[{principal:(if $check.app.id == 42 then "assessor" else "worker" end),
                 session:"job-9",status:$check.status,conclusion:$check.conclusion,
                 verdict:($check.output.text|fromjson)}]
    | del(.checks,.reviewer_app));
def opt_in: both(.delegation=true | .protections_verified=true
                 | .observations_matched=true | .grant.merge=true);
def body: . as $record | .pr | squash_request($record);

def expect($label; $expected):
  . as $r | [.pr | observe($r)] as $results
  | (if $expected == "author" or $expected == "orchestrator"
     then {sha:"head",merge_method:"squash"} else null end) as $want
  | if ($results | map([.recommendation,.effect])) == [[$expected,"none"]]
       and (body == null) and ((opt_in | body) == $want)
    then empty else error("\($label): expected \($expected), got \($results)") end;

.base as $base
| (if (.cases | length) == 0 then error("empty merge table") else .cases[] end
   | . as [$name,$patch,$expected] | $base * $patch | request
   | (expect("App: "+$name;$expected)), (direct | expect("session: "+$name;$expected))),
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
  ($base | request | direct |
    (both(.reviews=[]) | expect("missing session";"deny")),
    (both(.reviews+=.reviews) | expect("ambiguous session";"deny")),
    (both(.review_session="job-10") | expect("old session";"deny")),
    (both(.reviews[0].conclusion="failure") | expect("failed session";"deny")),
    (both(del(.reviews[0].conclusion)) | expect("missing outcome";"deny")),
    (both(.reviews[0].status="cancelled") | expect("cancelled";"deny")),
    (both(.reviews[0].principal="unknown") | expect("unassigned reviewer";"deny")),
    (both(.reviewer=.author | .reviews[0].principal=.author) | expect("self review";"deny")),
    (both(.integration=.reviewer) | expect("shared reviewer";"deny")),
    (both(.integration=.orchestrator) | expect("shared submitter";"deny")),
    (both(del(.integration)) | expect("no submitter";"deny")),
    (both(.reviewer_app=42) | expect("mixed policy";"deny")),
    (both(.checks=[]) | expect("mixed sources";"deny")),
    (.fresh.reviews[0].session="job-10" | expect("replaced review";"deny")),
    (.pr.head.sha="next" | expect("push after review";"deny"))),
  ($base | request | both(.reviews=[]) | expect("no fallback to valid App";"deny")),
  ($base | request | (.,direct) | opt_in |
    (both(.delegation=false), both(.grant.merge=false), both(.protections_verified=false),
     both(.observations_matched=false), (.fresh.delegation=false), (.fresh.grant.revoked=true))
    | if body == null then empty else error("submitted without authority") end),
  "ok: merge observations and squash requests"
