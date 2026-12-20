#!/usr/bin/env bash
# The vision graph only, build/trace/vision.mmd: scripts/trace_graph_vision.sh ZERO_ARGS... (see trace_graph.sh --help).
set -euo pipefail
script=$(dirname "$0")/trace_graph.sh
case "${1-}" in
  ""|-h|--help) exec "$script" --help ;;
esac
exec "$script" "$@" --trace vision
