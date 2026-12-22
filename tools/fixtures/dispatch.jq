# One fake host. A slot costs two units until settled. No live calls.
def initial:
  {now:0, deadline:8, tasks:2, slots:1, budget:4, trusted:true, paused:false, stop:false,
   main:"A", attempts:[], spent:0, reserved:0, claims:[], jobs:[], prs:[],
   tracker:[
     {id:1, harness:"codex", capable:true, held:false},
     {id:2, harness:"opencode", capable:true, held:false, parent:1, blocked:true},
     {id:3, harness:"claude", capable:true, held:true},
     {id:4, harness:"claude", capable:false, held:false}],
   merged:[], calls:[]};

def eligible($host):
  . as $issue | .capable and (.held | not) and (.blocked | not)
  and (.parent == null or ($host.merged | index($issue.parent) != null))
  and ($host.claims + $host.prs | index($issue.id) == null);

# A live session has no protected host grant or timer to fall back to.
def supervised:
  .mode="supervised" | .trusted=false | .present=true | .isolated=true
  | .stoppable=true | .hard_cap=false | .approved=[1,2] | .slots=2;
def wake:
  if .ended then .
  elif .mode == "supervised" and (.present != true or .paused or .isolated != true
      or .stoppable != true or .hard_cap != false) then .jobs=[] | .ended=true
  elif .stop or .now >= .deadline then .jobs=[] | .ended=true
  elif .mode != "supervised" and (.paused or .trusted != true) then .jobs |= map(.paused=true)
  else
    . as $host |
    .jobs |= map(. as $j | .paused=any($host.tracker[]; .id==$j.id and .held)) |
    reduce .tracker[] as $issue (.;
      . as $state |
      if ($issue | eligible($state)) and (.jobs|length) < .slots
         and (.mode != "supervised" or (.approved | index($issue.id) != null))
         and (.attempts|length) < .tasks and .spent + .reserved + 2 <= .budget
      then .claims += [$issue.id] | .reserved += 2 |
        .jobs += [{id:$issue.id, paused:false}] |
        .attempts += [{id:$issue.id, harness:$issue.harness, base:.main}] |
        .calls += ["launch"]
      else . end)
  end;

def check($name; condition): if condition then . else error($name) end;
def report:
  {merged, pending:(.prs-.merged), usage:{spent,reserved}, attempts,
   held:[.tracker[] | select(.held) | .id],
   unavailable:[.tracker[] | select(.capable == false) | .id],
   decisions:[(.prs-.merged)[] | "maintainer review of PR \(.)"]};

# The skill is the shipped contract. Keep the safety instructions in it.
($skill | gsub("\\s+";" ")) as $guide |
check("dispatcher safeguards"; all(["Never merge directly", "separate port and grant permission", "Claiming work",
  "go straight to Finish", "end this wake immediately",
  "atomically reserve", "Suspend held work", "explicit handoff", "redacted report"][];
  . as $rule | $guide | contains($rule))) |
check("supervised safeguards"; all(["while the maintainer is present", "fresh native subagents",
  "confined to its assigned branch and PR", "inherited credentials", "return a plan only",
  "No background work", "Decline unenforceable hard limits", "loss of supervision",
  "require fresh approval", "Never switch modes automatically", "merge tier"][];
  . as $rule | $guide | contains($rule))) |
(initial | supervised | .tracker[2].held=false | wake
 | check("live worker and frozen scope"; .claims==[1] and .calls==["launch"])
 | ((.present=false),(.paused=true),(.stop=true),(.now=8)) | wake
 | .present=true | .paused=false | .stop=false | .tracker[1].blocked=false
 | .merged=[1] | wake
 | check("no automatic restart"; .ended and .jobs==[] and .claims==[1]) | empty),
(initial | supervised | ((.isolated=false),(.stoppable=false),(.hard_cap=true),(.present=false))
 | wake | check("plan only"; .ended and .calls==[]) | empty),
(initial | supervised | wake | .jobs=[] | .prs=[1] | .merged=[1] | .main="B" | wake
 | check("manual squash still blocked"; .claims==[1])
 | .tracker[1].blocked=false | wake
 | check("fresh after manual merge"; .claims==[1,2] and .attempts[-1].base=="B"
     and .calls==["launch","launch"]) | empty),
(initial | .slots=4 | wake
| check("held or missing capability"; .claims==[1])
| .slots=1 | .now=1 | wake
| check("delayed draft"; .claims==[1] and .reserved==2 and .jobs[0].paused==false)
| . as $running
# Independent branches from the same checkpoint.
| (.paused=true | .slots=2 | .tracker[2].held=false | wake
   | check("pause ends wake"; .jobs[0].paused and .claims==[1]) | empty),
  (.trusted=false | wake | check("lost grant"; .jobs[0].paused and .reserved==2) | empty),
  (.tracker[0].held=true | wake | check("hold"; .jobs[0].paused) | empty),
  (.stop=true | wake | check("stop"; .ended and .jobs==[]) | empty),
  (.now=8 | wake | check("expiry"; .ended and .jobs==[]) | empty),
  (.trusted=false | wake | tojson | fromjson | .trusted=true | wake
   | check("resume"; .jobs==$running.jobs and .attempts==$running.attempts and .reserved==2)
   | empty),
  (.jobs=[] | tojson | fromjson | wake
   | check("crash before draft"; .claims==[1] and .attempts==$running.attempts and .reserved==2)
   | empty),
  (.tracker[1].blocked=false | .slots=2 | wake
   | check("unmerged parent"; .claims==[1]) | empty),
  (.tracker[1].parent=null | .tracker[1].blocked=false | wake
   | check("slot ceiling"; .claims==[1] and .jobs==$running.jobs)
   | .tasks=1 | .slots=2 | wake
   | check("task ceiling"; .claims==[1] and .jobs==$running.jobs) | empty),
  (.jobs=[] | .prs=[1] | .spent=2 | .reserved=0
   # The merge can arrive before issue closure. Repeated wakes must not claim the child.
   | .merged=[1] | .main="B" | .now=3 | wake
   | wake | check("unresolved blocker"; .claims==[1] and .jobs==[] and .reserved==0)
   | .tracker[1].blocked=false | tojson | fromjson | wake
   | .slots=2 | .tasks=3 | .budget=6 | wake
   | check("delayed closure launches once"; .claims==[1,2] and .calls==["launch","launch"])
   | check("restart accounting"; .spent==2 and .reserved==2 and .deadline==8)
   | check("fresh main"; .attempts[1]=={id:2,harness:"opencode",base:"B"})
   | .jobs=[] | .prs+=[2] | .spent=4 | .reserved=0 | .now=5 | wake
   | check("no merge request"; .calls==["launch","launch"])
   | report
   | check("run issue"; .merged==[1] and .pending==[2] and .held==[3] and .unavailable==[4]
      and .usage=={spent:4,reserved:0} and .attempts[0].harness=="codex"
      and .decisions==["maintainer review of PR 2"])))
