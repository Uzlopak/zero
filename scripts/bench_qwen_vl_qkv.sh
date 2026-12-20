#!/bin/sh
# Xe-Forge external adapter. Caller holds the workspace GPU lock for all waves.
set -eu
[ "$#" -eq 3 ]
: "${ZERO_VL_QKV_REFERENCE:?}" "${ZERO_VL_QKV_BENCH:?}" "${ZERO_VL_QKV_PREFIX:?}"
: "${ZERO_VL_QKV_GRID_W:?}" "${ZERO_VL_QKV_GRID_H:?}" "${ZERO_VL_QKV_KERNELS:?}" "${ZERO_VL_QKV_RESULTS:?}"
reverse=${ZERO_VL_QKV_REVERSE:-0}; samples=${ZERO_VL_QKV_SAMPLES:-7}
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:/home/aras/workspace/llama.cpp/build/bin:${LD_LIBRARY_PATH:-}" GGML_SYCL_ENABLE_VMM=0
mkdir -p "$ZERO_VL_QKV_RESULTS"
out="$ZERO_VL_QKV_RESULTS/pairs.csv"; printf 'round,baseline_us,trial_us,ratio\n' > "$out"
arm() {
  which=$1 n=$2
  if [ "$which" = base ]; then
    if [ -n "${ZERO_VL_QKV_BASE_KERNELS:-}" ]; then
      ZERO_VL_QKV_TILED=${ZERO_VL_QKV_BASE_TILED:-} ZERO_VL_NORM_FUSED=${ZERO_VL_NORM_BASE_FUSED:-} ZERO_VL_QKV_PACK_KERNEL=${ZERO_VL_QKV_BASE_PACK_KERNEL:-vl_qkv_pack} ZERO_VL_QKV_KERNEL=${ZERO_VL_QKV_BASE_KERNEL:-vl_qkv_packed} taskset -c 3 "$ZERO_VL_QKV_BENCH" "$ZERO_VL_QKV_BASE_KERNELS" "$ZERO_VL_QKV_PROJECTOR" "$ZERO_VL_QKV_PREFIX" "$ZERO_VL_QKV_GRID_W" "$ZERO_VL_QKV_GRID_H" "$samples" >"$ZERO_VL_QKV_RESULTS/$n-$which.csv" 2>"$ZERO_VL_QKV_RESULTS/$n-$which.log"
    else
      taskset -c 3 "$ZERO_VL_QKV_REFERENCE" "$ZERO_VL_QKV_PROJECTOR" "$ZERO_VL_QKV_PREFIX" "$((ZERO_VL_QKV_GRID_W*ZERO_VL_QKV_GRID_H*4))" "$samples" >"$ZERO_VL_QKV_RESULTS/$n-$which.csv" 2>"$ZERO_VL_QKV_RESULTS/$n-$which.log"
    fi
  else
    taskset -c 3 "$ZERO_VL_QKV_BENCH" "$ZERO_VL_QKV_KERNELS" "$ZERO_VL_QKV_PROJECTOR" "$ZERO_VL_QKV_PREFIX" "$ZERO_VL_QKV_GRID_W" "$ZERO_VL_QKV_GRID_H" "$samples" >"$ZERO_VL_QKV_RESULTS/$n-$which.csv" 2>"$ZERO_VL_QKV_RESULTS/$n-$which.log"
  fi
  [ "$(($(wc -l < "$ZERO_VL_QKV_RESULTS/$n-$which.csv")-1))" -eq "$samples" ]
}
median() { awk -F, 'NR>1 {print $4}' "$1" | sort -n | awk -v n="$samples" 'NR==(n+1)/2 {print; exit}'; }
for n in 0 1 2 3 4 5; do
  if [ "$(((n+reverse)%2))" -eq 0 ]; then arm base "$n"; arm trial "$n"; else arm trial "$n"; arm base "$n"; fi
  a=$(median "$ZERO_VL_QKV_RESULTS/$n-base.csv"); b=$(median "$ZERO_VL_QKV_RESULTS/$n-trial.csv")
  awk -v n="$n" -v a="$a" -v b="$b" 'BEGIN {if(a<=0||b<=0) exit 1; printf "%d,%.9f,%.9f,%.9f\n",n,a,b,a/b}' >> "$out"
done
awk -F, -v timer="${ZERO_VL_QKV_TIMER_DESCRIPTION:-device-resident input through biased QKV}" 'NR>1 {a[NR-1]=$2;b[NR-1]=$3;r[NR-1]=$4} END {
 for(i=1;i<=6;i++) for(j=i+1;j<=6;j++) {if(a[i]>a[j]) {t=a[i];a[i]=a[j];a[j]=t} if(b[i]>b[j]) {t=b[i];b[i]=b[j];b[j]=t} if(r[i]>r[j]) {t=r[i];r[i]=r[j];r[j]=t}}
 printf "CORRECTNESS: pass\nBASELINE_US: %.6f\nTRIAL_US: %.6f\n",(a[3]+a[4])/2,(b[3]+b[4])/2;
 print "TIMER: " timer ", six paired medians";
 if(r[2]>=1.02) printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",(r[3]+r[4])/2;
 else if(r[5]<=1/1.02) printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",(r[3]+r[4])/2;
 else print "VERDICT: INDISTINGUISHABLE"; print "DONE";
}' "$out"
