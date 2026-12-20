#!/bin/sh
# Alternating process medians, device-resident residual through merger completion.
set -eu
: "${ZERO_MERGER_MTMD:?}" "${ZERO_MERGER_NATIVE:?}" "${ZERO_MERGER_KERNELS:?}" "${ZERO_MERGER_MODEL:?}" "${ZERO_MERGER_CAPTURE:?}" "${ZERO_MERGER_W:?}" "${ZERO_MERGER_H:?}" "${ZERO_MERGER_RESULTS:?}"
reverse=${ZERO_MERGER_REVERSE:-0}
case "$reverse" in 0|1) ;; *) exit 2 ;; esac
mkdir -p "$ZERO_MERGER_RESULTS"
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:/home/aras/workspace/llama.cpp/build/bin:${LD_LIBRARY_PATH:-}"
run_arm() {
  round=$1 arm=$2
  if [ "$arm" = mtmd ]; then
    "$ZERO_MERGER_MTMD" "$ZERO_MERGER_MODEL" "$ZERO_MERGER_CAPTURE" "$ZERO_MERGER_W" "$ZERO_MERGER_H" > "$ZERO_MERGER_RESULTS/$round-$arm.csv" 2> "$ZERO_MERGER_RESULTS/$round-$arm.log"
  else
    "$ZERO_MERGER_NATIVE" "$ZERO_MERGER_KERNELS" "$ZERO_MERGER_MODEL" "$ZERO_MERGER_CAPTURE" "$ZERO_MERGER_W" "$ZERO_MERGER_H" > "$ZERO_MERGER_RESULTS/$round-$arm.csv" 2> "$ZERO_MERGER_RESULTS/$round-$arm.log"
  fi
}
for round in 0 1 2 3 4 5; do
  if [ $(((round+reverse)%2)) -eq 0 ]; then run_arm "$round" mtmd; run_arm "$round" native;
  else run_arm "$round" native; run_arm "$round" mtmd; fi
done
