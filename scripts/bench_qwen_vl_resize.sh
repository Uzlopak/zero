#!/bin/sh
# Xe-Forge external adapter. Arms are selected by the native benchmark mode.
set -eu
if [ "${1:-}" = --build-reference ]; then
  : "${ZERO_LLAMA_CPP_DIR:?}" "${ZERO_VL_NATIVE_BUILD:?}"
  out=${ZERO_VL_REFERENCE_DIR:-"$PWD/build/qwen-vl/resize-reference"}
  mkdir -p "$out"
  cat > "$out/bridge.cpp" <<'EOF'
#include "mtmd-image.cpp"
#include <cstring>
#include <cstdlib>
extern "C" void ggml_abort(const char*, int, const char*, ...) { std::abort(); }
extern "C" unsigned char* ref_wuffs_image_load_rgb_from_memory(const unsigned char*, size_t, int*, int*);
extern "C" void ref_wuffs_image_free(void*);
extern "C" bool resize_mtmd_reference(const uint8_t* src, size_t size, uint32_t w, uint32_t h,
                                      uint32_t ow, uint32_t oh, uint8_t* dst) {
  int rw=0, rh=0;
  auto* pixels=ref_wuffs_image_load_rgb_from_memory(src,size,&rw,&rh);
  if (!pixels) return false;
  if (rw!=int(w) || rh!=int(h)) { ref_wuffs_image_free(pixels); return false; }
  mtmd_image_u8 input, output;
  input.set_size({rw,rh}, false);
  for (int y=0;y<rh;++y) for (int x=0;x<rw;++x) {
    const uint8_t* p=pixels+(size_t(y)*w+uint32_t(x))*3;
    input.set_pixel(x,y,{p[0],p[1],p[2]});
  }
  ref_wuffs_image_free(pixels);
  img_tool::resize(input,output,{int(ow),int(oh)},RESIZE_ALGO_BICUBIC,PAD_NONE);
  const auto& resized=output.get_ro_buf();
  if (resized.size()!=size_t(ow)*oh*3) return false;
  std::memcpy(dst,resized.data(),resized.size());
  return true;
}
EOF
  cc -O3 -ffp-contract=off -ffunction-sections -fdata-sections -c "$ZERO_LLAMA_CPP_DIR/vendor/wuffs/wuffs-v0.4-impl.c" -o "$out/ref-wuffs.o"
  cc -O3 -ffp-contract=off -ffunction-sections -fdata-sections -c "$ZERO_LLAMA_CPP_DIR/vendor/wuffs/wuffs-image.c" -o "$out/ref-wrapper.o"
  # Capture original-resolution RGB independently of the linked mtmd binary's codec.
  c++ -O3 -std=c++23 -fno-exceptions -ffp-contract=off -DZERO_VL_REFERENCE -Isrc \
    src/bench/vision_stage_decode.cpp "$out/ref-wrapper.o" "$out/ref-wuffs.o" \
    -o "$out/vision_decode_reference"
  nm -g --defined-only "$out/ref-wuffs.o" "$out/ref-wrapper.o" |
    awk 'NF==3 && ($3 ~ /^wuffs_/ || $3 ~ /^stbi_/ || $3 ~ /^sizeof__wuffs_/) {print $3, "ref_" $3}' |
    sort -u > "$out/symbol-map.txt"
  objcopy --redefine-syms="$out/symbol-map.txt" "$out/ref-wuffs.o" "$out/ref-wuffs-namespaced.o"
  objcopy --redefine-syms="$out/symbol-map.txt" "$out/ref-wrapper.o" "$out/ref-wrapper-namespaced.o"
  c++ -O3 -ffp-contract=off -ffunction-sections -fdata-sections \
    -I"$ZERO_LLAMA_CPP_DIR/tools/mtmd" -I"$ZERO_LLAMA_CPP_DIR/include" \
    -I"$ZERO_LLAMA_CPP_DIR/ggml/include" -I"$ZERO_LLAMA_CPP_DIR/common" \
    -c "$out/bridge.cpp" -o "$out/bridge.o"
  c++ -O3 -std=c++23 -fno-exceptions -ffp-contract=off -DZERO_VL_MTMD_REFERENCE -Isrc \
    src/bench/vision_stage_resize.cpp "$out/bridge.o" "$out/ref-wrapper-namespaced.o" \
    "$out/ref-wuffs-namespaced.o" -ffunction-sections -fdata-sections -Wl,--gc-sections \
    "$ZERO_VL_NATIVE_BUILD/libqwen_vl_preprocess.a" "$ZERO_VL_NATIVE_BUILD/libqwen_vl_validation.a" \
    "$ZERO_VL_NATIVE_BUILD/libzero_wuffs.a" "$ZERO_VL_NATIVE_BUILD/libzero_ze.a" "$ZERO_VL_NATIVE_BUILD/libzero_core.a" \
    "$ZERO_VL_NATIVE_BUILD/libzero_jinja.a" "$ZERO_VL_NATIVE_BUILD/libjinja_template_json_writer.a" \
    "$ZERO_VL_NATIVE_BUILD/libsimdjson.a" -ldl "$ZERO_VL_NATIVE_BUILD/librapidyaml.a" \
    -lze_loader -o "$out/vision_stage_resize_mtmd"
  printf 'Built %s/vision_stage_resize_mtmd and vision_decode_reference\n' "$out"
  exit 0
