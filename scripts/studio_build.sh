#!/bin/sh
# Assemble the studio variants of the kernels: studio/<kernel>/variants/<variant>/, an `ocloc disasm` dump whose
# .text.<kernel>.asm is the source, into build/studio/<kernel>/<variant>/<kernel>.bin.
# A folder with a BROKEN file is kept for the record and not built.
# Usage: studio_build.sh [device] [out_dir]   (STUDIO_KERNEL="name ...": only those kernels)
set -eu
device=${1:-arl-h}
here=$(cd "$(dirname "$0")/.." && pwd)
root=${2:-$here/build/studio}
# assemble <dump dir> <kernel> <output dir> <label>
assemble() {
  [ -f "$1/.text.$2.asm" ] || return 0
  [ ! -e "$1/BROKEN" ] || { rm -rf "$3"; return 0; }
  rm -rf "$3"; mkdir -p "$3/work"
  cp -R "$1/." "$3/work/"
  ocloc asm -file "$2.bin" -dump "$3/work" -device "$device" > "$3/log"
  # ocloc returns 0 when the assembler rejects an instruction, and still writes a file.
  if grep -qi error "$3/log"; then echo "$4 does not assemble:" >&2; cat "$3/log" >&2; exit 1; fi
  rm "$3/log"
  cp "$3/work/$2.bin" "$3/$2.bin"
  echo "built $4"
}
for dir in "$here"/studio/*/variants/*/; do
  dir=${dir%/}; variant=${dir##*/}; kernel=${dir%/variants/*}; kernel=${kernel##*/}
  [ -z "${STUDIO_KERNEL:-}" ] || case " $STUDIO_KERNEL " in *" $kernel "*) ;; *) continue ;; esac
  assemble "$dir" "$kernel" "$root/$kernel/$variant" "$kernel/$variant"
done
# The opcode probes: studio/_opcodes/<family>/ is the base encoding, its variants/<name>/ other ones.
case " ${STUDIO_KERNEL:-_opcodes} " in *" _opcodes "*)
  for dir in "$here"/studio/_opcodes/*/; do
    dir=${dir%/}; family=${dir##*/}
    assemble "$dir" "opcodes_$family" "$root/_opcodes/$family/base" "_opcodes/$family"
    for var in "$dir"/variants/*/; do
      var=${var%/}
      assemble "$var" "opcodes_$family" "$root/_opcodes/$family/${var##*/}" "_opcodes/$family/${var##*/}"
    done
  done
  sh "$here/scripts/studio_opcodes_splice.sh"
  # The one probe of the compiler itself: what it makes of pow(), with and without fast math.
  for build in base fast; do
    options=-cl-intel-greater-than-4GB-buffer-required
    [ $build = base ] || options="$options -cl-fast-relaxed-math"
    out=$root/_opcodes/pow/$build; rm -rf "$out"; mkdir -p "$out/work"
    ocloc compile -file "$here/studio/_opcodes/tool/pow.cl" -device "$device" -options "$options" -out_dir "$out/work" > "$out/log" ||
      { cat "$out/log" >&2; exit 1; }
    cp "$out/work/pow_${device%%-*}.bin" "$out/opcodes_pow.bin"; rm "$out/log"
    echo "built _opcodes/pow/$build"
  done ;;
esac
