#!/usr/bin/env bash
# Alternate two built asr_trace executables with their own adjacent ze directories.
set -euo pipefail
if [[ $# != 4 ]]; then
  echo 'usage: bench_asr_stem.sh BASE_BUILD TRIAL_BUILD MODEL.safetensors AUDIO.wav' >&2
  exit 2
fi
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$root/build/qwen-vl"
exec 9>"$root/build/qwen-vl/gpu.lock"
flock -x 9
unset ZET_ENABLE_METRICS ZERO_KERNELS
for dir in "$1" "$2"; do
  "$dir/qwen_asr_stem_test" >&2
done
for order in 'base trial trial base' 'trial base base trial'; do
  for arm in $order; do
    dir=$1
    if [[ $arm == trial ]]; then dir=$2; fi
    "$dir/asr_trace" --model "$3" --audio "$4" --bench-runs 4 |
      sed 's/^{/{"arm":"'"$arm"'",/'
  done
done
