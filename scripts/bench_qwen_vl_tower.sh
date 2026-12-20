#!/bin/sh
# Run one balanced, unprofiled wave under the shared GPU lock.
# Usage: bench_qwen_vl_tower.sh BENCH KERNELS MMPROJ MODEL PREFIX WIDTH HEIGHT SAMPLES
set -eu
[ "$#" -eq 8 ] || { echo "usage: $0 BENCH KERNELS MMPROJ MODEL PREFIX WIDTH HEIGHT SAMPLES" >&2; exit 2; }
bench=$1 kernels=$2 mmproj=$3 model=$4 prefix=$5 width=$6 height=$7 samples=$8
lock=build/qwen-vl/gpu.lock
(
  flock 9
  for mode in fresh reuse reuse fresh; do
    "$bench" "$kernels" "$mmproj" "$model" "$prefix" "$width" "$height" "$samples" "$mode"
  done
) 9>"$lock"
