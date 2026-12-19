#!/usr/bin/env bash
# Compare two builds using one immutable trace. Run from the repository root.
set -euo pipefail
summarize_replay() {
  local dir=$1 file
  for file in "$dir"/{baseline,candidate}/{0..5}.jsonl; do
    jq -ces 'if .[0].kind!="runtime" or .[-1].kind!="summary" then error("incomplete wave") else
      [.[] | select(.kind=="turn")] as $requests |
      {config:.[0], summary:(.[-1] + {
        first:[$requests[] | select(.first_ms!=null) | .first_ms-.arrival_ms],
        duration:[$requests[] | .end_ms-.arrival_ms],
        queue:[$requests[] | select(.acquired_ms!=null) | .acquired_ms-.ready_ms]}),
       turns:[$requests[] |
        [.turn,.session_id,(.cached+.evaluated),.generated,.finish]]} end' "$file" || return 1
  done | jq -es --slurpfile trace "$dir/trace.json" '
    def spread: sort | {min:first, median:.[2], max:last};
    def latency:
      sort | length as $n |
      {n:$n, median:(if $n>0 then (.[($n/2|floor)]+.[(($n-1)/2|floor)])/2 else null end),
       p95:(if $n>=100 then .[($n*0.95|ceil)-1] else null end),
       p99:(if $n>=500 then .[($n*0.99|ceil)-1] else null end)};
    def report:
      {waves:length, completed:.[0].completed, generated:.[0].generated,
       workflow_ms:(map(.workflow_ms)|spread), turns_s:(map(.turns_s)|spread),
       tokens_s:(map(.tokens_s)|spread), visible_turns:map(.ttft_ms.n // 0),
       median_ttft_ms:(if all(.ttft_ms) then map(.ttft_ms.median)|spread else null end),
       ttft_ms:(map(.first[])|latency), request_ms:(map(.duration[])|latency),
       queue_ms:(map(.queue[])|latency)};
    if length!=12 or (map(.config)|unique|length)!=1 or (map(.turns)|unique|length)!=1 or
       (.[0].turns|map(.[1]))!=($trace[0].turns|map(.session_id)) or
       any(.[]; .config.diagnostics!=false or .config.runtime.profiling!=false or
         .config.runtime.max_expert_cache_slots_per_layer!=0 or
         (.config.runtime|has("expert_cache_file")|not) or .config.runtime.expert_cache_file!=null or
         .summary.generated!=(.turns|map(.[3])|add) or .summary.workflow_ms<=0)
    then error("missing, incomparable or invalid replay waves") else
      {baseline:(.[1:6]|map(.summary)|report), candidate:(.[7:12]|map(.summary)|report)}
    end'
}
if [[ $# == 2 && $1 == --summarize ]]; then
  summarize_replay "$2"
  exit
fi
if (( $# < 6 )); then
  echo "usage: $0 BASELINE_DIR CANDIDATE_DIR TRACE SLOTS CONTEXT OUTPUT_DIR [--routing-pair BEFORE AFTER] [--placement-pair BEFORE AFTER] [--prefix-pair BEFORE AFTER] [--closed] [--ram MIB] [--mmproj FILE]" >&2
  exit 2
fi
: "${MODEL:?Set MODEL to the Qwen4 GGUF}" "${PLE:?Set PLE to its engram file}"
base=$1
candidate=$2
trace=$3
slots=$4
context=$5
out=$6
shift 6
before=token
after=token
if [[ ${1:-} == --routing-pair ]]; then
  if (( $# < 3 )); then echo "expected two routing policies" >&2; exit 2; fi
  before=$2; after=$3; shift 3
  for policy in "$before" "$after"; do
    case "$policy" in
      token|longest|estimated) ;;
      *) echo "expected token, longest or estimated routing" >&2; exit 2 ;;
    esac
  done
fi
first_placement=periodic
second_placement=periodic
if [[ ${1:-} == --placement-pair ]]; then
  if (( $# < 3 )); then echo "expected two placement policies" >&2; exit 2; fi
  first_placement=$2; second_placement=$3; shift 3
  for placement in "$first_placement" "$second_placement"; do
    case "$placement" in
      periodic|observed|turns|tail|space64|space256|cap3) ;;
      *) echo "unknown placement policy" >&2; exit 2 ;;
    esac
  done
fi
first_prefix=linear
second_prefix=linear
if [[ ${1:-} == --prefix-pair ]]; then
  if (( $# < 3 )); then echo "expected two prefix policies" >&2; exit 2; fi
  first_prefix=$2; second_prefix=$3; shift 3
  for policy in "$first_prefix" "$second_prefix"; do
    case "$policy" in
      linear|tree|share) ;;
      *) echo "expected linear, tree or share" >&2; exit 2 ;;
    esac
  done
fi
mkdir -p "$out"
run_dir=$(mktemp -d "$out/waves.XXXXXXXX")
echo "$run_dir"
cp "$trace" "$run_dir/trace.json"
sha256sum "$run_dir/trace.json" "$base/qwen4_agent_replay" "$candidate/qwen4_agent_replay" > "$run_dir/hashes"
for variant in baseline candidate; do
  mkdir "$run_dir/$variant"
done
for wave in 0 1 2 3 4 5; do
  variants=(baseline candidate)
  if (( wave % 2 )); then variants=(candidate baseline); fi
  for variant in "${variants[@]}"; do
    build=$base
    if [[ $variant == candidate ]]; then build=$candidate; fi
    file="$run_dir/$variant/$wave"
    kernels="$build/ze"
    if [[ ! -d "$kernels" ]]; then kernels=${ZERO_KERNELS:?Set ZERO_KERNELS for builds without a ze directory}; fi
    command=("$build/qwen4_agent_replay" "$MODEL" "$PLE" "$slots" "$context" "$run_dir/trace.json" "$@")
    policy=$before
    if [[ $variant == candidate ]]; then policy=$after; fi
    if [[ $policy == longest ]]; then command+=(--longest-usable); fi
    if [[ $policy == estimated ]]; then command+=(--estimated-time); fi
    placement=$first_placement
    if [[ $variant == candidate ]]; then placement=$second_placement; fi
    if [[ $placement == observed ]]; then command+=(--observed-forks)
    elif [[ $placement != periodic ]]; then command+=(--placement "$placement"); fi
    prefix=$first_prefix
    if [[ $variant == candidate ]]; then prefix=$second_prefix; fi
    if [[ $prefix == tree ]]; then command+=(--prefix-tree); fi
    if [[ $prefix == share ]]; then command+=(--share-prefill); fi
    printf 'ZERO_KERNELS=%q ' "$kernels" > "$file.command"
    printf '%q ' "${command[@]}" >> "$file.command"
    printf '\n' >> "$file.command"
    ZERO_KERNELS="$kernels" "${command[@]}" > "$file.jsonl" 2> "$file.log" || { cat "$file.log" >&2; exit 1; }
    jq -es '.[0] | .kind=="runtime" and .diagnostics==false and
      .runtime.max_expert_cache_slots_per_layer==0 and .runtime.profiling==false and
      (.runtime | has("expert_cache_file") and .expert_cache_file==null)' "$file.jsonl" >/dev/null
    jq -ec --arg variant "$variant" --argjson wave "$wave" 'select(.kind=="summary") |
      {variant:$variant,wave:$wave,completed,generated,workflow_ms,tokens_s,ttft_ms}' "$file.jsonl"
  done
done
summarize_replay "$run_dir" | tee "$run_dir/comparison.json"
