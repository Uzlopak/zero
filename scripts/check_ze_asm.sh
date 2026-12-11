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
"$ocloc" asm -file "$name.bin" -dump "$commented" -device "$device" > /dev/null
"$ocloc" asm -file "$name.bin" -dump "$stripped" -device "$device" > /dev/null
if cmp -s "$commented/$name.bin" "$stripped/$name.bin"; then
  echo "$name: comments do not change the assembled kernel"
else
  echo "$name: stripping comments changes the assembled kernel" >&2
  exit 1
fi
