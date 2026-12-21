# Offline examples for the documented launch and synthetic host observations.
def eligible:
  .role == ".agent-workflow/skills/planner/SKILL.md" and .filled == true
  and .permissions == true and .stop == true and .bounded == true;
# This grant allows exactly one model. Even a background model needs authorization.
def succeeded:
  .subtype == "success" and .is_error == false and (.modelUsage | keys) == ["approved"];
{role:".agent-workflow/skills/planner/SKILL.md", filled:true,
 permissions:true, stop:true, bounded:true} |
if eligible and all((.role="kit/.claude/skills/planner/SKILL.md"),
    (.filled=false), (.permissions=false), (.stop=false), (.bounded=false); eligible | not)
  and ({subtype:"success", is_error:false, modelUsage:{approved:{}}} |
    succeeded and (.modelUsage={fallback:{}} | succeeded | not)
    and (.modelUsage.background={} | succeeded | not)
    and (.is_error=true | succeeded | not))
  and ($guide | contains("claude -p --no-session-persistence --output-format json --model \"$model\" --effort \"$effort\" \"$brief\""))
  and ($guide | gsub("\\s+"; " ") | . as $text |
    all(["Reject nested kit shortcuts","unresolved placeholders","verify `modelUsage`","Decline if permissions, required capabilities or hard limits cannot be enforced",
         "its own process group or OS job", "Confirm every writer has stopped"][]; . as $rule | $text | contains($rule)))
then "ok: claude adapter" else error("claude adapter") end
