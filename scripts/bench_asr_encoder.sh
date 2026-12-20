#!/usr/bin/env bash
# Compare prepared encoder batches and the graph from PCM through the same stage.
set -euo pipefail
stage=${5-encoder}
if [[ $# -lt 4 || $# -gt 6 || ( $stage != encoder && $stage != block && $stage != tower ) ||
      ( $# == 6 && $6 != --record-base ) ]]; then
  echo 'usage: bench_asr_encoder.sh BASE_BUILD TRIAL_BUILD MODEL.safetensors AUDIO.wav [encoder|block|tower] [--record-base]' >&2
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
for mode in "$stage-only" "$stage"; do
  runs=20
  if [[ $mode == "$stage" ]]; then runs=4; fi
  for arm in base trial trial base trial base base trial; do
    dir=$1
    flags=()
    if [[ $arm == base && ${6-} == --record-base ]]; then flags+=(--record-each); fi
    if [[ $arm == trial ]]; then dir=$2; fi
    "$dir/asr_trace" --model "$3" --audio "$4" --"$mode" --bench-runs "$runs" "${flags[@]}" |
      sed 's/^{/{"arm":"'"$arm"'","mode":"'"$mode"'",/'
  done
done
