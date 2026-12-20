#!/bin/sh
# Same tower, weights and fixture; compare two attention kernels in a locked wave.
set -eu
[ "$#" -eq 7 ] || { echo "usage: $0 BENCH KERNELS MMPROJ MODEL PREFIX WIDTH HEIGHT" >&2; exit 2; }
bench=$1 kernels=$2 mmproj=$3 model=$4 prefix=$5 width=$6 height=$7
out=$(mktemp)
trap 'rm -f "$out"' EXIT HUP INT TERM
(
  flock 9
  for arm in ${TOWER_ORDER:-nr128 qslm qslm nr128}; do
    case "$arm" in
      nr128) kernel=vl_attention_interleaved_nr128 ;;
      qslm) kernel=vl_attention_interleaved_qslm ;;
      *) echo "invalid arm" >&2; exit 2 ;;
    esac
    TOWER_ATTENTION_KERNEL=$kernel TOWER_COPY_TIMING=1 "$bench" "$kernels" "$mmproj" "$model" "$prefix" "$width" "$height" 3 reuse > "$out"
    sed "s/^/$arm,/" "$out"
  done
) 9>build/qwen-vl/gpu.lock
