#!/usr/bin/env bash
# Canned archive tests only: this never starts a model or a GPU process.
set -euo pipefail
(($#==2)) || exit 2
recheck=$(realpath "$1");checker=$(realpath "$2")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
base="$work/base";mkdir -p "$base/binaries"
printf '%s\n' 'CPU fixture binary marker; not model evidence' > "$base/binaries/zero.bin"
cp "$checker" "$base/binaries/structured_check"
: > "$base/requests.jsonl"
jq -n --arg binary "$(sha256sum "$base/binaries/zero.bin"|cut -d ' ' -f1)" \
  --arg checker "$(sha256sum "$base/binaries/structured_check"|cut -d ' ' -f1)" \
  '{format:"zero-server-consistency-v1",binary_sha256:$binary,checker_sha256:$checker,context:262144,
    kv:"nvfp4",profile:false,seed:42,other_seed:43,max_tokens:192,temperatures:[0.7,0],variants:["plain","mtp"]}' > "$base/manifest.json"
for variant in plain mtp;do for temperature in 0.7 0;do
  group="$base/$variant/t$temperature";mkdir -p "$group"
  printf 'zero_prompt_tokens_total 0\nzero_prefix_cache_hit_tokens_total 0\nzero_prefix_cache_query_tokens_total 0\nzero_generation_tokens_total 0\nzero_requests_running 0\nzero_requests_waiting 0\n' > "$group/metrics-before.prom"
  printf 'zero_prompt_tokens_total 314\nzero_prefix_cache_hit_tokens_total 1196\nzero_prefix_cache_query_tokens_total 1510\nzero_generation_tokens_total 30\nzero_requests_running 0\nzero_requests_waiting 0\n' > "$group/metrics-after.prom"
  for name in cold warm unrelated returned stream seed43;do
    directory="$group/$name";mkdir -p "$directory";seed=42;stream=false;cached=299;prompt=300;draft=0
    [[ $name != cold ]] || cached=0
    [[ $name != unrelated ]] || { prompt=10;cached=0; }
    [[ $name != seed43 ]] || seed=43
    [[ $name != stream ]] || stream=true
    [[ $variant != mtp || $name == unrelated ]] || draft=4
    jq -cn --arg variant "$variant" --argjson temperature "$temperature" --arg name "$name" \
      '{variant:$variant,temperature:$temperature,name:$name,http:"200",transport:true}' >> "$base/requests.jsonl"
    jq -n --argjson seed "$seed" --argjson stream "$stream" --argjson temperature "$temperature" --arg name "$name" \
      '{messages:[{role:"user",content:(if $name=="unrelated" then "short unrelated" else "stable long fixture prompt" end)}],
        temperature:$temperature,top_p:0.9,seed:$seed,max_tokens:192,stream:$stream,stream_options:{include_usage:true},enable_thinking:false,
        response_format:{type:"json_schema",json_schema:{name:"brief",schema:{type:"object",properties:{reply:{type:"string",maxLength:64}},required:["reply"],additionalProperties:false}}}}' > "$directory/request.json"
    color=blue;[[ $seed != 43 || $temperature == 0 ]] || color=green
    jq -cn --arg color "$color" --argjson prompt "$prompt" --argjson cached "$cached" --argjson draft "$draft" \
      '{choices:[{message:{content:({reply:$color}|tojson)},finish_reason:"stop"}],
        usage:{prompt_tokens:$prompt,completion_tokens:5,total_tokens:($prompt+5),prompt_tokens_details:{cached_tokens:$cached}},
        timings:{prompt_n:($prompt-$cached),cache_n:$cached,predicted_n:5,prompt_ms:3,predicted_ms:2,
          prompt_per_second:(($prompt-$cached)*1000/3),predicted_per_second:2000,draft_n:$draft,draft_n_accepted:0}}' > "$directory/response.raw"
    if $stream;then
      jq -c '{choices:[{delta:.choices[0].message,finish_reason:null}]},
        {choices:[{delta:{},finish_reason:"stop"}]},{choices:[],usage,timings}' "$directory/response.raw" |
        sed 's/^/data: /;G' > "$directory/sse.tmp"
      printf 'data: [DONE]\n\n' >> "$directory/sse.tmp";mv "$directory/sse.tmp" "$directory/response.raw"
    fi
  done
