# Offline examples for the documented launch and synthetic host observations.
def eligible:
  .role == ".agent-workflow/skills/planner/SKILL.md" and .filled == true
  and .permissions == true and .stop == true and .bounded == true;
def succeeded:
  .subtype == "success" and .is_error == false and (.modelUsage | keys) == ["approved"];
{role:".agent-workflow/skills/planner/SKILL.md", filled:true,
 permissions:true, stop:true, bounded:true} |
if eligible and all((.role="kit/.claude/skills/planner/SKILL.md"),
    (.filled=false), (.permissions=false), (.stop=false), (.bounded=false); eligible | not)
  and ({subtype:"success", is_error:false, modelUsage:{approved:{}}} |
    succeeded and (.modelUsage={fallback:{}} | succeeded | not)
    and (.is_error=true | succeeded | not))
  and ($guide | contains("claude -p --no-session-persistence --output-format json --model \"$model\" --effort \"$effort\" \"$brief\""))
then "ok: claude adapter" else error("claude adapter") end
