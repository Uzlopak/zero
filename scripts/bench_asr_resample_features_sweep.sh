#!/bin/sh
# Each short, balanced process obtains the shared GPU lock independently.
# Usage: ... FIXTURE_DIR OUTPUT_DIR [REPEATS]
set -eu
[ "$#" -ge 2 ] && [ "$#" -le 3 ] || { echo "usage: $0 FIXTURE_DIR OUTPUT_DIR [REPEATS]" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=$1; output=$2; repeats=${3:-6}; mkdir -p "$output"
for rate in 44100 48000; do for channels in 1 2; do
  fixture="$fixtures/$rate-$channels-$((rate+1)).pcm16"
  for length in short 1 10 30 60; do
    if [ "$length" = short ]; then frames=4800; else frames=$((rate*length+1)); fi
    for wave in 1 2; do
      "$root/scripts/bench_asr_resample_features.sh" "$rate" "$channels" "$frames" "$fixture" "$repeats" > "$output/$rate-$channels-$length-$wave.jsonl"
    done
  done
done; done
