#!/bin/bash
# Compile isolated OpenCL experiments. Never replace the installed Xe modules.
set -euo pipefail
cd "$(dirname "$0")/.."
cmake --build build --parallel 4 --target qsa_selection_bench
out=build/qsa-selection
mkdir -p "$out" build/qwen-vl
exec 9>build/qwen-vl/gpu.lock
flock 9
for variant in control scan replicate both; do
  flags=-cl-intel-greater-than-4GB-buffer-required
  case "$variant" in
    scan) flags+=" -DQSA_PARALLEL_RANK" ;;
    replicate) flags+=" -DQSA_REPLICATE" ;;
    both) flags+=" -DQSA_PARALLEL_RANK -DQSA_REPLICATE" ;;
  esac
  dir="$out/$variant"
  mkdir -p "$dir"
  ocloc compile -device arl-h -file shaders/qwen4/attn/qsa_select.cl -options "$flags" -out_dir "$dir"
  cp "$dir/qsa_select_arl.bin" "$dir/qsa_select.bin"
  for module in "$PWD"/build/ze/*.bin; do
    if [[ ${module##*/} != qsa_select.bin ]]; then ln -sfn "$module" "$dir/"; fi
  done
  ./build/qsa_selection_bench build/ze "$dir" > "$out/$variant.csv"
  echo "$out/$variant.csv"
done
