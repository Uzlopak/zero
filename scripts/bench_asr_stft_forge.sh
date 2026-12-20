#!/bin/sh
set -eu
[ "$#" -eq 3 ] && [ "$3" = speech-256 ] || exit 1
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"
: "${ZERO_ASR_BASELINE_BIN:?set ZERO_ASR_BASELINE_BIN to frozen baseline binary}"
: "${ZERO_ASR_SPEECH_PCM:?set ZERO_ASR_SPEECH_PCM to speech FP32 PCM}"
build_dir=${ZERO_ASR_BUILD_DIR:-build}
base=$ZERO_ASR_BASELINE_BIN
trial=$build_dir/ze/asr_stft_power.bin
for pair in "$1:$base" "$2:$trial"; do
 src=${pair%%:*}; bin=${pair#*:}; dest=$(mktemp -d build/qwen-asr/forge-stft.XXXXXX)
 cp -a "$(dirname "$src")/." "$dest/"
 ocloc asm -file asr_stft_power.bin -dump "$dest" -device arl-h > "$dest/assemble.log"
 if ! cmp -s "$dest/asr_stft_power.bin" "$bin"; then echo 'CORRECTNESS: fail'; echo 'VERDICT: binary mismatch'; echo DONE; exit 1; fi
done
fixture=$ZERO_ASR_SPEECH_PCM
if ! "$build_dir/qwen_asr_stft_trial_test" "$build_dir/ze" "$base" "$trial" 256 "$fixture" frame; then echo 'CORRECTNESS: fail'; echo 'VERDICT: correctness failure'; echo DONE; exit 1; fi
"$build_dir/asr_stft_trial" "$base" "$trial" 256 "$fixture" frame > build/qwen-asr/stft-forge-raw.jsonl
jq -r 'select(.samples==39381) | [.round,.arm,.us] | @tsv' build/qwen-asr/stft-forge-raw.jsonl > build/qwen-asr/stft-forge-pairs.tsv
awk '$2=="baseline" {b[$1]+=$3; nb[$1]++} $2=="trial" {t[$1]+=$3; nt[$1]++} END {for (i=0;i<8;i++) {if (nb[i]!=2 || nt[i]!=2 || t[i]<=0 || b[i]<=0) exit 1; print b[i]/t[i]}}' build/qwen-asr/stft-forge-pairs.tsv | sort -n > build/qwen-asr/stft-forge-ratios.txt
for arm in baseline trial; do awk -v arm="$arm" '$2==arm {print $3}' build/qwen-asr/stft-forge-pairs.tsv | sort -n > "build/qwen-asr/stft-forge-$arm.txt"; done
base_us=$(awk 'NR==8 {a=$1} NR==9 {print (a+$1)/2}' build/qwen-asr/stft-forge-baseline.txt)
trial_us=$(awk 'NR==8 {a=$1} NR==9 {print (a+$1)/2}' build/qwen-asr/stft-forge-trial.txt)
ratio=$(awk 'NR==4 {a=$1} NR==5 {print (a+$1)/2}' build/qwen-asr/stft-forge-ratios.txt)
lower=$(sed -n '2p' build/qwen-asr/stft-forge-ratios.txt); upper=$(sed -n '7p' build/qwen-asr/stft-forge-ratios.txt)
echo 'CORRECTNESS: pass'; echo "BASELINE_US: $base_us"; echo "TRIAL_US: $trial_us"; echo 'TIMER: paired STFT submit through synchronization; uploaded inputs and coefficients'
if awk -v x="$lower" 'BEGIN {exit !(x>=1.02)}'; then echo "SPEEDUP: $ratio"; echo 'VERDICT: FASTER'
elif awk -v x="$upper" 'BEGIN {exit !(x<=1/1.02)}'; then echo "SPEEDUP: $ratio"; echo 'VERDICT: SLOWER'
else echo 'VERDICT: INDISTINGUISHABLE'; fi
echo DONE
