#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 9 ]]; then
  echo "usage: $0 MODEL PLE KERNELS DECODE_PREFIX MMPROJ MERGER_PREFIX GRID_W GRID_H IMAGE" >&2
  exit 1
fi
cd "$(dirname "$0")/.."
out=build/qwen-vl/native-handoff
mkdir -p "$out"
for order in host-first device-first; do
  extra=()
  if [[ $order == device-first ]]; then extra=(--device-first); fi
  flock build/qwen-vl/gpu.lock build/vision_native_handoff_pipeline "$@" "${extra[@]}" >"$out/pipeline-$order.csv"
done
