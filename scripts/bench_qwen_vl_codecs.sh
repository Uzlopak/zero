#!/usr/bin/env bash
# Run from the repository root after building both pairs of stage benchmarks.
set -euo pipefail
if (( $# < 2 || $# > 4 )); then
  echo "usage: $0 BUILD_DIR OUTPUT_DIR [LARGE_LOSSY_WEBP [LARGE_ALPHA_WEBP]]" >&2
  exit 2
fi
build=$1
out=$2
shift 2
compare() {
  local name=$1 fixture target fresh reps dir
  shift
  target=extra_formats
  if [[ $name == webp ]]; then target=webp; fi
  for fixture in "$@"; do
    dir="$out/$name/${fixture##*/}"
    reps=201
    if [[ $fixture == *640x480* ]]; then reps=15; fi
    if [[ $name == webp && $(stat -c %s "$fixture") -gt 1024 ]]; then reps=3; fi
    for fresh in 1 0; do
      ZERO_VL_DECODE_REPS=${ZERO_VL_DECODE_REPS:-$reps} ZERO_VL_DECODE_FRESH=$fresh \
        scripts/bench_qwen_vl_decode.sh "$build/vision_stage_${target}_reference" \
        "$build/vision_stage_${target}" "$dir/$fresh" "$fixture"
    done
    echo "matched $fixture"
  done
}
extra=tests/vision/extra-formats
compare webp tests/vision/still-*.webp "$@"
compare bmp "$extra"/*.bmp
compare tga "$extra"/*.tga
compare netpbm "$extra"/*.p[pg]m
compare qoi "$extra"/*.qoi
compare wbmp "$extra"/*.wbmp
compare etc2 "$extra"/*.pkm
compare handsum "$extra"/*.handsum
compare nie "$extra"/*.nie
compare thumbhash "$extra"/*.thumbhash "$extra"/thumbhash/*.th
