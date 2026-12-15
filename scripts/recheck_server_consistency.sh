#!/usr/bin/env bash
# Reconstruct archived JSON/SSE and check exact server consistency, without a model.
set -euo pipefail
(($#==2)) || { echo 'usage: recheck_server_consistency.sh OUT STRUCTURED_CHECK' >&2;exit 2; }
out=$(realpath "$1");checker=$(realpath -m "$2")
[[ -d $out ]] || exit 2
check_case(){
  local directory=$1 variant=$2 temperature=$3 name=$4
  local seed=42 streamed=false
  [[ $name != seed43 ]] || seed=43
  [[ $name != stream ]] || streamed=true
  rm -f -- "$directory/normalized.json" "$directory/accounting.json"
  jq -e --argjson seed "$seed" --argjson stream "$streamed" --argjson temperature "$temperature" '
    .seed==$seed and .stream==$stream and .temperature==$temperature and .max_tokens==192 and .top_p==0.9 and
    .enable_thinking==false and .stream_options.include_usage==true and
    (.messages|type=="array" and length>0) and .response_format.type=="json_schema"' "$directory/request.json" >/dev/null
  [[ -s $directory/response.raw ]] || { echo 'missing/empty response' >&2;return 1; }
  "$checker" fold "$directory/response.raw" > "$directory/folded.tmp"
  jq -ceS '{content,reasoning,finish,calls:[.calls[]|{name,arguments:(.arguments|fromjson)}]} |
    select(.finish=="stop" and (.calls|length)==0 and (.content|type)=="string" and (.reasoning|type)=="string") |
    select((.content|fromjson) as $answer | ($answer|type)=="object" and ($answer|keys)==["reply"] and
      ($answer.reply|type)=="string" and ($answer.reply|length)<=64)' "$directory/folded.tmp" > "$directory/normalized.tmp"
  if $streamed;then
    # Every nonempty SSE line must be a data frame; JSON parsing rejects malformed or truncated frames.
    awk 'NF && $0 !~ /^data: / {exit 1}' "$directory/response.raw"
    sed -n 's/^data: //p' "$directory/response.raw" | sed '/^\[DONE\]\r\{0,1\}$/d' | jq -s '.' > "$directory/frames.tmp"
  else
    jq -s 'select(length==1)' "$directory/response.raw" > "$directory/frames.tmp"
  fi
  jq -ce --argjson stream "$streamed" '
    if $stream then [.[]|select(.usage!=null)] else . end |
    select(length==1) | .[0] | .usage as $u | .timings as $t |
    def natural: type=="number" and .>=0 and floor==.;
    select(($u.prompt_tokens|natural) and $u.prompt_tokens>0 and ($u.completion_tokens|natural) and
      ($u.total_tokens|natural) and ($u.prompt_tokens_details.cached_tokens|natural) and
      $u.prompt_tokens_details.cached_tokens<$u.prompt_tokens and
      $u.total_tokens==$u.prompt_tokens+$u.completion_tokens and
      ($t.prompt_n|natural) and ($t.cache_n|natural) and ($t.predicted_n|natural) and
      $t.prompt_n+$t.cache_n==$u.prompt_tokens and $t.cache_n==$u.prompt_tokens_details.cached_tokens and
      $t.predicted_n==$u.completion_tokens and $u.completion_tokens>0 and $u.completion_tokens<=192 and
      ($t.draft_n|natural) and ($t.draft_n_accepted|natural) and $t.draft_n_accepted<=$t.draft_n and
      all([$t.prompt_ms,$t.predicted_ms,$t.prompt_per_second,$t.predicted_per_second][];
        type=="number" and isfinite and .>=0)) |
    {prompt:$u.prompt_tokens,cached:$t.cache_n,read:$t.prompt_n,predicted:$t.predicted_n,draft:$t.draft_n}' \
    "$directory/frames.tmp" > "$directory/accounting.tmp"
  if [[ $name == unrelated ]];then
    jq -e '.prompt<256' "$directory/accounting.tmp" >/dev/null
  else
    jq -e '.prompt>=256' "$directory/accounting.tmp" >/dev/null
    if [[ $name == cold ]];then jq -e '.cached==0' "$directory/accounting.tmp" >/dev/null
    elif [[ $name != seed43 ]];then jq -e '.cached>0' "$directory/accounting.tmp" >/dev/null;fi
    if [[ $name != cold ]];then
      jq -e --slurpfile cold "$directory/../cold/accounting.json" '.prompt==$cold[0].prompt' "$directory/accounting.tmp" >/dev/null
      jq -S 'del(.stream,.stream_options,.seed)' "$directory/request.json" > "$directory/request-normalized.tmp"
      jq -S 'del(.stream,.stream_options,.seed)' "$directory/../cold/request.json" > "$directory/cold-request.tmp"
      cmp "$directory/request-normalized.tmp" "$directory/cold-request.tmp"
    fi
  fi
  if [[ $variant == plain ]];then jq -e '.draft==0' "$directory/accounting.tmp" >/dev/null;fi
  mv "$directory/accounting.tmp" "$directory/accounting.json"
  mv "$directory/normalized.tmp" "$directory/normalized.json"
}
if [[ ${CONSISTENCY_RECHECK_CHILD:-} == 1 ]];then
  [[ -x $checker ]] || exit 2
  check_case "$CONSISTENCY_DIRECTORY" "$CONSISTENCY_VARIANT" "$CONSISTENCY_TEMPERATURE" "$CONSISTENCY_CASE";exit
fi
# Clear generated success before validating inputs, including failures at manifest/hash validation.
printf '%s\n' '{"passed":false,"cases":24,"valid":0,"comparisons":24,"identical":0}' > "$out/results.json"
: > "$out/case-results.jsonl";: > "$out/comparisons.jsonl";: > "$out/diversity.jsonl"
for variant in plain mtp;do for temperature in 0.7 0;do for name in cold warm unrelated returned stream seed43;do
  directory="$out/$variant/t$temperature/$name"
  if [[ -d $directory ]];then rm -f -- "$directory/normalized.json" "$directory/accounting.json";fi
done;done;done
[[ -x $checker ]] || { echo 'response checker is missing or not executable' >&2;exit 2; }
jq -e '.format=="zero-server-consistency-v1" and .profile==false and .kv=="nvfp4" and
  (.context|type=="number" and floor==. and .>=512) and .seed==42 and .other_seed==43 and .max_tokens==192 and
  .temperatures==[0.7,0] and .variants==["plain","mtp"]' "$out/manifest.json" >/dev/null
[[ $(sha256sum "$out/binaries/zero.bin"|cut -d ' ' -f1) == "$(jq -r '.binary_sha256' "$out/manifest.json")" ]]
[[ $(sha256sum "$checker"|cut -d ' ' -f1) == "$(jq -r '.checker_sha256' "$out/manifest.json")" ]]
{
  printf '%s\n' binaries/zero.bin binaries/structured_check manifest.json requests.jsonl
  for variant in plain mtp;do for temperature in 0.7 0;do
    printf '%s\n' "$variant/t$temperature/metrics-before.prom" "$variant/t$temperature/metrics-after.prom"
    for name in cold warm unrelated returned stream seed43;do
      printf '%s\n' "$variant/t$temperature/$name/request.json" "$variant/t$temperature/$name/response.raw"
    done
  done;done
} | LC_ALL=C sort > "$out/expected-files.tmp"
sed -nE 's/^[0-9a-f]{64}  (.*)$/\1/p' "$out/artifacts.sha256" | LC_ALL=C sort > "$out/hashed-files.tmp"
cmp "$out/expected-files.tmp" "$out/hashed-files.tmp"
(cd "$out" && sha256sum --strict -c artifacts.sha256) > "$out/hash-check.log" 2>&1
jq -se 'length==24 and all(.[];.http=="200" and .transport==true and
  (.variant=="plain" or .variant=="mtp") and (.temperature==0.7 or .temperature==0) and
  (.name as $name|["cold","warm","unrelated","returned","stream","seed43"]|index($name)!=null)) and
  (unique_by([.variant,.temperature,.name])|length)==24' "$out/requests.jsonl" >/dev/null
for variant in plain mtp;do for temperature in 0.7 0;do for name in cold warm unrelated returned stream seed43;do
  directory="$out/$variant/t$temperature/$name";passed=false
  if [[ -d $directory ]] && CONSISTENCY_RECHECK_CHILD=1 CONSISTENCY_DIRECTORY="$directory" CONSISTENCY_VARIANT="$variant" \
      CONSISTENCY_TEMPERATURE="$temperature" CONSISTENCY_CASE="$name" \
      bash "$0" "$out" "$checker" > "$directory/recheck.log" 2>&1;then passed=true;fi
  jq -cn --arg variant "$variant" --argjson temperature "$temperature" --arg name "$name" --argjson passed "$passed" \
    '{variant:$variant,temperature:$temperature,name:$name,passed:$passed}' >> "$out/case-results.jsonl"
done;done;done
compare(){
  local kind=$1 left=$2 right=$3 same=false
  if [[ -s $out/$left/normalized.json && -s $out/$right/normalized.json ]] && cmp -s "$out/$left/normalized.json" "$out/$right/normalized.json";then same=true;fi
  jq -cn --arg kind "$kind" --arg left "$left" --arg right "$right" --argjson identical "$same" \
    '{kind:$kind,left:$left,right:$right,identical:$identical}' >> "$out/comparisons.jsonl"
  if ! $same;then printf 'DIFFERENT %s: %s vs %s\n' "$kind" "$left" "$right" >&2;fi
}
for variant in plain mtp;do for temperature in 0.7 0;do for name in warm returned stream;do
  compare same_seed "$variant/t$temperature/cold" "$variant/t$temperature/$name"
done;done;done
for temperature in 0.7 0;do for name in cold warm unrelated returned stream seed43;do
  compare plain_mtp "plain/t$temperature/$name" "mtp/t$temperature/$name"
done;done
for variant in plain mtp;do
  different=null
  if [[ -s $out/$variant/t0.7/cold/normalized.json && -s $out/$variant/t0.7/seed43/normalized.json ]];then
    different=true;cmp -s "$out/$variant/t0.7/cold/normalized.json" "$out/$variant/t0.7/seed43/normalized.json" && different=false
  fi
  jq -cn --arg variant "$variant" --argjson different "$different" '{variant:$variant,temperature:0.7,seeds:[42,43],different:$different,diagnostic_only:true}' >> "$out/diversity.jsonl"
done
metric(){ awk -v key="$2" '$1==key {if(++n>1)exit 1;v=$2} END {if(n!=1||v!~/^[0-9]+([.][0-9]+)?$/)exit 1;print v}' "$1"; }
: > "$out/metric-results.jsonl"
for variant in plain mtp;do for temperature in 0.7 0;do
  group="$out/$variant/t$temperature";passed=true;draft=false
  for entry in read:zero_prompt_tokens_total cached:zero_prefix_cache_hit_tokens_total prompt:zero_prefix_cache_query_tokens_total predicted:zero_generation_tokens_total;do
    key=${entry%%:*};name=${entry#*:};sum=0
    for case_name in cold warm unrelated returned stream seed43;do
      if [[ ! -s $group/$case_name/accounting.json ]];then passed=false;continue;fi
      value=$(jq -r --arg key "$key" '.[$key]' "$group/$case_name/accounting.json");sum=$((sum+value))
    done
    before=$(metric "$group/metrics-before.prom" "$name") || { before=-1;passed=false; }
    after=$(metric "$group/metrics-after.prom" "$name") || { after=-1;passed=false; }
    if ! jq -en --argjson before "$before" --argjson after "$after" --argjson sum "$sum" '$before>=0 and $after-$before==$sum' >/dev/null;then passed=false;fi
  done
  for gauge in zero_requests_running zero_requests_waiting;do
    value=$(metric "$group/metrics-after.prom" "$gauge") || { value=-1;passed=false; }
    [[ $value == 0 ]] || passed=false
  done
  if [[ $variant == mtp ]];then
    if jq -se 'any(.[];.draft>0)' "$group"/*/accounting.json >/dev/null 2>&1;then draft=true;else passed=false;fi
  fi
  jq -cn --arg variant "$variant" --argjson temperature "$temperature" --argjson passed "$passed" --argjson draft "$draft" \
    '{variant:$variant,temperature:$temperature,passed:$passed,draft_used:$draft}' >> "$out/metric-results.jsonl"
done;done
jq -n --slurpfile cases "$out/case-results.jsonl" --slurpfile comparisons "$out/comparisons.jsonl" --slurpfile metrics "$out/metric-results.jsonl" \
  '{cases:($cases|length),valid:([$cases[]|select(.passed)]|length),comparisons:($comparisons|length),
    identical:([$comparisons[]|select(.identical)]|length),metric_groups:($metrics|length),
    passed:(($cases|length)==24 and all($cases[];.passed) and ($comparisons|length)==24 and all($comparisons[];.identical) and
      ($metrics|length)==4 and all($metrics[];.passed))}' > "$out/results.json"
cat "$out/results.json"
jq -e '.passed' "$out/results.json" >/dev/null
