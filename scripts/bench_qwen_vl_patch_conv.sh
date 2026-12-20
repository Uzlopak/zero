#!/bin/sh
# Xe-Forge external adapter for two temporal convolutions plus their sum.
set -eu
trap 'rc=$?; if [ "$rc" -ne 0 ]; then printf "CORRECTNESS: fail\nVERDICT: FAILED\nDONE\n"; fi' EXIT
test "$#" -eq 3
test -f "$1" && test -f "$2"
mode=$3
case "$mode" in record|replay) ;; *) exit 2 ;; esac
: "${ZERO_VL_PATCH_REFERENCE:?}" "${ZERO_VL_PATCH_BENCH:?}" "${ZERO_VL_PATCH_PREFIX:?}"
: "${ZERO_VL_PATCH_CAPTURE:?}" "${ZERO_VL_PROJECTOR:?}" "${ZERO_VL_PATCH_GRID_W:?}" "${ZERO_VL_PATCH_GRID_H:?}"
: "${ZERO_KERNELS:?}" "${ZERO_VL_PATCH_RESULTS:?}"
samples=${ZERO_VL_PATCH_SAMPLES:-7}
reverse=${ZERO_VL_PATCH_REVERSE:-0}
case "$reverse" in 0|1) ;; *) exit 2 ;; esac
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}"
mkdir -p "$ZERO_VL_PATCH_RESULTS"
summary="$ZERO_VL_PATCH_RESULTS/pairs.csv"
printf 'round,baseline_us,trial_us,ratio\n' > "$summary"
run_arm() {
  arm=$1 round=$2
  if [ "$arm" = baseline ]; then
    if [ -n "${ZERO_VL_PATCH_BASE_KERNEL:-}" ]; then
      ZERO_VL_SEPARATE_POSITIONS=${ZERO_VL_PATCH_BASE_POS:-} ZERO_VL_RESIZE_PACK=${ZERO_VL_PATCH_BASE_PACK:-} \
        ZERO_VL_PATCH_FUSED=${ZERO_VL_PATCH_BASE_FUSED:-} ZERO_VL_PATCH_POST_KERNEL=${ZERO_VL_PATCH_BASE_POST_KERNEL:-vl_patch_conv_post} \
        ZERO_VL_PATCH_KERNEL=$ZERO_VL_PATCH_BASE_KERNEL taskset -c 3 "$ZERO_VL_PATCH_BENCH" \
        "${ZERO_VL_PATCH_BASE_KERNELS:-$ZERO_KERNELS}" "$ZERO_VL_PROJECTOR" "$ZERO_VL_PATCH_CAPTURE" \
        "$ZERO_VL_PATCH_GRID_W" "$ZERO_VL_PATCH_GRID_H" "${ZERO_VL_PATCH_BASE_MODE:-$mode}" "$samples" \
        > "$ZERO_VL_PATCH_RESULTS/$round-$arm.csv" 2> "$ZERO_VL_PATCH_RESULTS/$round-$arm.log"
    else
      taskset -c 3 "$ZERO_VL_PATCH_REFERENCE" "$ZERO_VL_PATCH_PREFIX.input.f16" \
        "$ZERO_VL_PATCH_PREFIX.weight0.f16" "$ZERO_VL_PATCH_PREFIX.weight1.f16" \
        "$ZERO_VL_PATCH_CAPTURE.patch.f32" "$((ZERO_VL_PATCH_GRID_W*ZERO_VL_PATCH_GRID_H*4))" "$samples" \
        > "$ZERO_VL_PATCH_RESULTS/$round-$arm.csv" 2> "$ZERO_VL_PATCH_RESULTS/$round-$arm.log"
    fi
  else
    taskset -c 3 "$ZERO_VL_PATCH_BENCH" "$ZERO_KERNELS" "$ZERO_VL_PROJECTOR" "$ZERO_VL_PATCH_CAPTURE" \
      "$ZERO_VL_PATCH_GRID_W" "$ZERO_VL_PATCH_GRID_H" "$mode" "$samples" \
      > "$ZERO_VL_PATCH_RESULTS/$round-$arm.csv" 2> "$ZERO_VL_PATCH_RESULTS/$round-$arm.log"
  fi
  test "$(($(wc -l < "$ZERO_VL_PATCH_RESULTS/$round-$arm.csv")-1))" -eq "$samples"
}
median() {
  awk -F, 'NR>1 {print $4}' "$1" | sort -n | awk '{a[NR]=$1} END {if(NR%2) print a[(NR+1)/2]; else print (a[NR/2]+a[NR/2+1])/2}'
}
for round in 0 1 2 3 4 5; do
  if [ $(((round+reverse)%2)) -eq 0 ]; then run_arm baseline "$round"; run_arm trial "$round";
  else run_arm trial "$round"; run_arm baseline "$round"; fi
  base=$(median "$ZERO_VL_PATCH_RESULTS/$round-baseline.csv")
  trial=$(median "$ZERO_VL_PATCH_RESULTS/$round-trial.csv")
  awk -v n="$round" -v a="$base" -v b="$trial" 'BEGIN {if(a<=0||b<=0) exit 1; printf "%d,%.9f,%.9f,%.9f\n",n,a,b,a/b}' >> "$summary"
done
awk -F, -v timer="${ZERO_VL_PATCH_TIMER_DESCRIPTION:-two device-resident temporal projections plus FP32 sum}" 'NR>1 {a[NR-1]=$2;b[NR-1]=$3;r[NR-1]=$4} END {
  for(i=1;i<=6;i++) for(j=i+1;j<=6;j++) {
    if(a[i]>a[j]) {t=a[i];a[i]=a[j];a[j]=t}
    if(b[i]>b[j]) {t=b[i];b[i]=b[j];b[j]=t}
    if(r[i]>r[j]) {t=r[i];r[i]=r[j];r[j]=t}
  }
  printf "CORRECTNESS: pass\nBASELINE_US: %.6f\nTRIAL_US: %.6f\n",(a[3]+a[4])/2,(b[3]+b[4])/2;
  print "TIMER: " timer "; six alternating paired process medians";
  if(r[2]>=1.02) {printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",(r[3]+r[4])/2}
  else if(r[5]<=1/1.02) {printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",(r[3]+r[4])/2}
  else print "VERDICT: INDISTINGUISHABLE";
  print "DONE";
}' "$summary"
