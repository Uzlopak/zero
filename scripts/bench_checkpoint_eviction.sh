#!/usr/bin/env bash
# Hold placement, parking, the RAM budget and arrivals fixed while changing victim selection.
set -euo pipefail

summarize_eviction() {
  jq -ces '
    def record($name): [.[]|select(.kind==$name)] |
      if length==1 then .[0] else error("missing or duplicate "+$name) end;
    def median: sort | (.[(length-1)/2|floor] + .[length/2|floor])/2;
    record("runtime") as $r | record("summary") as $s |
    [.[]|select(.kind=="turn")] as $t |
    (if $s.completed==40 then "tools" else "scan" end) as $fixture |
    (if $fixture=="tools" then $t[10:] else [$t[35],$t[71],$t[107]] end) as $returns |
    [$returns[] | select(.first_ms!=null) | .first_ms-.arrival_ms] as $times |
    if ($r.runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and $r.kv=="nvfp4" and $r.closed and
        $r.context==1024 and $r.ram_mib==2048 and $s.completed==($t|length) and
        (($fixture=="tools" and $r.slots==4 and $s.generated==160) or
        ($s.completed==108 and $s.generated==108 and $r.slots==2)) and
        record("parking").policy=="spare" and ($times|length)>0 then .
    else error("eviction workload changed") end |
    {fixture:$fixture,policy:record("eviction").policy,diagnostic:$r.diagnostics,
      workflow_ms:$s.workflow_ms,turns_s:$s.turns_s,evaluated:([$t[].evaluated]|add),
      return_hits:([$returns[]|select(.cached>0)]|length),return_samples:($times|length),
      median_ms:($times|median),max_ms:($times|max),slowest_ms:([.[]|select(.kind=="agent")|.request_ms]|max)} +
    (if $r.diagnostics then record("eviction_stats") as $e |
      if ($times|length)!=($returns|length) or record("cache_peak").retained_bytes>2147483648 or
         any($t[]; (.ids|length)!=.generated) then error("invalid diagnostics") else
      {evictions:record("checkpoints").evictions,decisions:$e.decisions,
       reclaimed_mib:($e.freed_bytes/1048576),evict_ms:$e.elapsed_ms,
       peak_mib:(record("cache_peak").retained_bytes/1048576),replayed:([$returns[].replayed]|add)} end
     else {} end)' "$1"
}

if [[ ${1:-} == --summarize ]]; then
  shift
  for f in "$@"; do
    [[ ${f##*/} == summary.jsonl ]] && continue
    summarize_eviction "$f"
  done
  exit
fi
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
case ${1:-} in
  ""|--verify|--diagnostics) ;;
  *) echo "Use --verify, --diagnostics or --summarize FILE..." >&2; exit 2 ;;
esac
policies=(lru saved recent rebuild)
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/10
out=$(mktemp -d build/multi-agent-cache/10/eviction.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
sha256sum build/qwen4_agent_{diagnostics,replay} >"$out/hashes"
if [[ ${1:-} == --verify ]]; then
  # With space for three checkpoints the default must retire old favorites
  # by the final phase. Keep LRU as a negative control for the same trace.
  build/qwen4_agent_replay --fixture eviction 257 2 >"$out/verify.json"
  build/qwen4_agent_diagnostics "$MODEL" "$PLE" 2 1024 "$out/verify.json" \
      --closed --share-prefill --ram 256 --verify "$out/cold" >"$out/verify.jsonl"
  jq -es '
      [.[]|select(.kind=="turn")] as $t |
      (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and
      any(.[]; .kind=="verified" and .turns==24) and
      any(.[]; .kind=="eviction_stats" and .decisions>0 and .freed_bytes>0) and
      any(.[]; .kind=="cache_peak" and .retained_bytes<=268435456) and
      $t[7].cached==256 and $t[15].cached==256 and $t[23].cached==256' "$out/verify.jsonl" >/dev/null
  build/qwen4_agent_diagnostics "$MODEL" "$PLE" 2 1024 "$out/verify.json" \
      --closed --share-prefill --ram 256 --eviction lru >"$out/control.jsonl"
  jq -es '
      [.[]|select(.kind=="turn")] as $t |
      (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and
      ($t|length)==24 and $t[7].cached==0 and $t[15].cached==0 and $t[23].cached==0' "$out/control.jsonl" >/dev/null
  for run in verify control; do
    jq -c 'select(.kind=="turn")|[.turn,.session_id,.cached+.evaluated,.finish,.ids]' "$out/$run.jsonl" >"$out/$run.ids"
  done
  cmp "$out/verify.ids" "$out/control.ids"
  echo "Verified all 24 turns against cold inference and the LRU control"
  exit
fi
build/qwen4_agent_replay --fixture tools 320 2 >"$out/tools.json"
build/qwen4_agent_replay --fixture eviction-long 257 2 >"$out/scan.json"

run_eviction() {
  local mode=$1 policy=$2 slots=$3 fixture=$4 wave=$5
  local file="$out/$fixture-$policy-$wave"
  local cmd=("build/qwen4_agent_$mode" "$MODEL" "$PLE" "$slots" 1024 "$out/$fixture.json"
             --parking spare --closed --share-prefill --ram 2048 --eviction "$policy")
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$file.command"
  printf '%q ' "${cmd[@]}" >>"$file.command"
  "${cmd[@]}" >"$file.jsonl" 2>"$file.log" || { tail "$file.log" >&2; exit 1; }
  summarize_eviction "$file.jsonl" | jq -c --arg wave "$wave" '.+{wave:$wave}' | tee -a "$out/summary.jsonl"
  if [[ $mode == diagnostics ]]; then
    jq -c 'select(.kind=="turn")|[.turn,.session_id,.cached+.evaluated,.finish,.ids]' "$file.jsonl" >"$file.ids"
    cmp "$out/$fixture-lru-$wave.ids" "$file.ids"
  fi
}
for fixture in scan tools; do
  slots=2
  if [[ $fixture == tools ]]; then slots=4; fi
  for policy in "${policies[@]}"; do run_eviction diagnostics "$policy" "$slots" "$fixture" diag; done
done
if [[ ${1:-} == --diagnostics ]]; then exit; fi
for ((wave=0; wave<=${WAVES:-5}; ++wave)); do
  for ((i=0; i<${#policies[@]}; ++i)); do
    j=$i
    if ((wave%2)); then j=$((${#policies[@]}-1-i)); fi
    policy=${policies[j]}
    run_eviction replay "$policy" 2 scan "$wave"
    run_eviction replay "$policy" 4 tools "$wave"
  done
done
