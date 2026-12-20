#!/bin/sh
# External Xe-Forge adapter. Max and scale use the same captured GPU mel values.
set -eu
if [ "$#" -ne 3 ] || [ "$3" != real-mel-256 ]; then
  echo "CORRECTNESS: fail"; echo "VERDICT: unsupported variant"; echo DONE; exit 1
fi
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"
mkdir -p build/qwen-asr
base=asr_mel_max; trial=asr_mel_max_vec4
: "${ZERO_ASR_BASELINE_BIN:?set ZERO_ASR_BASELINE_BIN to the externally preserved scalar binary}"
: "${ZERO_ASR_PRE_SCALE_MEL:?set ZERO_ASR_PRE_SCALE_MEL to the captured pre-scale mel file}"
if [ "$(basename "$1")" != ".text.$base.asm" ] ||
   [ "$(realpath "$2")" != "$(realpath shaders/qwen-asr/$trial/.text.$trial.asm)" ]; then
  echo "CORRECTNESS: fail"; echo "VERDICT: source mismatch"; echo DONE; exit 1
fi
for name in "$base" "$trial"; do
  dest="build/qwen-asr/forge-check-$name"; mkdir -p "$dest"
  if [ "$name" = "$base" ]; then source_dir=$(dirname "$1"); else source_dir="shaders/qwen-asr/$name"; fi
  cp -a "$source_dir/." "$dest/"
  ocloc asm -file "$name.bin" -dump "$dest" -device arl-h > /dev/null
  if [ "$name" = "$base" ]; then expected="$ZERO_ASR_BASELINE_BIN"; else expected="build/ze/$name.bin"; fi
  if ! cmp -s "$dest/$name.bin" "$expected"; then
    echo "CORRECTNESS: fail"; echo "VERDICT: binary mismatch"; echo DONE; exit 1
  fi
done
base_bin=$ZERO_ASR_BASELINE_BIN; trial_bin="build/ze/$trial.bin"
scale=build/ze/asr_mel_scale.bin
capture=$ZERO_ASR_PRE_SCALE_MEL
if ! build/qwen_asr_mel_reduce_test "$trial_bin" "$scale"; then
  echo "CORRECTNESS: fail"; echo "VERDICT: correctness failure"; echo DONE; exit 1
fi
log=build/qwen-asr/mel-forge-ab.jsonl
build/asr_mel_reduce "$base_bin" "$trial_bin" "$scale" "$trial" 256 "$capture" > "$log"
jq -r 'select(.count==31488 and .scope=="max_scale") | [.round,.arm,.us] | @tsv' "$log" > build/qwen-asr/mel-forge-pairs.tsv
awk '$2=="baseline" {b[$1]+=$3; nb[$1]++} $2=="trial" {t[$1]+=$3; nt[$1]++}
  END {for (i=0;i<8;i++) {if (nb[i]!=2 || nt[i]!=2 || t[i]<=0 || b[i]<=0) exit 1; print b[i]/t[i]}}' \
  build/qwen-asr/mel-forge-pairs.tsv | sort -n > build/qwen-asr/mel-forge-ratios.txt
for arm in baseline trial; do
  awk -v arm="$arm" '$2==arm {print $3}' build/qwen-asr/mel-forge-pairs.tsv | sort -n > "build/qwen-asr/mel-forge-$arm.txt"
  [ "$(wc -l < "build/qwen-asr/mel-forge-$arm.txt")" -eq 16 ] || { echo "CORRECTNESS: fail"; echo "VERDICT: missing measurement"; echo DONE; exit 1; }
done
base_us=$(awk 'NR==8 {a=$1} NR==9 {print (a+$1)/2}' build/qwen-asr/mel-forge-baseline.txt)
trial_us=$(awk 'NR==8 {a=$1} NR==9 {print (a+$1)/2}' build/qwen-asr/mel-forge-trial.txt)
ratio=$(awk 'NR==4 {a=$1} NR==5 {print (a+$1)/2}' build/qwen-asr/mel-forge-ratios.txt)
lower=$(sed -n '2p' build/qwen-asr/mel-forge-ratios.txt); upper=$(sed -n '7p' build/qwen-asr/mel-forge-ratios.txt)
echo "CORRECTNESS: pass"; echo "BASELINE_US: $base_us"; echo "TRIAL_US: $trial_us"
echo "TIMER: max and scale replay, submit through synchronization; input restored outside timer"
if awk -v x="$lower" 'BEGIN {exit !(x>=1.02)}'; then echo "SPEEDUP: $ratio"; echo "VERDICT: FASTER"
elif awk -v x="$upper" 'BEGIN {exit !(x<=1/1.02)}'; then echo "SPEEDUP: $ratio"; echo "VERDICT: SLOWER"
else echo "VERDICT: INDISTINGUISHABLE"; fi
echo DONE
