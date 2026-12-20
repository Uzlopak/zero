#!/bin/sh
# Same fixture for baseline and guarded local-FFT candidate, balanced under one lock.
# Usage: ... RATE CHANNELS FRAMES PCM16 OUTPUT_DIR [REPEATS]
set -eu
[ "$#" -ge 5 ] && [ "$#" -le 6 ] || { echo "usage: $0 RATE CHANNELS FRAMES PCM16 OUTPUT_DIR [REPEATS]" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "${ZERO_ASR_LOCK_HELD:-0}" != 1 ]; then
  exec flock -x "$root/build/qwen-vl/gpu.lock" env ZERO_ASR_LOCK_HELD=1 "$0" "$@"
fi
rate=$1; channels=$2; frames=$3; pcm=$4; output=$5; repeats=${6:-6}; mkdir -p "$output"
index=0
for arm in baseline candidate candidate baseline; do
  index=$((index+1))
  if [ "$arm" = baseline ]; then
    env -u ZERO_ASR_RADF4_THREE -u ZERO_ASR_RADF4_THREE_AUTO -u ZERO_ASR_EXPECT_THREE \
      "$root/scripts/bench_asr_resample_features.sh" "$rate" "$channels" "$frames" "$pcm" "$repeats" > "$output/$arm-$index.jsonl"
  else
    env -u ZERO_ASR_EXPECT_THREE ZERO_ASR_RADF4_THREE_AUTO=1 \
      "$root/scripts/bench_asr_resample_features.sh" "$rate" "$channels" "$frames" "$pcm" "$repeats" > "$output/$arm-$index.jsonl"
  fi
done
