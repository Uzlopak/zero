#!/usr/bin/env bash
set -euo pipefail
if (( $# < 4 )); then
  echo "usage: $0 REFERENCE NATIVE OUTPUT_DIR IMAGE..." >&2
  exit 2
fi
reference=$1
native=$2
out=$3
shift 3
mkdir -p "$out"
extra=()
if [[ ${ZERO_VL_DECODE_FRESH:-0} == 1 ]]; then extra+=(--fresh); fi
if [[ ${ZERO_VL_DECODE_REJECT:-0} == 1 ]]; then extra+=(--reject); fi
reverse=${ZERO_VL_DECODE_REVERSE:-0}
[[ "$reverse" == 0 || "$reverse" == 1 ]]
reps=${ZERO_VL_DECODE_REPS:-31}
[[ "$reps" =~ ^[0-9]+$ ]] && (( reps > 0 && reps <= 10000 ))
index=0
for fixture in "$@"; do
  case_dir="$out/$index"
  mkdir -p "$case_dir"
  printf '%s\n' "$fixture" > "$case_dir/fixture.txt"
  sha256sum "$fixture" > "$case_dir/fixture.sha256"
  for wave in 0 1 2 3 4; do
    if (( (wave + reverse) % 2 == 0 )); then modes=(reference native); else modes=(native reference); fi
    for mode in "${modes[@]}"; do
      if [[ "$mode" == reference ]]; then binary=$reference; else binary=$native; fi
      taskset -c 3 "$binary" "$fixture" "$reps" "$case_dir/$mode.rgb" "${extra[@]}" > "$case_dir/$mode-$wave.csv" 2> "$case_dir/$mode-$wave.log"
    done
    cmp "$case_dir/reference.rgb" "$case_dir/native.rgb"
  done
  sha256sum "$case_dir/reference.rgb" > "$case_dir/rgb.sha256"
  index=$((index + 1))
done
