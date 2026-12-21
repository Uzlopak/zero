#!/usr/bin/env bash
# Unprofiled, opt-in integration benchmark; never part of ctest.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$root/tests/agentic/workflow.sh"
tasks=(bug feature repair)
model= ple= out= repetitions=5 context=32768 port=18881 fake=false
constrain_tools=false draft=false kv=f32 slots=0 compact=false restart=true start_cache=false
zero="$root/build/zero"
usage() {
  echo 'usage: agentic_opencode.sh --model FILE --ple FILE [--zero EXE] [--out DIR] [--repetitions N] [--context N] [--port N]'
  echo '       agentic_opencode.sh --fake [same options]: harness check, not an agent-quality result'
  echo '       optional model flags: --constrain-tools --draft --kv-type f32|nvfp4 --expert-cache-max-slots N'
  echo '       --workflow runs the separate multi-file restart and retry scenario'
  echo '       --compact runs that workflow with OpenCode session compaction after diagnosis'
  echo '       --no-restart keeps the server running, so the summary request can extend live state'
  echo '       --start-cache serves with --start-prompt-cache and a --start-cache-dir under the output'
}
while (($#)); do
  case "$1" in
    --fake) fake=true; shift;;
    --workflow) tasks=(workflow); shift;;
    --compact) tasks=(workflow); compact=true; shift;;
    --no-restart) restart=false; shift;;
    --start-cache) start_cache=true; shift;;
    --constrain-tools) constrain_tools=true; shift;;
    --draft) draft=true; shift;;
    --help) usage; exit 0;;
    --model|--ple|--zero|--out|--repetitions|--context|--port|--kv-type|--expert-cache-max-slots)
      (($# >= 2)) || { usage >&2; exit 2; }
      case "$1" in
        --model) model=$2;; --ple) ple=$2;; --zero) zero=$2;; --out) out=$2;;
        --repetitions) repetitions=$2;; --context) context=$2;; --port) port=$2;;
        --kv-type) kv=$2;; --expert-cache-max-slots) slots=$2;;
      esac
      shift 2;;
    *) usage >&2; exit 2;;
  esac
done
[[ $kv == f32 || $kv == nvfp4 ]] || { usage >&2; exit 2; }
[[ $slots =~ ^(0|[1-9][0-9]{0,2})$ ]] && ((slots <= 256)) || { usage >&2; exit 2; }
if $fake && { $constrain_tools || $draft || [[ $kv != f32 || $slots != 0 ]]; }; then
  echo 'GPU constraints, KV type, expert caching and MTP need a real model' >&2; exit 2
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
stop_server() {
  if [[ -n $server_pid ]]; then kill -INT "$server_pid" 2>/dev/null || true; wait "$server_pid" || true; fi
  server_pid=
}
cleanup() {
  stop_server
  rm -rf -- "$work"
}
trap cleanup EXIT
args=(serve --host 127.0.0.1 --port "$port" --alias zero-agent -c "$context" --temp 0)
args+=(-ctk "$kv" -ctv "$kv")
$constrain_tools && args+=(--constrain-tools)
$draft && args+=(--draft)
if ((slots)); then args+=(--expert-cache-max-slots "$slots"); fi
if $fake; then args+=(--fake); else args+=(-m "$model" --ple "$ple"); fi
$start_cache && args+=(--start-prompt-cache --start-cache-dir "$out/start-cache")
start_server() {
  local waited
  "$zero" "${args[@]}" > "$1" 2>&1 &
  server_pid=$!
  for ((waited=0; waited<240; ++waited)); do
    kill -0 "$server_pid" 2>/dev/null || { cat "$1" >&2; exit 1; }
    if curl --max-time 1 -fsS "$base/health" >/dev/null 2>&1; then return; fi
    sleep 1
  done
  echo 'server startup timed out' >&2; exit 1
}
start_server "$out/server.log"
jq -n --arg commit "$(git -C "$root" rev-parse HEAD)" --arg version "$(opencode --version)" \
  --arg binary "$zero" --arg hash "$(sha256sum "$zero" | cut -d ' ' -f1)" \
  --arg model "$model" --arg ple "$ple" --argjson context "$context" --argjson fake "$fake" \
  --arg kv "$kv" --argjson draft "$draft" --argjson constrain_tools "$constrain_tools" --argjson slots "$slots" \
  --argjson compact "$compact" --argjson restart "$restart" --argjson start_cache "$start_cache" --argjson repetitions "$repetitions" --arg dirty "$(git -C "$root" status --porcelain)" --arg tasks "${tasks[*]}" \
  '{commit:$commit,dirty:$dirty,opencode:$version,binary:$binary,binary_sha256:$hash,model:$model,ple:$ple,compact:$compact,restart:$restart,start_cache:$start_cache,
    context:$context,kv:$kv,draft:$draft,constrain_tools:$constrain_tools,expert_cache_max_slots:$slots,
    output_limit:4096,temperature:0,profile:false,fake:$fake,repetitions:$repetitions,tasks:($tasks|split(" "))}' > "$out/manifest.json"
