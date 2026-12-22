#!/bin/sh
# Assemble the studio variants of the kernels: studio/<kernel>/variants/<variant>/, an `ocloc disasm` dump whose
# .text.<kernel>.asm is the source, into build/studio/<kernel>/<variant>/<kernel>.bin.
# A folder with a BROKEN file is kept for the record and not built.
# Usage: studio_build.sh [device] [out_dir]
set -eu
device=${1:-arl-h}
here=$(cd "$(dirname "$0")/.." && pwd)
root=${2:-$here/build/studio}
for dir in "$here"/studio/*/variants/*/; do
  dir=${dir%/}; variant=${dir##*/}; kernel=${dir%/variants/*}; kernel=${kernel##*/}
  [ -f "$dir/.text.$kernel.asm" ] || continue
  [ ! -e "$dir/BROKEN" ] || continue
  out="$root/$kernel/$variant"
  rm -rf "$out"; mkdir -p "$out/work"; cp -R "$dir/." "$out/work/"
  ocloc asm -file "$kernel.bin" -dump "$out/work" -device "$device" > /dev/null
  cp "$out/work/$kernel.bin" "$out/$kernel.bin"
  echo "built $kernel/$variant"
done
