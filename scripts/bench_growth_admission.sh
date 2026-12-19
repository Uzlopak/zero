#!/usr/bin/env bash
# Compare the same two live decoders and third arrival in both run orders.
set -euo pipefail
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/8
out=$(mktemp -d build/multi-agent-cache/8/admission.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum build/qwen4_agent_{replay,diagnostics} build/ze/attn*nvfp4.bin >"$out/hashes"
# At 7280 prompt tokens the second append crosses the final KV page.
build/qwen4_agent_replay --fixture admission 7280 3 |
  jq 'del(.turns[3]) | .turns[2].arrival_ms=2500' >"$out/arrival.json"

wave() {
  local mode=$1 horizon=$2 name=$3
  local f="$out/$name-$horizon.jsonl"
  # Keep the original scheduler so this comparison isolates reservations.
  local cmd=("build/qwen4_agent_$mode" "$MODEL" "$PLE" 3 7680 "$out/arrival.json"
             --growth-window "$horizon" --adaptive-prefill 0)
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$f.command"
  printf '%q ' "${cmd[@]}" >>"$f.command"
  "${cmd[@]}" >"$f" 2>"$f.log" || { tail -20 "$f.log" >&2; exit 1; }
  jq -ces --argjson h "$horizon" --arg name "$name" '
    if (.[0].runtime | .max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and .[0].growth_window==$h
        and .[0].kv=="nvfp4" and .[0].diagnostics==($name=="inspect") then .
    else error("invalid control") end |
    [.[]|select(.kind=="turn")] as $t |
    $t[2] as $new |
    if ($t|length)==4 and $t[3].finish=="rejected" and $new.generated==4 and $new.evaluated==7280
        and all($t[:2][]; .generated==128 and .first_ms<$new.arrival_ms and .end_ms>$new.acquired_ms)
    then . else error("work or overlap changed") end |
    {run:$name,window:$h,admission_ms:($new.acquired_ms-$new.ready_ms),
     turns_s:(.[]|select(.kind=="summary" and .generated==260 and .completed==3)|.turns_s)} +
    (if $name=="inspect" then
       if all($t[:3][]; .growth.failures==0 and .growth.step.peak<=.growth.step.predicted and
            .growth.window.peak<=.growth.window.predicted and
            .growth.consumed==(if $h==0 then 0 else .growth.peak end)) and
          $new.growth.admitted==(if $h==0 then 0 elif $h==1 then $new.growth.step.predicted
                               else $new.growth.window.predicted end) and
          $new.growth.step.predicted<$new.growth.window.predicted
       then ([$t[:2][].inter_token_ms[]]|sort) as $gaps |
         if ($gaps|length)!=254 then error("incomplete stream intervals") else
           {stream_p95_ms:$gaps[241],stream_median_ms:(($gaps[126]+$gaps[127])/2),
            stream_renewals:[$t[:2][].growth.renewals],
            arrival:$new.growth,unused:([$t[:3][].growth.unused]|add)}
         end
       else error("failed or unprotected growth") end
     else {} end)' "$f" | tee -a "$out/summary.jsonl"
}
for h in 0 1 32; do wave replay "$h" forward; done
for h in 32 1 0; do wave replay "$h" reverse; done
for h in 0 1 32; do
  wave diagnostics "$h" inspect
  jq -se '[.[]|select(.kind=="turn")|[.ids,.finish,.evaluated,.cached]]' "$out/inspect-$h.jsonl" >"$out/$h.outputs"
  cmp "$out/0.outputs" "$out/$h.outputs"
done
jq -cs 'map(select(.run!="inspect")) | group_by(.window)[] |
  if length!=2 then error("incomplete timing pair") else
    {window:.[0].window,mean_admission_ms:([.[].admission_ms]|add/2),mean_turns_s:([.[].turns_s]|add/2)}
  end' "$out/summary.jsonl"
