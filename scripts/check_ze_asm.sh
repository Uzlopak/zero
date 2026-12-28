#!/bin/sh
# Comments in a Level Zero kernel's assembly must never change the code: assemble
# shaders/<group>/<name>/ as written and with every // comment removed, and require the
# same bytes. Usage: check_ze_asm.sh <kernel_dir> <ocloc> <device> <work_dir>
set -eu
dir=$1; ocloc=$2; device=$3; work=$4
name=$(basename "$dir")
commented="$work/$name.commented"; stripped="$work/$name.stripped"
mkdir -p "$commented" "$stripped"
cp -R "$dir/." "$commented/"
cp -R "$dir/." "$stripped/"
# Comments are // only (whole lines or trailing); blank lines carry no code either.
sed -e 's|[[:space:]]*//.*$||' -e '/^[[:space:]]*$/d' "$dir/.text.$name.asm" > "$stripped/.text.$name.asm"
# A `dpas` below systolic depth 8 assembles, but the GPU ignores the depth and runs 8 (studio/_opcodes/README.md);
# the manual forbids it for `dpasw` too.
if grep -E '(^|[[:space:])])dpasw?\.[124]x[0-9]' "$stripped/.text.$name.asm" >&2; then
  echo "$name: dpas with a systolic depth below 8, which the GPU does not have" >&2
  exit 1
fi
# `ocloc` exits 0 on an instruction it rejects, so its output is read. A binary left by an earlier run goes first.
assemble() {  # <dir>
  rm -f "$1/$name.bin"
  log=$("$ocloc" asm -file "$name.bin" -dump "$1" -device "$device" 2>&1) || { printf '%s\n' "$log" >&2; exit 1; }
  case $log in *'Error while assembling'*) printf '%s: ocloc rejects the assembly:\n%s\n' "$name" "$log" >&2; exit 1 ;; esac
}
assemble "$commented"
assemble "$stripped"
if cmp -s "$commented/$name.bin" "$stripped/$name.bin"; then
  echo "$name: comments do not change the assembled kernel"
else
  echo "$name: stripping comments changes the assembled kernel" >&2
  exit 1
fi
