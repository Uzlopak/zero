#!/usr/bin/env bash
# Capture actual MTP target graphs; active M2 currently uses capacity M4.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
draft=${ZERO_MTP_WEIGHTS:-$HOME/models/inkling-2-mini-dspark/mtp.safetensors}
prompt=$repo/prompts/qa200.txt
output=$repo/mermaid
samples=2
dry=0
usage() {
  echo 'usage: export_mermaid_mtp.sh [--gguf FILE] [--mtp FILE] [--prompt-file FILE] [--output-dir DIR] [--samples 2..16] [--dry-run]'
  echo 'Writes mtp_m1.mmd, mtp_m2.mmd, mtp_m4.mmd and mtp_m8.mmd; M means active target rows.'
  echo 'Target-only timestamps/resources; draft work, acceptance and emitted-token throughput are excluded.'
  exit "${1:-2}"
}
while (($#)); do
  case $1 in
    --help|-h) usage 0 ;;
    --dry-run) dry=1;shift ;;
    --gguf|--mtp|--prompt-file|--output-dir|--samples)
      (($#>=2)) && [[ -n $2 ]] || usage
      case $1 in
        --gguf) model=$2 ;; --mtp) draft=$2 ;; --prompt-file) prompt=$2 ;;
        --output-dir) output=$2 ;; --samples) samples=$2 ;;
      esac
      shift 2 ;;
    *) usage ;;
  esac
done
[[ $samples =~ ^([2-9]|1[0-6])$ ]] || usage
if ((dry)); then
  printf '%q ' "$repo/build/mtp_graph_capture" "$model" "$draft" "$prompt" "$output" "$samples"
  printf '\n'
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
log=$repo/build/mtp-mermaid/capture-$(date -u +%Y%m%dT%H%M%SZ).log
status=0
(cd -- "$repo" && bash scripts/benchmark_gpu_guard.sh mtp-mermaid "$log" \
  ./build/mtp_graph_capture "$model" "$draft" "$prompt" "$output" "$samples") || status=$?
cat "$log"
exit "$status"
