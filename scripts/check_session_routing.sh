#!/usr/bin/env bash
# Two identical live prefixes, a return to the newer one and a rewritten history.
set -euo pipefail
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
diag=build/qwen4_agent_diagnostics
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/9
out=$(mktemp -d build/multi-agent-cache/9/session.XXXXXXXX)
echo "Results in $out"
# Limit each seed to one output so its live state ends exactly at the prompt.
"$diag" --fixture route 320 2 | jq -e '
  .turns[0] as $a |
  .turns[1].session_id as $id |
  ($a | .session_id=$id) as $b |
  .turns=[$a,$b,($b | .parent=1 | .tokens+= [range(3100;3116)]),
                 ($b | .parent=2 | .tokens[0]=51)]' >"$out/trace.json"
"$diag" "$MODEL" "$PLE" 2 512 "$out/trace.json" --verify "$out/cold" --split-seeds >"$out/check.jsonl"
jq -es '
  [.[]|select(.kind=="turn")] as $t |
  if (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
      and .expert_cache_file==null and .profiling==false) and .[0].kv=="nvfp4" and
      any(.[]; .kind=="verified" and .turns==4) and ($t|length)==4 and
      $t[0].slot!=$t[1].slot and $t[2].slot==$t[1].slot and $t[2].cached==320 and
      $t[3].slot==$t[0].slot and $t[3].cached==0
  then $t|map({turn,slot,cached,evaluated}) else error("session routing or verification failed") end
' "$out/check.jsonl"
