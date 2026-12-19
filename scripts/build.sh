#!/usr/bin/env bash
# Build the inference engine and its Level Zero kernels in build/.
set -euo pipefail

usage() {
  cat <<'EOF2'
usage: scripts/build.sh [-DNAME=VALUE ...]

Build zero and its assembled kernels (build/ze) in the repository's
build/ directory. Defaults to Release with the bundled web UI and mmproj
using the GPU-enabled mtmd build in $HOME/workspace/llama.cpp. For SYCL,
source /opt/intel/oneapi/setvars.sh before building and running zero.
Run from any directory. Pass -D options to override the defaults.

Environment:
  CMAKE_BUILD_PARALLEL_LEVEL  Build job count (default: available CPUs)

Examples:
  ./scripts/build.sh
  CMAKE_BUILD_PARALLEL_LEVEL=4 ./scripts/build.sh
  ./scripts/build.sh -DCMAKE_BUILD_TYPE=Debug
  ./scripts/build.sh -DZERO_LLAMA_CPP_DIR=/path/to/llama.cpp
  ./scripts/build.sh -DZERO_LLAMA_CPP_DIR= -DZERO_BUILD_WEB_UI=OFF
EOF2
}

for option in "$@"; do
  case $option in
    --help|-h) usage; exit 0 ;;
    -D?*=*) ;;
    *) printf 'Unsupported option: %s\n' "$option" >&2; usage >&2; exit 2 ;;
  esac
done

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cmake -S "$repo" -B "$repo/build" -DCMAKE_BUILD_TYPE=Release \
  -DZERO_LLAMA_CPP_DIR="$HOME/workspace/llama.cpp" -DZERO_BUILD_WEB_UI=ON "$@"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}" --target zero

printf '\nBuilt engine: %s/build/zero\n' "$repo"
printf 'The kernels are assembled next to it in %s/build/ze.\n' "$repo"
