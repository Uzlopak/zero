#!/usr/bin/env bash
# Observe admission forecasts with real paging. This is a diagnostic run.
set -euo pipefail
if [[ $# == 3 && $1 == --compare ]]; then
  for name in first later cancel fork; do
    cmp "$2/$name.json" "$3/$name.json"
    jq -nce --arg name "$name" --slurpfile a "$2/$name.jsonl" --slurpfile b "$3/$name.jsonl" '
      def turns: [.[]|select(.kind=="turn")|[.turn,.session_id,.ids,.cached+.evaluated,.generated,.finish]];
      # Either concurrent branch can win the single cold prefill.
      def work: [.[]|select(.kind=="turn")|[.cached,.evaluated]] |
        if $name=="fork" then sort else . end;
      def memory: [.[]|select(.kind=="cache")|.paged_state_committed_bytes] |
        if length==1 then .[0] else error("incomplete cache report") end;
      if ($a[0]|del(.growth_window))!=($b[0]|del(.growth_window)) or ($a|turns)!=($b|turns) or ($a|work)!=($b|work) or
          ([$a[]|select(.kind=="turn" and .generated>0)] |
           length==0 or any(.[]; (.ids|length)!=.generated))
      then error("runtime or generated turns differ") else
        {fixture:$name,tokens:([$a[]|select(.kind=="turn")|.generated]|add),
         committed_before:($a|memory),committed_after:($b|memory)}
      end'
  done
  exit
fi
if (( $# )); then echo "usage: $0 [--compare BEFORE AFTER]" >&2; exit 2; fi
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
diag=build/qwen4_agent_diagnostics
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_diagnostics
mkdir -p build/multi-agent-cache/8
out=$(mktemp -d build/multi-agent-cache/8/shadow.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum "$diag" build/ze/attn*nvfp4.bin >"$out/hashes"

run_wave() {
  local name=$1 slots=$2
  shift 2
  local f="$out/$name.jsonl"
  local args=("$diag" "$MODEL" "$PLE" "$slots" 7680 "$out/$name.json" "$@")
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$f.command"
  printf '%q ' "${args[@]}" >>"$f.command"
  "${args[@]}" >"$f" 2>"$f.log" || { tail -20 "$f.log" >&2; exit 1; }
  jq -ces --arg name "$name" '
    if (.[0].runtime | .max_expert_cache_slots_per_layer==0 and
        has("expert_cache_file") and .expert_cache_file==null and .profiling==false)
       and .[0].kv=="nvfp4" and .[0].growth_window==32 and .[0].diagnostics then . else error("invalid control") end |
    [.[]|select(.kind=="turn")] as $t |
    [$t[]|select(.finish!="rejected")] as $live |
    (.[]|select(.kind=="level_zero")) as $ze |
    (.[]|select(.kind=="cache")) as $cache |
    if ([$live[].slot]|unique|length)==($live|length) and
       ([$live[].growth.peak]|add)==$ze.mapped_bytes and
       ([$live[].growth.committed]|add)+$ze.mapped_bytes-$ze.unmapped_bytes==$cache.paged_state_committed_bytes
       then . else error("slot observations disagree with physical mappings") end |
    if all($live[]; .growth!=null and .growth.failures==0 and
      .growth.step.predicted>=.growth.step.peak and .growth.window.predicted>=.growth.window.peak and
      .growth.admitted==.growth.window.predicted and .growth.consumed==.growth.peak and
      .growth.unused==(.growth.admitted-.growth.consumed))
      then . else error("missing observation, incorrect reservation or failed growth") end |
    if $name=="fork" then
      if ([$live[].growth.shared_rows]|sort)==[0,7282] and
         ([$live[].cached]|sort)==[0,7282] and all($live[]; .generated==4) then .
      else error("shared fork did not reuse the publication") end
    else
      $t[2] as $new |
      if ($t|length)==4 and $t[3].finish=="rejected" and
         all($t[:2][]; .generated==128 and .first_ms<$new.arrival_ms and .end_ms>$new.acquired_ms) and
         (if $name=="cancel" then $new.finish=="cancelled" and $new.generated==1 and $new.growth.unused>0
          else $new.finish=="length" and $new.generated==4 end)
      then . else error("two streams must be decoding when the long request arrives") end
    end |
    {fixture:$name,observations:[$live[]|{turn,generated,growth}],mapped_bytes:$ze.mapped_bytes,
     unmapped_bytes:$ze.unmapped_bytes,
     admission_ms:(if $name!="fork" then $t[2].acquired_ms-$t[2].ready_ms else null end),
     stream_p95_ms:(if $name!="fork" then [$t[:2][].inter_token_ms[]]|sort|.[(length*0.95|ceil)-1] else null end),
     turns_s:(.[]|select(.kind=="summary")|.turns_s)}' "$f"
}

# Leave the third slot free. Give the first two streams time to begin
# decoding and keep the original dependent over-context rejection.
for name in first later cancel; do
  n=7280
  if [[ $name == first ]]; then n=7281; fi
  "$diag" --fixture admission "$n" 3 |
    jq --arg name "$name" 'del(.turns[3]) | .turns[2].arrival_ms=2500 |
      if $name=="cancel" then .turns[2].cancel_after=1 else . end' >"$out/$name.json"
  run_wave "$name" 3
done
"$diag" --fixture cold-fork 7282 2 >"$out/fork.json"
run_wave fork 2 --share-prefill
