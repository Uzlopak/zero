#!/usr/bin/env bash
# Fresh resident model per shape. A rejected allocation is a result, never a request to stream.
set -euo pipefail
if (( $# < 2 )); then
  echo "usage: $0 BUILD OUTPUT [PREFIX ...]" >&2
  exit 2
fi
: "${MODEL:?Set MODEL to the Qwen4 GGUF}" "${PLE:?Set PLE to its engram file}"
diag=$1/qwen4_agent_diagnostics
if [[ -d $1/ze ]]; then export ZERO_KERNELS=$1/ze; fi
out=$2
shift 2
if (( $# == 0 )); then
  set -- 7 8 9 255 256 257 1023 1024 1025 4096 7281 7282 7283 8191 8192 8193 16384 40000
fi
mkdir -p "$out"
run=$(mktemp -d "$out/sweep.XXXXXXXX")
echo "$run"
sha256sum "$diag" > "$run/hashes"
for prefix in "$@"; do
  [[ $prefix =~ ^[1-9][0-9]{0,5}$ ]] || { echo "invalid prefix $prefix" >&2; exit 2; }
  context=$((prefix+20))
  for slots in 2 4 8; do
    file="$run/$prefix-$slots"
    "$diag" --fixture fork "$prefix" "$slots" > "$file.json"
    sha256sum "$file.json" >> "$run/hashes"
    command=("$diag" "$MODEL" "$PLE" "$slots" "$context" "$file.json")
    printf '%q ' "${command[@]}" > "$file.command"
    printf '\n' >> "$file.command"
    grep -E '^(MemAvailable|GPUReclaim|SwapFree):' /proc/meminfo > "$file.memory"
    echo "$(date -u +%T) prefix=$prefix slots=$slots"
    if ! "${command[@]}" > "$file.jsonl" 2> "$file.log"; then
      if ! grep -Eq 'not enough memory (to grow a paged buffer|for another sequence)|Qwen4 needs about .* GiB of free memory' "$file.log"; then
        cat "$file.log" >&2
        exit 1
      fi
      jq -cn --argjson p "$prefix" --argjson n "$slots" --rawfile why "$file.log" \
        '{prefix:$p,slots:$n,status:"capacity",reason:$why}' | tee -a "$run/results.jsonl"
      continue
    fi
    jq -ces --argjson p "$prefix" --argjson n "$slots" '
      def record($k): map(select(.kind==$k)) | if length==1 then .[0] else error($k) end;
      record("runtime") as $r | record("summary") as $s | record("cache") as $c |
      record("level_zero") as $z | record("checkpoints") as $m |
      map(select(.kind=="turn")) as $t |
      if $r.slots!=$n or $r.context!=($p+20) or $r.kv!="nvfp4" or $r.ram_mib!=2048 or
         $r.diagnostics!=true or $r.runtime.profiling!=false or $r.runtime.max_expert_cache_slots_per_layer!=0 or
         ($r.runtime|has("expert_cache_file")|not) or $r.runtime.expert_cache_file!=null or
         $s.completed!=($n+1) or ($t|length)!=($n+1) or $t[0].cached!=0 or
         any($t[]; .cached+.evaluated!=($p+16) or .generated!=(.ids|length) or
           (.turn>0 and (.parent_match!=$p or .cached>$p))) or
         $z.peak_bytes!=($z.host_at_peak+$z.device_at_peak) or
         $c.paged_state_committed_bytes>$c.paged_state_reserved_bytes
      then error("invalid sweep result") else
        {prefix:$p,slots:$n,status:"ok",active:($t[1:]|map(.slot)|unique|length),
         cached:($t[1:]|map(.cached)),evaluated:($t|map(.evaluated)|add),
         replayed:($t|map(.replayed)|add),restore_bytes:($t|map(.restore_bytes)|add),
         evictions:$m.evictions,peak_bytes:$z.peak_bytes,host_bytes:$z.host_at_peak,device_bytes:$z.device_at_peak,
         maps:$z.maps,state_bytes:$c.paged_state_committed_bytes,unique_bytes:$c.unique_host_bytes,
         workflow_ms:$s.workflow_ms}
      end' "$file.jsonl" | tee -a "$run/results.jsonl"
    # The parent and first two children have identical inputs at every fan-out.
    jq -c 'select(.kind=="turn" and .turn<=2) | [.turn,.ids,.finish]' "$file.jsonl" > "$file.ids"
    if [[ $slots != 2 && -f $run/$prefix-2.ids ]]; then
      cmp "$run/$prefix-2.ids" "$file.ids"
    fi
  done
done
