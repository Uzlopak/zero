#!/bin/sh
# Xe-Forge external adapter. Variant: rate,channels,frames,absolute-PCM-path.
# Raw timing records are retained in ZERO_ASR_XE_RAW.
set -eu
[ "$#" -eq 3 ] || exit 2
[ -n "${ZERO_ASR_XE_RAW:-}" ] || { echo 'set ZERO_ASR_XE_RAW' >&2; exit 2; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
oldifs=$IFS; IFS=,; set -- $3; IFS=$oldifs
[ "$#" -eq 4 ] || exit 2
"$root/scripts/bench_asr_resample_xe.sh" "$1" "$2" "$3" "$4" 8 > "$ZERO_ASR_XE_RAW" || { printf 'CORRECTNESS: fail\nVERDICT: FAIL\nDONE\n'; exit 1; }
summary=$(awk -F '"ms":' '/"arm":"cpu_host_output"/{split($2,a,","); print a[1]}' "$ZERO_ASR_XE_RAW" | sort -n | awk '{a[NR]=$1} END{if(NR!=16)exit 1; print (a[8]+a[9])/2}')
trial=$(awk -F '"ms":' '/"arm":"xe_host_output"/{split($2,a,","); print a[1]}' "$ZERO_ASR_XE_RAW" | sort -n | awk '{a[NR]=$1} END{if(NR!=16)exit 1; print (a[8]+a[9])/2}')
awk -v a="$summary" -v b="$trial" 'BEGIN { if(a<=0||b<=0) exit 1; printf "CORRECTNESS: pass\nBASELINE_US: %.3f\nTRIAL_US: %.3f\nSPEEDUP: %.6f\nTIMER: paired CPU or Xe resample, host PCM to host waveform\nVERDICT: %s\nDONE\n",a*1000,b*1000,a/b,(a/b<0.98 ? "SLOWER" : (a/b>1.02 ? "FASTER" : "INDISTINGUISHABLE")); }'
