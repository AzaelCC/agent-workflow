# Offline policy examples only. Identity, current state and policy come from
# independent inputs. File names are canonical paths, a trailing slash protects a directory.
# The author promotion case guards against trusting author_verification in future.
def present: type == "string" and test("\\S");
def bound:
  .current as $c | .verdict as $v
  | ($c | all(.repository,.head_sha,.base_sha,.brief_revision; present)
      and (.pr_number | type == "number" and . > 0 and floor == .)
      and (.evidence_refs | type == "array" and length > 0 and all(.[]; present)))
    and all(["repository","pr_number","head_sha","base_sha","brief_revision","evidence_refs"][];
            . as $key | $v[$key] == $c[$key]);

def ready:
  .enabled == true and .ci == "passed" and .review == "completed"
  and .source == "reviewer-app" and .criteria_met == true and .disputed == false
  and .verdict.open_blocking == 0 and .verdict.open_should_fix == 0
  and .grant.revoked == false and (.now | type == "number")
  and (.grant.expires | type == "number") and .now < .grant.expires
  and .actor == .grant.role and (.actor == "author" or .actor == "orchestrator")
  and (.files | type == "array" and length > 0 and all(.[]; present))
  and (.policy.protected | type == "array" and all(.[]; present))
  and bound;

def protected:
  .policy.protected as $paths
  | any(.files[]; . as $file
      | any($paths[]; . as $path
          | . == $file or (endswith("/") and ($file | startswith($path)))));

def decide:
  if .disputed == true or .fork == true then "maintainer"
  elif .fork != false or (ready | not) then "deny"
  elif any(.brief_risk,.policy.risk,.verdict.risk; . != "low" and . != "medium")
    or protected
    then "maintainer"
  elif .verdict.verification == "strong" then
    if .actor == "author" then "author" else "deny" end
  elif .verdict.verification == "partial" or .verdict.verification == "weak" then
    if .actor != "orchestrator" then "deny"
    elif .decision.action == "merge" and (.decision.reason | present)
      then "orchestrator"
    else "maintainer" end
  else "deny" end;

# Each row overrides a known-good request. Missing or malformed data cannot grant access.
.base as $base
| if (.cases | length) == 0 then error("empty merge table") else .cases end
| [ .[] | . as [$name,$patch,$expected]
    | ($base * $patch | decide) as $actual
    | select($actual != $expected)
    | "\($name): expected \($expected), got \($actual)" ]
| if length > 0 then error(join("\n")) else "ok: merge decisions" end
