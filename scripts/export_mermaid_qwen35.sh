#!/usr/bin/env bash
# Export every Qwen3.5 Mermaid view: static, startup, decode, prefill and FP32
# prefill (int8 is the default). Decode and prefill carry byte counters; startup,
# decode and prefill also get the GPU-wide Level Zero OA replays.
set -euo pipefail
usage() {
  echo 'usage: export_mermaid_qwen35.sh [--gguf FILE] [--prompt-file FILE] [--out-dir DIR]' >&2
  echo '       [--views "static startup decode prefill prefill-exact draft"] [--no-cache-counters] [--no-mermaid-global-metrics]' >&2
  exit "${1:-2}"
}
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model=${ZERO_QWEN35_GGUF:-$HOME/models/Qwen3.5-9B-Heretic/Qwen3.5-9B-Heretic-Q8_0.gguf}
prompt=$repo/prompts/qa200.txt
out=$repo/mermaid/qwen35
views='static startup decode prefill prefill-exact draft'
counters=1
global=1
while (($#)); do
  case $1 in
    --help|-h) usage 0 ;;
    --no-cache-counters) counters=0; shift ;;
    --no-mermaid-global-metrics) global=0; shift ;;
    --gguf|--prompt-file|--out-dir|--views)
      (($# >= 2)) && [[ -n $2 ]] || usage
      case $1 in
        --gguf) model=$2 ;;
        --prompt-file) prompt=$2 ;;
        --out-dir) out=$2 ;;
        --views) views=$2 ;;
      esac
      shift 2 ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
done
[[ -f $model ]] || { echo "Model not found: $model" >&2; exit 1; }
[[ -f $prompt ]] || { echo "Prompt not found: $prompt" >&2; exit 1; }
model=$(realpath -- "$model")
prompt=$(realpath -- "$prompt")
out=$(realpath -m -- "$out")
# Same cooperative lock as export_mermaid.sh and the benchmark queue.
exec {gpu_lock}>>"/tmp/zero-arc140t-gpu-$UID.lock"
flock -x "$gpu_lock"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-2}" --target qwen35_graph
mkdir -p -- "$out"
cd -- "$repo"
for view in $views; do
  output=$out/$view.mmd
  mode=${view%-exact}
  args=(--gguf "$model")
  [[ $view == "$mode" ]] || args+=(--exact)
  case $mode in
    static) ;;
    startup) args+=(--mermaid-profile startup) ;;
    decode|prefill|draft) args+=(--mermaid-profile "$mode" --prompt-file "$prompt") ;;
    *) echo "Unknown view: $view" >&2; exit 2 ;;
  esac
  primary=("${args[@]}")
  if ((counters)) && [[ $mode == decode || $mode == prefill || $mode == draft ]]; then primary+=(--mermaid-cache-counters); fi
  ./build/qwen35_graph --dump-mermaid "$output" "${primary[@]}"
  if ((global)) && [[ $mode != static ]]; then
    [[ $mode == startup ]] || args+=(--mermaid-samples 2)
    scripts/mermaid_oa_export.sh "$output" "$mode" "$repo/build/qwen35_graph" --dump-mermaid "$output" "${args[@]}"
  fi
  printf 'Graph: %s\n' "$output"
done
