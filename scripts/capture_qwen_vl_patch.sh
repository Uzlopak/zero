#!/bin/sh
# Compare source-Wuffs + mtmd with a second capture from resized RGB8.
set -eu
if [ "$#" -ne 4 ]; then
  echo "usage: $0 MODEL MMPROJ IMAGE OUTPUT_DIR" >&2
  exit 2
fi
model=$1 projector=$2 input=$3 output=$4
build=${ZERO_VL_NATIVE_BUILD:-"$PWD/build"}
capture=${ZERO_VL_PATCH_CAPTURE:-"$build/vision_capture_patch"}
decoder=${ZERO_VL_REFERENCE_DIR:-"$PWD/build/qwen-vl/resize-reference"}/vision_decode_reference
if [ ! -x "$decoder" ]; then
  echo "Run scripts/bench_qwen_vl_resize.sh --build-reference first" >&2
  exit 1
fi
mkdir -p "$output"
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}"
export GGML_SYCL_ENABLE_VMM=0
sha256sum "$projector" "$input" "$capture" "$decoder" > "$output/inputs.sha256"
"$decoder" "$input" 1 "$output/source.rgb8" > "$output/decode.csv"
dimensions=$(awk -F, 'NR==2 && $2~/^[0-9]+$/ && $3~/^[0-9]+$/ {print $2,$3}' "$output/decode.csv")
set -- $dimensions
if [ "$#" -ne 2 ]; then echo "missing source dimensions" >&2; exit 1; fi
"$capture" "$model" "$projector" "$output/source.rgb8" "$output/compressed" "$1" "$2" --source-rgb \
  > "$output/compressed.log" 2>&1
dimensions=$(sed -n 's/^width=\([0-9][0-9]*\) height=\([0-9][0-9]*\) .*/\1 \2/p' "$output/compressed.log")
set -- $dimensions
if [ "$#" -ne 2 ]; then echo "missing capture dimensions" >&2; exit 1; fi
"$capture" "$model" "$projector" "$output/compressed.rgb8" "$output/rgb" "$1" "$2" > "$output/rgb.log" 2>&1
for suffix in rgb8 normalized.f32 im2col.f16 temporal0.f32 temporal1.f32 patch.f32 bias_weight.f32 patch_bias.f32 position.f32 position_output.f32; do
  cmp "$output/compressed.$suffix" "$output/rgb.$suffix"
done
sha256sum "$output"/compressed.rgb8 "$output"/compressed.normalized.f32 "$output"/compressed.im2col.f16 \
  "$output"/compressed.temporal0.f32 "$output"/compressed.temporal1.f32 \
  "$output"/compressed.patch.f32 "$output"/compressed.bias_weight.f32 "$output"/compressed.patch_bias.f32 \
  "$output"/compressed.position.f32 "$output"/compressed.position_output.f32 > "$output/captures.sha256"
cat > "$output/layout.txt" <<EOF
rgb8: uint8 [height=$2,width=$1,3], packed RGB
normalized.f32: float32 [3,height=$2,width=$1], planar CHW
im2col.f16: float16 [patch_y=$(( $2 / 16 )),patch_x=$(( $1 / 16 )),3,16,16]
temporal0.f32, temporal1.f32: float32 [1152,patch_y,patch_x]
patch.f32, patch_bias.f32, position.f32, position_output.f32:
  float32 [tile_y=$(( $2 / 32 )),tile_x=$(( $1 / 32 )),dy=2,dx=2,channels=1152]
bias_weight.f32: float32 [1152]
EOF
tail -n 1 "$output/compressed.log"
echo "source Wuffs and resized RGB8 captures match bit-for-bit"
"$build/vision_stage_patch_input" "$build/ze" "$input" replay 1 \
  "$output/compressed.rgb8" "$output/compressed.im2col.f16"
ZERO_VL_TEMPORAL_PREFIX="$output/compressed" "$build/qwen_vl_patch_conv_test" \
  "$build/ze" "$projector" "$output/compressed" "$(($1/32))" "$(($2/32))"
"$build/qwen_vl_patch_pipeline_test" \
  "$build/ze" "$projector" "$output/compressed" "$(($1/32))" "$(($2/32))" "$model"
