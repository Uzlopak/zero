#!/usr/bin/env bash
# Unprofiled, opt-in integration benchmark; never part of ctest.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model= ple= out= repetitions=5 context=32768 port=18881 fake=false
constrain_tools=false draft=false kv=f32
zero="$root/build/zero"
usage() {
  echo 'usage: agentic_opencode.sh --model FILE --ple FILE [--zero EXE] [--out DIR] [--repetitions N] [--context N] [--port N]'
  echo '       agentic_opencode.sh --fake [same options]: harness check, not an agent-quality result'
  echo '       optional model flags: --constrain-tools --draft --kv-type f32|nvfp4'
}
while (($#)); do
  case "$1" in
    --fake) fake=true; shift;;
    --constrain-tools) constrain_tools=true; shift;;
    --draft) draft=true; shift;;
    --help) usage; exit 0;;
    --model|--ple|--zero|--out|--repetitions|--context|--port|--kv-type)
      (($# >= 2)) || { usage >&2; exit 2; }
      case "$1" in
        --model) model=$2;; --ple) ple=$2;; --zero) zero=$2;; --out) out=$2;;
        --repetitions) repetitions=$2;; --context) context=$2;; --port) port=$2;;
        --kv-type) kv=$2;;
      esac
      shift 2;;
    *) usage >&2; exit 2;;
  esac
done
[[ $kv == f32 || $kv == nvfp4 ]] || { usage >&2; exit 2; }
if $fake && { $constrain_tools || $draft || [[ $kv != f32 ]]; }; then
  echo 'GPU constraints, KV type and MTP need a real model' >&2; exit 2
