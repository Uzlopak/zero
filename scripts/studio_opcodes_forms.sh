#!/bin/sh
# Which instruction forms iga64 takes: one a line of studio/_opcodes/forms/*.asm, each assembled alone for the Arc 140T
# (12p71) and, to tell a form this GPU lacks from one written wrong, for Xe-HPC (12p72) and Xe2 (2).
# An accepted form is not yet a working one: that takes a probe kernel and ze_opcodes.
# Usage: studio_opcodes_forms.sh [category...]
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
out=$here/build/studio/_opcodes/forms
mkdir -p "$out"
for file in "$here"/studio/_opcodes/forms/*.asm; do
  category=${file##*/}; category=${category%.asm}
  [ $# = 0 ] || case " $* " in *" $category "*) ;; *) continue ;; esac
  printf '\n%s\n  12p71 12p72 xe2\n' "$category"
  grep -v '^[[:space:]]*//' "$file" | grep . | while IFS= read -r line; do
    printf '%s\n' "$line" > "$out/form.asm"
    row=
    for platform in 12p71 12p72 2; do
      if iga64 -a -p=$platform "$out/form.asm" -o "$out/form.bin" > /dev/null 2>&1; then row="$row  yes "; else row="$row  -   "; fi
    done
    printf '%s  %s\n' "$row" "$line"
  done
done
