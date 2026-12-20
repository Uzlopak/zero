#!/bin/sh
# Balanced whole-tower wave; reference starts after patch output, native includes device input copy.
# Usage: BENCH REF KERNELS MMPROJ MODEL PREFIX RGB GRID_W GRID_H
set -eu
[ "$#" -eq 9 ] || { echo "usage: $0 BENCH REF KERNELS MMPROJ MODEL PREFIX RGB GRID_W GRID_H" >&2; exit 2; }
bench=$1 ref=$2 kernels=$3 mmproj=$4 model=$5 prefix=$6 rgb=$7 width=$8 height=$9
export GGML_SYCL_ENABLE_VMM=0
(
  flock 9
  for arm in ${TOWER_ORDER:-mtmd native native mtmd}; do
    if [ "$arm" = mtmd ]; then
      "$ref" "$model" "$mmproj" "$rgb" "$((width*32))" "$((height*32))" 2
    else
      "$bench" "$kernels" "$mmproj" "$model" "$prefix" "$width" "$height" 2 reuse
    fi
  done
) 9>build/qwen-vl/gpu.lock
