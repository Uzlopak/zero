#!/bin/sh
# check_ze_asm.sh refuses a `dpas` below systolic depth 8: the assembler takes it, the GPU runs it as depth 8. The
# studio's depth probes are the kernels to try it on. Usage: check_ze_asm_test.sh <ocloc> <device> <work_dir>
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
ocloc=$1; device=$2; work=$3

check() {  # <depth>: the check's output and status on a copy of that probe, named as its kernel
  rm -rf "$work/$1"
  mkdir -p "$work/$1/opcodes_dpas_$1x8"
  cp -R "$here/studio/_opcodes/dpas_$1x8/." "$work/$1/opcodes_dpas_$1x8/"
  "$here/scripts/check_ze_asm.sh" "$work/$1/opcodes_dpas_$1x8" "$ocloc" "$device" "$work/$1" 2>&1
}

for depth in 1 2 4; do
  if out=$(check $depth); then echo "depth $depth passes the check: $out" >&2; exit 1; fi
  case $out in *"depth below 8"*) ;; *) echo "depth $depth fails for another reason: $out" >&2; exit 1 ;; esac
done
# Depth 8 passes, with a shallow form named in a comment.
grep -q '//.*dpas\.1x8' "$here/studio/_opcodes/dpas_8x8/.text.opcodes_dpas_8x8.asm" ||
  { echo "the depth 8 probe no longer names dpas.1x8 in a comment" >&2; exit 1; }
check 8 || exit 1
echo "check_ze_asm.sh refuses depths 1, 2 and 4"
