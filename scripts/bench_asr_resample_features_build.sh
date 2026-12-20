#!/bin/sh
# Build the isolated feature comparison after bench_asr_resample_xe_build.sh.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
: "${ZERO_SOXR_SRC:?set ZERO_SOXR_SRC to pinned libsoxr source}"
: "${ZERO_SOXR_LIB:?set ZERO_SOXR_LIB to pinned libsoxr static library}"
core=${ZERO_ASR_CORE_BUILD:-"$root/build/qwen-asr/cpu"}
out=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
source="$root/src/qwen-asr/soxr_port/experimental"
[ "$(git -C "$ZERO_SOXR_SRC" rev-parse HEAD)" = 88eeb1a20a1854b47af268e972b2a8122110a924 ] || { echo 'unexpected libsoxr revision' >&2; exit 1; }
[ -f "$out/dbesi0.o" ] || { echo 'first run scripts/bench_asr_resample_xe_build.sh' >&2; exit 1; }
TMPDIR="$out/tmp" c++ -O2 -std=c++23 -fno-exceptions -I"$root/src" -I"$ZERO_SOXR_SRC/src" \
 "${1:-$root/src/bench/asr_resample_features.cpp}" "$root/src/qwen-asr/resample_features_harness.cpp" "$root/src/qwen-asr/resample.cpp" \
 "$root/src/qwen-asr/resample_features.cpp" "$root/src/qwen-asr/features.cpp" "$root/src/qwen-asr/feature_constants.cpp" "$root/src/qwen-asr/mel_sparse.cpp" "$root/src/qwen-asr/pcm.cpp" \
 "$root/src/qwen-asr/soxr_port/resample_poly_full.cpp" "$root/src/qwen-asr/soxr_port/resample_gather.cpp" \
 "$root/src/qwen-asr/soxr_port/resample_frame.cpp" "$root/src/qwen-asr/soxr_port/resample_frame_radf4.cpp" "$root/src/qwen-asr/soxr_port/resample_normalize.cpp" \
 "$source/filter_plan.cpp" "$source/twiddle.cpp" "$out/dbesi0.o" "$ZERO_SOXR_LIB" \
 "$core/libzero_ze.a" "$core/libzero_core.a" "$core/librapidyaml.a" -lze_loader -ldl -lpthread -lm -o "$out/${2:-asr_resample_features}"
