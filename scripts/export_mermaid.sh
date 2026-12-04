#!/usr/bin/env bash
# Build, then export a static graph or an explicitly requested profiling capture.
set -euo pipefail
usage() {
  echo 'usage: export_mermaid.sh [--gguf FILE] [--output PATH.mmd] [capture options]' >&2
  echo '  --gguf    model file (default: $ZERO_GGUF, else ~/models/Inkling-2-Mini-UD-Q4_K_XL.gguf)' >&2
  echo '  --output  destination (default: mermaid/<mode>.mmd in the repository root)' >&2
  echo '  --mermaid-profile decode|prefill --prompt TEXT|--prompt-file FILE' >&2
  echo '  --mermaid-profile startup  one measured initialization; no prompt, warmup or inference' >&2
  echo '  --expert-prefill --mermaid-samples N --mermaid-warmup N' >&2
  echo '  --prefill-batch N  packed prefill size (also selects decode profiling prelude)' >&2
  echo '  --mermaid-cache-counters  collect GPU cache bytes in separate fixed-workload runs' >&2
  echo '  --mermaid-global-metrics  optional GPU-wide Level Zero OA startup/decode/prefill captures' >&2
  echo '  --mermaid-hot-pct N --mermaid-warm-pct N --mermaid-hot-blocks N --mermaid-fusion-grf-limit N' >&2
  echo '  --mermaid-block-hot-pct N --mermaid-block-warm-pct N' >&2
  exit "${1:-2}"
}
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
output=
capture=()
profile_mode=
global_metrics=0
while (($#)); do
  case $1 in
    --help|-h) usage 0 ;;
    --mermaid-global-metrics) global_metrics=1; shift ;;
    --gguf|--output)
      (($# >= 2)) && [[ -n $2 ]] || usage
      if [[ $1 == --gguf ]]; then model=$2; else output=$2; fi
      shift 2 ;;
    --expert-prefill|--mermaid-cache-counters) capture+=("$1"); shift ;;
    --mermaid-profile|--prompt|--prompt-file|--prefill-batch|--mermaid-samples|--mermaid-warmup|--mermaid-hot-pct|--mermaid-warm-pct|--mermaid-block-hot-pct|--mermaid-block-warm-pct|--mermaid-hot-blocks|--mermaid-fusion-grf-limit)
      (($# >= 2)) && [[ -n $2 ]] || usage
      [[ $1 != --mermaid-profile ]] || profile_mode=$2
      if [[ $1 == --prompt-file ]]; then
        capture+=("$1" "$(realpath -- "$2")")
      else
        capture+=("$1" "$2")
      fi
      shift 2 ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
done
if ((global_metrics)) && [[ $profile_mode != startup && $profile_mode != decode && $profile_mode != prefill ]]; then
  echo '--mermaid-global-metrics requires startup, decode or prefill' >&2; exit 2
fi
if [[ -z $output ]]; then
  name=${profile_mode:-static}
  if [[ $profile_mode == prefill && " ${capture[*]} " == *' --expert-prefill '* ]]; then name=expert_prefill; fi
  output=$repo/mermaid/$name.mmd
fi
[[ -f $model ]] || { echo "Model not found: $model" >&2; exit 1; }
# Relative paths refer to the caller's directory; the export runs in the repository.
model=$(realpath -- "$model")
output=$(realpath -m -- "$output")

# The iGPU and compiler share system RAM. Serialize configure, build and all
# model replays with the benchmark queue, including across Git worktrees.
lock_gpu() {
  local path=/tmp/zero-arc140t-gpu-$UID.lock fd
  # An outer 'flock FILE command' passes its locked file description to Bash.
  # Opening FILE again would wait on the caller's own lock.
  for fd in /proc/$$/fd/*; do
    if [[ $fd -ef $path ]] && flock -xn "${fd##*/}"; then return 0; fi
  done
  exec {gpu_lock_fd}>>"$path"
  flock -x "$gpu_lock_fd"
}
lock_gpu

configure=(-S "$repo" -B "$repo/build")
if [[ ! -f $repo/build/CMakeCache.txt ]]; then
  configure+=(-DCMAKE_BUILD_TYPE=Release)
  # A local Vulkan toolchain outside the system paths needs explicit hints once.
  deps=${ZERO_VULKAN_DEPS:-$HOME/opt/vulkan-build-deps}
  loader=/usr/lib/x86_64-linux-gnu/libvulkan.so.1
  [[ -x $deps/bin/glslc ]] && configure+=("-DGLSLC=$deps/bin/glslc")
  [[ -d $deps/root/usr/include/vulkan ]] && configure+=("-DVulkan_INCLUDE_DIR=$deps/root/usr/include")
  [[ -e $loader ]] && configure+=("-DVulkan_LIBRARY=$loader")
fi
cmake "${configure[@]}"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-2}" --target zero

# Shader paths are relative to the repository root. The binary also prints the
# graph to stdout, which the file already holds.
(cd -- "$repo" && ./build/zero --gguf "$model" --dump-mermaid "$output" "${capture[@]}" > /dev/null)
if ((global_metrics)); then
  replay=()
  skip=0
  for option in "${capture[@]}"; do
    if ((skip)); then skip=0; continue; fi
    if [[ $option == --mermaid-samples ]]; then skip=1; continue; fi
    [[ $option == --mermaid-cache-counters ]] || replay+=("$option")
  done
  if [[ $profile_mode != startup ]]; then replay+=(--mermaid-samples 2); fi
  (cd -- "$repo" && "$repo/scripts/mermaid_oa_export.sh" "$output" "$profile_mode" \
    "$repo/build/zero" --gguf "$model" --dump-mermaid "$output" "${replay[@]}")
fi

if [[ $profile_mode == startup ]]; then
  grep -m1 -o 'startup_wall_ms=[0-9.]*' "$output"
  grep -m1 -o 'cumulative_allocated_bytes=[0-9]*' "$output"
else
  grep -m1 -o '[0-9]* dispatches, [0-9]* vkCmdPipelineBarrier2 calls' "$output"
  printf 'max GRF=%s\n' "$(grep -o 'GRF=[0-9]*' "$output" | cut -d= -f2 | sort -n | tail -1)"
fi
printf 'Graph: %s\n' "$output"
