#!/bin/sh
# Forces instructions the assembler refuses into a built probe kernel. studio/_opcodes/<family>/splice.txt, and
# variants/<variant>/splice.txt in it, holds a line an instruction, `<immediate> <w0> <w1> <w2> <w3>`: the kernel's one
# `mov ... <immediate>:ud` in build/studio/_opcodes/<family>/base/ (or <variant>/) is replaced by those four words. The GPU
# may hang on the result. studio_build.sh runs this.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
for spec in "$here"/studio/_opcodes/*/splice.txt "$here"/studio/_opcodes/*/variants/*/splice.txt; do
  [ -f "$spec" ] || continue
  folder=${spec%/splice.txt}; variant=base
  case $folder in */variants/*) variant=${folder##*/}; folder=${folder%/variants/*} ;; esac
  family=${folder##*/}
  bin=$here/build/studio/_opcodes/$family/$variant/opcodes_$family.bin
  [ -f "$bin" ] || { echo "not built: $bin" >&2; exit 1; }
  new=${bin%.bin}.splice
  grep -v '^#' "$spec" | while read -r immediate words; do
    [ -n "$immediate" ] || continue
    : > "$new"
    for word in $words; do
      v=$((word))
      printf "\\$(printf %o $((v & 255)))\\$(printf %o $((v >> 8 & 255)))\\$(printf %o $((v >> 16 & 255)))\\$(printf %o $((v >> 24 & 255)))" >> "$new"
    done
    [ "$(wc -c < "$new")" -eq 16 ] || { echo "$family/$variant: the instruction is not 16 bytes" >&2; exit 1; }
    # The immediate is the last word of the 16-byte mov that is replaced.
    v=$((immediate))
    pattern=$(printf '\\x%02x\\x%02x\\x%02x\\x%02x' $((v & 255)) $((v >> 8 & 255)) $((v >> 16 & 255)) $((v >> 24 & 255)))
    found=$(LC_ALL=C grep -obUaP "$pattern" "$bin" | cut -d: -f1)
    [ "$(printf '%s\n' "$found" | grep -c .)" -eq 1 ] || { echo "$family/$variant: the placeholder is not there exactly once" >&2; exit 1; }
    dd if="$new" of="$bin" bs=1 seek=$((found - 12)) conv=notrunc status=none
    echo "$family/$variant: spliced at byte $((found - 12))"
  done
done
