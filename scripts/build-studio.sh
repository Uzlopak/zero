#!/bin/sh
# Build the kernel studio, which the normal build leaves out: its tools, CPU references and assembly variants.
# The build directory is left with ZERO_STUDIO off, so a later `cmake --build build` skips the studio again.
# Usage: build-studio.sh [--test]   (--test: also run the studio's tests)
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
build=$here/build
case ${1:-} in ''|--test) ;; *) echo "usage: build-studio.sh [--test]" >&2; exit 2 ;; esac
cmake -S "$here" -B "$build" -DZERO_STUDIO=ON > /dev/null
trap 'cmake -S "$here" -B "$build" -DZERO_STUDIO=OFF > /dev/null' EXIT
cmake --build "$build" --parallel 4
"$here/scripts/studio_build.sh"
if [ "${1:-}" = --test ]; then ctest --test-dir "$build" --output-on-failure -R '^ze_studio'; fi
