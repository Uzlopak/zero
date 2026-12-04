#!/usr/bin/env bash
# Caller holds both GPU locks. OA observes the device, never an individual dispatch.
set -euo pipefail
(($#==5)) || { echo 'usage: mermaid_mtp_oa_export.sh OUTPUT ROWS MODEL DRAFT PROMPT' >&2;exit 2; }
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
output=$1;rows=$2;model=$3;draft=$4;prompt=$5
case $rows in 1) capacity=1 ;; 2|4) capacity=4 ;; 8) capacity=8 ;; *) exit 2 ;; esac
logs=$output.oa
mkdir -p -- "$logs/replay"
groups=(Ext13 Ext14 Ext173)
for group in "${groups[@]}";do
  rm -f -- "$logs/$group.identity" "$logs/$group.mmd" "$logs/$group.replay.mmd" "$logs/$group.log" "$logs/$group.stderr" "$logs/$group.log.memory.json"
done
# This section is always last. Replace it on reruns, including unsuccessful ones.
awk '/^  subgraph mtp_oa\[/{exit} {print}' "$output" > "$logs/primary.mmd"
section=$(mktemp "$logs/section.XXXXXX")
completed=$(mktemp "$logs/complete.XXXXXX")
replay=$logs/replay/mtp_m$rows.mmd
trap 'rm -f -- "$section" "$completed" "$replay"' EXIT
identity() { grep -o 'workload=[^<]* graph=[^<]*' "$1" | head -1; }
source_id() { grep -o 'revision=[^<]*' "$1" | head -1; }
device_id() { grep -o 'vendorID=[0-9]* deviceID=[0-9]* driverVersion=[0-9]* apiVersion=[0-9]* queueFamily=[0-9]*' "$1" | head -1; }
primary_identity=$(identity "$logs/primary.mmd")
primary_source=$(source_id "$logs/primary.mmd")
primary_device=$(device_id "$logs/primary.mmd")
[[ -n $primary_identity && -n $primary_source && -n $primary_device ]] || { echo 'Incomplete primary MTP identity' >&2;exit 1; }
grep -q "^%% Actual target graph: active_rows=$rows capacity=$capacity;" "$logs/primary.mmd" || exit 1
queue_args=()
# Preserve the primary queue selection while disabling all Vulkan cache queries.
if grep -q 'VK_KHR_performance_query' "$logs/primary.mmd";then queue_args=(--counter-queue);fi
command=("$repo/build/mtp_graph_capture" "$model" "$draft" "$prompt" "$logs/replay" 2 --rows "$rows" --no-cache-counters "${queue_args[@]}")
{
  echo '  subgraph mtp_oa["MTP target stalls: Level Zero OA"]'
  echo '    oa_scope["Three separate GPU-wide target replays; one measured forward/verify after one excluded warmup'
  printf '      <br/>active_rows=%s verifier_capacity=%s; drafting, prefill, acceptance and rollback excluded\n' "$rows" "$capacity"
  echo '      <br/>Synchronized START/ACK and END/ACK surround target execution and readback; MTP context update included'
  echo '      <br/>Timestamp and byte-counter statistics above remain from the primary capture'
  echo '      <br/>Vulkan performance queries disabled; primary queue, source and workload identities checked'
  echo '      <br/>GPU-wide observations: no dispatch attribution; other GPU clients can contribute'
  echo '      <br/>OA window boundaries are quantized by the sampling period; host submission/readback gaps remain'
  echo '      <br/>Ext13/14: L3 banks 0-3/4-7 request queue slots waiting for responses'
  echo '      <br/>Ext173: XeCore0/XVE0/Thread0 waiting for SEND to write a GRF; not all GPU threads'
  echo '      <br/>Percentages are GpuTime-weighted API means, not lost-time shares; no miss-to-stall causal claim'
  printf '      <br/>%s; exact commands, hashes, raw logs and per-replay guards in companion .mmd.oa directory"]\n' "$primary_identity"
} > "$section"
{
  echo 'mode=mtp-target; effective_oa_samples=1; excluded_warmup=1'
  printf 'active_rows=%s verifier_capacity=%s\n' "$rows" "$capacity"
  printf 'command=';printf '%q ' "${command[@]}";printf '\n'
  printf '%s\n' "$primary_identity" "$primary_source" "$primary_device"
  git -C "$repo" rev-parse HEAD
  sha256sum "$repo/build/mtp_graph_capture" "$repo/scripts/mermaid_oa_capture.cpp" \
    "$repo/scripts/mermaid_oa_render.awk" "$repo/scripts/mermaid_mtp_oa_export.sh" \
    "$repo/src/mtp_graph_capture.cpp" "$repo/src/mtp_graph_options.hpp" "$repo/src/mermaid_oa_window.hpp"
  sha256sum -- "$logs/primary.mmd" "$model" "$draft" "$prompt"
} > "$logs/provenance.txt"
capture_group() {
  local group=$1
  rm -f -- "$replay"
  bash "$repo/scripts/benchmark_gpu_guard.sh" "mtp-oa-m$rows-$group" "$logs/$group.log" \
    env ZET_ENABLE_METRICS=1 "$repo/build/mermaid_oa_capture" "$group" "${command[@]}" 2> "$logs/$group.stderr" || return 1
  [[ $(identity "$replay") == "$primary_identity" && $(source_id "$replay") == "$primary_source" &&
      $(device_id "$replay") == "$primary_device" ]] || return 1
  grep -q "^%% Actual target graph: active_rows=$rows capacity=$capacity;" "$replay" || return 1
  local collector_device=${primary_device%% driverVersion=*}
  [[ $(grep '^vendorID=' "$logs/$group.log") == "$collector_device" ]] || return 1
  awk -v group="$group" -f "$repo/scripts/mermaid_oa_render.awk" "$logs/$group.log" > "$logs/$group.mmd" || return 1
  cp -- "$replay" "$logs/$group.replay.mmd" || return 1
  printf '%s\n' "$primary_identity" > "$logs/$group.identity"
}
if ! c++ -std=c++23 -O2 -fno-exceptions "$repo/scripts/mermaid_oa_capture.cpp" -lze_loader -o "$repo/build/mermaid_oa_capture" > "$logs/build.log" 2>&1;then
  echo '    oa_unavailable["Level Zero OA collector unavailable; no stall metrics reported; see companion build.log"]' >> "$section"
else
  sha256sum "$repo/build/mermaid_oa_capture" >> "$logs/provenance.txt"
  for group in "${groups[@]}";do
    printf 'MTP OA active_rows=%s group=%s\n' "$rows" "$group" >&2
    if capture_group "$group";then
      cat "$logs/$group.mmd" >> "$section"
    else
      rm -f -- "$logs/$group.identity" "$logs/$group.mmd" "$logs/$group.replay.mmd"
      printf '    oa_%s["%s unavailable or invalid; no stall value reported; see companion log"]\n' "$group" "$group" >> "$section"
    fi
  done
fi
echo '  end' >> "$section"
cat "$logs/primary.mmd" "$section" > "$completed"
mv -- "$completed" "$output"
