#!/usr/bin/env bash
# Build the inference engine, benchmark and their shaders in build/.
set -euo pipefail

usage() {
  cat <<'EOF'
usage: scripts/build.sh [-DNAME=VALUE ...]

Build zero (engine), zero-bench and shaders in the repository's
build/ directory. Defaults to Release; -D options override CMake settings.
The script can be run from any working directory.

Environment:
  CMAKE_BUILD_PARALLEL_LEVEL  Build job count (default: available CPUs)
  ZERO_VULKAN_DEPS           Local Vulkan tools/headers directory
                            (default: ~/opt/vulkan-build-deps)

Examples:
  ./scripts/build.sh
  CMAKE_BUILD_PARALLEL_LEVEL=4 ./scripts/build.sh
  ./scripts/build.sh -DCMAKE_BUILD_TYPE=Debug
EOF
}

for option in "$@"; do
  case $option in
    --help|-h) usage; exit 0 ;;
    -D?*=*) ;;
    *) printf 'Unsupported option: %s\n' "$option" >&2; usage >&2; exit 2 ;;
  esac
done

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
configure=(-S "$repo" -B "$repo/build" -DCMAKE_BUILD_TYPE=Release)
if [[ ! -f $repo/build/CMakeCache.txt ]]; then
  # Match the local Vulkan toolchain hints used by export_mermaid.sh.
  deps=${ZERO_VULKAN_DEPS:-$HOME/opt/vulkan-build-deps}
  loader=/usr/lib/x86_64-linux-gnu/libvulkan.so.1
  [[ ! -x $deps/bin/glslc ]] || configure+=("-DGLSLC=$deps/bin/glslc")
  [[ ! -d $deps/root/usr/include/vulkan ]] || configure+=("-DVulkan_INCLUDE_DIR=$deps/root/usr/include")
  [[ ! -e $loader ]] || configure+=("-DVulkan_LIBRARY=$loader")
fi
cmake "${configure[@]}" "$@"
cmake --build "$repo/build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}" \
  --target shaders zero zero-bench

printf '\nBuilt engine: %s/build/zero\n' "$repo"
printf 'Built benchmark: %s/build/zero-bench\n' "$repo"
printf 'Run both from %s so they can load shaders from build/.\n' "$repo"
