#!/bin/sh
# Same tower and fixture, differing only in scratch allocation size.
set -eu
[ "$#" -eq 8 ] || { echo "usage: $0 LARGE SMALL KERNELS MMPROJ MODEL PREFIX WIDTH HEIGHT" >&2; exit 2; }
large=$1 small=$2 kernels=$3 mmproj=$4 model=$5 prefix=$6 width=$7 height=$8
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT HUP INT TERM
(
  flock 9
  for arm in ${TOWER_ORDER:-large small small large}; do
    if [ "$arm" = large ]; then bench=$large; else bench=$small; fi
    "$bench" "$kernels" "$mmproj" "$model" "$prefix" "$width" "$height" 2 reuse > "$tmp"
    sed "s/^/$arm,/" "$tmp"
  done
) 9>build/qwen-vl/gpu.lock
