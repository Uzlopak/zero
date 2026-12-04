#!/usr/bin/env bash
# Capture actual MTP target graphs; active M2 currently uses capacity M4.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
draft=${ZERO_MTP_WEIGHTS:-$HOME/models/inkling-2-mini-dspark/mtp.safetensors}
prompt=$repo/prompts/qa200.txt
output=$repo/mermaid
samples=2
rows=0
cache_args=()
global_metrics=1
dry=0
usage() {
  echo 'usage: export_mermaid_mtp.sh [--gguf FILE] [--mtp FILE] [--prompt-file FILE] [--output-dir DIR] [--samples 2..16] [--rows 1|2|4|8] [--no-cache-counters] [--no-mermaid-global-metrics] [--dry-run]'
  echo 'Writes mtp_m1.mmd, mtp_m2.mmd, mtp_m4.mmd and mtp_m8.mmd; M means active target rows.'
  echo 'Target-only timestamps/resources plus separate hardware L1/L3/GPU byte counter replays by default.'
  echo 'Separate GPU-wide OA L3-queue and XVE SENDWR stall replays are enabled by default.'
  echo 'Draft work, acceptance and emitted-token throughput are excluded.'
  exit "${1:-2}"
}
while (($#)); do
  case $1 in
    --help|-h) usage 0 ;;
    --dry-run) dry=1;shift ;;
    --no-cache-counters) cache_args=(--no-cache-counters);shift ;;
    --mermaid-global-metrics) global_metrics=1;shift ;;
    --no-mermaid-global-metrics) global_metrics=0;shift ;;
    --gguf|--mtp|--prompt-file|--output-dir|--samples|--rows)
      (($#>=2)) && [[ -n $2 ]] || usage
      case $1 in
        --gguf) model=$2 ;; --mtp) draft=$2 ;; --prompt-file) prompt=$2 ;;
        --output-dir) output=$2 ;; --samples) samples=$2 ;;
        --rows) [[ $2 =~ ^(1|2|4|8)$ ]] || usage;rows=$2 ;;
      esac
      shift 2 ;;
    *) usage ;;
  esac
done
[[ $samples =~ ^([2-9]|1[0-6])$ ]] || usage
variants=(1 2 4 8)
if ((rows)); then variants=("$rows");fi
if ((dry)); then
  for variant in "${variants[@]}"; do
    printf '%q ' "$repo/build/mtp_graph_capture" "$model" "$draft" "$prompt" "$output" "$samples" --rows "$variant" "${cache_args[@]}"
    printf '\n'
    if ((global_metrics));then
      printf '%q ' "$repo/scripts/mermaid_mtp_oa_export.sh" "$output/mtp_m$variant.mmd" "$variant" "$model" "$draft" "$prompt"
      printf '\n'
    fi
  done
  exit 0
fi
for path in "$model" "$draft" "$prompt"; do
  [[ -f $path ]] || { echo "Missing capture input: $path" >&2;exit 1; }
done
model=$(realpath -- "$model");draft=$(realpath -- "$draft");prompt=$(realpath -- "$prompt")
output=$(realpath -m -- "$output")
# Serialize the compiler and GPU with both queues. Reuse an inherited locked
# file description so an outer flock never causes this wrapper to wait on itself.
for path in /tmp/zero-gpu-benchmark.lock "/tmp/zero-arc140t-gpu-$UID.lock"; do
  inherited=0
  for descriptor in /proc/$$/fd/*; do
    if [[ $descriptor -ef $path ]] && flock -xn "${descriptor##*/}"; then inherited=1;break;fi
  done
  if ((!inherited)); then exec {gpu_fd}>>"$path";flock -x "$gpu_fd";fi
done
configure=(-S "$repo" -B "$repo/build")
if [[ ! -f $repo/build/CMakeCache.txt ]]; then
  configure+=(-DCMAKE_BUILD_TYPE=Release)
  deps=${ZERO_VULKAN_DEPS:-$HOME/opt/vulkan-build-deps}
  [[ ! -x $deps/bin/glslc ]] || configure+=("-DGLSLC=$deps/bin/glslc")
  [[ ! -d $deps/root/usr/include/vulkan ]] || configure+=("-DVulkan_INCLUDE_DIR=$deps/root/usr/include")
fi
cmake "${configure[@]}"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-2}" --target mtp_graph_capture
mkdir -p "$repo/build/mtp-mermaid"
# Keep the existing per-process time/memory limits as counter replays add work.
# Each variant receives its own guard and complete model/context initialization.
stamp=$(date -u +%Y%m%dT%H%M%SZ)
for variant in "${variants[@]}"; do
  log=$repo/build/mtp-mermaid/capture-$stamp-m$variant.log
  status=0
  (cd -- "$repo" && bash scripts/benchmark_gpu_guard.sh "mtp-mermaid-m$variant" "$log" \
    ./build/mtp_graph_capture "$model" "$draft" "$prompt" "$output" "$samples" --rows "$variant" "${cache_args[@]}") || status=$?
  cat "$log"
  ((status==0)) || exit "$status"
  if ((global_metrics));then
    "$repo/scripts/mermaid_mtp_oa_export.sh" "$output/mtp_m$variant.mmd" "$variant" "$model" "$draft" "$prompt"
  fi
done
