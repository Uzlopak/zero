#!/usr/bin/env bash
# Independent CPU fixtures exercise the MTP OA join, guards and stale-evidence rejection.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,src,build,bin}
printf 'gitdir: %s\n' "$(git -C "$repo" rev-parse --absolute-git-dir)" > "$tmp/.git"
cp "$repo/scripts/mermaid_mtp_oa_export.sh" "$tmp/scripts/"
cp "$repo"/scripts/mermaid_oa_{render.awk,capture.cpp} "$tmp/scripts/"
cp "$repo"/src/{mtp_graph_capture.cpp,mtp_graph_options.hpp,mermaid_oa_window.hpp} "$tmp/src/"
printf 'model\n' > "$tmp/model.gguf"
printf 'draft\n' > "$tmp/draft"
printf 'prompt\n' > "$tmp/prompt"
cat > "$tmp/primary.mmd" <<'GRAPH'
%% Actual target graph: active_rows=2 capacity=4; not a full adaptive-round profile.
flowchart TD
  capture["revision=fixture tree=clean<br/>device=Arc vendorID=32902 deviceID=32081 driverVersion=1 apiVersion=1 queueFamily=0<br/>workload=mtp-target-active2-capacity4:123 graph=456<br/>gpu_pass_ms mean=123 n=2"]
  cache_status["VK_KHR_performance_query"]
GRAPH
cat > "$tmp/build/mtp_graph_capture" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ $6 == --rows && $7 == 2 && $8 == --no-cache-counters && $9 == --counter-queue ]]
mkdir -p "$4"
output=$4/mtp_m2.mmd
cp "$OA_FIXTURE/primary.mmd" "$output"
case ${OA_CASE:-} in
  identity) sed -i 's/graph=456/graph=999/' "$output" ;;
  queue) sed -i 's/queueFamily=0/queueFamily=1/' "$output" ;;
  source) sed -i 's/tree=clean/tree=dirty/' "$output" ;;
  rows) sed -i 's/active_rows=2/active_rows=4/' "$output" ;;
esac
STUB
cat > "$tmp/bin/c++" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ ${OA_CASE:-} != missing ]] || exit 1
cp "$OA_FIXTURE/collector" "${!#}"
STUB
cat > "$tmp/scripts/benchmark_gpu_guard.sh" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ $1 == mtp-oa-m2-* ]]
printf '%s\n' "$1" >> "$OA_FIXTURE/guards"
log=$2;shift 2
"$@" > "$log" 2>&1
printf '{"exit":0,"stopped":0}\n' > "$log.memory.json"
STUB
cat > "$tmp/collector" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ $ZET_ENABLE_METRICS == 1 ]]
group=$1;shift
"$@"
[[ ${OA_CASE:-} != failed ]] || exit 12
cat <<'LOG'
vendorID=32902 deviceID=32081
samplingPeriod=851968
child=0 chunks=2 dropped=0 wall_seconds=0.01
metric=GpuTime unit=ns count=4 sum=3407872 description=Time
LOG
printf 'candidate=%s sampling=2 domain=3 metrics=27\n' "$group"
if [[ ${OA_CASE:-} == schema ]];then echo 'metric=wrong unit=percent count=4 sum=0';exit 0;fi
percent() {
  printf 'weighted_metric=%s mean_percent=12.5 duration_ns=3407872\nmetric=%s unit=percent count=4 sum=50 description=Stall\n' "$1" "$1"
}
case $group in
  Ext13) for bank in {0..3};do percent "L3_SUPERQ_FULL_L3BANK$bank";done ;;
  Ext14) for bank in {4..7};do percent "L3_SUPERQ_FULL_L3BANK$bank";done ;;
  Ext173) percent XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0 ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$tmp/build/mtp_graph_capture" "$tmp/bin/c++" "$tmp/collector"
export PATH="$tmp/bin:$PATH" OA_FIXTURE="$tmp"
for scenario in valid missing failed schema identity queue source rows;do
  # Seed successes before each failure; no previous OA fragment may survive.
  for attempt in valid "$scenario";do
    export OA_CASE=$attempt
    cp "$tmp/primary.mmd" "$tmp/output.mmd"
    "$tmp/scripts/mermaid_mtp_oa_export.sh" "$tmp/output.mmd" 2 "$tmp/model.gguf" "$tmp/draft" "$tmp/prompt"
  done
  output=$tmp/output.mmd
  [[ $(grep -c 'gpu_pass_ms mean=123 n=2' "$output") == 1 ]]
  if [[ $scenario == valid ]];then
    [[ $(grep -c 'oa_Ext.*GPU-wide synchronized workload window' "$output") == 3 ]]
    grep -q 'XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0: 12.5 percent' "$output"
    grep -q 'no dispatch attribution' "$output"
    [[ $(wc -l < "$output.oa/Ext173.identity") == 1 ]]
    grep -q 'effective_oa_samples=1' "$output.oa/provenance.txt"
  else
    ! grep -q 'oa_Ext.*GPU-wide synchronized workload window' "$output"
    for group in Ext13 Ext14 Ext173;do
      [[ ! -e $output.oa/$group.identity && ! -e $output.oa/$group.mmd ]]
    done
  fi
done
[[ $(wc -l < "$tmp/guards") -gt 3 ]]
