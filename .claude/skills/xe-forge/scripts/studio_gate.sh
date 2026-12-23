#!/bin/sh
# Xe-Forge external benchmark for a kernel studio variant: times the case with scripts/studio_bench.sh and
# restates the variant's row against the shipped one in Xe-Forge's protocol.
# Usage: studio_gate.sh CASE.yaml VARIANT [rounds]. This is a timing run: ask before starting it.
# STUDIO_BENCH replaces the bench command, for trying the protocol without a GPU.
set -eu
[ $# -ge 2 ] || { echo "usage: studio_gate.sh CASE.yaml VARIANT [rounds]" >&2; exit 2; }
case_file=$1; variant=$2; rounds=${3:-20}
here=$(cd "$(dirname "$0")/../../../.." && pwd)
results="$(dirname "$(dirname "$case_file")")/results/$(basename "$case_file" .yaml).jsonl"
fail() { echo "gate: $1" >&2; printf 'CORRECTNESS: fail\nVERDICT: %s\nDONE\n' "$2"; exit 1; }

[ -n "$variant" ] || fail "no --variant was given" NO_VARIANT
before=0
[ ! -f "$results" ] || before=$(wc -l < "$results")
# The bench fails when any variant is wrong; only this variant's row decides here.
"${STUDIO_BENCH:-$here/scripts/studio_bench.sh}" "$case_file" "$rounds" >&2 || echo "gate: the bench reported a failure" >&2
[ -f "$results" ] || fail "no results file $results" ERROR

# Only rows of this run, without the counter rows, whose times include the queries.
row() {
  tail -n +"$((before + 1))" "$results" |
    jq -c --arg v "$1" 'select(.variant == $v and (.label | endswith(" counters") | not))' | tail -n 1
}
base=$(row shipped); trial=$(row "$variant")
[ -n "$base" ] && [ -n "$trial" ] || fail "no new rows for shipped and $variant" ERROR

printf '%s' "$trial" | jq -e '.correct and (.exact or .same_as_shipped) and .spill_bytes == 0' > /dev/null ||
  fail "$variant is wrong, differs in bits or spills: $trial" FAILED

jq -rn --argjson b "$base" --argjson t "$trial" '
  (if $t.speedup_p10 >= 1.02 then "FASTER" elif $t.speedup_p90 <= 1 / 1.02 then "SLOWER"
   else "INDISTINGUISHABLE" end) as $verdict |
  "CORRECTNESS: pass",
  "BASELINE_US: \($b.median_ms * 1000)",
  "TRIAL_US: \($t.median_ms * 1000)",
  (if $verdict == "INDISTINGUISHABLE" then empty else "SPEEDUP: \($t.speedup)" end),
  "TIMER: kernel studio, \($t.rounds) rounds; speedup p10 \($t.speedup_p10), p90 \($t.speedup_p90)",
  "VERDICT: \($verdict)",
  "DONE"'
