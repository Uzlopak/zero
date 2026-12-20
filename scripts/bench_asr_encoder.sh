#!/usr/bin/env bash
# Compare prepared first-attention batches and the complete PCM-to-residual graph.
set -euo pipefail
if [[ $# != 4 ]]; then
  echo 'usage: bench_asr_encoder.sh BASE_BUILD TRIAL_BUILD MODEL.safetensors AUDIO.wav' >&2
  exit 2
fi
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$root/build/qwen-vl"
exec 9>"$root/build/qwen-vl/gpu.lock"
flock -x 9
unset ZET_ENABLE_METRICS ZERO_KERNELS
for dir in "$1" "$2"; do
  "$dir/qwen_asr_encoder_test" >&2
done
for mode in encoder-only encoder; do
  runs=20
  if [[ $mode == encoder ]]; then runs=4; fi
  for arm in base trial trial base trial base base trial; do
    dir=$1
    if [[ $arm == trial ]]; then dir=$2; fi
    "$dir/asr_trace" --model "$3" --audio "$4" --"$mode" --bench-runs "$runs" |
      sed 's/^{/{"arm":"'"$arm"'","mode":"'"$mode"'",/'
  done
done
