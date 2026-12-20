#!/bin/sh
# Same fixture arguments as bench_asr_resample_xe.sh; output is device-ready mel.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "${ZERO_ASR_LOCK_HELD:-0}" != 1 ]; then
  exec flock -x "$root/build/qwen-vl/gpu.lock" env ZERO_ASR_LOCK_HELD=1 "$0" "$@"
fi
export ZERO_ASR_FUSED_FRAME=1 ZERO_ASR_PINNED_INPUT=1
export ZERO_ASR_XE_EXECUTABLE=${ZERO_ASR_XE_EXECUTABLE:-asr_resample_features}
export ZERO_ASR_FEATURE_KERNEL_DIR=${ZERO_ASR_FEATURE_KERNEL_DIR:-"$root/build/ze"}
if [ -n "${ZERO_ASR_RADF4_THREE_AUTO:-}" ]; then
  b=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
  export ZERO_ASR_RADF4_THREE="$b/bin/asr_resample_radf4_three_arl.bin"
fi
exec "$root/scripts/bench_asr_resample_xe.sh" "$@"
