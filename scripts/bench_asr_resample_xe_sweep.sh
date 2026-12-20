#!/bin/sh
# Interleave pageable, host-USM staging and already-borrowed host-USM inputs.
# Usage: ... FIXTURE_DIR OUTPUT_DIR [REPEATS]
set -eu
[ "$#" -ge 2 ] && [ "$#" -le 3 ] || { echo "usage: $0 FIXTURE_DIR OUTPUT_DIR [REPEATS]" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=$1; output=$2; repeats=${3:-6}
mkdir -p "$output"
for rate in 44100 48000; do
  for channels in 1 2; do
    pcm="$fixtures/$rate-$channels-$((rate+1)).pcm16"
    for seconds in short 1 10 60; do
      if [ "$seconds" = short ]; then frames=4800; else frames=$((rate*seconds+1)); fi
      position=0
      for mode in pageable pinned borrowed borrowed pinned pageable; do
        position=$((position+1)); dest="$output/$rate-$channels-$seconds-$mode-$position.jsonl"
        case "$mode" in
          pageable) env -u ZERO_ASR_PINNED_INPUT -u ZERO_ASR_BORROWED_INPUT "$root/scripts/bench_asr_resample_xe.sh" "$rate" "$channels" "$frames" "$pcm" "$repeats" > "$dest" ;;
          pinned) env -u ZERO_ASR_BORROWED_INPUT ZERO_ASR_PINNED_INPUT=1 "$root/scripts/bench_asr_resample_xe.sh" "$rate" "$channels" "$frames" "$pcm" "$repeats" > "$dest" ;;
          borrowed) env -u ZERO_ASR_PINNED_INPUT ZERO_ASR_BORROWED_INPUT=1 "$root/scripts/bench_asr_resample_xe.sh" "$rate" "$channels" "$frames" "$pcm" "$repeats" > "$dest" ;;
        esac
      done
    done
  done
done
