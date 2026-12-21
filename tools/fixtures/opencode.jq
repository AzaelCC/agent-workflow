# Offline examples for the documented launch and synthetic host observations.
def eligible:
  .selection == "provider/model#low" and .account == "approved"
  and .permissions == true and .stop == true and .bounded == true;
def matches:
  .observed.selection == .selection and .observed.account == .account;
def succeeded:
  any(.[]; .type == "text") and last.type == "step_finish"
  and all(.[]; .type != "error");
{selection:"provider/model#low", account:"approved",
 permissions:true, stop:true, bounded:true} |
.observed = {selection:.selection, account:.account} |
if eligible and matches
  and all((.observed.selection="provider/default"), (.observed.account="paid"),
    (.observed=null); matches | not)
  and all((.selection="other/model#low"), (.selection="provider/default"),
    (.account="paid"), (.account=null), (.permissions=false),
    (.stop=false), (.bounded=false); eligible | not)
  and ([{type:"step_start"},{type:"text"},{type:"step_finish"}] |
    succeeded and (.[1].type="error" | succeeded | not)
    and (.[0:2] | succeeded | not))
  and ($guide | contains("opencode run --standalone --format json --model \"$selection\" \"$brief\""))
  and ($guide | gsub("\\s+"; " ") | . as $text |
    all(["cannot be verified, stop","Verify the actual selection","Decline if permissions, required capabilities or hard limits cannot be enforced","Confirm every writer has stopped"][]; . as $rule | $text | contains($rule)))
then "ok: opencode adapter" else error("opencode adapter") end
