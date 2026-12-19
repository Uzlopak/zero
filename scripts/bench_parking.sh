#!/usr/bin/env bash
# Compare conversation parking with identical full histories, through tool waits and eviction.
set -euo pipefail

summarize_parking() {
  jq -ces '
    def median: sort | (.[(length-1)/2|floor] + .[length/2|floor])/2;
    def record($k): [.[]|select(.kind==$k)] | if length==1 then .[0] else error("missing or duplicate "+$k) end;
    record("runtime") as $r | record("summary") as $s |
    [.[]|select(.kind=="turn")] as $t |
    [$t[10:][]|select(.first_ms!=null)|.first_ms-.arrival_ms] as $ttft |
    if ($r.runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and $r.kv=="nvfp4" and $r.closed and
        ($r.slots==2 or $r.slots==4) and $r.context==1024 and $r.ram_mib==2048 and
        ($t|length)==$s.completed and ($s.completed==40 or $s.completed==20) and
        ($t|map(.session_id)|unique|length)==10 and
        all($t[10:][]; . as $row | $row.arrival_ms >= $t[$row.turn-10].end_ms and
          $row.session_id==$t[$row.turn-10].session_id) and ($ttft|length)>0 then .
    else error("inconsistent configuration, dependent arrivals or incomplete replay") end |
    {policy:record("parking").policy,slots:$r.slots,diagnostic:$r.diagnostics,
     workload:(if $s.completed==40 then "tools" else "parking" end),
     workflow_ms:$s.workflow_ms,turns_s:$s.turns_s,slowest:$s.slowest_agent,
     slowest_ms:([.[]|select(.kind=="agent")|.request_ms]|max),
     ttft_samples:($ttft|length),return_median_ms:($ttft|median),return_max_ms:($ttft|max),
     hits:([$t[10:][]|select(.cached>0)]|length),evaluated:([$t[].evaluated]|add)} +
    (if $r.diagnostics then
       record("cache_peak").retained_bytes as $peak |
       if ($ttft|length)==($s.completed-10) and $peak<=($r.ram_mib*1048576) and
          $peak>=record("cache").pool_realized_bytes and all($t[]; .acquired_ms!=null and (.ids|length)==.generated)
       then {attempts:([$t[].park_attempts]|add),evictions:record("checkpoints").evictions,
          peak_bytes:$peak,replayed:([$t[10:][].replayed]|add),
          occupancy:(([$t[]|.end_ms-.acquired_ms]|add)/($s.workflow_ms*$r.slots))}
       else error("missing diagnostic counters or invalid retained bytes") end
     else {} end)' "$1"
}

if [[ ${1:-} == --summarize ]]; then
  shift
  for f in "$@"; do summarize_parking "$f"; done
  exit
fi
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/9
out=$(mktemp -d build/multi-agent-cache/9/parking.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
sha256sum build/qwen4_agent_{diagnostics,replay} >"$out/hashes"
build/qwen4_agent_replay --fixture tools 320 2 >"$out/tools.json"
build/qwen4_agent_replay --fixture parking 192 2 >"$out/parking.json"

# Check the backend default without a policy override. A is displaced
# by C, then returns on B's slot. Reuse the same UUID
# for an alternate suffix and again after rewriting the entire prefix.
jq '.turns as $t | .turns=[$t[0],$t[1],$t[2],($t[10]|.after=2),
    ($t[10]|.tokens[192]=12345|.after=3|.seed=97),($t[10]|.tokens[0]=555|.after=4)]' \
    "$out/parking.json" >"$out/verify.json"
build/qwen4_agent_diagnostics "$MODEL" "$PLE" 2 1024 "$out/verify.json" \
    --verify "$out/cold" >"$out/verify.jsonl"
jq -es '
  [.[]|select(.kind=="turn")] as $t |
  (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
    and .expert_cache_file==null and .profiling==false) and
  any(.[]; .kind=="verified" and .turns==6) and
  $t[0].park_attempts==0 and $t[2].park_attempts==1 and
  $t[0].slot!=$t[3].slot and $t[3].source=="shared" and $t[3].cached==192 and
  $t[4].cached==192 and $t[5].cached==0' "$out/verify.jsonl" >/dev/null
if [[ ${1:-} == --verify ]]; then exit; fi

run_parking() {
  local mode=$1 policy=$2 slots=$3 workload=$4 wave=$5
  local file="$out/$workload-$policy-$slots-$wave"
  local cmd=("build/qwen4_agent_$mode" "$MODEL" "$PLE" "$slots" 1024 "$out/$workload.json"
             --parking "$policy" --closed --share-prefill --eviction lru)
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$file.command"
  printf '%q ' "${cmd[@]}" >>"$file.command"
  "${cmd[@]}" >"$file.jsonl" 2>"$file.log" || { tail "$file.log" >&2; exit 1; }
  summarize_parking "$file.jsonl" | jq -c --arg wave "$wave" '.+{wave:$wave}' | tee -a "$out/summary.jsonl"
  if [[ $mode == diagnostics ]]; then
    jq -c 'select(.kind=="turn")|[.turn,.session_id,.cached+.evaluated,.finish,.ids]' "$file.jsonl" >"$file.ids"
    cmp "$out/$workload-off-$slots-$wave.ids" "$file.ids"
  fi
}
for slots in 2 4; do
  for workload in tools parking; do
    for policy in off eager displace spare; do run_parking diagnostics "$policy" "$slots" "$workload" diag; done
    for ((wave=0; wave<=${WAVES:-5}; ++wave)); do
      policies=(off eager displace spare)
      if ((wave%2)); then policies=(spare displace eager off); fi
      for policy in "${policies[@]}"; do run_parking replay "$policy" "$slots" "$workload" "$wave"; done
    done
  done
done
