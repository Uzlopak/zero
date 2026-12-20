#!/bin/sh
# Caller holds the GPU lock across this alternating process group.
set -eu
trap 'rc=$?; if [ "$rc" -ne 0 ]; then printf "CORRECTNESS: fail\nVERDICT: FAILED\nDONE\n"; fi' EXIT
: "${ZERO_MLP_MTMD:?}" "${ZERO_MLP_NATIVE:?}" "${ZERO_MLP_KERNELS:?}" "${ZERO_MLP_MODEL:?}" "${ZERO_MLP_CAPTURE:?}" "${ZERO_MLP_W:?}" "${ZERO_MLP_H:?}" "${ZERO_MLP_BLOCK:?}" "${ZERO_MLP_RESULTS:?}"
reverse=${ZERO_MLP_REVERSE:-0}
case "$reverse" in 0|1) ;; *) exit 2 ;; esac
mkdir -p "$ZERO_MLP_RESULTS"
summary="$ZERO_MLP_RESULTS/pairs.csv"
printf 'round,baseline_us,trial_us,ratio\n' > "$summary"
export GGML_SYCL_ENABLE_VMM=0
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:/home/aras/workspace/llama.cpp/build/bin:${LD_LIBRARY_PATH:-}"
run_arm() {
  round=$1 arm=$2
  if [ "$arm" = mtmd ]; then
    "$ZERO_MLP_MTMD" "$ZERO_MLP_MODEL" "$ZERO_MLP_CAPTURE" "$ZERO_MLP_W" "$ZERO_MLP_H" "$ZERO_MLP_BLOCK" > "$ZERO_MLP_RESULTS/$round-$arm.csv" 2> "$ZERO_MLP_RESULTS/$round-$arm.log"
  else
    "$ZERO_MLP_NATIVE" "$ZERO_MLP_KERNELS" "$ZERO_MLP_MODEL" "$ZERO_MLP_CAPTURE" "$ZERO_MLP_W" "$ZERO_MLP_H" "$ZERO_MLP_BLOCK" > "$ZERO_MLP_RESULTS/$round-$arm.csv" 2> "$ZERO_MLP_RESULTS/$round-$arm.log"
  fi
}
for round in 0 1 2 3 4 5; do
  if [ $(((round+reverse)%2)) -eq 0 ]; then run_arm "$round" mtmd; run_arm "$round" native;
  else run_arm "$round" native; run_arm "$round" mtmd; fi
  test "$(wc -l < "$ZERO_MLP_RESULTS/$round-mtmd.csv")" -eq 22
  test "$(wc -l < "$ZERO_MLP_RESULTS/$round-native.csv")" -eq 43
  base=$(awk -F, 'NR>1 {print $2}' "$ZERO_MLP_RESULTS/$round-mtmd.csv" | sort -n | awk 'NR==11 {print; exit}')
  trial=$(awk -F, '$2=="fused" {print $3}' "$ZERO_MLP_RESULTS/$round-native.csv" | sort -n | awk 'NR==11 {print; exit}')
  awk -v r="$round" -v a="$base" -v b="$trial" 'BEGIN {if(a<=0||b<=0) exit 1; printf "%d,%.9f,%.9f,%.9f\n",r,a,b,a/b}' >> "$summary"
done
awk -F, 'NR>1 {a[NR-1]=$2;b[NR-1]=$3;r[NR-1]=$4} END {
  if(NR!=7) exit 1;
  for(i=1;i<=6;i++) for(j=i+1;j<=6;j++) {
    if(a[i]>a[j]) {t=a[i];a[i]=a[j];a[j]=t}
    if(b[i]>b[j]) {t=b[i];b[i]=b[j];b[j]=t}
    if(r[i]>r[j]) {t=r[i];r[i]=r[j];r[j]=t}
  }
  print "CORRECTNESS: pass";
  printf "BASELINE_US: %.6f\nTRIAL_US: %.6f\n",(a[3]+a[4])/2,(b[3]+b[4])/2;
  print "TIMER: resident patch input through completed first block, six alternating paired process medians";
  if(r[2]>=1.02) {printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",(r[3]+r[4])/2}
  else if(r[5]<=1/1.02) {printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",(r[3]+r[4])/2}
  else print "VERDICT: INDISTINGUISHABLE";
  print "DONE";
}' "$summary"
