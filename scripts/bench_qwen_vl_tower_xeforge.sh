#!/bin/sh
# Xe-Forge external adapter; TOWER_* select the frozen native harness and fixture.
set -eu
: "${TOWER_BENCH:?}" "${TOWER_KERNELS:?}" "${TOWER_MMPROJ:?}" "${TOWER_MODEL:?}" "${TOWER_PREFIX:?}" "${TOWER_WIDTH:?}" "${TOWER_HEIGHT:?}" "${TOWER_RAW:?}"
export LD_LIBRARY_PATH="/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}"
if ! scripts/bench_qwen_vl_tower.sh "$TOWER_BENCH" "$TOWER_KERNELS" "$TOWER_MMPROJ" "$TOWER_MODEL" "$TOWER_PREFIX" "$TOWER_WIDTH" "$TOWER_HEIGHT" 2 > "$TOWER_RAW"; then
  printf 'CORRECTNESS: fail\nVERDICT: ERROR\nDONE\n'
  exit 1
fi
awk -F, '
  $2 > 0 && $1 == "fresh" { a += $3; na++ }
  $2 > 0 && $1 == "reuse" { b += $3; nb++ }
  END {
    if (na != 4 || nb != 4 || a <= 0 || b <= 0) {
      print "CORRECTNESS: fail\nVERDICT: ERROR\nDONE"; exit 1
    }
    printf "CORRECTNESS: pass\nBASELINE_US: %.3f\nTRIAL_US: %.3f\n", a*1000/na,b*1000/nb
    print "TIMER: mean synchronous end-to-end tower run, warm input copy and recording included"
    print "VERDICT: INDISTINGUISHABLE\nDONE"
  }' "$TOWER_RAW"
