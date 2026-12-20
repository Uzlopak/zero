#!/bin/sh
# Run non-timing integration checks under the shared GPU lock.
# Usage: ... FIXTURE_DIR
set -eu
[ "$#" -eq 1 ] || { echo "usage: $0 FIXTURE_DIR" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "${ZERO_ASR_LOCK_HELD:-0}" != 1 ]; then
  exec flock -x "$root/build/qwen-vl/gpu.lock" env ZERO_ASR_LOCK_HELD=1 "$0" "$@"
fi
fixtures=$1
"$root/build/qwen-asr/resample_features_test"
"$root/build/qwen-asr/resample_features_16k_test" "${ZERO_ASR_FEATURE_KERNEL_DIR:-$root/build/ze}"
export ZERO_ASR_XE_EXECUTABLE=asr_resample_features_test
for rate in 44100 48000; do for channels in 1 2; do
  frames=$((rate+1))
  "$root/scripts/bench_asr_resample_features.sh" "$rate" "$channels" "$frames" "$fixtures/$rate-$channels-$frames.pcm16" 1
done; done
