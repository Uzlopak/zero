#!/bin/sh
# Compare mtmd to native, or compare two sets of native kernels and host code.
set -eu
control=mtmd
if [ "${1:-}" = --native-pair ]; then control=baseline; shift; fi
[ "$#" -eq 9 ] || {
  echo "usage: $0 NATIVE MTMD KERNELS MMPROJ MODEL IMAGE REFERENCE WIDTH HEIGHT" >&2
  echo "       [PIPELINE_BASELINE_BIN=OLD_NATIVE] $0 --native-pair NATIVE OLD_KERNELS NEW_KERNELS MMPROJ MODEL IMAGE REFERENCE WIDTH HEIGHT" >&2
  exit 2
}
native=$1 previous=$2 kernels=$3 mmproj=$4 model=$5 image=$6 reference=$7 width=$8 height=$9
samples=${PIPELINE_SAMPLES:-2}
mkdir -p build/qwen-vl
out=$(mktemp)
trap 'rm -f "$out"' EXIT HUP INT TERM
export GGML_SYCL_ENABLE_VMM=0
(
  flock 9
  for arm in ${PIPELINE_ORDER:-$control native native $control}; do
    case "$control/$arm" in
      */native) "$native" "$kernels" "$mmproj" "$model" "$image" "$reference" "$width" "$height" "$samples" > "$out" ;;
      baseline/baseline) "${PIPELINE_BASELINE_BIN:-$native}" "$previous" "$mmproj" "$model" "$image" "$reference" "$width" "$height" "$samples" > "$out" ;;
      mtmd/mtmd) "$previous" "$model" "$mmproj" "$image" "$reference" "$width" "$height" "$samples" > "$out" ;;
      *) echo "invalid arm" >&2; exit 2 ;;
    esac
    # Publish samples only after the harness checks the reference output.
    sed "s/^native,/$arm,/" "$out"
  done
) 9>build/qwen-vl/gpu.lock
