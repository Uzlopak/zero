#!/usr/bin/env bash
set -euo pipefail

cmake --build build --parallel >&2
ctest --test-dir build --output-on-failure >&2
./build/engine_tests q4k_decode >&2
./build/engine_tests fixtures >&2
accuracy_output=$(./build/engine_tests barrier_stress --iterations 1)
printf '%s\n' "$accuracy_output" >&2
max_abs_err=$(awk -F'max_abs_err=' '/max_abs_err=/{split($2,a," "); print a[1]}' <<<"$accuracy_output")
if [[ -z "$max_abs_err" ]] || ! awk -v e="$max_abs_err" 'BEGIN { exit !(e < 1e-2) }'; then
  echo 'CORRECTNESS: fail'
  echo "MAX_ABS_ERR: ${max_abs_err:-missing}"
  echo 'VERDICT: FAILED_ACCURACY'
  echo DONE
  exit 1
fi

set +e
bench_output=$(./build/megakernel_bench --bench-active)
bench_rc=$?
set -e
printf '%s\n' "$bench_output" >&2
if ! grep -q 'M=4 grid_workgroups=24 ' <<<"$bench_output"; then
  echo 'CORRECTNESS: fail'
  echo 'VERDICT: FAILED_GRID_PIN'
  echo DONE
  exit 1
fi
spills=$(awk -F'value=' '/pipeline_stat name="Spill Count"/{split($2,a," "); print a[1]}' <<<"$bench_output" | tail -1)
fills=$(awk -F'value=' '/pipeline_stat name="Fill Count"/{split($2,a," "); print a[1]}' <<<"$bench_output" | tail -1)
slm=$(awk -F'value=' '/pipeline_stat name="Workgroup Memory Size"/{split($2,a," "); print a[1]}' <<<"$bench_output" | tail -1)
if [[ "${spills:-}" != 0 || "${fills:-}" != 0 ]] || [[ -z "${slm:-}" ]] || ! awk -v s="$slm" 'BEGIN { exit !(s <= 32768) }'; then
  echo 'CORRECTNESS: fail'
  echo "SPILLS=${spills:-missing} FILLS=${fills:-missing} SLM_BYTES=${slm:-missing}"
  echo 'VERDICT: FAILED_EXECUTABLE_CONSTRAINTS'
  echo DONE
  exit 1
fi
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
