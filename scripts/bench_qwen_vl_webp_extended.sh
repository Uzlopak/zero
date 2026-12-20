#!/usr/bin/env bash
set -euo pipefail
if (( $# != 5 )); then
  echo "usage: $0 REFERENCE NATIVE BARE_VP8L EXTENDED_WEBP OUTPUT_DIR" >&2
  exit 2
fi
reference=$1
native=$2
bare=$3
extended=$4
out=$5
mkdir -p "$out"
sha256sum "$bare" "$extended" > "$out/input.sha256"
reps=${ZERO_VL_DECODE_REPS:-7}
[[ "$reps" =~ ^[0-9]+$ ]] && (( reps > 0 && reps <= 10000 ))
for state in fresh reuse; do
  extra=()
  if [[ "$state" == fresh ]]; then extra+=(--fresh); fi
  for wave in 0 1 2 3 4 5; do
    if (( wave % 2 == 0 )); then modes=(reference native); else modes=(native reference); fi
    for mode in "${modes[@]}"; do
      if [[ "$mode" == reference ]]; then binary=$reference; input=$bare; else binary=$native; input=$extended; fi
      taskset -c 3 "$binary" "$input" "$reps" "$out/$mode.rgb" "${extra[@]}" > "$out/$state-$mode-$wave.csv" 2> "$out/$state-$mode-$wave.log"
    done
    cmp "$out/reference.rgb" "$out/native.rgb"
  done
done
sha256sum "$out/reference.rgb" > "$out/rgb.sha256"
