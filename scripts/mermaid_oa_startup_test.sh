#!/usr/bin/env bash
# Exercise the real append/fallback logic without Level Zero or a GPU.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,src,build,bin}
printf 'gitdir: %s\n' "$(git -C "$repo" rev-parse --absolute-git-dir)" > "$tmp/.git"
cp "$repo"/scripts/mermaid_oa_{export.sh,render.awk,capture.cpp} "$tmp/scripts/"
cp "$repo"/src/{model_graph_measure.cpp,model_startup_capture.cpp,mermaid_oa_window.hpp} "$tmp/src/"
printf 'model\n' > "$tmp/model.gguf"
cat > "$tmp/primary.mmd" <<'GRAPH'
flowchart TD
  startup["mode=startup<br/>model=model.gguf<br/>revision=revision tree=clean<br/>device=Arc vendorID=32902 deviceID=32081<br/>startup_wall_ms=1.000<br/>file_bytes=4 tensors=1 vocabulary=2<br/>context_capacity=64 prefill_batch=8 expert_prefill=0<br/>inference_dispatches=0; no warmup or inference; teardown excluded<br/>one observed startup; OS page cache and driver cache are not reset"]
GRAPH
cat > "$tmp/build/zero" <<'STUB'
#!/usr/bin/env bash
set -eu
while (($#)); do
  if [[ $1 == --dump-mermaid ]]; then output=$2; break; fi
  shift
done
sed 's/startup_wall_ms=1.000/startup_wall_ms=2.000/' "$OA_FIXTURE/primary.mmd" > "$output"
if [[ ${OA_CASE:-} == identity ]]; then sed -i 's/prefill_batch=8/prefill_batch=64/' "$output"; fi
STUB
cat > "$tmp/bin/c++" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ ${OA_CASE:-} != missing ]] || exit 1
cp "$OA_FIXTURE/collector" "${!#}"
STUB
cat > "$tmp/collector" <<'STUB'
#!/usr/bin/env bash
set -eu
group=$1
shift
"$@"
[[ ${OA_CASE:-} != invalid ]] || exit 12
[[ ${OA_CASE:-} != empty ]] || exit 0
cat <<'LOG'
vendorID=32902 deviceID=32081
samplingPeriod=851968
child=0 chunks=2 dropped=0 wall_seconds=0.01
metric=GpuTime unit=ns count=4 sum=3407872 description=Time
LOG
printf 'candidate=%s sampling=2 domain=3 metrics=27\n' "$group"
if [[ ${OA_CASE:-} == schema ]]; then
  echo 'metric=L3_HIT_L3BANK0 unit=events count=4 sum=0 description=WrongSchema'; exit 0
fi
percent() {
  printf 'weighted_metric=%s mean_percent=0 duration_ns=3407872\nmetric=%s unit=percent count=4 sum=0 description=Stall\n' "$1" "$1"
}
case $group in
  Ext6|Ext236)
    prefix=L3_HIT; [[ $group != Ext236 ]] || prefix=L3_MISS
    for bank in {0..7}; do printf 'metric=%s_L3BANK%s unit=events count=4 sum=0 description=Events\n' "$prefix" "$bank"; done ;;
  Ext13) for bank in {0..3}; do percent "L3_SUPERQ_FULL_L3BANK$bank"; done ;;
  Ext14) for bank in {4..7}; do percent "L3_SUPERQ_FULL_L3BANK$bank"; done ;;
  Ext173) percent XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0 ;;
  ComputeOverview)
    for name in L3_BYTE_READ L3_BYTE_WRITE GPU_MEMORY_BYTE_READ GPU_MEMORY_BYTE_WRITE; do
      printf 'metric=%s unit=bytes count=4 sum=0 description=Bytes\n' "$name"
    done ;;
esac
STUB
chmod +x "$tmp/build/zero" "$tmp/bin/c++" "$tmp/collector"
export PATH="$tmp/bin:$PATH" OA_FIXTURE="$tmp"
for scenario in valid missing invalid empty identity schema; do
  # Reuse the same destination: every failure follows a valid capture and must
  # clear its old identity, metric fragment and instrumented startup trace.
  output=$tmp/capture.mmd
  if [[ $scenario != valid ]]; then
    export OA_CASE=valid
    cp "$tmp/primary.mmd" "$output"
    "$tmp/scripts/mermaid_oa_export.sh" "$output" startup "$tmp/build/zero" --model "$tmp/model.gguf" --dump-mermaid "$output" --mermaid-profile startup
    [[ -s $output.oa/Ext173.identity && -s $output.oa/Ext173.startup.mmd ]]
  fi
  export OA_CASE=$scenario
  cp "$tmp/primary.mmd" "$output"
  "$tmp/scripts/mermaid_oa_export.sh" "$output" startup "$tmp/build/zero" --model "$tmp/model.gguf" --dump-mermaid "$output" --mermaid-profile startup
  grep -q 'startup_wall_ms=1.000' "$output"
  grep -q 'CPU and file I/O' "$output"
  grep -q 'not a cold-start' "$output"
  ! grep -q 'after regular warmup\|workload=\|graph=' "$output"
  if [[ $scenario == valid ]]; then
    [[ $(grep -c 'oa_[A-Za-z0-9]*\["[A-Za-z0-9]*; GPU-wide synchronized workload window' "$output") == 6 ]]
    grep -q 'L3_HIT_L3BANK0: 0 events' "$output"
    grep -q 'GPU_MEMORY_BYTE_READ: 0 bytes' "$output"
    grep -q 'Replay startup_wall_ms=2.000' "$output"
    grep -q 'startup_wall_ms=2.000' "$output.oa/Ext6.startup.mmd"
    grep -q 'effective_oa_initializations=1' "$output.oa/provenance.txt"
  elif [[ $scenario == missing ]]; then
    grep -q 'optional collector could not be built' "$output"
  else
    [[ $(grep -c 'unavailable or invalid' "$output") == 6 ]]
    ! grep -q 'oa_[A-Za-z0-9]*\["[A-Za-z0-9]*; GPU-wide synchronized workload window' "$output"
  fi
  if [[ $scenario != valid ]]; then
    for group in Ext6 Ext236 Ext13 Ext14 Ext173 ComputeOverview; do
      [[ ! -e $output.oa/$group.identity && ! -e $output.oa/$group.mmd && ! -e $output.oa/$group.startup.mmd ]]
    done
  fi
done
