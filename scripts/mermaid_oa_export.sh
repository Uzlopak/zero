#!/usr/bin/env bash
# Caller holds the cooperative GPU lock. No nested lock is acquired here.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
output=$1
mode=$2
shift 2
logs=$output.oa
mkdir -p -- "$logs"
section=$(mktemp)
trap 'rm -f -- "$section" "$logs/capture.mmd"' EXIT
identity() { grep -o 'workload=[^<]* graph=[^<]*' "$1" | head -1; }
primary_identity=$(identity "$output")
[[ -n $primary_identity ]] || { echo 'Missing workload identity in main graph' >&2; exit 1; }
primary_device=$(grep -o 'vendorID=[0-9]* deviceID=[0-9]*' "$output" | head -1)
[[ -n $primary_device ]] || { echo 'Missing device identity in main graph' >&2; exit 1; }
{
  echo '  subgraph global_oa["Global workload metrics: Level Zero OA"]'
  echo '    oa_scope["GPU-wide separate workload replays; one measured forward/prefill after regular warmup'
  echo '      <br/>Synchronized START/ACK and END/ACK exclude setup, uploads, decode prompt prefill and warmup'
  echo '      <br/>OA reporting quantizes window boundaries to the sampling period; host submission/readback gaps remain'
  echo '      <br/>Other GPU clients may contribute; cooperative flock does not isolate the device'
  echo '      <br/>No dispatch attribution, L2 relabeling, cross-group hit ratio or miss-to-stall causal claim'
  echo '      <br/>Separate groups; Vulkan cache queries disabled in OA replays; Ext13/14 banks 0-3/4-7, Ext173 XeCore0/XVE0/Thread0 only'
  echo '      <br/>Percent values are GpuTime-weighted API means, not lost nanoseconds'
  echo '      <br/>SUPERQ_FULL: request queue slots waiting for response; SENDWR: sampled thread waiting for SEND to write GRF'
  printf '      <br/>%s; mode=%s; exact replay command and SHA256 provenance in companion .mmd.oa directory"]\n' "$primary_identity" "$mode"
} > "$section"
{
  printf 'mode=%s\n' "$mode"
  echo 'effective_oa_samples=1 (internal inherited-socket replay overrides regular CLI count)'
  printf 'command='; printf '%q ' "$@"; printf '\n'
  git -C "$repo" rev-parse HEAD
  sha256sum "$repo/build/zero"
  sha256sum "$repo/scripts/mermaid_oa_capture.cpp" "$repo/scripts/mermaid_oa_render.awk" \
    "$repo/src/model_graph_measure.cpp" "$repo/src/mermaid_oa_window.hpp"
  sha256sum "$output"
  for ((i=1;i<=$#;i++)); do
    if [[ ${!i} == --gguf || ${!i} == --prompt-file ]]; then
      j=$((i+1)); sha256sum -- "${!j}"
    fi
  done
} > "$logs/provenance.txt"
if ! c++ -std=c++23 -O2 -fno-exceptions "$repo/scripts/mermaid_oa_capture.cpp" -lze_loader -o "$repo/build/mermaid_oa_capture" > "$logs/build.log" 2>&1; then
  echo '    oa_unavailable["Level Zero OA unavailable: optional collector could not be built; see companion build.log"]' >> "$section"
else
  for group in Ext6 Ext236 Ext13 Ext14 Ext173; do
    # Each group repeats the identical export command. The primary graph and
    # dispatch timing/byte samples are never overwritten by OA-instrumented runs.
    command=("$@")
    for ((i=0;i<${#command[@]};i++)); do
      if [[ ${command[i]} == --dump-mermaid ]]; then command[i+1]=$logs/capture.mmd; fi
    done
    if env ZET_ENABLE_METRICS=1 "$repo/build/mermaid_oa_capture" "$group" "${command[@]}" > "$logs/$group.log" 2> "$logs/$group.stderr" &&
       [[ $(identity "$logs/capture.mmd") == "$primary_identity" ]] &&
       [[ $(grep '^vendorID=' "$logs/$group.log") == "$primary_device" ]] &&
       awk -v group="$group" -f "$repo/scripts/mermaid_oa_render.awk" "$logs/$group.log" > "$logs/$group.mmd"; then
      printf '%s\n' "$primary_identity" > "$logs/$group.identity"
      cat "$logs/$group.mmd" >> "$section"
    else
      printf '    oa_%s["%s unavailable or invalid; no metric reported; see companion capture log"]\n' "$group" "$group" >> "$section"
    fi
  done
fi
echo '  end' >> "$section"
# Append within the existing flowchart, before trailing style directives is also
# valid Mermaid; subgraphs can follow existing nodes and edges.
cat "$section" >> "$output"
