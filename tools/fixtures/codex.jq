# Offline examples for the documented launch and synthetic host observations.
def eligible:
  .cwd == "assigned" and .fresh == true and .permissions == true
  and .stop == true and .bounded == true;
def succeeded:
  .[0].type == "thread.started" and .[0].thread_id != "old"
  and .[0].thread_id != null and last.type == "turn.completed"
  and all(.[]; .type != "error" and .type != "turn.failed");
{cwd:"assigned", fresh:true, permissions:true, stop:true, bounded:true} |
if eligible and all((.cwd="previous"), (.fresh=false),
    (.permissions=false), (.stop=false), (.bounded=false); eligible | not)
  and ([{type:"thread.started",thread_id:"new"},{type:"turn.completed"}] |
    succeeded and (.[0].thread_id="old" | succeeded | not)
    and (.[1].type="turn.failed" | succeeded | not))
  and ($guide | contains("codex exec --cd \"$checkout\" --ephemeral --sandbox \"$sandbox\" --model \"$model\" -c \"model_reasoning_effort=$effort\" --json -- \"$brief\""))
  and ($guide | gsub("\\s+"; " ") | . as $text |
    all(["Refuse resume, fork","Reject an old thread","Decline if permissions, required capabilities or hard limits cannot be enforced",
         "its own process group or OS job", "Confirm every writer has stopped"][]; . as $rule | $text | contains($rule)))
then "ok: codex adapter" else error("codex adapter") end
