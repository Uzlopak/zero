#!/bin/sh
# Adds {Compacted} to every line of a kernel's .asm whose instruction libiga64 can compact; nothing else in the file changes.
#   scripts/studio_add_compacted.sh IN.asm OUT.asm        (IN and OUT may be the same file)
# The first 16 instructions stay as they are: the relocations of .rel.text point into them by byte offset.
# Afterwards assemble OUT.asm with ocloc (it returns 0 on errors too: read what it prints), prove the bits and time it:
# smaller code is not always faster (tune-kernel skill, section 3).
set -eu
[ $# = 2 ] || { echo "usage: $0 IN.asm OUT.asm" >&2; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
tool=$root/build/igacompact
source=$root/.claude/skills/tune-kernel/igacompact.cpp
if [ ! -x "$tool" ] || [ "$source" -nt "$tool" ]; then
    mkdir -p "$root/build"
    g++ -std=gnu++23 -fno-exceptions -I"$HOME/workspace/intel-graphics-compiler/visa/iga/IGALibrary/api" \
        "$source" /usr/local/lib/libiga64.so.2 -o "$tool"
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
"$tool" "$1" "$work/code" compact >/dev/null
# Bit 29 of an instruction's first dword: compacted, 8 bytes instead of 16.
od -A n -v -t u4 -w8 "$work/code" | awk 'skip { skip = 0; next } { c = int($1 / 536870912) % 2; print c; if (!c) skip = 1 }' > "$work/flags"
awk -v flags="$work/flags" '
BEGIN { while ((getline c < flags) > 0) flag[++total] = c }
{
    at = index($0, "//")
    code = at ? substr($0, 1, at - 1) : $0
    rest = at ? substr($0, at) : ""
    if (code ~ /^[ \t]*$/ || code ~ /^[ \t]*[A-Za-z_][A-Za-z0-9_]*:[ \t]*$/) { print; next }
    k++
    if (!flag[k] || code ~ /Compacted/) { print; next }
    space = ""
    if (match(code, /[ \t]+$/)) { space = substr(code, RSTART); code = substr(code, 1, RSTART - 1) }
    if (code ~ /\}$/) code = substr(code, 1, length(code) - 1) ",Compacted}"
    else code = code " {Compacted}"
    added++
    print code space rest
}
END {
    if (k != total) { printf "instructions: %d in the asm, %d in the code\n", k, total > "/dev/stderr"; exit 1 }
    printf "%d instructions, %d tags added\n", k, added > "/dev/stderr"
}' "$1" > "$work/out.asm"
cat "$work/out.asm" > "$2"
