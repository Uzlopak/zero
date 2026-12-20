#!/usr/bin/env bash
# Run zero with --trace-graph, with hardware counters where a Metrics Library that can read them is installed.
set -euo pipefail

usage() {
  cat <<'EOF2'
usage: scripts/trace_graph.sh ZERO_ARGS...

Run build/zero and write each traced phase as a Mermaid flowchart, DIR/PHASE.mmd.
Adds "--trace decode" and "--trace-graph build/trace" unless ZERO_ARGS give their own.
Open a graph with scripts/mermaid_viewer.html.

Environment:
  ZERO              the binary (default: build/zero)
  ZERO_METRICS_LIB  directory of the Metrics Library for hardware counters
                    (default: ~/.local/opt/unitrace-arc140t/lib/arc140t)
  ZERO_COUNTERS=0   trace without hardware counters

Examples:
  scripts/trace_graph.sh -m MODEL --ple TABLE -p "Why is the sky blue?" -n 32
  scripts/trace_graph.sh -m MODEL --ple TABLE -p "Hello" --trace prefill,decode --trace-graph /tmp/graphs
  scripts/trace_graph_vision.sh -m MODEL --ple TABLE --mmproj PROJECTOR --image IMAGE -p "Describe it" -n 1
  scripts/trace_graph_asr.sh --audio FILE.wav
EOF2
}

case "${1-}" in
  ""|-h|--help) usage; exit 0 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
zero=${ZERO:-$root/build/zero}
[ -x "$zero" ] || { echo "no binary at $zero; build it with scripts/build.sh" >&2; exit 1; }

trace=(--trace decode)
graph=(--trace-graph "$root/build/trace")
for argument in "$@"; do
  case "$argument" in
    --trace) trace=() ;;
    --trace-graph) graph=() ;;
  esac
done

library=${ZERO_METRICS_LIB:-$HOME/.local/opt/unitrace-arc140t/lib/arc140t}
if [ "${ZERO_COUNTERS:-1}" = 0 ]; then
  unset ZET_ENABLE_METRICS
elif [ -d "$library" ]; then
  export ZET_ENABLE_METRICS=1 UNITRACE_ARL_OA_CLOCK_FIX=1
  export LD_LIBRARY_PATH="$library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
else
  echo "no Metrics Library at $library: tracing without hardware counters" >&2
fi

[ ${#graph[@]} -eq 0 ] || echo "graphs: ${graph[1]}" >&2
exec "$zero" "$@" ${trace[@]+"${trace[@]}"} ${graph[@]+"${graph[@]}"}
