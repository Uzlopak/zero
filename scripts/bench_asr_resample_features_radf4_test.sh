#!/bin/sh
# Validate captured FFT stages and exact 45-second selection boundaries.
# Usage: ... FIXTURE_DIR CAPTURE_44100 CAPTURE_48000
set -eu
[ "$#" -eq 3 ] || { echo "usage: $0 FIXTURE_DIR CAPTURE_44100 CAPTURE_48000" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "${ZERO_ASR_LOCK_HELD:-0}" != 1 ]; then
  exec flock -x "$root/build/qwen-vl/gpu.lock" env ZERO_ASR_LOCK_HELD=1 "$0" "$@"
fi
b=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
"$root/build/qwen-asr/resample_radf4_three_test" "$b/bin/asr_resample_radf4_three_arl.bin" "$2" "$3"
export ZERO_ASR_XE_EXECUTABLE=asr_resample_features_test ZERO_ASR_RADF4_THREE_AUTO=1
for rate in 44100 48000; do for channels in 1 2; do
  for side in below at; do
    if [ "$side" = below ]; then frames=$((rate*45-1)); expected=0; else frames=$((rate*45)); expected=1; fi
    ZERO_ASR_EXPECT_THREE="$expected" "$root/scripts/bench_asr_resample_features.sh" "$rate" "$channels" "$frames" "$1/$rate-$channels-$((rate+1)).pcm16" 1
done; done; done
