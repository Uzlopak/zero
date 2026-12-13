#!/usr/bin/env bash
# The startup graph only, build/trace/startup.mmd: scripts/trace_graph_startup.sh ZERO_ARGS... (see trace_graph.sh --help).
set -euo pipefail
script=$(dirname "$0")/trace_graph.sh
case "${1-}" in
  ""|-h|--help) exec "$script" --help ;;
esac
exec "$script" "$@" --trace startup
