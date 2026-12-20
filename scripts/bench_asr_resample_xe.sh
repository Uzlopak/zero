#!/bin/sh
# Experimental compiler-generated 44.1/48 kHz prototype; no production dispatch.
# Usage: bench_asr_resample_xe.sh RATE CHANNELS FRAMES INPUT_PCM16 [REPEATS]
set -eu
[ "$#" -ge 4 ] && [ "$#" -le 5 ] || { echo "usage: $0 RATE CHANNELS FRAMES INPUT_PCM16 [REPEATS]" >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
b=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
k="$b/bin"
case "$1" in
  44100) last="$k/asr_resample_poly_full_arl.bin" ;;
  48000) last="$k/asr_resample_gather_48000_arl.bin" ;;
  *) echo "supported rates: 44100 and 48000" >&2; exit 2 ;;
esac
if [ -n "${ZERO_ASR_FUSED_FRAME:-}" ]; then frame="$k/asr_resample_frame_radf4_arl.bin"; else frame="$k/asr_resample_frame_pcm16_arl.bin"; fi
frame=${ZERO_ASR_FRAME_KERNEL:-"$frame"}
exec "$b/${ZERO_ASR_XE_EXECUTABLE:-asr_resample_xe}" "$frame" "$k/asr_resample_radf4_first_arl.bin" "$k/asr_resample_radf4_general_arl.bin" "$k/asr_resample_radf2_last_arl.bin" "$k/asr_resample_pffft_finalize_arl.bin" "$k/asr_resample_spectrum_arl.bin" "$k/asr_resample_pffft_preprocess_arl.bin" "$k/asr_resample_radb2_first_arl.bin" "$k/asr_resample_radb4_general_arl.bin" "$last" "$k/asr_resample_absmax_arl.bin" "$k/asr_resample_normalize_arl.bin" "$1" "$2" "$3" "$4" "${5:-8}"
