#!/bin/sh
# Build experimental fixed-rate benchmark against an externally built libsoxr.
# ZERO_SOXR_SRC must be the pinned 88eeb1a20a1854b47af268e972b2a8122110a924 source.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
: "${ZERO_SOXR_SRC:?set ZERO_SOXR_SRC to the pinned libsoxr source tree}"
: "${ZERO_SOXR_LIB:?set ZERO_SOXR_LIB to the externally built pinned libsoxr.a}"
core=${ZERO_ASR_CORE_BUILD:-"$root/build/qwen-asr/cpu"}
out=${ZERO_ASR_XE_BUILD:-"$root/build/qwen-asr/resample-xe-repro"}
source="$root/src/qwen-asr/soxr_port/experimental"
[ "$(git -C "$ZERO_SOXR_SRC" rev-parse HEAD)" = 88eeb1a20a1854b47af268e972b2a8122110a924 ] || { echo 'unexpected libsoxr revision' >&2; exit 1; }
[ -f "$ZERO_SOXR_LIB" ] && [ -f "$core/libzero_ze.a" ] && [ -f "$core/libzero_core.a" ] && [ -f "$core/librapidyaml.a" ] || { echo 'missing external libsoxr or zero libraries' >&2; exit 1; }
mkdir -p "$out/bin" "$out/tmp"
for cl in "$source"/kernels/*.cl; do
  name=$(basename "$cl" .cl)
  flags=-cl-intel-greater-than-4GB-buffer-required
  [ "$name" != asr_resample_normalize ] || flags="$flags -cl-fp32-correctly-rounded-divide-sqrt"
  ocloc compile -file "$cl" -device arl-h -options "$flags" -out_dir "$out/bin" > "$out/$name.compile.log"
done
# The maintained Xe assembly is the source of truth; assemble a copy so the
# source directory, including comments and metadata, is never regenerated.
for name in asr_resample_frame_radf4 asr_resample_radf4_three; do
  shader="$root/shaders/qwen-asr/$name"
  "$root/scripts/check_ze_asm.sh" "$shader" "$(command -v ocloc)" arl-h "$out/asm-check"
  mkdir -p "$out/asm-$name"
  cp -R "$shader/." "$out/asm-$name/"
  ocloc asm -file "$name.bin" -dump "$out/asm-$name" -device arl-h > "$out/$name.assemble.log"
  cp "$out/asm-$name/$name.bin" "$out/bin/${name}_arl.bin"
done
cc -O2 -c "$source/dbesi0.c" -o "$out/dbesi0.o"
TMPDIR="$out/tmp" c++ -O2 -std=c++23 -fno-exceptions -I"$root/src" -I"$ZERO_SOXR_SRC/src" \
  "$root/src/bench/asr_resample_xe.cpp" "$root/src/qwen-asr/resample.cpp" \
  "$root/src/qwen-asr/soxr_port/resample_poly_full.cpp" "$root/src/qwen-asr/soxr_port/resample_gather.cpp" \
  "$root/src/qwen-asr/soxr_port/resample_frame.cpp" "$root/src/qwen-asr/soxr_port/resample_frame_radf4.cpp" "$root/src/qwen-asr/soxr_port/resample_normalize.cpp" \
  "$source/filter_plan.cpp" "$source/twiddle.cpp" "$out/dbesi0.o" "$ZERO_SOXR_LIB" \
  "$core/libzero_ze.a" "$core/libzero_core.a" "$core/librapidyaml.a" -lze_loader -ldl -lpthread -lm -o "$out/asr_resample_xe"
{
  printf 'libsoxr revision: %s\n' "$(git -C "$ZERO_SOXR_SRC" rev-parse HEAD)"
  printf 'device: arl-h; OpenCL flags: greater-than-4GB; normalize adds correctly-rounded divide\n'
  sha256sum "$ZERO_SOXR_LIB" "$out/asr_resample_xe" "$out"/bin/*.bin
} > "$out/manifest.txt"
printf 'Built %s\n' "$out/asr_resample_xe"
