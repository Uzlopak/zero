#!/usr/bin/env bash
# Build the inference engine and its Level Zero kernels in build/.
set -euo pipefail

usage() {
  cat <<'EOF2'
usage: scripts/build.sh [-DNAME=VALUE ...]

Build zero and its assembled kernels (build/ze) in the repository's
build/ directory. Defaults to Release; -D options override CMake settings.
The script can be run from any working directory.

Environment:
  CMAKE_BUILD_PARALLEL_LEVEL  Build job count (default: available CPUs)

Examples:
  ./scripts/build.sh
  CMAKE_BUILD_PARALLEL_LEVEL=4 ./scripts/build.sh
  ./scripts/build.sh -DCMAKE_BUILD_TYPE=Debug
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
cmake -S "$repo" -B "$repo/build" -DCMAKE_BUILD_TYPE=Release "$@"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}" --target zero

printf '\nBuilt engine: %s/build/zero\n' "$repo"
printf 'The kernels are assembled next to it in %s/build/ze.\n' "$repo"
