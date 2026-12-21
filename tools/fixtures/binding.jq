def present: type == "string" and test("\\S");
def bound:
  .current as $c | .verdict as $v
  | ($c | all(.repository,.head_sha,.base_sha,.brief_revision; present)
      and (.pr_number | type == "number" and . > 0 and floor == .)
      and (.evidence_refs | type == "array" and length > 0 and all(.[]; present)))
    and all(["repository","pr_number","head_sha","base_sha","brief_revision","evidence_refs"][];
            . as $key | $v[$key] == $c[$key]);
