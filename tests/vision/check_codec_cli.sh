#!/usr/bin/env bash
# End-to-end CLI checks. Each group shares one model load.
set -euo pipefail
: "${ZERO_MODEL:?Set ZERO_MODEL}" "${ZERO_PLE:?Set ZERO_PLE}" "${ZERO_MMPROJ:?Set ZERO_MMPROJ}"
zero=${1:-build/zero}
fixtures=$(cd -- "$(dirname -- "$0")" && pwd)
extra=$fixtures/extra-formats
run() {
  local args=()
  for file in "$@"; do args+=(--image "$file"); done
  "$zero" -m "$ZERO_MODEL" --ple "$ZERO_PLE" --mmproj "$ZERO_MMPROJ" --expert-cache-max-slots 0 \
    "${args[@]}" -p 'Describe these images.' --temp 0 --seed 42 -n 2
}
run "$fixtures/still-alpha.webp" "$extra/alpha-v4.bmp" "$extra/rgb-rle.tga" "$extra/endpoints-16.pgm" \
    "$extra/unhinted-alpha.qoi" "$extra/pattern-640x480.wbmp"
run "$extra/alpha-cropped.pkm" "$extra/bricks-color.c3q2.handsum" "$extra/pattern-640x480-p4.nie" \
    "$extra/upstream.thumbhash" "$fixtures/single-frame.gif"
if [[ -n ${EXTENDED_WEBP:-} ]]; then run "$EXTENDED_WEBP"; fi

# Verify that /reset reattaches the original images in order.
question='Name the colors of the three pictures in order. Use only three words.'
answer=$(printf '%s\n/reset\n%s\n/exit\n' "$question" "$question" |
  "$zero" -m "$ZERO_MODEL" --ple "$ZERO_PLE" --mmproj "$ZERO_MMPROJ" --expert-cache-max-slots 0 \
    --image "$fixtures/red.png" --image "$fixtures/blue.png" --image "$fixtures/red.png" \
    --conversation -c 1024 --temp 0 -n 16)
if [[ $(grep -ic 'red blue red' <<<"$answer") != 2 ]]; then
  printf 'Unexpected image answers before and after /reset\n%s\n' "$answer" >&2
  exit 1
fi
