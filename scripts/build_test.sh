#!/usr/bin/env bash
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/scripts" "$work/test home"
cp "$(dirname -- "${BASH_SOURCE[0]}")/build.sh" "$work/scripts/"
export HOME="$work/test home" CMAKE_BUILD_PARALLEL_LEVEL=1

# Exercise CMake's cache and override order without compiling the engine.
cat > "$work/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.20)
project(build_options NONE)
set(ZERO_LLAMA_CPP_DIR "" CACHE PATH "Vision dependencies")
option(ZERO_BUILD_WEB_UI "Bundled UI" OFF)
add_custom_target(zero)
EOF
check_build() {
  local llama=$1 ui=$2
  shift 2
  bash "$work/scripts/build.sh" "$@"
  grep -Fx "ZERO_LLAMA_CPP_DIR:PATH=$llama" "$work/build/CMakeCache.txt"
  grep -Fx "ZERO_BUILD_WEB_UI:BOOL=$ui" "$work/build/CMakeCache.txt"
}

check_build "$HOME/workspace/llama.cpp" ON
check_build "$work/custom llama" OFF "-DZERO_LLAMA_CPP_DIR=$work/custom llama" -DZERO_BUILD_WEB_UI=OFF
check_build "" ON -DZERO_LLAMA_CPP_DIR=
check_build "$HOME/workspace/llama.cpp" ON
