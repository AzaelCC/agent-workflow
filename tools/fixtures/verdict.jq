include "binding";
# Synthetic GitHub response and independently refreshed inputs. Digests abbreviated.
def current:
  {repository:"org/repo", pr_number:7, head_sha:"abc", base_sha:"def",
   brief_revision:"digest1", evidence_refs:["digest2 https://example.org/test#step:4"]};
def verdict:
  current + {risk:"low", verification:"strong", open_blocking:0, open_should_fix:0};
def count: type == "number" and . >= 0 and floor == .;

# Only a candidate for the merge policy, never permission to merge.
def candidate:
  try (
    .checks[0] as $check |
    (.checks | length == 1) and .repository == (current | .repository)
    and $check.app.id == 42 and $check.name == "Independent review"
    and $check.head_sha == (current | .head_sha) and $check.status == "completed"
    and $check.conclusion == "success"
    and ($check.output.text | fromjson |
      . as $v | ({current:current, verdict:$v} | bound)
      and (.risk == "low" or .risk == "medium")
      and (.verification == "strong" or .verification == "partial" or .verification == "weak")
      and all(.open_blocking,.open_should_fix; count and . == 0))
  ) catch false;
def expect($label; $want): if candidate == $want then empty else error($label) end;
def edit(f): .checks[0].output.text |= (fromjson | f | tojson);

{repository:"org/repo", checks:[($guide | split("## 6. Independent verdict")[1] |
  split("```json")[1] | split("```")[0] | fromjson) + {app:{id:42}}]}
| expect("clean"; true),
  (edit(.risk="medium" | .verification="partial") | expect("partial"; true)),
  (edit(.open_blocking=1) | .comment=verdict | expect("successful job with blocker"; false)),
  (edit(.open_should_fix="0") | expect("string count"; false)),
  (edit(.risk="unknown") | expect("unknown"; false)),
  (edit(.risk="high") | .author_risk="low" | expect("disagreement"; false)),
  (edit(.verification="excellent") | expect("invalid rating"; false)),
  ((current | keys[]) as $key | edit(del(.[$key])) | expect($key; false)),
  ((current | keys[]) as $key | edit(.[$key]="changed") | expect($key; false)),
  (.checks[0].head_sha="old" | expect("stale check"; false)),
  (edit(.evidence_refs=["https://example.org/test#changed"]) | expect("edited proof"; false)),
  (.checks[0].app.id=41 | expect("other publisher"; false)),
  (.checks[0].output.text="{" | expect("malformed"; false)),
  (.checks[0].conclusion="skipped" | expect("skipped"; false)),
  (.checks += .checks | expect("ambiguous"; false)),
  (.checks=[] | .comment=verdict | expect("comment alone"; false)),
  "ok: independent verdict"
