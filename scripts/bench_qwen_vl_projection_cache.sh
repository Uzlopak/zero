#!/bin/sh
# Caller holds the GPU lock across both balanced runs.
set -eu
trap 'rc=$?; if [ "$rc" -ne 0 ]; then printf "CORRECTNESS: fail\nVERDICT: FAILED\nDONE\n"; fi' EXIT
: "${ZERO_CACHE_BENCH:?}" "${ZERO_CACHE_KERNELS:?}" "${ZERO_CACHE_MODEL:?}" "${ZERO_CACHE_CAPTURE:?}" "${ZERO_CACHE_W:?}" "${ZERO_CACHE_H:?}" "${ZERO_CACHE_RESULTS:?}"
scenario=${ZERO_CACHE_CASE:-fresh}
case "$scenario" in fresh|repeated|mixed|queued|evicted|count) ;; *) exit 2 ;; esac
mkdir -p "$ZERO_CACHE_RESULTS"
"$ZERO_CACHE_BENCH" "$ZERO_CACHE_KERNELS" "$ZERO_CACHE_MODEL" "$ZERO_CACHE_CAPTURE" "$ZERO_CACHE_W" "$ZERO_CACHE_H" > "$ZERO_CACHE_RESULTS/forward.csv" 2> "$ZERO_CACHE_RESULTS/forward.log"
ZERO_PROJECTION_REVERSE=1 "$ZERO_CACHE_BENCH" "$ZERO_CACHE_KERNELS" "$ZERO_CACHE_MODEL" "$ZERO_CACHE_CAPTURE" "$ZERO_CACHE_W" "$ZERO_CACHE_H" > "$ZERO_CACHE_RESULTS/reverse.csv" 2> "$ZERO_CACHE_RESULTS/reverse.log"
awk -F, -v wanted="$scenario" '
  FNR==1 {file++;next}
  $1==wanted { key=file SUBSEP $2; if($3=="host") h[key]=$4; else if($3=="device") d[key]=$4 }
  END {for(file=1;file<=2;file++) for(i=0;i<6;i++) {k=file SUBSEP i;if(h[k]<=0||d[k]<=0) exit 1;n++;a[n]=h[k];b[n]=d[k];r[n]=h[k]/d[k]}
    for(i=1;i<=n;i++) for(j=i+1;j<=n;j++) {if(a[i]>a[j]){t=a[i];a[i]=a[j];a[j]=t} if(b[i]>b[j]){t=b[i];b[i]=b[j];b[j]=t} if(r[i]>r[j]){t=r[i];r[i]=r[j];r[j]=t}}
    print "CORRECTNESS: pass"; printf "BASELINE_US: %.6f\nTRIAL_US: %.6f\n",(a[6]+a[7])/2,(b[6]+b[7])/2;
    if(wanted=="count") print "TIMER: count-only image planning; no projection or overlay";
    else print "TIMER: paired cache preparation through completed embedding overlay; diagnostic readback excluded";
    if(r[3]>=1.02){printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",(r[6]+r[7])/2}
    else if(r[10]<=1/1.02){printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",(r[6]+r[7])/2}
    else print "VERDICT: INDISTINGUISHABLE";
    print "DONE";
  }' "$ZERO_CACHE_RESULTS/forward.csv" "$ZERO_CACHE_RESULTS/reverse.csv"
