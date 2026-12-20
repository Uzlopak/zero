#!/usr/bin/env bash
set -euo pipefail
if (( $# != 5 )); then
  echo "usage: $0 BENCH MODEL MMPROJ STAGING_BYTES OUTPUT_DIR" >&2
  exit 2
fi
bench=$1
model=$2
projector=$3
staging=$4
out=$5
mkdir -p "$out"
printf 'mode,sample,startup_ms,payload_bytes,reserved_bytes,staging_bytes\n' > "$out/startup.csv"
# Reverse the order in each consecutive pair; every sample is a fresh process.
for sample in 0 1 2 3 4 5; do
  if (( sample % 2 == 0 )); then modes=(mtmd native); else modes=(native mtmd); fi
  for mode in "${modes[@]}"; do
    # Both modes start with the same warm file-cache condition.
    cat "$projector" > /dev/null
    "$bench" "$mode" "$model" "$projector" "$staging" > "$out/$mode-$sample.csv" 2> "$out/$mode-$sample.log"
    IFS=, read -r actual elapsed payload reserved stage < "$out/$mode-$sample.csv"
    [[ "$actual" == "$mode" && -n "$elapsed" ]]
    printf '%s,%s,%s,%s,%s,%s\n' "$actual" "$sample" "$elapsed" "$payload" "$reserved" "$stage" >> "$out/startup.csv"
  done
done
