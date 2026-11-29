#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == --phase-split || ${1:-} == --gate-up || ${1:-} == --down || ${1:-} == --route ]]; then
  if [[ $# != 5 || ! $5 =~ ^(0|6)$ ]]; then
    echo 'usage: xe_forge_eval.sh --phase-split|--route|--gate-up|--down MODEL BASELINE_SPV TRIAL_SPV LAYER' >&2
    exit 2
  fi
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
  model=$(realpath -- "$2")
  mode=$1
  layer=$5
  phase=${mode#--}
  phase=${phase//-/_}
  mkdir -p "$repo/build/xmx-phases"
  logs=$(mktemp -d "$repo/build/xmx-phases/compare.XXXXXX")
  printf 'Phase comparison logs: %s\n' "$logs" >&2
  run_phase_layer() {
    local shader arm
    shader=$(realpath -- "$1")
    arm=$(dirname -- "$(dirname -- "$shader")")
    if [[ "$shader" == "$arm/build/moe_gate_up.spv" ]]; then
      (cd -- "$arm" && ./build/megakernel_bench --bench-active --xmx --gguf "$model" --layer "$layer")
    elif [[ "$mode" == --phase-split && "$shader" == "$arm/build/moe_xmx_megakernel.spv" ]]; then
      (cd -- "$arm" && ./build/megakernel_bench --bench-active --xmx --gguf "$model" --layer "$layer" --grid-workgroups 24)
    else
      return 1
    fi
  }
  if ! run_phase_layer "$3" >"$logs/baseline.log" 2>&1 ||
     ! run_phase_layer "$4" >"$logs/trial.log" 2>&1; then
    echo 'CORRECTNESS: fail'
    echo 'VERDICT: FAILED_NATIVE_GATE'
    echo DONE
    exit 1
  fi
  awk -v mode="$mode" -v phase="$phase" -v layer="$layer" '
    $1 == "phase=" phase || (mode == "--phase-split" && /^M=4 /) {
      for (i=1; i<=NF; ++i) if ($i ~ /^median_ms=/) {
        split($i,kv,"=")
        times[++n]=kv[2]*1000
      }
    }
    END {
      if (n != 2 || times[1] <= 0 || times[2] <= 0) {
        print "CORRECTNESS: fail\nVERDICT: FAILED_TIMING\nDONE"
        exit 1
      }
      printf "CORRECTNESS: pass\nBASELINE_US: %.3f\nTRIAL_US: %.3f\n",times[1],times[2]
      printf "TIMER: Vulkan timestamps for %s on M=4 Inkling layer %s\n",mode,layer
      ratio=times[1]/times[2]
      if (ratio > 1.02) printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",ratio
      else if (ratio < 1/1.02) printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",ratio
      else print "VERDICT: INDISTINGUISHABLE"
      print "DONE"
    }' "$logs/baseline.log" "$logs/trial.log"
  exit
fi

if [[ ${1:-} == --xmx ]]; then
  if [[ $# != 5 || ! $5 =~ ^(0|6)$ ]]; then
    echo 'usage: xe_forge_eval.sh --xmx MODEL BASELINE_SPV TRIAL_SPV LAYER' >&2
    exit 2
  fi
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
  model=$(realpath -- "$2")
  baseline=$(realpath -- "$3")
  trial=$(realpath -- "$4")
  layer=$5
  mkdir -p "$repo/build/xmx-step5b"
  logs=$(mktemp -d "$repo/build/xmx-step5b/compare.XXXXXX")
  printf 'XMX comparison logs: %s\n' "$logs" >&2
  run_layer() {
    local spv=$1
    local bin="$repo/build/megakernel_bench"
    local arm
    arm=$(dirname -- "$(dirname -- "$spv")")
    [[ "$spv" == "$arm/build/moe_xmx_megakernel.spv" && -f "$spv" ]] || return 1
    if [[ -x "$arm/build/megakernel_bench" ]]; then
      bin="$arm/build/megakernel_bench"
    fi
    (cd -- "$arm" && "$bin" --bench-active --xmx --gguf "$model" --layer "$layer" --grid-workgroups 24)
  }
  if ! run_layer "$baseline" >"$logs/baseline.log" 2>&1 ||
     ! run_layer "$trial" >"$logs/trial.log" 2>&1; then
    echo 'CORRECTNESS: fail'
    echo 'VERDICT: FAILED_NATIVE_GATE'
    echo DONE
    exit 1
  fi
  awk -v layer="$layer" '
    /^M=4 grid_workgroups=24 / {
      for(i=1;i<=NF;++i) if($i~/^median_ms=/) {
        split($i,kv,"=")
        times[++n]=kv[2]*1000
      }
    }
    END {
      if (n != 2 || times[1] <= 0 || times[2] <= 0) {
        print "CORRECTNESS: fail\nVERDICT: FAILED_TIMING\nDONE"
        exit 1
      }
      printf "CORRECTNESS: pass\nBASELINE_US: %.3f\nTRIAL_US: %.3f\n",times[1],times[2]
      printf "TIMER: Vulkan timestamps for M=4 Inkling layer %s, grid 24\n",layer
      ratio=times[1]/times[2]
      if (ratio > 1.02) printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",ratio
      else if (ratio < 1/1.02) printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",ratio
      else print "VERDICT: INDISTINGUISHABLE"
      print "DONE"
    }' "$logs/baseline.log" "$logs/trial.log"
  exit
fi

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
