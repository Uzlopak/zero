#!/usr/bin/env bash
# Compare two builds of the in-process HTTP replay, with the same mtmd and GPU kernels.
set -euo pipefail
umask 077
: "${MODEL:?Set MODEL}" "${PLE:?Set PLE}" "${MMPROJ:?Set MMPROJ}"
base=${1:?Pass a directory with the baseline replay and diagnostic executables}
mode=${2:---timed}
case "$mode" in --verify|--timed) ;; *) echo "Use --verify or --timed" >&2; exit 2 ;; esac
export ZERO_KERNELS="$PWD/build/ze"
mkdir -p build/multi-agent-cache/11
out=$(mktemp -d build/multi-agent-cache/11/vision.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
sha256sum "$base"/qwen4_agent_{diagnostics,replay} build/qwen4_agent_{diagnostics,replay} >"$out/hashes"
# Identical prompts need a new selection. Only a longer transcript can
# use the same-slot visual backup.
build/qwen4_agent_replay --fixture vision 32 2 | jq '
  .turns as $t | .turns=[$t[0],$t[1],($t[1]|.after=1|.messages+=[
    {"role":"assistant","content":"Red."},{"role":"user","content":"What color again?"}]),
    ($t[2]|.after=2),($t[3]|.after=3),($t[4]|.after=4),($t[5]|.after=5),($t[6]|.after=6)]' >"$out/check.json"
# Start an independent text prompt alongside the final two-image request.
jq '.turns as $t | .turns+=[($t[5]|.after=7|.max_tokens=16),
  ($t[7]|.after=7|.session_id="80df7b09-32b9-4efe-a000-000000000002"|.max_tokens=32|
  .messages=[{"role":"user","content":((" a" * 320)+" Count from 1 to 100 in words.")}])]' \
  "$out/check.json" >"$out/mixed.json"

run_vision_cache() {
  local name=$1 dir=$2 file="$out/$1"
  local cmd=("$dir/qwen4_agent_replay" "$MODEL" "$PLE" 2 512 "$out/mixed.json" --mmproj "$MMPROJ")
  if [[ $mode == --verify ]]; then
    cmd=("$dir/qwen4_agent_diagnostics" "$MODEL" "$PLE" 2 512 "$out/check.json" --mmproj "$MMPROJ" --verify "$file.cold")
  fi
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$file.command"
  if [[ -v GGML_SYCL_ENABLE_VMM ]]; then printf 'GGML_SYCL_ENABLE_VMM=%q ' "$GGML_SYCL_ENABLE_VMM" >>"$file.command"; fi
  printf '%q ' "${cmd[@]}" >>"$file.command"
  "${cmd[@]}" >"$file.jsonl" 2>"$file.log" || { tail "$file.log" >&2; return 1; }
  jq -es 'any(.[];.kind=="runtime" and .kv=="f32" and .slots==2 and .context==512 and
    (.runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file") and
     .expert_cache_file==null and .profiling==false)) and
    ([.[]|select(.kind=="turn")] | .[0].cached==0 and .[1].cached==0 and
    .[2].cached==.[0].evaluated and .[2].cached>0 and all(.[3:8][];.cached==0))' "$file.jsonl" >/dev/null
  if [[ $mode == --verify ]]; then
    jq -es 'any(.[];.kind=="verified" and .turns==8) and
      ([.[]|select(.kind=="placeholder_control" and .cached==0)]|length)==7' "$file.jsonl" >/dev/null
    jq -c 'select(.kind=="turn")|[.turn,.ids,.cached,.evaluated,.finish]' "$file.jsonl" >"$file.ids"
  else
    jq -ces --arg name "$name" '
      def ttft: .first_ms-.arrival_ms;
      [.[]|select(.kind=="turn")] as $t | $t[9] as $text |
      if ($t|length)!=10 or any($t[]; .first_ms==null) or $text.generated<2 or
         $text.arrival_ms >= $t[8].end_ms or $t[8].arrival_ms >= $text.end_ms
      then error("missing visible token or concurrent request") else
      {trial:$name,initial_ms:($t[0]|ttft),hit_ms:($t[1]|ttft),followup_ms:($t[2]|ttft),
       fresh_ms:($t[3]|ttft),text_evaluated:$text.evaluated,text_generated:$text.generated,
       text_pp:($text.evaluated*1000/($text|ttft)),
       text_tg:(($text.generated-1)*1000/($text.end_ms-$text.first_ms))} end' "$file.jsonl" | tee -a "$out/summary.jsonl"
  fi
}

if [[ $mode == --verify ]]; then
  run_vision_cache before "$base"
  run_vision_cache after build
  cmp "$out"/{before,after}.ids
  cmp "$out"/{before,after}.cold/logits.f32
  echo "Matched all emitted IDs, cached boundaries, finish reasons and logit bits"
else
  run_vision_cache before1 "$base"
  run_vision_cache after1 build
  run_vision_cache after2 build
  run_vision_cache before2 "$base"
fi
