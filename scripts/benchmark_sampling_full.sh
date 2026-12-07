#!/usr/bin/env bash
# Use an immutable copy of this launcher while comparing recorded GPU graphs.
set -euo pipefail
if (($#!=2)); then echo 'usage: benchmark_sampling_full.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY' >&2; exit 2; fi
baseline=$(realpath "$1")
output=$2
[[ -x $baseline/build/zero && ! -e $output ]] || exit 2
mkdir -p "$output/candidate/build"
output=$(realpath "$output")
cp build/zero build/*.spv "$output/candidate/build/"
cp "${BASH_SOURCE[0]}" "$output/launcher.sh"
cp prompts/qa200.txt "$output/prompt.txt"
sha256sum "$baseline/build/zero" "$output/candidate/build/zero" > "$output/binaries.sha256"
sha256sum "$output/launcher.sh" "$output/prompt.txt" > "$output/provenance.sha256"
for path in /tmp/zero-gpu-benchmark.lock "/tmp/zero-arc140t-gpu-$UID.lock"; do
  exec {lock_fd}>>"$path"; flock -x "$lock_fd"
done
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
mtp=${ZERO_MTP_WEIGHTS:-$HOME/models/inkling-2-mini-dspark/mtp.safetensors}
for scenario in ordinary-p1 mtp-p1 ordinary-p09; do
  top_p=1
  options=(--no-speculative)
  adaptive=0
  if [[ $scenario == mtp-p1 ]]; then
    options=(--mtp "$mtp" --mtp-drafts 2 --mtp-verify-width 4); adaptive=1
  fi
  if [[ $scenario == ordinary-p09 ]]; then top_p=0.9; fi
  index=0
  for variant in baseline candidate candidate baseline; do
    frozen=$baseline
    if [[ $variant == candidate ]]; then frozen=$output/candidate; fi
    name=$scenario-$index-$variant
    bash scripts/benchmark_gpu_guard.sh "$name" "$output/$name.log" \
      bash -c 'input=$1; out=$2; frozen=$3; shift 3; cd "$frozen"; exec < "$input" > "$out"; exec "$@"' bash \
      "$output/prompt.txt" "$output/$name.txt" "$frozen" \
      env ZERO_MTP_ADAPTIVE="$adaptive" ZERO_MTP_HEAD_PROXY="$adaptive" ZERO_MTP_SHORT_DRAFTS=2 \
      ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 ZERO_Q8_HEAD_INT8=1 \
      ./build/zero --conversation --model "$model" --temp 0.7 --top-p "$top_p" --seed 42 \
      --predict 64 --no-prefill-fallback "${options[@]}"
    cmp "$output/$scenario-0-baseline.txt" "$output/$name.txt"
    tail -n 2 "$output/$name.log"
    index=$((index+1))
  done
done
