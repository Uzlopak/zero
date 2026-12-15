#!/usr/bin/env bash
# Unprofiled two-stream HTTP throughput. Run alone on the GPU after correctness checks.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
zero="$root/build/zero";baseline= model= ple= dflash= out= port=18889 repetitions=3 tokens=128
while (($#));do
  (($#>=2)) || exit 2
  case $1 in
    --zero)zero=$2;;--baseline)baseline=$2;;--model)model=$2;;--ple)ple=$2;;--dflash2)dflash=$2;;
    --out)out=$2;;--port)port=$2;;--repetitions)repetitions=$2;;--tokens)tokens=$2;;*)exit 2;;
  esac
  shift 2
done
[[ -x $zero && -x $baseline && -f $model && -f $ple && -n $out && ! -e $out ]] || exit 2
for value in "$port" "$repetitions" "$tokens";do [[ $value =~ ^[0-9]+$ && ${#value} -lt 7 ]] || exit 2;done
((10#$port>0&&10#$port<65536&&10#$repetitions>0&&10#$tokens>1)) || exit 2
if (exec 3<>/dev/tcp/127.0.0.1/"$port") 2>/dev/null;then echo 'benchmark port occupied' >&2;exit 2;fi
variants=(plain mtp);if [[ -n $dflash ]];then [[ -d $dflash ]] || exit 2;dflash=$(realpath "$dflash");variants+=(dflash2);fi
zero=$(realpath "$zero");baseline=$(realpath "$baseline");model=$(realpath "$model");ple=$(realpath "$ple")
mkdir -p "$(dirname "$out")";mkdir "$out";out=$(realpath "$out")
cp "${BASH_SOURCE[0]}" "$out/";cp "$zero" "$out/candidate.bin";cp "$baseline" "$out/baseline.bin"
(cd "$out" && sha256sum candidate.bin baseline.bin) > "$out/binaries.sha256"
git -C "$root" diff HEAD > "$out/source.patch"
jq -n --arg model "$model" --arg ple "$ple" --arg dflash2 "$dflash" --argjson repetitions "$repetitions" --argjson tokens "$tokens" \
  '{model:$model,ple:$ple,dflash2:$dflash2,repetitions:$repetitions,max_tokens:$tokens,context:262144,slots:2,temperature:0,kv:"nvfp4",profile:false}' > "$out/manifest.json"
for ((i=0;i<32;++i));do printf 'Record %03d: a garden contains amber stones, blue ribbons, green leaves and red flowers.\n' "$i";done > "$out/context.txt"
pid=;children=()
stop(){
  for child in "${children[@]}";do kill "$child" 2>/dev/null || true;wait "$child" 2>/dev/null || true;done;children=()
  if [[ -n $pid ]];then kill -INT "$pid" 2>/dev/null || true;wait "$pid" || true;pid=;fi
}
trap stop EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
base="http://127.0.0.1:$port"
send(){
  local directory=$1
  curl --max-time 1200 -sS -N -o "$directory/response.raw" -w '{"http":%{http_code},"total_s":%{time_total}}\n' \
    -H 'Content-Type: application/json' --data-binary "@$directory/request.json" "$base/v1/chat/completions" > "$directory/transport.json"
}
normalize(){
  local directory=$1
  jq -e '.http==200' "$directory/transport.json" >/dev/null
  sed -n 's/^data: //p' "$directory/response.raw" | sed '/^\[DONE\]$/d' | jq -sce '
    if any(.[];has("error")) then error("failed stream") else . end |
    {content:([.[].choices[]?.delta.content//empty]|join("")),finish:([.[].choices[]?.finish_reason//empty]|last),
     usage:([.[]|select(.usage!=null)|.usage]|last)} |
    select((.finish=="length" or .finish=="stop") and .usage.completion_tokens>1)' > "$directory/result.json"
  rg -q '^data: \[DONE\]' "$directory/response.raw"
}
for draft in "${variants[@]}";do for mode in baseline candidate;do
  group="$out/$draft/$mode";mkdir -p "$group";extra=()
  [[ $draft != mtp ]] || extra+=(--draft)
  [[ $draft != dflash2 ]] || extra+=(--model-draft "$dflash" --spec-draft-n-max 7)
  ZERO_KERNELS="$root/build/ze" "$out/$mode.bin" serve -m "$model" --ple "$ple" -c 262144 -ctk nvfp4 -ctv nvfp4 \
    --parallel 2 --port "$port" "${extra[@]}" > "$group/server.log" 2>&1 &pid=$!
  ready=false
  for ((n=0;n<300;++n));do
    kill -0 "$pid" 2>/dev/null || { tail -20 "$group/server.log" >&2;exit 1; }
    if curl --max-time 1 -fsS "$base/health" > "$group/health.json" 2>/dev/null;then ready=true;break;fi
    sleep 1
  done
  $ready || exit 1
  for ((wave=0;wave<=10#$repetitions;++wave));do
    count=$tokens;((wave!=0)) || count=16
    for who in 0 1;do
      directory="$group/wave$wave/$who";mkdir -p "$directory"
      jq -n --rawfile context "$out/context.txt" --argjson who "$who" --argjson count "$count" '
        {messages:[{role:"user",content:$context},{role:"assistant",content:"I read these records."},
          {role:"user",content:("Write a very long imaginative story, at least 1000 words, about a garden visitor named "+(["Ada","Bela"][$who])+". Start the story immediately.")}],
         seed:(42+$who),temperature:0,top_p:0.9,max_tokens:$count,stream:true,stream_options:{include_usage:true},enable_thinking:false}' > "$directory/request.json"
    done
    started=$(date +%s%N)
    send "$group/wave$wave/0" &children=($!)
    send "$group/wave$wave/1" &children+=($!)
    for child in "${children[@]}";do wait "$child";done;children=()
    ended=$(date +%s%N)
    elapsed=$(awk -v first="$started" -v last="$ended" 'BEGIN{printf "%.9f",(last-first)/1e9}')
    # Parse and validate the captured streams after the timing interval.
    for who in 0 1;do
      normalize "$group/wave$wave/$who"
      if ((wave>0));then jq -e '.usage.prompt_tokens_details.cached_tokens>0' "$group/wave$wave/$who/result.json" >/dev/null;fi
    done
    jq -s --argjson elapsed "$elapsed" --argjson wave "$wave" '
      {wave:$wave,seconds:$elapsed,tokens:(map(.usage.completion_tokens)|add),cached:(map(.usage.prompt_tokens_details.cached_tokens)|add)} |
      .+{tokens_per_second:(.tokens/.seconds)}' "$group/wave$wave/"{0,1}/result.json > "$group/wave$wave/summary.json"
    if ((wave>0));then jq -e '.cached>0' "$group/wave$wave/summary.json" >/dev/null;cat "$group/wave$wave/summary.json";fi
  done
  curl -fsS "$base/metrics" > "$group/metrics.prom"
  if [[ $mode == candidate ]];then awk '$1=="zero_joint_batches_total"{found=1;if($2<=0)exit 1}END{if(!found)exit 1}' "$group/metrics.prom";fi
  stop
done;done
for draft in "${variants[@]}";do
  for ((wave=1;wave<=10#$repetitions;++wave));do for who in 0 1;do
    for mode in baseline candidate;do jq -Sc '{content,finish,completion_tokens:.usage.completion_tokens}' \
      "$out/$draft/$mode/wave$wave/$who/result.json" > "$out/$draft/$mode/wave$wave/$who/exact.json";done
    cmp "$out/$draft/baseline/wave$wave/$who/exact.json" "$out/$draft/candidate/wave$wave/$who/exact.json"
  done;done
  for mode in baseline candidate;do
    jq -s '{tokens:(map(.tokens)|add),seconds:(map(.seconds)|add),samples:map(.tokens_per_second)} |
      .+{tokens_per_second:(.tokens/.seconds)}' "$out/$draft/$mode/"wave[1-9]*/summary.json > "$out/$draft/$mode/summary.json"
  done
  jq -s --arg mode "$draft" '{mode:$mode,baseline:.[0],candidate:.[1],gain_percent:((.[1].tokens_per_second/.[0].tokens_per_second-1)*100)}' \
    "$out/$draft/"{baseline,candidate}/summary.json > "$out/$draft/summary.json"
done
summaries=();for draft in "${variants[@]}";do summaries+=("$out/$draft/summary.json");done
jq -s '{passed:true,modes:.}' "${summaries[@]}" > "$out/results.json"
cat "$out/results.json"
