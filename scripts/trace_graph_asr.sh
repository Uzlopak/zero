#!/usr/bin/env bash
# Use the same graph directory and optional Intel metrics setup as text tracing.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
case "${1-}" in
  ""|-h|--help)
    echo 'usage: scripts/trace_graph_asr.sh --audio FILE.wav [--model MODEL.safetensors [--encoder | --block | --tower | --decoder | --first-token]] [--trace-graph DIR]'
    echo 'Trace 16 kHz PCM16 through log-mel and optionally the stem, first attention residual, first full encoder block, complete tower, first decoder block or first greedy token into DIR/asr.mmd (default build/trace).'
    exit 0 ;;
esac
export ZERO=${ZERO_ASR_TRACE:-"$root/build/asr_trace"}
if [[ ! -x $ZERO ]]; then
  echo 'Build the ASR trace tool with cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON && cmake --build build --parallel 4 --target asr_trace' >&2
  exit 1
fi
exec "$root/scripts/trace_graph.sh" "$@" --trace asr
