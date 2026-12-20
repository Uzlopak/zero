#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 3 ]]; then
  echo "usage: $0 ROW5_PREFIX KERNEL_DIR OUTPUT_DIR" >&2
  exit 1
fi
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
row5=$1
kernels=$2
out=$3
for field in qkv rope_q rope_k; do
  stride=1152
  if [[ $field == qkv ]]; then stride=3456; fi
  if [[ ! -f $row5.$field.f32 || $(stat -c %s "$row5.$field.f32") != "$((1024*stride*4))" ]]; then
    echo "expected a 1024-row capture: $row5.$field.f32" >&2
    exit 1
  fi
done
mkdir -p "$out"
set +u
source /opt/intel/oneapi/setvars.sh >/dev/null 2>&1
set -u
export GGML_SYCL_ENABLE_VMM=0
lock="$root/build/qwen-vl/gpu.lock"
for rows in 4 8 12 16 20 24 28 32 124 128 132 4096; do
  input="$out/input-$rows"
  probe="$out/probe-$rows"
  for field in qkv rope_q rope_k; do
    stride=1152
    if [[ $field == qkv ]]; then stride=3456; fi
    if (( rows <= 1024 )); then
      head -c "$((rows*stride*4))" "$row5.$field.f32" >"$input.$field.f32"
    else
      for i in 1 2 3 4; do cat "$row5.$field.f32"; done >"$input.$field.f32"
    fi
  done
  if (( rows == 4096 )); then width=32; height=32; else width=1; height=$((rows/4)); fi
  flock "$lock" build/qwen-vl/row6/vision_attention_probe "$input" "$probe" "$width" "$height" identity >"$probe.log" 2>&1
  if (( rows < 32 )); then
    for test in attention_small_test attention_interleaved_small_test; do
      flock "$lock" "build/qwen-vl/row6/$test" "$kernels" "$probe" "$probe" "$width" "$height"
    done
  else
    flock "$lock" build/qwen-vl/row6/attention_interleaved_qslm_test "$kernels" "$probe" "$probe" "$width" "$height"
  fi
  printf 'P=%s passed\n' "$rows"
done
