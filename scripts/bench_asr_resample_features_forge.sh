#!/bin/sh
# Xe-Forge external adapter. Variant: rate,channels,frames,absolute-PCM-path.
set -eu
[ "$#" -eq 3 ] || exit 2
: "${ZERO_ASR_FEATURE_RAW:?set ZERO_ASR_FEATURE_RAW to retain raw records}"
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
oldifs=$IFS; IFS=,; set -- $3; IFS=$oldifs
[ "$#" -eq 4 ] || exit 2
"$root/scripts/bench_asr_resample_features.sh" "$1" "$2" "$3" "$4" 8 > "$ZERO_ASR_FEATURE_RAW" || { printf 'CORRECTNESS: fail\nVERDICT: FAIL\nDONE\n'; exit 1; }
summary=$(awk -F '"output_ready_ms":' '/"arm":"cpu_features"/{split($2,a,"}"); print a[1]}' "$ZERO_ASR_FEATURE_RAW" | sort -n | awk '{a[NR]=$1} END{if(NR!=16)exit 1; print (a[8]+a[9])/2}')
trial=$(awk -F '"output_ready_ms":' '/"arm":"xe_features"/{split($2,a,"}"); print a[1]}' "$ZERO_ASR_FEATURE_RAW" | sort -n | awk '{a[NR]=$1} END{if(NR!=16)exit 1; print (a[8]+a[9])/2}')
awk -v a="$summary" -v b="$trial" 'BEGIN { if(a<=0||b<=0) exit 1; printf "CORRECTNESS: pass\nBASELINE_US: %.3f\nTRIAL_US: %.3f\nSPEEDUP: %.6f\nTIMER: paired PCM input through device-ready normalized mel\nVERDICT: %s\nDONE\n",a*1000,b*1000,a/b,(a/b<0.98 ? "SLOWER" : (a/b>1.02 ? "FASTER" : "INDISTINGUISHABLE")); }'
