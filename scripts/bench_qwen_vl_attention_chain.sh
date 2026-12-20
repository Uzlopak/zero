#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 3 || ! -f $1 || ! -f $2 ]]; then echo 'CORRECTNESS: fail'; echo 'DONE'; exit 1; fi
case "$3" in
  png) width=16; height=16 ;;
  newspaper) width=20; height=15 ;;
  tiny) width=3; height=3 ;;
  *) echo 'CORRECTNESS: fail'; echo 'DONE'; exit 1 ;;
esac
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
set +u
source /opt/intel/oneapi/setvars.sh >/dev/null 2>&1
set -u
export GGML_SYCL_ENABLE_VMM=0
dir=$(mktemp -d "build/qwen-vl/row6/attention-pairs-$3.XXXXXX")
echo "raw samples: $dir" >&2
prefix="build/qwen-vl/row6/$3"
row5="build/qwen-vl/block-proof/$3"
if [[ $3 == tiny ]]; then row5=build/qwen-vl/row6/tiny-row5; fi
exec 9>build/qwen-vl/gpu.lock
flock -x 9
arms=(baseline candidate candidate baseline)
if [[ ${ROW6_REVERSE:-0} == 1 ]]; then arms=(candidate baseline baseline candidate); fi
for arm in "${arms[@]}"; do
  index=0
  while [[ -e $dir/$arm-$index.csv ]]; do ((index+=1)); done
  if [[ $arm == baseline ]]; then
    if [[ ${ROW6_CONTROL_TILE8:-0} == 40 ]]; then
      build/qwen-vl/row6/vision_attention_chain_interleaved_qslm build/qwen-vl/row6 "$row5" "$prefix" "$width" "$height" 5 >"$dir/$arm-$index.csv" 2>"$dir/$arm-$index.log"
    elif [[ ${ROW6_CONTROL_TILE8:-0} == 36 ]]; then
      build/qwen-vl/row6/vision_attention_chain_interleaved128 build/qwen-vl/row6 "$row5" "$prefix" "$width" "$height" 5 >"$dir/$arm-$index.csv" 2>"$dir/$arm-$index.log"
    elif [[ ${ROW6_CONTROL_NATIVE:-0} == 1 ]]; then
      build/qwen-vl/row6/vision_attention_chain build/qwen-vl/row6 "$row5" "$prefix" "$width" "$height" 5 >"$dir/$arm-$index.csv" 2>"$dir/$arm-$index.log"
    else
      build/qwen-vl/row6/vision_attention_baseline "$row5" "$prefix" "$width" "$height" 5 >"$dir/$arm-$index.csv" 2>"$dir/$arm-$index.log"
    fi
  else
    candidate=vision_attention_chain
    if [[ ${ROW6_TILED:-0} == 36 ]]; then candidate=vision_attention_chain_interleaved128; fi
    if [[ ${ROW6_TILED:-0} == 37 ]]; then candidate=vision_attention_chain_interleaved_pad; fi
    if [[ ${ROW6_TILED:-0} == 40 ]]; then candidate=vision_attention_chain_interleaved_qslm; fi
    "build/qwen-vl/row6/$candidate" build/qwen-vl/row6 "$row5" "$prefix" "$width" "$height" 5 >"$dir/$arm-$index.csv" 2>"$dir/$arm-$index.log"
  fi
done
flock -u 9
for arm in baseline candidate; do
  awk -F, 'FNR>1 {print $3}' "$dir/$arm"-*.csv | sort -n >"$dir/$arm.sorted"
done
for pair in 0 1; do
  paste -d, "$dir/baseline-$pair.csv" "$dir/candidate-$pair.csv" |
    awk -F, 'NR>1 && $1==$4 && $2==$5 && $3>0 && $6>0 {print $3/$6}'
done | sort -n >"$dir/ratios.sorted"
awk 'FILENAME==ARGV[1] {a[++n]=$1;next} FILENAME==ARGV[2] {b[++m]=$1;next} {ratio[++p]=$1} END {
  if(n!=10 || m!=n || p!=n) exit 1;
  x=(a[n/2]+a[n/2+1])/2; y=(b[n/2]+b[n/2+1])/2;
  if(x<=0 || y<=0) exit 1;
  print "CORRECTNESS: pass";
  printf "BASELINE_US: %.6f\nTRIAL_US: %.6f\n",x,y;
  print "TIMER: warm graph submit-to-completion; readback excluded";
  if(ratio[8] <= 1/1.02) {printf "SPEEDUP: %.6f\n",(ratio[5]+ratio[6])/2; print "VERDICT: SLOWER";}
  else if(ratio[3] >= 1.02) {printf "SPEEDUP: %.6f\n",(ratio[5]+ratio[6])/2; print "VERDICT: FASTER";}
  else print "VERDICT: INDISTINGUISHABLE";
  print "DONE";
}' "$dir/baseline.sorted" "$dir/candidate.sorted" "$dir/ratios.sorted"
