#!/usr/bin/env bash
# Opt-in model correctness matrix. GPU runs are serial and unprofiled.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model= ple= out= context=262144 port=18886 zero="$root/build/zero"
cases="$root/tests/structured/scenarios.json"
temperatures='0 0.7'
usage(){ echo 'usage: check_structured.sh --model FILE --ple FILE [--out DIR] [--zero EXE] [--context N] [--port N] [--cases FILE]'; }
while (($#)); do
  [[ $1 != --help ]] || { usage; exit 0; }
  (($#>=2)) || { usage >&2; exit 2; }
  case $1 in --model)model=$2;;--ple)ple=$2;;--out)out=$2;;--zero)zero=$2;;--context)context=$2;;--port)port=$2;;
    --cases)cases=$2;;
    *)usage >&2;exit 2;;esac
  shift 2
done
[[ -f $model && -f $ple && -f $cases && -x $zero && -x $root/build/structured_check ]] || { usage >&2; exit 2; }
jq -e '(.cases|length)>0 and all(.cases[];.name|test("^[a-zA-Z0-9_-]+$")) and
  ([.cases[].name]|unique|length)==(.cases|length)' "$cases" >/dev/null
for x in "$context" "$port"; do [[ $x =~ ^[0-9]+$ && ${#x} -lt 9 ]] && ((10#$x>0)) || exit 2; done
((10#$port<65536)) || exit 2
for x in curl jq cmp; do command -v "$x" >/dev/null; done
model=$(realpath "$model");ple=$(realpath "$ple");zero=$(realpath "$zero")
out=${out:-"$root/build/structured/$(date -u +%Y%m%dT%H%M%SZ)"}
mkdir -p "$out";out=$(realpath "$out")
[[ ! -e $out/results.jsonl ]] || { echo 'output already contains a run' >&2; exit 2; }
cp "$cases" "$out/scenarios.json"
cases="$out/scenarios.json";count=$(jq '.cases|length' "$cases")
base="http://127.0.0.1:$port"
if curl --max-time 1 -fsS "$base/health" >/dev/null 2>&1; then echo 'test port already occupied' >&2;exit 2;fi
server_pid=
stop_server(){ if [[ -n $server_pid ]]; then kill -INT "$server_pid" 2>/dev/null || true;wait "$server_pid" || true;server_pid=;fi; }
trap stop_server EXIT
: > "$out/results.jsonl"
jq -n --arg hash "$(sha256sum "$zero"|cut -d ' ' -f1)" --arg commit "$(git -C "$root" rev-parse HEAD)" \
  --arg model "$model" --arg ple "$ple" --argjson context "$context" \
  '{binary_sha256:$hash,commit:$commit,model:$model,ple:$ple,context:$context,kv:"nvfp4",seed:123,profile:false,
    matrix:{temperature:[0,0.7],stream:[false,true],mtp:[false,true]}}' > "$out/manifest.json"
for variant in plain mtp; do
  mkdir -p "$out/$variant"
  args=(serve -m "$model" --ple "$ple" --alias zero-agent -c "$context" -ctk nvfp4 -ctv nvfp4 --constrain-tools --port "$port")
  [[ $variant != mtp ]] || args+=(--draft)
  "$zero" "${args[@]}" > "$out/$variant/server.log" 2>&1 &server_pid=$!
  ready=false
  for ((i=0;i<240;++i)); do
    kill -0 "$server_pid" 2>/dev/null || { cat "$out/$variant/server.log" >&2;exit 1; }
    if curl --max-time 1 -fsS "$base/health" >/dev/null 2>&1;then ready=true;break;fi
    sleep 1
  done
  $ready || { echo 'server startup timed out' >&2;exit 1; }
  for temperature in $temperatures; do for stream in false true; do for ((index=0;index<count;++index)); do
    name=$(jq -r --argjson i "$index" '.cases[$i].name' "$cases")
    directory="$out/$variant/t$temperature-s$stream-$name";mkdir -p "$directory"
    passed=false
    if bash "$root/scripts/structured_case.sh" "$base" "$cases" "$index" "$temperature" "$stream" "$directory" \
        "$root/build/structured_check" > "$directory/check.log" 2>&1;then passed=true;fi
    jq -cn --arg variant "$variant" --arg name "$name" --argjson temperature "$temperature" --argjson stream "$stream" \
      --argjson passed "$passed" '{variant:$variant,name:$name,temperature:$temperature,stream:$stream,passed:$passed}' >> "$out/results.jsonl"
    printf '%s temp=%s stream=%s %s: %s\n' "$variant" "$temperature" "$stream" "$name" "$passed"
  done;done;done
  curl -fsS "$base/metrics" > "$out/$variant/metrics.prom"
  stop_server
done
bash "$root/scripts/recheck_structured.sh" "$out" "$cases" "$root/build/structured_check"
printf 'all model checks and MTP comparisons passed; artifacts: %s\n' "$out"