fi
for value in "$repetitions" "$context" "$port"; do
  [[ $value =~ ^[0-9]+$ && ${#value} -lt 9 ]] && ((10#$value > 0)) || exit 2
done
((10#$port < 65536 && 10#$context > 4096)) || exit 2
for command in opencode jq curl timeout c++; do command -v "$command" >/dev/null; done
[[ -x $zero ]] || { echo "missing executable: $zero" >&2; exit 2; }
zero=$(realpath -- "$zero")
if ! $fake; then
  [[ -f $model && -f $ple ]] || { usage >&2; exit 2; }
  model=$(realpath -- "$model"); ple=$(realpath -- "$ple")
fi
out=${out:-"$root/build/agentic/$(date -u +%Y%m%dT%H%M%SZ)"}
mkdir -p -- "$out"
out=$(realpath -- "$out")
[[ ! -e $out/results.jsonl ]] || { echo 'output already contains a run' >&2; exit 2; }
base="http://127.0.0.1:$port"
if curl --max-time 1 -fsS "$base/health" >/dev/null 2>&1; then
  echo "port $port already serves a model" >&2; exit 2
fi
work=$(mktemp -d /tmp/zero-agentic.XXXXXX)
server_pid=
cleanup() {
  if [[ -n $server_pid ]]; then kill -INT "$server_pid" 2>/dev/null || true; wait "$server_pid" || true; fi
  rm -rf -- "$work"
}
trap cleanup EXIT
args=(serve --host 127.0.0.1 --port "$port" --alias zero-agent -c "$context" --temp 0)
args+=(-ctk "$kv" -ctv "$kv")
$constrain_tools && args+=(--constrain-tools)
$draft && args+=(--draft)
if $fake; then args+=(--fake); else args+=(-m "$model" --ple "$ple"); fi
"$zero" "${args[@]}" > "$out/server.log" 2>&1 &
server_pid=$!
ready=false
for ((waited=0; waited<240; ++waited)); do
  kill -0 "$server_pid" 2>/dev/null || { cat "$out/server.log" >&2; exit 1; }
  if curl --max-time 1 -fsS "$base/health" >/dev/null 2>&1; then ready=true; break; fi
  sleep 1
done
$ready || { echo 'server startup timed out' >&2; exit 1; }
jq -n --arg commit "$(git -C "$root" rev-parse HEAD)" --arg version "$(opencode --version)" \
  --arg binary "$zero" --arg hash "$(sha256sum "$zero" | cut -d ' ' -f1)" \
  --arg model "$model" --arg ple "$ple" --argjson context "$context" --argjson fake "$fake" \
  --arg kv "$kv" --argjson draft "$draft" --argjson constrain_tools "$constrain_tools" \
  --argjson repetitions "$repetitions" --arg dirty "$(git -C "$root" status --porcelain)" \
  '{commit:$commit,dirty:$dirty,opencode:$version,binary:$binary,binary_sha256:$hash,model:$model,ple:$ple,
    context:$context,kv:$kv,draft:$draft,constrain_tools:$constrain_tools,
    output_limit:4096,temperature:0,profile:false,fake:$fake,repetitions:$repetitions}' > "$out/manifest.json"
curl -fsS "$base/v1/models" > "$out/models.json"
: > "$out/results.jsonl"
for ((round=1; round<=repetitions; ++round)); do
  for task in bug feature repair; do
    name="$task-$round"
    project="$work/$name"
    artifact="$out/$name"
    mkdir -p "$project" "$artifact"
    cp "$root/tests/agentic/calc.hpp" "$root/tests/agentic/calc_test.cpp" "$project/"
    if [[ $task == repair ]]; then
      sed -i 's/sum_positive({2, 3})/sum_positive({2, -3, 3})/' "$project/calc_test.cpp"
    fi
    jq --arg url "$base/v1" --argjson context "$context" \
      '.providers.zero.settings.baseURL=$url | .providers.zero.models.qwen4.limit.context=$context |
       .policies=[{"action":"provider.use","resource":"*","effect":"deny"},
                  {"action":"provider.use","resource":"zero","effect":"allow"},
                  {"action":"tool.use","resource":"subagent:*","effect":"deny"},
                  {"action":"websearch.use","resource":"*","effect":"deny"},
                  {"action":"tool.use","resource":"webfetch:*","effect":"deny"},
                  {"action":"mcp.use","resource":"*","effect":"deny"}]' \
      "$root/docs/examples/opencode.json" > "$project/opencode.json"
    curl -fsS "$base/metrics" > "$artifact/before.prom"
    session= complete=true
    for turn in 1 2 3; do
      if [[ $task == repair && $turn == 3 ]]; then
        cat >> "$project/calc_test.cpp" <<'CPP'

#include <cstdlib>
const int additional_regression = [] {
  if (sum_positive({-7, 0, -2}) != 0 || sum_positive({4, -10, 6}) != 10) std::exit(1);
  return 0;
}();
CPP
      fi
      prompt=$(jq -r --arg task "$task" --argjson turn "$turn" '.[$task][$turn-1]' "$root/tests/agentic/prompts.json")
      opts=(run --standalone --auto --archived --format json --model zero/qwen4)
      [[ -z $session ]] || opts+=(--session "$session")
      started=$(date +%s%3N)
      status=0
      (cd "$project" && timeout --kill-after=10s 600 opencode "${opts[@]}" "$prompt") \
        > "$artifact/turn-$turn.jsonl" 2> "$artifact/turn-$turn.log" || status=$?
      elapsed=$(( $(date +%s%3N) - started ))
      jq -n --argjson turn "$turn" --argjson elapsed "$elapsed" --argjson status "$status" \
        '{turn:$turn,wall_ms:$elapsed,exit_code:$status}' >> "$artifact/turns.jsonl"
      session=$(jq -sr '[.[] | .sessionID // empty] | first // empty' "$artifact/turn-$turn.jsonl")
      if ((status != 0)) || [[ -z $session ]] || ! jq -se 'any(.[]; .type == "step_finish") and all(.[]; .type != "error")' "$artifact/turn-$turn.jsonl" >/dev/null; then
        complete=false; break
      fi
    done
    curl -fsS "$base/metrics" > "$artifact/after.prom"
    cp "$project/calc.hpp" "$project/calc_test.cpp" "$project/opencode.json" "$artifact/"
    flags=(); [[ $task != feature ]] || flags+=(-DCHECK_FEATURE)
    oracle=false
    if c++ -std=c++23 -fno-exceptions "${flags[@]}" -I "$project" "$root/tests/agentic/oracle.cpp" \
         -o "$artifact/oracle" > "$artifact/oracle.log" 2>&1 && "$artifact/oracle" "$task" >> "$artifact/oracle.log" 2>&1; then oracle=true; fi
    jq -s '.' "$artifact"/turn-*.jsonl > "$artifact/events.json"
    jq -n --arg task "$task" --argjson round "$round" --argjson complete "$complete" --argjson oracle "$oracle" \
      --slurpfile events "$artifact/events.json" --slurpfile turns "$artifact/turns.jsonl" \
      '{task:$task,round:$round,complete:$complete,oracle_pass:$oracle,success:($complete and $oracle),
        turns:$turns,tool_calls:([$events[0][] | select(.type=="tool_use")] | length),
        tokens:[$events[0][] | select(.type=="step_finish") | .part.tokens],
        errors:[$events[0][] | select(.type=="error")]}' >> "$out/results.jsonl"
    echo "$name: completed=$complete independent_checks=$oracle"
  done
done
jq -s '{runs:length,passed:([.[]|select(.success)]|length),results:.}' "$out/results.jsonl" > "$out/results.json"
echo "results: $out/results.json"
$fake || jq -e --argjson expected "$((3 * repetitions))" '.runs==$expected and .passed >= ($expected - 1)' "$out/results.json" >/dev/null
