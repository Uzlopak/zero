#!/usr/bin/env bash
# Caller holds the cooperative GPU lock. No nested lock is acquired here.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
output=$1
mode=$2
shift 2
logs=$output.oa
mkdir -p -- "$logs"
groups=(Ext6 Ext236 Ext13 Ext14 Ext173 ComputeOverview)
# A failed rerun must not inherit successful evidence from a previous capture,
# including when the optional collector cannot be built at all this time.
for group in "${groups[@]}"; do
  rm -f -- "$logs/$group.identity" "$logs/$group.mmd" "$logs/$group.startup.mmd" "$logs/$group.log" "$logs/$group.stderr"
done
section=$(mktemp)
trap 'rm -f -- "$section" "$logs/capture.mmd"' EXIT
identity() {
  if [[ $mode == startup ]]; then
    # Startup has no dispatch graph. Compare the complete configuration/device
    # header while excluding only its independently observed wall duration.
    sed -n 's/^  startup\["\(.*\)"\]$/\1/p' "$1" | sed 's@<br/>startup_wall_ms=[^<]*@@'
  else
    grep -o 'workload=[^<]* graph=[^<]*' "$1" | head -1
  fi
}
primary_identity=$(identity "$output")
[[ -n $primary_identity ]] || { echo 'Missing capture identity in main graph' >&2; exit 1; }
primary_device=$(grep -o 'vendorID=[0-9]* deviceID=[0-9]*' "$output" | head -1)
[[ -n $primary_device ]] || { echo 'Missing device identity in main graph' >&2; exit 1; }
{
  echo '  subgraph global_oa["Global workload metrics: Level Zero OA"]'
  if [[ $mode == startup ]]; then
    echo '    oa_scope["GPU-wide separate startup replays; one initialization per process; no prompt, warmup or inference'
    echo '      <br/>START/ACK before GGUF open and StartupTrace; END/ACK after initialized runner and synchronized preparation, before serialization/teardown'
    echo '      <br/>First startup_wall_ms is the separate normal capture; OA replay times are not substituted'
    echo '      <br/>CPU and file I/O can dominate: GpuTime sums reported OA intervals, not GPU busy time; low or zero GPU events may be valid'
    echo '      <br/>OS page cache and driver caches are not reset: repeated startup, not a cold-start measurement'
  else
    echo '    oa_scope["GPU-wide separate workload replays; one measured forward/prefill after regular warmup'
    echo '      <br/>Synchronized START/ACK and END/ACK exclude setup, uploads, decode prompt prefill and warmup'
  fi
  echo '      <br/>OA reporting quantizes window boundaries to the sampling period; host submission/readback gaps remain'
  echo '      <br/>Other GPU clients may contribute; cooperative flock does not isolate the device'
  echo '      <br/>No dispatch attribution, L2 relabeling, cross-group hit ratio or miss-to-stall causal claim'
  echo '      <br/>Separate groups; Vulkan cache queries disabled in OA replays; Ext13/14 banks 0-3/4-7, Ext173 XeCore0/XVE0/Thread0 only'
  echo '      <br/>Percent values are GpuTime-weighted API means, not lost nanoseconds'
  echo '      <br/>ComputeOverview: window byte totals; Vulkan per-dispatch GPU Memory Byte Read has measured about 4x low on Arc 140T'
  echo '      <br/>SUPERQ_FULL: request queue slots waiting for response; SENDWR: sampled thread waiting for SEND to write GRF'
  printf '      <br/>%s; mode=%s; exact replay command and SHA256 provenance in companion .mmd.oa directory"]\n' "$primary_identity" "$mode"
} > "$section"
{
  printf 'mode=%s\n' "$mode"
  if [[ $mode == startup ]]; then
    echo 'effective_oa_initializations=1 per process; no prompt, warmup or inference; first primary startup time retained'
  else
    echo 'effective_oa_samples=1 (internal inherited-socket replay overrides regular CLI count)'
  fi
  printf 'command='; printf '%q ' "$@"; printf '\n'
  git -C "$repo" rev-parse HEAD
  sha256sum -- "$1"
  sha256sum "$repo/scripts/mermaid_oa_capture.cpp" "$repo/scripts/mermaid_oa_render.awk" \
    "$repo/src/model_graph_measure.cpp" "$repo/src/model_startup_capture.cpp" "$repo/src/mermaid_oa_window.hpp"
  sha256sum "$output"
  for ((i=1;i<=$#;i++)); do
    if [[ ${!i} == --gguf || ${!i} == --prompt-file ]]; then
      j=$((i+1)); sha256sum -- "${!j}"
    fi
  done
} > "$logs/provenance.txt"
capture_group() {
  local group=$1 startup_wall=
  rm -f -- "$logs/capture.mmd"
  env ZET_ENABLE_METRICS=1 "$repo/build/mermaid_oa_capture" "$group" "${command[@]}" > "$logs/$group.log" 2> "$logs/$group.stderr" || return 1
  [[ $(identity "$logs/capture.mmd") == "$primary_identity" ]] || return 1
  [[ $(grep '^vendorID=' "$logs/$group.log") == "$primary_device" ]] || return 1
  if [[ $mode == startup ]]; then
    startup_wall=$(grep -m1 -o 'startup_wall_ms=[0-9.]*' "$logs/capture.mmd" | cut -d= -f2)
    [[ $startup_wall =~ ^[0-9]+\.[0-9]+$ ]] || return 1
  fi
  awk -v group="$group" -v startup_wall="$startup_wall" -f "$repo/scripts/mermaid_oa_render.awk" "$logs/$group.log" > "$logs/$group.mmd" || return 1
  if [[ $mode == startup ]]; then cp -- "$logs/capture.mmd" "$logs/$group.startup.mmd" || return 1; fi
  printf '%s\n' "$primary_identity" > "$logs/$group.identity"
}
if ! c++ -std=c++23 -O2 -fno-exceptions "$repo/scripts/mermaid_oa_capture.cpp" -lze_loader -o "$repo/build/mermaid_oa_capture" > "$logs/build.log" 2>&1; then
  echo '    oa_unavailable["Level Zero OA unavailable: optional collector could not be built; see companion build.log"]' >> "$section"
else
  for group in "${groups[@]}"; do
    # Each group repeats the identical export command. The primary graph and
    # dispatch timing/byte samples are never overwritten by OA-instrumented runs.
    command=("$@")
    for ((i=0;i<${#command[@]};i++)); do
      if [[ ${command[i]} == --dump-mermaid ]]; then command[i+1]=$logs/capture.mmd; fi
    done
    if capture_group "$group"; then
      cat "$logs/$group.mmd" >> "$section"
    else
      rm -f -- "$logs/$group.identity" "$logs/$group.mmd" "$logs/$group.startup.mmd"
      printf '    oa_%s["%s unavailable or invalid; no metric reported; see companion capture log"]\n' "$group" "$group" >> "$section"
    fi
  done
fi
echo '  end' >> "$section"
# Append within the existing flowchart, before trailing style directives is also
# valid Mermaid; subgraphs can follow existing nodes and edges.
cat "$section" >> "$output"
