#!/usr/bin/env bash
# Re-evaluate archived model responses without generating any new tokens.
set -euo pipefail
(($#==3)) || { echo 'usage: recheck_structured.sh OUT CASES CHECKER' >&2;exit 2; }
out=$(realpath "$1");cases=$(realpath "$2");checker=$(realpath "$3")
[[ -d $out && -f $cases && -x $checker ]] || exit 2
count=$(jq '.cases|length' "$cases")
check_case() {
  local directory=$1 index=$2 summary= raw sequence=0
  : > "$directory/replayed-transcript.jsonl"
  : > "$directory/replayed-transcript.json"
  : > "$directory/replayed-calls.jsonl"
  for raw in "$directory"/turn-*.raw "$directory"/final.raw;do
    [[ -f $raw ]] || continue
    summary="$directory/replayed-$sequence.json"
    "$checker" fold "$raw" > "$summary"
    jq -c '{content,reasoning,finish,calls:[.calls[]|{name,arguments:(.arguments|fromjson)}]}' \
      "$summary" >> "$directory/replayed-transcript.jsonl"
    if jq -e '.calls|length>0' "$summary" >/dev/null;then
      "$checker" call "$cases" "$index" "$summary"
      jq -c '.calls[]|{name,arguments:(.arguments|fromjson)}' "$summary" >> "$directory/replayed-calls.jsonl"
    fi
    sequence=$((sequence+1))
  done
  [[ -n $summary ]] || { echo 'no archived response' >&2;return 1; }
  jq -sS '.' "$directory/replayed-transcript.jsonl" > "$directory/replayed-transcript.json"
  jq -s '.' "$directory/replayed-calls.jsonl" > "$directory/replayed-calls.json"
  jq --argjson i "$index" '.cases[$i]' "$cases" > "$directory/replayed-scenario.json"
  if jq -e '.after_tools//false' "$directory/replayed-scenario.json" >/dev/null;then
    [[ -f $directory/final.raw ]] || { echo 'structured follow-up was not requested' >&2;return 1; }
  fi
  "$checker" check "$cases" "$index" "$summary"
  jq -e --slurpfile trace "$directory/replayed-calls.json" '(.required_tools//[]) as $required |
    all($required[]; . as $name | any($trace[0][]; .name==$name))' "$directory/replayed-scenario.json" >/dev/null
  if jq -e 'has("allowed_ids")' "$directory/replayed-scenario.json" >/dev/null;then
    if ! jq -e --slurpfile c "$directory/replayed-scenario.json" --slurpfile trace "$directory/replayed-calls.json" '
      (.content|fromjson|.ranked_candidates|map(.product_id)) as $ids |
      ($ids|unique|length)>=2 and all($ids[]; . as $id |
        ($c[0].allowed_ids|index($id))!=null and any($trace[0][];
          .name=="get_product_details" and .arguments.product_id==$id))' "$summary" >/dev/null;then
      echo 'ranked products include IDs without a completed detail lookup' >&2;return 1
    fi
  fi
}
# Run each recheck in its own shell so -e remains active even when the caller inspects its exit code.
if [[ ${STRUCTURED_RECHECK_CHILD:-} == 1 ]];then check_case "$STRUCTURED_RECHECK_DIRECTORY" "$STRUCTURED_RECHECK_INDEX";exit;fi
: > "$out/rechecked.jsonl"
for variant in plain mtp;do for temperature in 0 0.7;do for stream in false true;do for ((index=0;index<count;++index));do
  name=$(jq -r --argjson i "$index" '.cases[$i].name' "$cases");directory="$out/$variant/t$temperature-s$stream-$name"
  passed=false
  if [[ -d $directory ]] && STRUCTURED_RECHECK_CHILD=1 STRUCTURED_RECHECK_DIRECTORY="$directory" STRUCTURED_RECHECK_INDEX="$index" \
      bash "$0" "$out" "$cases" "$checker" > "$directory/recheck.log" 2>&1;then passed=true;fi
  jq -cn --arg variant "$variant" --arg name "$name" --argjson temperature "$temperature" --argjson stream "$stream" \
    --argjson passed "$passed" '{variant:$variant,name:$name,temperature:$temperature,stream:$stream,passed:$passed}' >> "$out/rechecked.jsonl"
done;done;done;done
: > "$out/mtp-equality.jsonl"
for temperature in 0 0.7;do for stream in false true;do for ((index=0;index<count;++index));do
  name=$(jq -r --argjson i "$index" '.cases[$i].name' "$cases");same=false
  suffix="t$temperature-s$stream-$name/replayed-transcript.json"
  if [[ -s $out/plain/$suffix && -s $out/mtp/$suffix ]] && cmp -s "$out/plain/$suffix" "$out/mtp/$suffix";then same=true;fi
  jq -cn --arg name "$name" --argjson temperature "$temperature" --argjson stream "$stream" --argjson identical "$same" \
    '{name:$name,temperature:$temperature,stream:$stream,identical:$identical}' >> "$out/mtp-equality.jsonl"
done;done;done
jq -s --arg fixture_sha256 "$(sha256sum "$cases"|cut -d ' ' -f1)" \
  '{fixture_sha256:$fixture_sha256,runs:length,passed:([.[]|select(.passed)]|length),results:.}' "$out/rechecked.jsonl" > "$out/results.json"
jq -s '{pairs:length,identical:([.[]|select(.identical)]|length)}' "$out/mtp-equality.jsonl" > "$out/mtp-equality.json"
jq '{runs,passed}' "$out/results.json"
cat "$out/mtp-equality.json"
jq -e '.runs==.passed' "$out/results.json" >/dev/null
jq -se 'all(.[];.identical)' "$out/mtp-equality.jsonl" >/dev/null
