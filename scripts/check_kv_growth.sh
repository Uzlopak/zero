#!/usr/bin/env bash
# Cold logit comparisons around the 2 MiB / 288-byte NVFP4 page crossing.
set -euo pipefail
: "${MODEL:?Set MODEL to the Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/7
out=$(mktemp -d build/multi-agent-cache/7/verify.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum build/qwen4_agent_{diagnostics,replay} build/ze/attn*nvfp4.bin >"$out/hashes"
for n in 7281 7282 7283; do
  build/qwen4_agent_replay --fixture cold-fork "$n" 2 >"$out/$n.json"
  command=(build/qwen4_agent_diagnostics "$MODEL" "$PLE" 2 8192 "$out/$n.json" --share-prefill --verify "$out/$n")
  printf '%q ' "${command[@]}" >"$out/$n.command"
  "${command[@]}" >"$out/$n.jsonl" 2>"$out/$n.log" || { tail -20 "$out/$n.log" >&2; exit 1; }
  jq -ces --argjson n "$n" '
    [ .[] | select(.kind=="turn") ] as $turns |
    if (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and
       ([$turns[].cached]|sort)==[0,$n] and ([$turns[].evaluated]|sort)==[16,$n+16] and
       all($turns[]; .generated==4 and .finish=="length") and
       any(.[]; .kind=="verified" and .turns==2)
    then {prefix:$n,verified:2,restore_bytes:([$turns[].restore_bytes]|add)}
    else error("invalid cold-fork comparison") end' "$out/$n.jsonl"
  sha256sum "$out/$n.json" "$out/$n/logits.f32" >>"$out/hashes"
done
