#!/usr/bin/env bash
# One live-model scenario. Called by check_structured.sh; no tools execute outside canned fixtures.
set -euo pipefail
(($# == 7)) || { echo 'usage: structured_case.sh BASE CASES INDEX TEMP STREAM OUT CHECKER' >&2; exit 2; }
base=$1 cases=$2 index=$3 temperature=$4 stream=$5 out=$6 checker=$7
mkdir -p "$out"
jq --argjson i "$index" '.cases[$i]' "$cases" > "$out/scenario.json"
scenario="$out/scenario.json"
jq -n --slurpfile c "$scenario" --argjson temperature "$temperature" --argjson stream "$stream" \
  '{model:"zero-agent",messages:[{role:"user",content:$c[0].prompt}],temperature:$temperature,seed:123,
    max_tokens:512,stream:$stream,stream_options:{include_usage:true}} +
   (if $c[0].tools then {tools:$c[0].tools} else {} end) +
   (if $c[0].tool_choice then {tool_choice:$c[0].tool_choice} else {} end) +
   (if $c[0].schema and ($c[0].after_tools//false|not) then
     {response_format:{type:"json_schema",json_schema:{name:"report",strict:true,schema:$c[0].schema}}} else {} end)' > "$out/request.json"
: > "$out/trace.jsonl"
: > "$out/transcript.jsonl"
trap 'jq -s . "$out/transcript.jsonl" > "$out/transcript.json"' EXIT
request() {
  local name=$1 status
  cp "$out/request.json" "$out/$name.request.json"
  status=$(curl --max-time 180 -sS -H 'Content-Type: application/json' --data-binary "@$out/request.json" \
    "$base/v1/chat/completions" -o "$out/$name.raw" -w '%{http_code}')
  [[ $status == 200 ]] || { cat "$out/$name.raw" >&2; return 1; }
  "$checker" fold "$out/$name.raw" > "$out/$name.json"
  jq -c '{content,reasoning,finish,calls:[.calls[]|{name,arguments:(.arguments|fromjson)}]}' \
    "$out/$name.json" >> "$out/transcript.jsonl"
}
finished=false
for ((turn=0;turn<8;++turn)); do
  request "turn-$turn"
  response="$out/turn-$turn.json"
  count=$(jq '.calls|length' "$response")
  if ((count==0)); then
    final=$response; finished=true; break
  fi
  "$checker" call "$cases" "$index" "$response"
  if jq -e 'has("expect_call")' "$scenario" >/dev/null; then
    "$checker" check "$cases" "$index" "$response"
    jq -s '.' "$out/transcript.jsonl" > "$out/transcript.json"
    exit 0
  fi
  jq --slurpfile r "$response" '.messages += [{role:"assistant",content:$r[0].content,
    tool_calls:[$r[0].calls[]|{id,type:"function",function:{name,arguments}}]}]' "$out/request.json" > "$out/next.json"
  mv "$out/next.json" "$out/request.json"
  for ((call=0;call<count;++call)); do
    jq -c --argjson i "$call" '.calls[$i]|{id,name,arguments:(.arguments|fromjson)}' "$response" > "$out/call.json"
    cat "$out/call.json" >> "$out/trace.jsonl"
    jq -n --slurpfile c "$scenario" --slurpfile call "$out/call.json" '
      $call[0] as $t | $c[0] as $c |
      (if $c.lookup[$t.name] then $c.replies[$t.name][$t.arguments[$c.lookup[$t.name]]] else $c.replies[$t.name] end) as $result |
      if $result==null then error("no canned reply for tool arguments") else
        {role:"tool",tool_call_id:$t.id,content:($result|tojson)} end' > "$out/tool.json"
    jq --slurpfile tool "$out/tool.json" '.messages += $tool' "$out/request.json" > "$out/next.json"
    mv "$out/next.json" "$out/request.json"
  done
done
$finished || { echo 'tool loop exceeded eight requests' >&2; exit 1; }
jq -s '.' "$out/trace.jsonl" > "$out/trace.json"
jq -e --slurpfile trace "$out/trace.json" '(.required_tools//[]) as $required |
  all($required[]; . as $name | any($trace[0][]; .name==$name))' "$scenario" >/dev/null
if jq -e '.after_tools//false' "$scenario" >/dev/null; then
  jq --slurpfile c "$scenario" --slurpfile answer "$final" '
    .messages += [{role:"assistant",content:$answer[0].content},
      {role:"user",content:"Now return the concise JSON report using the tool results above."}] |
    del(.tools,.tool_choice) | .response_format={type:"json_schema",json_schema:{name:"report",strict:true,schema:$c[0].schema}}' \
    "$out/request.json" > "$out/next.json"
  mv "$out/next.json" "$out/request.json"
  request final
  final="$out/final.json"
fi
"$checker" check "$cases" "$index" "$final"
if jq -e 'has("allowed_ids")' "$scenario" >/dev/null; then
  jq -e --slurpfile c "$scenario" --slurpfile trace "$out/trace.json" '
    (.content|fromjson|.ranked_candidates|map(.product_id)) as $ids |
    ($ids|unique|length)>=2 and all($ids[]; . as $id |
      ($c[0].allowed_ids|index($id))!=null and any($trace[0][];
        .name=="get_product_details" and .arguments.product_id==$id))' "$final" >/dev/null
fi
jq -s '.' "$out/transcript.jsonl" > "$out/transcript.json"
