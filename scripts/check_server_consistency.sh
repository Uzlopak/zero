#!/usr/bin/env bash
# Opt-in real-model cache/sampling/MTP checks. Serial, unprofiled, no timing acceptance.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
zero="$root/build/zero";model= ple= out= context=262144 port=18887
usage(){ echo 'usage: check_server_consistency.sh --model FILE --ple FILE [--zero EXE] [--out NEW_DIR] [--context N] [--port N]'; }
while (($#));do
  [[ $1 != --help ]] || { usage;exit 0; }
  (($#>=2)) || { usage >&2;exit 2; }
  case $1 in --zero)zero=$2;;--model)model=$2;;--ple)ple=$2;;--out)out=$2;;--context)context=$2;;--port)port=$2;;*)usage >&2;exit 2;;esac
  shift 2
done
for tool in jq curl cmp sha256sum realpath awk sed find sort xargs;do command -v "$tool" >/dev/null;done
[[ -x $zero && -f $model && -f $ple && -x $root/build/structured_check ]] || { usage >&2;exit 2; }
for number in "$context" "$port";do [[ $number =~ ^[0-9]+$ && ${#number} -lt 9 ]] || exit 2;done
context=$((10#$context));port=$((10#$port));((context>=512&&port>0&&port<65536)) || exit 2
zero=$(realpath "$zero");model=$(realpath "$model");ple=$(realpath "$ple")
# Any TCP listener owns the port, even if it is not an HTTP health endpoint.
if (exec 3<>/dev/tcp/127.0.0.1/"$port") 2>/dev/null;then echo 'test port already occupied' >&2;exit 2;fi
out=${out:-"$root/build/structured/server-consistency-$(date -u +%Y%m%dT%H%M%SZ)"}
[[ ! -e $out ]] || { echo 'output directory must be new' >&2;exit 2; }
mkdir -p -- "$(dirname -- "$out")";mkdir -- "$out";out=$(realpath "$out")
mkdir "$out/binaries";cp "$zero" "$out/binaries/zero.bin";cp "$root/build/structured_check" "$out/binaries/structured_check"
cp "${BASH_SOURCE[0]}" "$root/scripts/recheck_server_consistency.sh" "$out/"
server_pid=
stop_server(){
  if [[ -n $server_pid ]];then kill -INT "$server_pid" 2>/dev/null || true;wait "$server_pid" || true;server_pid=;fi
}
trap stop_server EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
jq -n --arg binary "$(sha256sum "$out/binaries/zero.bin"|cut -d ' ' -f1)" \
  --arg checker "$(sha256sum "$out/binaries/structured_check"|cut -d ' ' -f1)" \
  --arg zero "$zero" --arg commit "$(git -C "$root" rev-parse HEAD)" --arg model "$model" --arg ple "$ple" \
  --argjson context "$context" --argjson port "$port" \
  '{format:"zero-server-consistency-v1",binary_sha256:$binary,checker_sha256:$checker,zero:$zero,commit:$commit,
    model:$model,ple:$ple,context:$context,port:$port,kv:"nvfp4",profile:false,seed:42,other_seed:43,
    max_tokens:192,temperatures:[0.7,0],variants:["plain","mtp"],
    coverage:"chat same-seed output/cache/stream and plain-MTP; no file/slot restore or batch-size sweep"}' > "$out/manifest.json"
printf '%s\n' '{"passed":false,"reason":"run incomplete"}' > "$out/results.json"
# Record shader identities without modifying the loaded files. The archive keeps the executable separately.
if [[ -d $(dirname "$zero")/ze ]];then
  find "$(dirname "$zero")/ze" -type f -name '*.bin' -print0 | sort -z | xargs -0 -r sha256sum > "$out/kernel-hashes.sha256"
fi
# Multiple messages place a retained prefix before the final question. The checker verifies actual >=256 tokens.
{
  printf 'Reference records for this synthetic writing task. Each record is independent.\n'
  for ((record=0;record<96;++record));do
    printf 'Record %03d: a quiet garden contains amber stones, blue ribbons, green leaves and red flowers.\n' "$record"
  done
} > "$out/long-context.txt"
base="http://127.0.0.1:$port"
: > "$out/requests.jsonl"
for variant in plain mtp;do for temperature in 0.7 0;do
  group="$out/$variant/t$temperature";mkdir -p "$group"
  args=(serve -m "$model" --ple "$ple" --alias zero-consistency -c "$context" -ctk nvfp4 -ctv nvfp4 --port "$port")
  [[ $variant != mtp ]] || args+=(--draft)
  printf '%s\n' "$zero" "${args[@]}" > "$group/command.txt"
  "$zero" "${args[@]}" > "$group/server.log" 2>&1 &server_pid=$!
  ready=false
  for ((attempt=0;attempt<300;++attempt));do
    if ! kill -0 "$server_pid" 2>/dev/null;then
      echo "server failed to load; artifacts retained in $group" >&2;tail -30 "$group/server.log" >&2;exit 1
    fi
    if curl --max-time 1 -fsS "$base/health" > "$group/health.json" 2>/dev/null;then ready=true;break;fi
    sleep 1
  done
  $ready || { echo "server startup timed out; artifacts: $group" >&2;exit 1; }
  curl --max-time 30 -fsS "$base/metrics" > "$group/metrics-before.prom"
  for name in cold warm unrelated returned stream seed43;do
    directory="$group/$name";mkdir "$directory";seed=42;stream=false
    [[ $name != seed43 ]] || seed=43
    [[ $name != stream ]] || stream=true
    jq -n --rawfile context "$out/long-context.txt" --arg name "$name" --argjson temperature "$temperature" \
      --argjson seed "$seed" --argjson stream "$stream" '
      {messages:(if $name=="unrelated" then [{role:"user",content:"Give a short greeting."}]
        else [{role:"user",content:$context},{role:"assistant",content:"I have read the reference records."},
          {role:"user",content:"Write one short imaginative sentence about a garden in the reply field. Use at most eight words."}] end),
        temperature:$temperature,top_p:0.9,seed:$seed,max_tokens:192,stream:$stream,stream_options:{include_usage:true},enable_thinking:false,
        response_format:{type:"json_schema",json_schema:{name:"brief",schema:{type:"object",properties:{reply:{type:"string",maxLength:64}},required:["reply"],additionalProperties:false}}}}' > "$directory/request.json"
    code=000
    if code=$(curl --max-time 1200 -sS -N -D "$directory/headers.txt" -o "$directory/response.raw" -w '%{http_code}' \
        -H 'Content-Type: application/json' --data-binary "@$directory/request.json" "$base/v1/chat/completions");then transport=true;else transport=false;fi
    jq -cn --arg variant "$variant" --argjson temperature "$temperature" --arg name "$name" --arg http "$code" --argjson transport "$transport" \
      '{variant:$variant,temperature:$temperature,name:$name,http:$http,transport:$transport}' >> "$out/requests.jsonl"
    printf '%s t%s %s HTTP %s transport=%s\n' "$variant" "$temperature" "$name" "$code" "$transport"
    # Preserve failures and continue the serial matrix; replay will report every unusable response.
    curl --max-time 30 -fsS "$base/metrics" > "$directory/metrics.prom" || true
  done
  curl --max-time 30 -fsS "$base/metrics" > "$group/metrics-after.prom"
  stop_server
done;done
(cd "$out" && find binaries plain mtp -type f \( -name zero.bin -o -name structured_check -o -name request.json -o -name response.raw -o -name 'metrics-*.prom' \) \
  -print0 | sort -z | xargs -0 sha256sum;sha256sum manifest.json requests.jsonl) > "$out/artifacts.sha256"
bash "$root/scripts/recheck_server_consistency.sh" "$out" "$out/binaries/structured_check"
printf 'server consistency checks passed; artifacts: %s\n' "$out"
