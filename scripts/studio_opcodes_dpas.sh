#!/bin/sh
# Rewrites the type fields of the one `dpas.8x8` in the built kernel forced_dpas to every code, one at a time, and prints
# the 64 result words. EXPECT GPU RESETS. After a failed run the unchanged kernel runs, and the sweep stops if that fails.
# usage: scripts/studio_opcodes_dpas.sh [ze_opcodes]    after scripts/studio_build.sh with STUDIO_KERNEL=_opcodes
# Output, a line a run: <int|float> <which> <type> <sub> | <64 words>. <which> names what takes the code: src1, src2,
# both of them, or dst (with src0); the others stay b (int) or hf (float). `control` for the words means what b*b gives,
# `hang` a failed run. Each form runs twice; a second line says `again` when the two differ.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tool=${1:-$here/build/ze_opcodes}
kernel=$here/build/studio/_opcodes/forced_dpas/base/opcodes_forced_dpas.bin
out=$here/build/studio/_opcodes/dpas_codes
[ -x "$tool" ] && [ -f "$kernel" ] || { echo "build ze_opcodes and the studio kernels first" >&2; exit 1; }
mkdir -p "$out/forced_dpas/base"

# The first word of `dpas.8x8 (8|M0) r64:d null:d r16:b r24:b {$4}`.
found=$(LC_ALL=C grep -obUaP '\x59\x44\x03\x80' "$kernel" | cut -d: -f1)
[ "$(printf '%s\n' "$found" | grep -c .)" -eq 1 ] || { echo "the dpas is not there exactly once" >&2; exit 1; }

bytes() {  # <word>...
  for word; do
    v=$((word))
    printf "\\$(printf %o $((v & 255)))\\$(printf %o $((v >> 8 & 255)))\\$(printf %o $((v >> 16 & 255)))\\$(printf %o $((v >> 24 & 255)))"
  done
}

cursor() { journalctl -k -n0 --show-cursor | sed -n 's/^-- cursor: //p'; }

control() {
  timeout 60 "$tool" --kernels "$here/build/studio/_opcodes" forced_dpas 2>/dev/null | grep -q '2 of 2 as expected'
}

# <float> <dst type> <src1 type> <src1 sub> <src2 type> <src2 sub>: the second and third word of the instruction.
run() {
  w1=$((0x40073800 | $2 << 4 | $1 << 7 | $2 << 8))
  w2=$(($5 << 16 | $6 << 20 | $4 << 22 | $3 << 24))
  bin=$out/forced_dpas/base/opcodes_forced_dpas.bin
  cp "$kernel" "$bin"
  bytes $w1 $w2 | dd of="$bin" bs=1 seek=$((found + 4)) conv=notrunc status=none
  since=$(cursor)
  timeout 60 "$tool" --show --kernels "$out" forced_dpas > "$out/log" 2>&1; status=$?
  messages=$(journalctl -k --after-cursor="$since" --no-pager)
  if echo "$messages" | grep -qi wedged; then echo wedged; return 2; fi
  if [ $status -ne 0 ] || echo "$messages" | grep -qiE 'engine reset'; then echo hang; return 1; fi
  grep -q '(the kernel ran) ok' "$out/log" || { echo "the copy of x is missing"; return 0; }
  if grep -q 'rows  *ok$' "$out/log"; then echo control; return 0; fi
  sed -n '/^  rows:$/,/ want /p' "$out/log" | grep -v -e rows: -e ' want ' | sed 's/.* got //' | xargs
}

probe() {  # <label> <float> <dst> <src1> <src1 sub> <src2> <src2 sub>
  label=$1; shift
  result=$(run "$@"); status=$?
  echo "$label | $result"
  [ $status -ne 2 ] || { echo "STOP: the GPU is wedged" >&2; exit 1; }
  if [ $status -ne 0 ]; then
    control || { sleep 10; control; } || { echo "STOP: the control fails after $label" >&2; exit 1; }
    return
  fi
  again=$(run "$@") || true
  [ "$again" = "$result" ] || echo "$label again | $again"
}

control || { echo "the control fails before the sweep" >&2; exit 1; }

# The documented forms first: int (dst d = 6) of b = 4 and ub = 0 at 8, 4 and 2 bits; float (dst f = 2) of hf = 1, bf = 5.
for one in "4 0" "4 1" "4 2" "0 0" "0 1" "0 2"; do
  probe "known int src1 $one" 0 6 $one 4 0
  probe "known int src2 $one" 0 6 4 0 $one
done
probe "known float both 1 0" 1 2 1 0 1 0
probe "known float both 5 0" 1 2 5 0 5 0
probe "known float src1 5 0" 1 2 5 0 1 0
probe "known float src2 5 0" 1 2 1 0 5 0

for float in 0 1; do
  if [ $float -eq 0 ]; then name=int dst=6 base=4; else name=float dst=2 base=1; fi
  for type in 0 1 2 3 4 5 6 7; do
    probe "$name dst $type 0" $float $type $base 0 $base 0
    for sub in 0 1 2 3; do
      probe "$name src1 $type $sub" $float $dst $type $sub $base 0
      probe "$name src2 $type $sub" $float $dst $base 0 $type $sub
      probe "$name both $type $sub" $float $dst $type $sub $type $sub
    done
  done
done
