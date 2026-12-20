#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
cmake -S . -B build
cmake --build build --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-4}" --target \
  vision_native_handoff_test vision_native_handoff vision_native_handoff_pipeline vision_native_handoff_capture
