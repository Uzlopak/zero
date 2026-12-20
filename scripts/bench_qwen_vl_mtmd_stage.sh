#!/bin/sh
# Build or invoke the actual mtmd partial-graph benchmark used by the adapter.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
llama=${ZERO_LLAMA_CPP_DIR:-"$root/../llama.cpp"}
build=${ZERO_VL_NATIVE_BUILD:-"$root/build"}
out=${ZERO_VL_MTMD_STAGE_BUILD:-"$build/qwen-vl"}
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}"
if [ "${1:-}" = --build ]; then
  mkdir -p "$out"
  ref=${ZERO_VL_REFERENCE_DIR:-"$root/build/qwen-vl/resize-reference"}
  ZERO_LLAMA_CPP_DIR="$llama" ZERO_VL_NATIVE_BUILD="$build" "$root/scripts/bench_qwen_vl_resize.sh" --build-reference
  c++ -std=c++23 -O3 -march=native -ffp-contract=off -fno-exceptions \
    -I"$root/src" -I"$llama/tools/mtmd" -I"$llama/include" -I"$llama/ggml/include" \
    "$root/scripts/bench_qwen_vl_mtmd_stage.cpp" "$build/libzero_core.a" \
    "$ref/ref-wrapper-namespaced.o" "$ref/ref-wuffs-namespaced.o" \
    -Wl,-rpath,"$llama/build/bin" "$llama/build/bin/libmtmd.so" "$llama/build/bin/libllama.so" \
    "$llama/build/bin/libggml.so" "$llama/build/bin/libggml-base.so" \
    "$build/libzero_jinja.a" "$build/libjinja_template_json_writer.a" "$build/libsimdjson.a" \
    "$build/librapidyaml.a" -ldl -o "$out/patch-mtmd-stage"
  exit
fi
# The external adapter passes six operator-reference arguments; this executable
# instead consumes the captured RGB and final rows named by the environment.
[ "$#" -eq 6 ] || { echo 'use --build or invoke through bench_qwen_vl_patch_conv.sh' >&2; exit 2; }
[ "$6" = 7 ] || { echo 'mtmd stage requires seven samples' >&2; exit 2; }
: "${ZERO_VL_TEXT_MODEL:?}" "${ZERO_VL_PROJECTOR:?}" "${ZERO_VL_PATCH_CAPTURE:?}"
: "${ZERO_VL_PATCH_GRID_W:?}" "${ZERO_VL_PATCH_GRID_H:?}"
export GGML_SYCL_ENABLE_VMM=0
if [ -n "${ZERO_VL_PATCH_IMAGE:-}" ]; then
  exec "$out/patch-mtmd-stage" "$ZERO_VL_TEXT_MODEL" "$ZERO_VL_PROJECTOR" "$ZERO_VL_PATCH_IMAGE" "$ZERO_VL_PATCH_CAPTURE"
fi
exec "$out/patch-mtmd-stage" "$ZERO_VL_TEXT_MODEL" "$ZERO_VL_PROJECTOR" \
  "${ZERO_VL_PATCH_RGB:?}" "$ZERO_VL_PATCH_CAPTURE" "${ZERO_VL_SOURCE_W:?}" "${ZERO_VL_SOURCE_H:?}"
