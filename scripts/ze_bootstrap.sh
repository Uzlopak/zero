#!/bin/sh
# Make the first assembly of a Level Zero kernel from its OpenCL C baseline:
#   studio/<name>/<name>.cl  ->  shaders/<group>/<name>/  (an `ocloc disasm` dump)
# Refuses to touch an existing directory: after the bootstrap the .asm is the source
# of truth, and regenerating it would drop any comments it carries.
# Usage: ze_bootstrap.sh <group>/<name> [device], for example qwen4/attn/attn_g8
set -eu
case "${1:-}" in */*) ;; *) echo "usage: ze_bootstrap.sh <group>/<name> [device]" >&2; exit 2;; esac
group=${1%/*}; name=${1##*/}; device=${2:-arl-h}
here=$(cd "$(dirname "$0")/.." && pwd)
source="$here/studio/$name/$name.cl"
[ -f "$source" ] || { echo "no baseline source studio/$name/$name.cl" >&2; exit 1; }
[ -d "$here/shaders/$group" ] || { echo "no kernel group shaders/$group" >&2; exit 1; }
# Kernel names are unique across the groups: the build finds a directory by name alone.
for existing in "$here"/shaders/*/"$name" "$here"/shaders/*/*/"$name"; do
  [ ! -e "$existing" ] || { echo "$existing exists; edit its .asm instead of regenerating" >&2; exit 1; }
done
target="$here/shaders/$group/$name"
work=${TMPDIR:-/tmp}/ze_bootstrap_$name
mkdir -p "$work"
# Default: stateless 64-bit addressing. A "// ze-options: FLAGS" line in the source replaces the flags
# (empty FLAGS selects stateful 32-bit surface offsets, which every buffer must then fit in: under 4 GB).
if grep -q "^// ze-options:" "$source"; then options=$(sed -n "s#^// ze-options: *##p" "$source" | head -n 1); else options="-cl-intel-greater-than-4GB-buffer-required"; fi
# The internal option drops the relocation slot the loader never patches: a table of byte positions (.rel.text.<name>)
# and an add of zero in each prolog. Some two-entry kernels still carry one such add, without a table.
ocloc compile -file "$source" -device "$device" -options "$options" -internal_options "-cl-skip-reloc-add" -out_dir "$work" > /dev/null
ocloc disasm -file "$work/${name}_${device%%-*}.bin" -device "$device" -dump "$target" > /dev/null
# The disassembler prints immediates with limited digits; the reassembled code must still equal
# the compiler's code byte for byte, or the baseline silently changes numerics.
text() {  # <zebin> -> its .text.<name> bytes on stdout
  read -r offset size <<EOT
$(readelf -S -W "$1" | awk -v n=".text.$name" '{for (i=1;i<=NF;i++) if ($i==n) {print $(i+3), $(i+4); exit}}')
EOT
  dd if="$1" bs=1 skip=$((0x$offset)) count=$((0x$size)) 2> /dev/null
}
check="$work/check"; mkdir -p "$check"; cp -R "$target/." "$check/"
ocloc asm -file "$name.bin" -dump "$check" -device "$device" > /dev/null
text "$work/${name}_${device%%-*}.bin" > "$work/compiled.text"
text "$check/$name.bin" > "$work/assembled.text"
# The two sections may differ in trailing zero padding only.
compiled_size=$(wc -c < "$work/compiled.text"); assembled_size=$(wc -c < "$work/assembled.text")
common=$(( compiled_size < assembled_size ? compiled_size : assembled_size ))
tail_is_zero() { tail -c +$(( common + 1 )) "$1" | tr -d '\000' | wc -c | grep -qx 0; }
cmp -s -n "$common" "$work/compiled.text" "$work/assembled.text" && tail_is_zero "$work/compiled.text" && tail_is_zero "$work/assembled.text" \
  || { echo "reassembled code differs from the compiler's; do not use $target" >&2; exit 1; }
echo "bootstrapped $target (code verified identical); comments in .text.$name.asm are optional"
