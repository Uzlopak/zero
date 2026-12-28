#!/bin/sh
# check_ze_asm.sh fails a kernel that ocloc rejects: ocloc then exits 0 and may still write the same binary twice.
# A stand-in for ocloc plays both outcomes. Usage: check_ze_asm_rejected_test.sh <work_dir>
set -eu
work=$1
here=$(dirname "$0")
rm -rf "$work"
mkdir -p "$work/kernel"
printf 'nop\n' > "$work/kernel/.text.kernel.asm"
# Called as: ocloc asm -file <name>.bin -dump <dir> -device <device>
stub() {
  printf '#!/bin/sh\n%s\necho bytes > "$5/$3"\n' "$1" > "$work/ocloc"
  chmod +x "$work/ocloc"
}
run() { "$here/check_ze_asm.sh" "$work/kernel" "$work/ocloc" none "$work/out" > "$work/log" 2>&1; }
stub ':'
run || { echo "a kernel that assembles must pass:" >&2; cat "$work/log" >&2; exit 1; }
stub 'echo "Error while assembling with IGA!"'
if run; then
  echo "a rejected instruction must fail the check" >&2
  exit 1
fi
grep -q 'invalid\|assembling' "$work/log" || { echo "the check must show what ocloc said" >&2; exit 1; }
echo "check_ze_asm.sh: ok"
