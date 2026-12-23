#!/bin/sh
# Assemble the studio variants of the kernels: studio/<kernel>/variants/<variant>/, an `ocloc disasm` dump whose
# .text.<kernel>.asm is the source, into build/studio/<kernel>/<variant>/<kernel>.bin.
# A folder with a BROKEN file is kept for the record and not built.
# Usage: studio_build.sh [device] [out_dir]   (STUDIO_KERNEL="name ...": only those kernels)
set -eu
device=${1:-arl-h}
here=$(cd "$(dirname "$0")/.." && pwd)
root=${2:-$here/build/studio}
for dir in "$here"/studio/*/variants/*/; do
  dir=${dir%/}; variant=${dir##*/}; kernel=${dir%/variants/*}; kernel=${kernel##*/}
  [ -z "${STUDIO_KERNEL:-}" ] || case " $STUDIO_KERNEL " in *" $kernel "*) ;; *) continue ;; esac
  [ -f "$dir/.text.$kernel.asm" ] || continue
  out="$root/$kernel/$variant"
  [ ! -e "$dir/BROKEN" ] || { rm -rf "$out"; continue; }
  rm -rf "$out"; mkdir -p "$out/work"; cp -R "$dir/." "$out/work/"
  ocloc asm -file "$kernel.bin" -dump "$out/work" -device "$device" > "$out/log"
  # ocloc returns 0 when the assembler rejects an instruction, and still writes a file.
  if grep -qi error "$out/log"; then echo "$kernel/$variant does not assemble:" >&2; cat "$out/log" >&2; exit 1; fi
  rm "$out/log"
  cp "$out/work/$kernel.bin" "$out/$kernel.bin"
  echo "built $kernel/$variant"
done