done;done
hashes(){ (cd "$1" && find binaries plain mtp -type f \( -name zero.bin -o -name structured_check -o -name request.json -o -name response.raw -o -name 'metrics-*.prom' \) -print0 | sort -z | xargs -0 sha256sum;sha256sum manifest.json requests.jsonl) > "$1/artifacts.sha256"; }
hashes "$base"
bash "$recheck" "$base" "$checker" > "$work/success.log"
jq -e '.passed and .cases==24 and .valid==24 and .comparisons==24 and .identical==24' "$base/results.json" >/dev/null
jq -se 'length==2 and all(.[];has("different"))' "$base/diversity.jsonl" >/dev/null
bad=0
reject(){
  local name=$1
  if bash "$recheck" "$work/candidate" "$checker" > "$work/$name.log" 2>&1;then
    echo "recheck accepted invalid fixture: $name" >&2;exit 1
  fi
  jq -e '.passed==false' "$work/candidate/results.json" >/dev/null
  bad=$((bad+1))
}
reset(){ rm -rf -- "$work/candidate";cp -a "$base" "$work/candidate"; }
edit(){ local file=$1 filter=$2;jq "$filter" "$file" > "$work/edit.json";mv "$work/edit.json" "$file"; }
# Different seeds may legitimately choose the same output: record, do not reject.
reset;for variant in plain mtp;do edit "$work/candidate/$variant/t0.7/seed43/response.raw" '.choices[0].message.content="{\"reply\":\"blue\"}"';done
hashes "$work/candidate";bash "$recheck" "$work/candidate" "$checker" > "$work/same-different-seed.log"
jq -se 'all(.[];.different==false and .diagnostic_only)' "$work/candidate/diversity.jsonl" >/dev/null
reset;edit "$work/candidate/plain/t0.7/warm/response.raw" '.choices[0].message.content="{\"reply\":\"changed\"}"';hashes "$work/candidate";reject same-seed
reset;edit "$work/candidate/plain/t0.7/warm/response.raw" '.choices[0].message.reasoning_content="changed reasoning"';hashes "$work/candidate";reject same-seed-reasoning
reset;edit "$work/candidate/mtp/t0/cold/response.raw" '.choices[0].message.content="{\"reply\":\"changed\"}"';hashes "$work/candidate";reject mtp-output
reset;printf '{\n' > "$work/candidate/plain/t0.7/cold/response.raw";hashes "$work/candidate";reject malformed
[[ ! -s $work/candidate/plain/t0.7/cold/normalized.json ]] || { echo 'stale normalized success survived malformed input' >&2;exit 1; }
reset;: > "$work/candidate/plain/t0.7/stream/response.raw";hashes "$work/candidate";reject empty-stream
reset;sed -i '/^data: \[DONE\]/d' "$work/candidate/plain/t0.7/stream/response.raw";hashes "$work/candidate";reject incomplete-stream
reset;edit "$work/candidate/plain/t0/warm/response.raw" '.usage.total_tokens+=1';hashes "$work/candidate";reject usage-total
reset;edit "$work/candidate/plain/t0/warm/response.raw" '.usage.prompt_tokens_details.cached_tokens=0|.timings.cache_n=0|.timings.prompt_n=300';hashes "$work/candidate";reject missing-warm-cache
reset;edit "$work/candidate/plain/t0/returned/response.raw" '.timings.prompt_n+=1';hashes "$work/candidate";reject cache-sum
reset;edit "$work/candidate/plain/t0/seed43/request.json" '.seed=42';hashes "$work/candidate";reject stale-request
reset;edit "$work/candidate/plain/t0/warm/response.raw" '.choices[0].message.content="changed"';reject stale-hash
reset;sed -i '\|plain/t0/warm/response.raw$|d' "$work/candidate/artifacts.sha256";reject omitted-hash
reset;rm "$work/candidate/mtp/t0/returned/response.raw";reject missing-response
reset;edit "$work/candidate/manifest.json" '.profile=true';hashes "$work/candidate";reject manifest
reset;edit "$work/candidate/requests.jsonl" 'if .name=="warm" then .transport=false else . end';hashes "$work/candidate";reject failed-transport
reset;sed -i 's/zero_generation_tokens_total 30/zero_generation_tokens_total 31/' "$work/candidate/plain/t0/metrics-after.prom";hashes "$work/candidate";reject metric-total
reset;for name in cold warm unrelated returned seed43;do edit "$work/candidate/mtp/t0/$name/response.raw" '.timings.draft_n=0';done
sed -i 's/"draft_n":4/"draft_n":0/g' "$work/candidate/mtp/t0/stream/response.raw";hashes "$work/candidate";reject draft-unused
printf '2 valid canned matrices (24 cases/24 comparisons each), including same-output different seeds, and %s rejection mutations passed (CPU only)\n' "$bad"