curl -fsS "$base/v1/models" > "$out/models.json"
: > "$out/results.jsonl"
for ((round=1; round<=repetitions; ++round)); do
  for task in "${tasks[@]}"; do
    name="$task-$round"
    project="$work/$name"
    artifact="$out/$name"
    mkdir -p "$project" "$artifact"
    if [[ $task == workflow ]]; then
      adjustment=$((36 + round))
      prepare_workflow "$project" "$adjustment"
    else
      cp "$root/tests/agentic/calc.hpp" "$root/tests/agentic/calc_test.cpp" "$project/"
    fi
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
    session= compact_session= complete=true compaction=null
    if $compact; then compaction=false; fi
    for turn in 1 2 3; do
      if [[ $task == workflow && $turn == 2 ]]; then
        curl -fsS "$base/metrics" > "$artifact/pre-restart.prom"
        if $restart; then
          stop_server
          sha256sum "$zero" > "$artifact/restart.sha256"
          start_server "$artifact/restart.log"
        fi
        if $compact; then
          compact_session=$session
          mv "$project/settings.txt" "$artifact/"
          if ! (cd "$project" && timeout --kill-after=10s 600 opencode api --standalone session.compact \
              --param "sessionID=$session" --data '{}') > "$artifact/compact.json" 2> "$artifact/compact.log"; then
            complete=false; break
          fi
        fi
      fi
      if [[ $task == repair && $turn == 3 ]]; then
        cat >> "$project/calc_test.cpp" <<'CPP'

#include <cstdlib>
const int additional_regression = [] {
  if (sum_positive({-7, 0, -2}) != 0 || sum_positive({4, -10, 6}) != 10) std::exit(1);
  return 0;
}();
CPP
      fi
      prompt=$(jq -er --arg task "$task" --argjson turn "$turn" --argjson compact "$compact" \
        'if $compact then .compact[$turn-1] else .[$task][$turn-1] end' "$root/tests/agentic/prompts.json")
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
    jq -s '.' "$artifact"/turn-*.jsonl > "$artifact/events.json"
    trace=true report=null
    if [[ $task == workflow ]]; then
      cp "$project/calc.cpp" "$artifact/"
      if [[ ! -f $artifact/settings.txt ]]; then cp "$project/settings.txt" "$artifact/"; fi
      if [[ -n $compact_session ]] && (cd "$project" && timeout 60 opencode session export --standalone "$compact_session") \
          > "$artifact/session.json" 2> "$artifact/export.log" &&
          workflow_compacted "$adjustment" "$compact_session" "$artifact/compact.json" "$artifact/session.json"; then
        compaction=true
      fi
      flags+=(-DCHECK_WORKFLOW "-DEXPECTED_ADJUSTMENT=$adjustment" "$project/calc.cpp")
      workflow_events "$adjustment" "$artifact"/turn-*.jsonl || trace=false
      if workflow_report "$adjustment" "$artifact/turn-1.jsonl"; then report=true; else report=false; fi
    fi
    oracle=false
    if c++ -std=c++23 -fno-exceptions "${flags[@]}" -I "$project" "$root/tests/agentic/oracle.cpp" \
         -o "$artifact/oracle" > "$artifact/oracle.log" 2>&1 && "$artifact/oracle" "$task" >> "$artifact/oracle.log" 2>&1; then oracle=true; fi
    jq -n --arg task "$task" --argjson round "$round" --argjson complete "$complete" --argjson oracle "$oracle" --argjson trace "$trace" \
      --slurpfile events "$artifact/events.json" --slurpfile turns "$artifact/turns.jsonl" --argjson report "$report" \
      --argjson compaction "$compaction" \
      '{task:$task,round:$round,complete:$complete,oracle_pass:$oracle,success:($complete and $oracle and $trace and $report!=false and $compaction!=false),
        turns:$turns,tool_calls:([$events[0][] | select(.type=="tool_use")] | length),
        tokens:[$events[0][] | select(.type=="step_finish") | .part.tokens],
        errors:[$events[0][] | select(.type=="error")]} +
        (if $task=="workflow" then {trace_pass:$trace,reported_adjustment:$report} else {} end) +
        (if $compaction!=null then {compaction_pass:$compaction} else {} end)' >> "$out/results.jsonl"
    echo "$name: completed=$complete independent_checks=$oracle"
    if [[ $task == workflow ]]; then echo "trace=$trace reported_adjustment=$report"; fi
    if $compact; then echo "compaction=$compaction"; fi
  done
done
jq -s '{runs:length,passed:([.[]|select(.success)]|length),results:.}' "$out/results.jsonl" > "$out/results.json"
echo "results: $out/results.json"
if ! $fake; then
  expected=$((${#tasks[@]} * repetitions))
  allowed=1
  [[ ${tasks[0]} != workflow ]] || allowed=0
  jq -e --argjson n "$expected" --argjson allowed "$allowed" '.runs==$n and .passed >= ($n - $allowed)' "$out/results.json" >/dev/null
fi
