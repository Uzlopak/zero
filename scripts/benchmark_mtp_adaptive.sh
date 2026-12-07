#!/usr/bin/env bash
# Frozen, alternating process pairs; run from the repository root after gates.
set -euo pipefail
if (($#!=2)); then echo 'usage: benchmark_mtp_adaptive.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY' >&2; exit 2; fi
baseline=$(realpath "$1")
proxy=${ZERO_MTP_BENCH_PROXY:-0}
short_drafts=${ZERO_MTP_BENCH_SHORT:-3}
draft_limit=${ZERO_MTP_BENCH_DRAFTS:-7}
focused=${ZERO_MTP_BENCH_FOCUSED:-0}
[[ $proxy == 0 || $proxy == 1 ]] || exit 2
[[ $short_drafts == 2 || $short_drafts == 3 ]] || exit 2
[[ $draft_limit =~ ^[1-7]$ && ( $focused == 0 || $focused == 1 ) ]] || exit 2
output=$2
[[ -x $baseline/build/zero && ! -e $output ]] || exit 2
mkdir -p "$output/candidate/build"
output=$(realpath "$output")
cp build/zero build/*.spv "$output/candidate/build/"
sha256sum "$baseline/build/zero" "$output/candidate/build/zero" > "$output/binaries.sha256"
for path in /tmp/zero-gpu-benchmark.lock "/tmp/zero-arc140t-gpu-$UID.lock"; do
  exec {lock_fd}>>"$path"; flock -x "$lock_fd"
done
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
mtp=${ZERO_MTP_WEIGHTS:-$HOME/models/inkling-2-mini-dspark/mtp.safetensors}
IFS= read -r -d '' prompt < prompts/qa200.txt || [[ -n $prompt ]]
for temperature in 0 0.7; do
  index=0
  modes=(ordinary best baseline adaptive adaptive baseline)
  if [[ $focused == 1 ]]; then modes=(ordinary best adaptive adaptive best); fi
  for mode in "${modes[@]}"; do
    frozen=$baseline
    adaptive=0
    head_proxy=0
    options=(--no-speculative)
    if [[ $mode != ordinary ]]; then options=(--mtp "$mtp" --mtp-drafts 7); fi
    if [[ $mode == best ]]; then options=(--mtp "$mtp" --mtp-drafts 2 --mtp-verify-width 4); fi
    if [[ $mode == adaptive ]]; then
      adaptive=1; head_proxy=$proxy; frozen=$output/candidate
      options=(--mtp "$mtp" --mtp-drafts "$draft_limit")
      if ((draft_limit<=3)); then options+=(--mtp-verify-width 4); fi
    fi
    name=t$temperature-$index-$mode
    args=(--model "$model" --predict 64 --no-prefill-fallback)
    if [[ $temperature == 0 ]]; then args+=(--prompt "$prompt" --trace-token-ids);
    else args+=(--conversation --temp "$temperature" --top-p 1 --seed 42); fi
    bash scripts/benchmark_gpu_guard.sh "$name" "$output/$name.log" \
      bash -c 'input=$1; out=$2; frozen=$3; shift 3; cd "$frozen"; exec < "$input" > "$out"; exec "$@"' bash \
      "$PWD/prompts/qa200.txt" "$output/$name.txt" "$frozen" \
      env ZERO_MTP_ADAPTIVE="$adaptive" ZERO_MTP_HEAD_PROXY="$head_proxy" ZERO_MTP_SHORT_DRAFTS="$short_drafts" ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 ZERO_Q8_HEAD_INT8=1 \
      ./build/zero "${args[@]}" "${options[@]}"
    if [[ $temperature == 0 ]]; then
      sed -n 's/^token_id=//p' "$output/$name.log" > "$output/$name.ids"
      [[ $(wc -l < "$output/$name.ids") == 64 ]]
      cmp "$output/t0-0-ordinary.ids" "$output/$name.ids"
    fi
    tail -n 2 "$output/$name.log"
    index=$((index+1))
  done
done
