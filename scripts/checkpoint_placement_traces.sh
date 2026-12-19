#!/usr/bin/env bash
# Generate the serialized checkpoint-placement controls from the replay fixtures.
set -euo pipefail
if (( $# != 2 )); then
  echo "usage: $0 BUILD_DIR OUTPUT_DIR" >&2
  exit 2
fi
bench=$1/qwen4_agent_replay
out=$2
mkdir -p "$out"

for length in 319 320 576 1024 4096; do
  "$bench" --fixture late-fork "$length" 3 | jq -c . > "$out/late-$length.json"
done
jq -c '.turns |= ([.[0] | .tokens=.tokens[:257]] +
  (to_entries | map(.value.after=.key | .value.parent=0 | .value)))' \
  "$out/late-576.json" > "$out/ancestor.json"
jq -c '.turns |= map(.temperature=0.7) |
  .turns += [(.turns[-1] | .tokens+=[1800] | .parent=3 | .after=3)]' \
  "$out/late-320.json" > "$out/sample.json"

# One generated token leaves the live state exactly at the end of each prompt.
token_trace() {
  "$bench" --fixture solo 1800 1 | jq -c --arg name "$1" --argjson sizes "$2" '
    .turns |= (.[0] as $base | [range($sizes|length) as $i |
      $base | .max_tokens=1 | .tokens=.tokens[:$sizes[$i]] |
      if $i>0 then .after=($i-1) | .parent=.after else . end |
      if $name=="edit" then .tokens[1152]=(7000+$i) else . end])' > "$out/$1.json"
}
token_trace turns '[320,400,400,480,480]'
token_trace append '[320,400,480,560,640]'
token_trace edit '[1360,1360,1360]'
token_trace tailappend '[1360,1440,1520]'

# Serialize one tool conversation, then revisit the first result after two more calls.
"$bench" --fixture tools 320 2 | jq -ce '
  .turns |= (.[0].session_id as $id | map(select(.session_id==$id)) |
    if length!=4 then error("expected four tool turns") else . end |
    to_entries | map(.key as $i | .value | del(.arrival_ms,.tool_delay_ms) |
      if $i>0 then .parent=($i-1) | .after=.parent else . end))' > "$out/loop.json"
jq -c '.turns += [(.turns[1] | .after=3 | .parent=1 |
  .messages[-1].content="Updated tool result" | .tool_result=.messages[-1].content)]' \
  "$out/loop.json" > "$out/return.json"
"$bench" --fixture opencode 320 2 > "$out/compact.json"
