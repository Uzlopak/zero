#!/usr/bin/env bash
# Opt-in serial versus joint model correctness; no throughput acceptance.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
zero="$root/build/zero";baseline= model= ple= dflash= out= context=262144 port=18887
while (($#));do
  (($#>=2)) || exit 2
  case $1 in --zero)zero=$2;;--baseline)baseline=$2;;--model)model=$2;;--ple)ple=$2;;--dflash2)dflash=$2;;--out)out=$2;;--context)context=$2;;--port)port=$2;;*)exit 2;;esac
  shift 2
done
baseline=${baseline:-$zero}
variants=(plain mtp);if [[ -n $dflash ]];then [[ -d $dflash ]] || exit 2;dflash=$(realpath "$dflash");variants+=(dflash2);fi
[[ -x $zero && -x $baseline && -f $model && -f $ple && -n $out && ! -e $out ]] || exit 2
for value in "$context" "$port";do [[ $value =~ ^[0-9]+$ && ${#value} -lt 9 ]] || exit 2;done
((10#$context>=16384&&10#$port>0&&10#$port<65536)) || exit 2
if (exec 3<>/dev/tcp/127.0.0.1/"$port") 2>/dev/null;then echo 'test port occupied' >&2;exit 2;fi
zero=$(realpath "$zero");baseline=$(realpath "$baseline");model=$(realpath "$model");ple=$(realpath "$ple")
mkdir -p "$(dirname "$out")";mkdir "$out";out=$(realpath "$out")
printf '%s\n' '{"passed":false,"reason":"incomplete"}' > "$out/results.json"
cp "${BASH_SOURCE[0]}" "$out/"
cp "$zero" "$out/zero.bin";cp "$baseline" "$out/baseline.bin";cp "$root/build/structured_check" "$out/structured_check"
(cd "$out" && sha256sum zero.bin baseline.bin structured_check) > "$out/binaries.sha256"
zero="$out/zero.bin";baseline="$out/baseline.bin";checker="$out/structured_check"
git -C "$root" diff HEAD > "$out/source.patch"
while IFS= read -r -d '' path;do
  (cd "$root" && git diff --no-index -- /dev/null "$path") >> "$out/source.patch" || [[ $? == 1 ]]
done < <(git -C "$root" ls-files --others --exclude-standard -z)
jq -n --arg model "$model" --arg ple "$ple" --argjson context "$context" \
  --arg dflash2 "$dflash" '{model:$model,ple:$ple,dflash2:$dflash2,context:$context,kv:"nvfp4",slots:[1,2],temperatures:[0,0.7],draft:[false,true],profile:false}' > "$out/manifest.json"
for ((i=0;i<320;++i));do printf 'Record %03d: a quiet garden contains amber stones, blue ribbons, green leaves and red flowers.\n' "$i";done > "$out/context.txt"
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
  curl --max-time 1200 -sS -N -D "$directory/headers.txt" -o "$directory/response.raw" -w '%{http_code}' \
    -H 'Content-Type: application/json' --data-binary "@$directory/request.json" "$base/v1/chat/completions" > "$directory/status"
  [[ $(cat "$directory/status") == 200 ]]
}
normalize(){
  local directory=$1
  "$checker" fold "$directory/response.raw" | jq -ceS \
    '{content,reasoning,finish,calls} | select(.finish=="stop" and (.calls|length)==0) |
     select((.content|fromjson) as $a | ($a|keys)==["reply"] and ($a.reply|type)=="string" and ($a.reply|length)<=64)' > "$directory/normalized.json"
  sed -n 's/^data: //p' "$directory/response.raw" | sed '/^\[DONE\]$/d' |
    jq -sce '[.[]|select(.usage!=null)]|last|{usage,timings}|
      select(.usage.prompt_tokens>0 and .usage.completion_tokens>0 and
        .usage.total_tokens==(.usage.prompt_tokens+.usage.completion_tokens) and
        .usage.prompt_tokens_details.cached_tokens<=.usage.prompt_tokens)' > "$directory/accounting.json"
}
for draft in "${variants[@]}";do for mode in serial parallel;do
  group="$out/$draft/$mode";mkdir -p "$group"
  exe=$baseline;extra=();[[ $mode != parallel ]] || { exe=$zero;extra=(--parallel 2); }
  [[ $draft != mtp ]] || extra+=(--draft)
  [[ $draft != dflash2 ]] || extra+=(--model-draft "$dflash" --spec-draft-n-max 7)
  # DFlash's full-context tap ring needs paged backing on this laptop. Keep
  # two baseline slots too, but send the serial controls one request at a time.
  [[ $draft != dflash2 || $mode != serial ]] || extra+=(--parallel 2)
  printf '%s\n' "$exe" "${extra[@]}" > "$group/command.txt"
  ZERO_KERNELS="$root/build/ze" "$exe" serve -m "$model" --ple "$ple" -c "$context" -ctk nvfp4 -ctv nvfp4 --port "$port" "${extra[@]}" > "$group/server.log" 2>&1 &pid=$!
  ready=false
  for ((n=0;n<300;++n));do
    kill -0 "$pid" 2>/dev/null || { tail -20 "$group/server.log" >&2;exit 1; }
    if curl --max-time 1 -fsS "$base/health" > "$group/health.json" 2>/dev/null;then ready=true;break;fi
    sleep 1
  done
  $ready || exit 1
  curl -fsS "$base/props" > "$group/props.json"
  slots=1;[[ $mode != parallel && $draft != dflash2 ]] || slots=2
  jq -e --argjson slots "$slots" '.total_slots==$slots' "$group/props.json" >/dev/null
  for temperature in 0 0.7;do for wave in cold warm;do
    for who in long short;do
      directory="$group/t$temperature/$wave/$who";mkdir -p "$directory"
      jq -n --rawfile context "$out/context.txt" --arg who "$who" --argjson temperature "$temperature" \
        '{messages:(if $who=="long" then [{role:"user",content:$context},{role:"assistant",content:"I read these records."},
          {role:"user",content:"Write a short imaginative garden sentence in the reply field."}]
          else [{role:"user",content:"Write a short greeting in the reply field."}] end),
          seed:(if $who=="long" then 42 else 43 end),temperature:$temperature,top_p:0.9,max_tokens:192,stream:true,
          stream_options:{include_usage:true},enable_thinking:false,response_format:{type:"json_schema",json_schema:{name:"brief",
          schema:{type:"object",properties:{reply:{type:"string",maxLength:64}},required:["reply"],additionalProperties:false}}}}' > "$directory/request.json"
    done
    left="$group/t$temperature/$wave/long";right="$group/t$temperature/$wave/short"
    if [[ $mode == serial ]];then send "$left";send "$right"
    else
      send "$left" &children=($!)
      for ((n=0;n<6000;++n));do
        [[ ! -s $left/response.raw ]] || break
        kill -0 "${children[0]}" 2>/dev/null || { wait "${children[0]}";exit 1; }
        sleep 0.01
      done
      [[ -s $left/response.raw ]] || exit 1
      send "$right"
      if [[ $temperature == 0 && $wave == cold ]];then
        ! rg -q '"content":' "$left/response.raw" || { echo 'short request blocked behind long prefill' >&2;exit 1; }
        printf 'short completed before long first content\n' > "$group/interleaved.txt"
      fi
      wait "${children[0]}";children=()
    fi
    normalize "$left";normalize "$right"
    printf '%s %s t%s %s passed transport/schema\n' "$draft" "$mode" "$temperature" "$wave"
  done;done
  curl -fsS "$base/metrics" > "$group/metrics.prom"
  rg -q '^zero_requests_running 0$' "$group/metrics.prom"
  rg -q '^zero_requests_waiting 0$' "$group/metrics.prom"
  if [[ $draft != plain ]];then awk '$1=="zero_draft_tokens_total" {found=1;if($2<=0)exit 1}END{if(!found)exit 1}' "$group/metrics.prom";fi
  if [[ $mode == parallel ]];then awk '$1=="zero_joint_batches_total" {found=1;if($2<=0)exit 1}END{if(!found)exit 1}' "$group/metrics.prom";fi
  stop
done;done
for draft in "${variants[@]}";do for temperature in 0 0.7;do for wave in cold warm;do for who in long short;do
  cmp "$out/$draft/serial/t$temperature/$wave/$who/normalized.json" "$out/$draft/parallel/t$temperature/$wave/$who/normalized.json"
done;done;done;done
for mode in serial parallel;do for temperature in 0 0.7;do for wave in cold warm;do for who in long short;do
  cmp "$out/plain/$mode/t$temperature/$wave/$who/normalized.json" "$out/mtp/$mode/t$temperature/$wave/$who/normalized.json"
done;done;done;done
(cd "$out" && find "${variants[@]}" -type f -print0 | sort -z | xargs -0 sha256sum) > "$out/artifacts.sha256"
jq -n --argjson n "${#variants[@]}" '{responses:($n*16),comparisons:($n*8+16),identical:($n*8+16),prefill_interleaved_groups:$n,passed:true}' > "$out/results.json"
cat "$out/results.json"
