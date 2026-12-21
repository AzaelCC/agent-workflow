# Offline model of one issue. Each page lists remaining barriers to assignment.
def eligible:
  .open == true and .ready == true and .authorized == true
  and (.pages | type == "array" and length > 0
    and all(.[]; .barriers == [])
    and all(.[:-1][]; .more == true) and last.more == false);

def transfer:
  eligible and .stopped == true and .transferred == true
  and .owner == "replacement" and .attempt == 2 and .tip == "checkpoint";

def won:
  .reply.status == 201 and .reply.ref == "refs/heads/7-work"
  and .reply.object.sha == "main-tip";

def assign:
  (.before | eligible and .owner == null) and won
  and (.after | eligible and .owner == "worker" and .attempt == 1 and .tip == "main-tip");

# Both starters read the same snapshot. Creation is atomic, even if the reply is lost.
def race($exists):
  reduce ["manual","dispatcher"][] as $starter
    ({exists:$exists,winners:[],request:.};
     .exists as $busy | .exists = true
     | if (.request | if $busy then .reply.status = 422 else . end | assign)
       then .winners += [$starter] else . end)
  | .winners;

def check($name; condition):
  if condition then "ok: " + $name else error($name) end;

{open:true,ready:true,authorized:true,owner:null,
 pages:[{more:true,barriers:[]},{more:false,barriers:[]}]} as $issue
| {before:$issue,reply:{status:201,ref:"refs/heads/7-work",object:{sha:"main-tip"}},
   after:($issue + {owner:"worker",attempt:1,tip:"main-tip"})}
| check("one claim at same SHA"; race(false) == ["manual"]),
  check("existing branch before draft"; race(true) == []),
  check("lost response and retry"; (.reply = null | race(false)) == []),
  (.after + {stopped:true,transferred:true,owner:"replacement",attempt:2,tip:"checkpoint"}
   | check("explicit handoff"; transfer and all((del(.stopped)),(.transferred = false),
         (.tip = "moved"),(.authorized = false); transfer | not))),
  check("wrong response"; all((.reply.status = 200),(.reply.ref = "other"),
    (.reply.object.sha = "old"),(.reply.status = 500); assign | not)),
  check("incomplete pages"; all((.before.pages |= .[:1]),(.after.pages = []); assign | not)),
  check("changed eligibility"; all((.before.owner = "other"),(.after.ready = false),
    (.after.open = false),(.after.authorized = false),(.after.tip = "moved"),
    (.after.owner = "other"),(.after.attempt = 2); assign | not)),
  (("hold","decision","blocker","linked PR") as $barrier
   | check($barrier; all((.before.pages[1].barriers = [$barrier]),
                        (.after.pages[1].barriers = [$barrier]); assign | not)))
