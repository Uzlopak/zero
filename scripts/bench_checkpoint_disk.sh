#!/usr/bin/env bash
# Cold, local, evicted, and process-restart restores on the same serialized GPU trace.
set -euo pipefail
umask 077
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_diagnostics qwen4_spill_bench
mkdir -p build/multi-agent-cache/10
out=$(mktemp -d build/multi-agent-cache/10/disk.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
sha256sum build/{qwen4_agent_diagnostics,qwen4_spill_bench} >"$out/hashes"
bin=build/qwen4_agent_diagnostics
"$bin" --fixture eviction 257 2 | jq '.turns |= .[:8]' >"$out/trace.json"

for trial in ram spill restart; do
  options=(--disk "$out/cache")
  if [[ $trial == ram ]]; then options=(--eviction lru); fi
  cmd=("$bin" "$MODEL" "$PLE" 2 1024 "$out/trace.json" --ram 160 --closed "${options[@]}")
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$out/$trial.command"
  printf '%q ' "${cmd[@]}" >>"$out/$trial.command"
  file="$out/$trial.jsonl"
  "${cmd[@]}" >"$file" 2>"$out/$trial.log" || { tail "$out/$trial.log" >&2; exit 1; }
  jq -ces --arg name "$trial" '
    [.[]|select(.kind=="turn")] as $t |
    (.[]|select(.kind=="checkpoints")) as $c |
    (.[]|select(.kind=="runtime")) as $r |
    if ($r.runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and
       $r.kv=="nvfp4" and $r.ram_mib==160 and $r.slots==2 and $r.diagnostics and
       $r.disk==($name!="ram") and ($t|length)==8 and all($t[];(.ids|length)==1) and
       $t[1].source=="local" and $t[1].cached==256 and
       (if $name=="restart" then $t[0].source=="disk" and $c.disk_written_bytes==0
        else $t[0].cached==0 end) and
       (if $name=="ram" then $t[7].cached==0 else $t[7].source=="disk" and
          $t[7].cached==256 and $c.disk_read_bytes>0 end) and
       ($name!="spill" or $c.disk_written_bytes>0)
    then {trial:$name,first_ms:($t[0].first_ms-$t[0].arrival_ms),local_ms:($t[1].first_ms-$t[1].arrival_ms),
          return_ms:($t[7].first_ms-$t[7].arrival_ms),return_source:$t[7].source,
          evaluated:([$t[].evaluated]|add),queue_wait_ms:([$t[]|.disk_wait_ms//0]|add),
          flush_ms:([.[]|select(.kind=="disk_flush").elapsed_ms][0]//0),
          read_bytes:$c.disk_read_bytes,written_bytes:$c.disk_written_bytes}
    else error("disk replay failed to exercise expected restore sources") end' "$file" | tee -a "$out/summary.jsonl"
  jq -c 'select(.kind=="turn")|[.turn,.session_id,.cached+.evaluated,.finish,.ids]' "$file" >"$out/$trial.ids"
  cmp "$out/ram.ids" "$out/$trial.ids"
done
# Use actual serialized GPU snapshots to measure pending lookup and backpressure separately.
build/qwen4_spill_bench "$out/cache" "$out" | tee -a "$out/summary.jsonl"
