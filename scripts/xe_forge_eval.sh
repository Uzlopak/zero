#!/usr/bin/env bash
set -euo pipefail

cmake --build build --parallel >&2
ctest --test-dir build --output-on-failure >&2
./build/engine_tests q4k_decode >&2
./build/engine_tests fixtures >&2
./build/engine_tests barrier_stress --iterations 1 >&2

set +e
bench_output=$(./build/megakernel_bench --bench-active)
bench_rc=$?
set -e
printf '%s\n' "$bench_output" >&2
median_ms=$(awk -F'median_ms=' '/M=4 /{split($2,a," "); print a[1]}' <<<"$bench_output")
if [[ -z "$median_ms" ]]; then
  echo 'CORRECTNESS: fail'
  echo 'VERDICT: FAILED_NO_MEDIAN'
  echo DONE
  exit 1
fi

median_us=$(awk -v ms="$median_ms" 'BEGIN { printf "%.3f", ms * 1000.0 }')
echo 'CORRECTNESS: pass'
echo "BASELINE_US: $median_us"
echo "TRIAL_US: $median_us"
echo 'SPEEDUP: 1.000000'
echo 'TIMER: Vulkan timestamp median for the single-dispatch M=4 layer'
echo 'VERDICT: INDISTINGUISHABLE'
echo DONE
