#!/bin/sh
# Time a studio case, then collect hardware counters in a second run (their queries would perturb the times).
# Results are appended to studio/<kernel>/results/<case file>.jsonl. Needs the GPU to itself, on mains power.
# Usage: studio_bench.sh CASE.yaml [rounds]   (ZERO_METRICS_LIB: directory of the Metrics Library)
set -eu
case_file=$1; rounds=${2:-20}
here=$(cd "$(dirname "$0")/.." && pwd)
if grep -qx 0 /sys/class/power_supply/AC*/online 2> /dev/null; then echo "on battery: timings would not be comparable" >&2; exit 1; fi
# The kernels the case names: a folder of related kernels is not named after any of them.
kernel=$(sed -n 's/^ *- kernel: *//p' "$case_file" | tr '\n' ' ')
STUDIO_KERNEL=$kernel "$here/scripts/studio_build.sh" > /dev/null
results="$(dirname "$(dirname "$case_file")")/results/$(basename "$case_file" .yaml).jsonl"
label=$(git -C "$here" rev-parse --short HEAD)
git -C "$here" diff --quiet HEAD || label="$label-dirty"
run() { "$here/build/ze_studio" "$case_file" --kernels "$here/build/ze" --variants "$here/build/studio" --results "$results" "$@"; }
echo "== times, $rounds rounds"
# A case that differs from its reference is still timed and counted; the exit status says so at the end.
verdict=0
run --repeat "$rounds" --label "$label" || verdict=1
library=${ZERO_METRICS_LIB:-$HOME/.local/opt/unitrace-arc140t/lib/arc140t}
if [ -d "$library" ]; then
  echo "== counters (separate run; its times include the queries)"
  export ZET_ENABLE_METRICS=1 UNITRACE_ARL_OA_CLOCK_FIX=1 LD_LIBRARY_PATH="$library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  run --repeat 5 --label "$label counters" > "$here/build/studio/counters.txt" || verdict=1
  sed -n '/^counters (/,$p' "$here/build/studio/counters.txt"   # its times and counts repeat the above
else
  echo "no Metrics Library at $library: no counters" >&2
fi
exit $verdict
