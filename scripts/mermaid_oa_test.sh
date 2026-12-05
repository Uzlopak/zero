#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
fixture() {
  local group=$1 prefix first last bank
  printf 'candidate=%s sampling=2 domain=3 metrics=27\nsamplingPeriod=851968\nchild=0 chunks=3 dropped=0 wall_seconds=0.01\nmetric=GpuTime unit=ns count=4 sum=3407872 description=Time\n' "$group"
  case $group in
    Ext6|Ext236)
      prefix=L3_HIT; [[ $group != Ext236 ]] || prefix=L3_MISS
      for bank in {0..7}; do printf 'metric=%s_L3BANK%s unit=events count=4 sum=0 description=Events\n' "$prefix" "$bank"; done ;;
    Ext13|Ext14)
      first=0; last=3; [[ $group != Ext14 ]] || { first=4; last=7; }
      for ((bank=first;bank<=last;bank++)); do percent "L3_SUPERQ_FULL_L3BANK$bank"; done ;;
    Ext173) percent XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0 ;;
    ComputeOverview)
      for name in L3_BYTE_READ L3_BYTE_WRITE GPU_MEMORY_BYTE_READ GPU_MEMORY_BYTE_WRITE; do
        printf 'metric=%s unit=bytes count=4 sum=2500000000 description=Bytes\n' "$name"
      done ;;
  esac
}
percent() {
  printf 'weighted_metric=%s mean_percent=12.5 duration_ns=3407872\nmetric=%s unit=percent count=4 sum=99 description=Stall\n' "$1" "$1"
}
render() { awk -v group="$1" -f "$repo/scripts/mermaid_oa_render.awk" "$2"; }
reject() { if render "$1" "$2" > "$tmp/result"; then echo "invalid $1 capture accepted" >&2; exit 1; fi; }
for group in Ext6 Ext236 Ext13 Ext14 Ext173 ComputeOverview; do
  fixture "$group" > "$tmp/log"
  render "$group" "$tmp/log" > "$tmp/result"
  grep -q 'samples=4' "$tmp/result"
  grep -q '3407872 ns' "$tmp/result"
  ! grep -q 'hit.rate\|dispatch=\|99' "$tmp/result"
  if [[ $group == Ext6 || $group == Ext236 ]]; then grep -q 'total across banks 0-7=0 events' "$tmp/result"
  elif [[ $group == ComputeOverview ]]; then
    grep -q 'GPU_MEMORY_BYTE_READ: 2500000000 bytes (2.500 GB)' "$tmp/result"
  else grep -q '12.5 percent (GpuTime-weighted API mean)' "$tmp/result"; fi
  # Removing any required raw metric or any required weighted value invalidates it.
  sed '0,/^metric=[LX]/{/^metric=[LX]/d;}' "$tmp/log" > "$tmp/bad"
  reject "$group" "$tmp/bad"
  sed 's/dropped=0/dropped=1/' "$tmp/log" > "$tmp/bad"; reject "$group" "$tmp/bad"
  sed 's/count=4 sum=/count=5 sum=/' "$tmp/log" > "$tmp/bad"
  # Change only a named event/percent metric's sample count, not GpuTime.
  awk '/^metric=GpuTime /{sub(/count=5/,"count=4")} {print}' "$tmp/bad" > "$tmp/count"
  reject "$group" "$tmp/count"
  if [[ $group == Ext1[34] || $group == Ext173 ]]; then
    sed '0,/^weighted_metric=/{/^weighted_metric=/d;}' "$tmp/log" > "$tmp/bad"; reject "$group" "$tmp/bad"
    sed 's/duration_ns=3407872/duration_ns=1/' "$tmp/log" > "$tmp/bad"; reject "$group" "$tmp/bad"
  fi
done
fixture Ext6 > "$tmp/log"
reject Ext173 "$tmp/log"
sed 's/unit=events/unit=bytes/' "$tmp/log" > "$tmp/bad"; reject Ext6 "$tmp/bad"
fixture ComputeOverview | sed 's/unit=bytes/unit=events/' > "$tmp/bad"; reject ComputeOverview "$tmp/bad"
reject Ext6 /dev/null
"$repo/scripts/mermaid_oa_startup_test.sh"
