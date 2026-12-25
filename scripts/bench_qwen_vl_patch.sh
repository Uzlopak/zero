#!/bin/sh
# Compare complete preprocessing stages using the real capture as the output oracle.
set -eu
[ "$#" -eq 6 ] || {
  echo "usage: $0 CAPTURE_DIR IMAGE compressed|rgb pack|positions|recording|mtmd record|replay RESULTS_DIR" >&2
  exit 2
}
: "${ZERO_VL_PROJECTOR:?}"
build=${ZERO_VL_NATIVE_BUILD:-"$PWD/build"}
capture=$1 image=$2 source=$3 comparison=$4 mode=$5 results=$6
export ZERO_VL_PATCH_CAPTURE="$capture/compressed" ZERO_VL_PATCH_PREFIX="$capture/compressed"
export ZERO_KERNELS="$build/ze" ZERO_VL_PATCH_BENCH="$build/vision_stage_patch_chain"
export ZERO_VL_PATCH_REFERENCE="$PWD/scripts/bench_qwen_vl_mtmd_stage.sh"
export ZERO_VL_PATCH_FUSED=1 ZERO_VL_RESIZE_PACK=1 ZERO_VL_PATCH_SAMPLES=7
unset ZERO_VL_PATCH_IMAGE ZERO_VL_PATCH_RGB ZERO_VL_PATCH_BASE_KERNEL ZERO_VL_PATCH_BASE_MODE
unset ZERO_VL_PATCH_BASE_PACK ZERO_VL_PATCH_SYNC_IO ZERO_VL_PATCH_POST_KERNEL
unset ZERO_VL_PATCH_BASE_POS ZERO_VL_SEPARATE_POSITIONS ZERO_VL_PATCH_BASE_POST_KERNEL ZERO_VL_PATCH_BASE_KERNELS
set -- $(sed -n 's/^width=.* grid=\([0-9]*\)x\([0-9]*\) .*/\1 \2/p' "$capture/compressed.log")
[ "$#" -eq 2 ]
export ZERO_VL_PATCH_GRID_W=$1 ZERO_VL_PATCH_GRID_H=$2
case "$source" in
  compressed) export ZERO_VL_PATCH_IMAGE="$image" ;;
  rgb)
    set -- $(awk -F, 'NR==2 {print $2,$3}' "$capture/decode.csv")
    [ "$#" -eq 2 ]
    export ZERO_VL_PATCH_RGB="$capture/source.rgb8" ZERO_VL_SOURCE_W=$1 ZERO_VL_SOURCE_H=$2 ;;
  *) exit 2 ;;
esac
case "$comparison" in
  pack)
    export ZERO_VL_PATCH_BASE_KERNEL=vl_patch_conv_xmx32_128 ZERO_VL_PATCH_BASE_FUSED=1
    export ZERO_VL_PATCH_TIMER_DESCRIPTION="$source through device rows, separate vs fused resize and packing" ;;
  positions|recording)
    export ZERO_VL_PATCH_BASE_KERNEL=vl_patch_conv_xmx32_128 ZERO_VL_PATCH_BASE_FUSED=1 ZERO_VL_PATCH_BASE_PACK=1
    if [ "$comparison" = positions ]; then
      export ZERO_VL_PATCH_BASE_POS=1
      export ZERO_VL_PATCH_TIMER_DESCRIPTION="$source through device rows, separate vs in-place positions"
    else
      [ "$mode" = replay ] || exit 2
      export ZERO_VL_PATCH_BASE_MODE=record
      export ZERO_VL_PATCH_TIMER_DESCRIPTION="$source through device rows, fresh patch recording vs replay"
    fi ;;
  mtmd)
    : "${ZERO_VL_TEXT_MODEL:?}"
    export ZERO_VL_PATCH_SYNC_IO=1
    export ZERO_VL_PATCH_TIMER_DESCRIPTION="$source through host rows, mtmd vs native" ;;
  *) exit 2 ;;
esac
for order in 0 1; do
  export ZERO_VL_PATCH_RESULTS="$results/$order" ZERO_VL_PATCH_REVERSE=$order
  env -u LD_LIBRARY_PATH xe-forge-skill benchmark studio/vl_resize/vl_resize.cl studio/vl_resize_patch/vl_resize_patch.cl \
    --dsl opencl --device xpu --variant "$mode" \
    --external-benchmark 'scripts/bench_qwen_vl_patch_conv.sh {baseline} {trial} {variant}'
done
