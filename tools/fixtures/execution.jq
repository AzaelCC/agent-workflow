# Check the two example records in reading order. Missing fields are different from null.
def valid:
  (keys == (["run_id","issue_number","role","attempt","harness","harness_version","model",
             "effort","outcome","elapsed_seconds","input_tokens","output_tokens","cost_usd"] | sort))
  and all(.run_id,.role,.harness,.harness_version,.model,.outcome; type == "string")
  and (.effort == null or (.effort | type == "string"))
  and all(.elapsed_seconds,.input_tokens,.output_tokens,.cost_usd; . == null or type == "number");

def arrays: [scan("```json\\r?\\n([^`]+)```") | .[0] | fromjson];

contains("## Issue 12\n") and (split("## Pull request\n") | length == 2
  and (.[0] | arrays | length == 1)
  and (.[1] | contains("[First attempt](#issue-12)")))
and (arrays as $records
  | ($template | arrays | .[0][0] | keys) == ($records[0][0] | keys)
  and ($records | map(length)) == [1,1]
  and ($records | flatten(1)
    | all(.[]; valid and .issue_number == 12)
    and map(.attempt) == [1,2]
    and .[0].run_id == .[1].run_id and .[0].model != .[1].model
    and (.[0] | all(.elapsed_seconds,.input_tokens,.output_tokens,.cost_usd; . == null))
    and (.[1] | all(.elapsed_seconds,.input_tokens,.output_tokens,.cost_usd; type == "number"))))
