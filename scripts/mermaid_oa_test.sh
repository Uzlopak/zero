#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/log" <<'LOG'
candidate=Ext6 sampling=2 domain=3 metrics=2
samplingPeriod=851968
child=0 chunks=3 dropped=0
metric=GpuTime unit=ns count=4 sum=3407872 description=GPU time
metric=L3_HIT_L3BANK0 unit=events count=4 sum=123 description=Hits
LOG
awk -v group=Ext6 -f "$repo/scripts/mermaid_oa_render.awk" "$tmp/log" > "$tmp/result"
grep -q 'L3_HIT_L3BANK0: 123 events' "$tmp/result"
grep -q 'samples=4' "$tmp/result"
grep -q '3407872 ns' "$tmp/result"
! grep -q 'hit.rate\|dispatch=' "$tmp/result"
! grep -q 'total across banks' "$tmp/result"
for bank in {1..7}; do
  printf 'metric=L3_HIT_L3BANK%s unit=events count=4 sum=1 description=Hits\n' "$bank" >> "$tmp/log"
done
awk -v group=Ext6 -f "$repo/scripts/mermaid_oa_render.awk" "$tmp/log" > "$tmp/result"
grep -q 'L3_HIT total across banks 0-7=130 events' "$tmp/result"
cat >> "$tmp/log" <<'LOG'
weighted_metric=L3_SUPERQ_FULL_L3BANK0 mean_percent=12.5 duration_ns=3407872
metric=L3_SUPERQ_FULL_L3BANK0 unit=percent count=4 sum=99 description=Stall
LOG
awk -v group=Ext13 -f "$repo/scripts/mermaid_oa_render.awk" "$tmp/log" > "$tmp/result"
grep -q '12.5 percent (GpuTime-weighted API mean)' "$tmp/result"
! grep -q '99' "$tmp/result"
if awk -v group=Ext6 -f "$repo/scripts/mermaid_oa_render.awk" /dev/null > "$tmp/result"; then
  echo 'empty capture unexpectedly accepted' >&2; exit 1
fi
