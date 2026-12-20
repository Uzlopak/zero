#!/usr/bin/env bash
# Opt-in Qwen4-35B-A3B test. Keep the trace separate from throughput measurements.
set -euo pipefail
build=$1
paper=${2:-${ZERO_VISION_JPEG:-${JPEG:-}}}
: "${paper:?Set ZERO_VISION_JPEG to the newspaper JPEG for the OCR check}"
fixtures=$(cd -- "$(dirname -- "$0")" && pwd)
export ZERO_KERNELS="$build/ze"
: "${ZERO_MODEL:?Set ZERO_MODEL}" "${ZERO_PLE:?Set ZERO_PLE}" "${ZERO_MMPROJ:?Set ZERO_MMPROJ}"
"$build/vision_quality_test" "$ZERO_MODEL" "$ZERO_PLE" "$ZERO_MMPROJ" "$ZERO_KERNELS" \
    "$fixtures/red.png" "$fixtures/blue.png" "$paper"
trace=$(mktemp -d "$build/vision-trace.XXXXXX")
trap 'rm -rf -- "$trace"' EXIT
"$build/zero" -m "$ZERO_MODEL" --ple "$ZERO_PLE" --expert-cache-max-slots 16 \
    --mmproj "$ZERO_MMPROJ" --image "$paper" -p 'Describe the details of the image in 200 words.' \
    -n 3 --seed 42 --temp 0 --trace vision,prefill,decode --trace-graph "$trace" >/dev/null
bash "$fixtures/../../scripts/check_vision_graph.sh" "$trace"