fi
trap 'rc=$?; if [ "$rc" -ne 0 ]; then printf "CORRECTNESS: fail\nVERDICT: FAILED\nDONE\n"; fi' EXIT
test "$#" -eq 3
test -f "$1" && test -f "$2"
variant=$3
case "$variant" in cpu|host|device|direct|record|replay|auto|reuse|fresh) ;; *) exit 2 ;; esac
: "${ZERO_VL_RESIZE_BENCH:?}" "${ZERO_KERNELS:?}" "${ZERO_VL_RESIZE_IMAGE:?}" "${ZERO_VL_RESIZE_DIR:?}"
LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}"
export LD_LIBRARY_PATH
samples=${ZERO_VL_RESIZE_SAMPLES:-7}
cpu=${ZERO_VL_RESIZE_CPU:-3}
reverse=${ZERO_VL_RESIZE_REVERSE:-0}
case "$reverse" in 0|1) ;; *) exit 2 ;; esac
mkdir -p "$ZERO_VL_RESIZE_DIR"
summary="$ZERO_VL_RESIZE_DIR/pairs.csv"
printf 'round,baseline_us,trial_us,ratio\n' > "$summary"
run_arm() {
  arm=$1 round=$2 mode=$3
  bench=$ZERO_VL_RESIZE_BENCH
  if [ "$arm" = baseline ]; then bench=${ZERO_VL_RESIZE_BASE_BENCH:-$bench}; else bench=${ZERO_VL_RESIZE_TRIAL_BENCH:-$bench}; fi
  taskset -c "$cpu" "$bench" "$ZERO_KERNELS" "$ZERO_VL_RESIZE_IMAGE" "$mode" "$samples" \
    > "$ZERO_VL_RESIZE_DIR/$round-$arm.csv" 2> "$ZERO_VL_RESIZE_DIR/$round-$arm.log"
  test "$(($(wc -l < "$ZERO_VL_RESIZE_DIR/$round-$arm.csv") - 1))" -eq "$samples"
}
median() {
  awk -F, 'NR>1 {print $5}' "$1" | sort -n | awk '{a[NR]=$1} END {if(NR%2) print a[(NR+1)/2]; else print (a[NR/2]+a[NR/2+1])/2}'
}
for round in 0 1 2 3 4 5; do
  if [ $(((round + reverse) % 2)) -eq 0 ]; then
    run_arm baseline "$round" "${ZERO_VL_RESIZE_BASE_MODE:-cpu}"
    run_arm trial "$round" "$variant"
  else
    run_arm trial "$round" "$variant"
    run_arm baseline "$round" "${ZERO_VL_RESIZE_BASE_MODE:-cpu}"
  fi
  base=$(median "$ZERO_VL_RESIZE_DIR/$round-baseline.csv")
  trial=$(median "$ZERO_VL_RESIZE_DIR/$round-trial.csv")
  awk -v n="$round" -v a="$base" -v b="$trial" 'BEGIN {if(a<=0||b<=0) exit 1; printf "%d,%.9f,%.9f,%.9f\n", n,a,b,a/b}' >> "$summary"
done
awk -F, 'NR>1 {a[NR-1]=$2;b[NR-1]=$3;r[NR-1]=$4} END {
  for(i=1;i<=6;i++) for(j=i+1;j<=6;j++) {
    if(a[i]>a[j]) {t=a[i];a[i]=a[j];a[j]=t}
    if(b[i]>b[j]) {t=b[i];b[i]=b[j];b[j]=t}
    if(r[i]>r[j]) {t=r[i];r[i]=r[j];r[j]=t}
  }
  printf "CORRECTNESS: pass\nBASELINE_US: %.6f\nTRIAL_US: %.6f\n",(a[3]+a[4])/2,(b[3]+b[4])/2;
  printf "TIMER: compressed decode through synchronous device-ready RGB; six alternating paired process medians\n";
  if(r[2]>=1.02) {printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",(r[3]+r[4])/2}
  else if(r[5]<=1/1.02) {printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",(r[3]+r[4])/2}
  else print "VERDICT: INDISTINGUISHABLE";
  print "DONE";
}' "$summary"
