#!/bin/sh
# Build isolated CPU shape, 16 kHz GPU and optional libsoxr comparison tests.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
core=${ZERO_ASR_CORE_BUILD:-"$root/build/qwen-asr/cpu"}
out=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
"$root/scripts/bench_asr_resample_features_build.sh" "$root/src/qwen-asr/resample_features_gpu_test.cpp" asr_resample_features_test
for name in resample_features_test resample_features_16k_test; do
  TMPDIR="$out/tmp" c++ -O2 -std=c++23 -fno-exceptions -I"$root/src" \
    "$root/src/qwen-asr/$name.cpp" "$root/src/qwen-asr/resample_features.cpp" "$root/src/qwen-asr/features.cpp" \
    "$root/src/qwen-asr/feature_constants.cpp" "$root/src/qwen-asr/mel_sparse.cpp" "$root/src/qwen-asr/pcm.cpp" \
    "$root/src/qwen-asr/soxr_port/resample_frame_radf4.cpp" "$root/src/qwen-asr/soxr_port/resample_gather.cpp" \
    "$root/src/qwen-asr/soxr_port/resample_poly_full.cpp" "$root/src/qwen-asr/soxr_port/resample_normalize.cpp" \
    "$core/libzero_ze.a" "$core/libzero_core.a" "$core/librapidyaml.a" -lze_loader -ldl -lpthread -o "$root/build/qwen-asr/$name"
done

TMPDIR="$out/tmp" c++ -O2 -std=c++23 -fno-exceptions -I"$root/src" \
  "$root/src/qwen-asr/resample_radf4_three_test.cpp" "$core/libzero_ze.a" "$core/libzero_core.a" \
  "$core/librapidyaml.a" -lze_loader -ldl -lpthread -o "$root/build/qwen-asr/resample_radf4_three_test"
