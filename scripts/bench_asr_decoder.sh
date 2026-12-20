#!/usr/bin/env bash
# Alternate two full PCM-to-block-0 builds with the extra-copy control.
set -euo pipefail
if [[ $# != 4 ]]; then
  echo 'usage: bench_asr_decoder.sh BASE_BUILD TRIAL_BUILD MODEL.safetensors AUDIO.wav' >&2
  exit 2
fi
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$root/build/qwen-vl"
exec 9>"$root/build/qwen-vl/gpu.lock"
flock -x 9
unset ZET_ENABLE_METRICS ZERO_KERNELS
for dir in "$1" "$2"; do
  "$dir/qwen_asr_decoder_test" >&2
done
for arm in base direct copy copy direct base copy direct base base direct copy; do
  dir=$2
  flags=()
  if [[ $arm == base ]]; then dir=$1; fi
  if [[ $arm == copy ]]; then flags+=(--copy-audio); fi
  "$dir/asr_trace" --model "$3" --audio "$4" --decoder "${flags[@]}" --bench-runs 8 |
    sed 's/^{/{"arm":"'"$arm"'",/'
done
