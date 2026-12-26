#!/bin/sh
# Runs the function codes without a name, three times each: `sync` 1 and 4 to 12 in the built kernel forced_sync (in the
# place of its `sync.nop`), and `math` 0 and 8 in forced_state_f (:f) and forced_state (:d), in the place of their `mac`.
# Named codes go first as controls; `sync.bar` and `sync.host`, which wait for a signal nobody sends, are not run.
# EXPECT GPU RESETS. After a failed run the unpatched kernel runs, and the script stops if that fails.
# usage: scripts/studio_opcodes_codes.sh [ze_opcodes]    after scripts/studio_build.sh with STUDIO_KERNEL=_opcodes
# Output, a line a run: `sync <code> | <r41: read right after> | <r40: read after sync.allwr>` and
# `math <code> <type> | <r40> | <acc0> | <f0.0>`, where `=` means what the unpatched kernel gives (for math's r40: the
# `mac`'s result, so never seen).
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tool=${1:-$here/build/ze_opcodes}
kernels=$here/build/studio/_opcodes
out=$kernels/codes
[ -x "$tool" ] || { echo "build ze_opcodes first" >&2; exit 1; }

bytes() {  # <word>...
  for word; do
    v=$((word))
    printf "\\$(printf %o $((v & 255)))\\$(printf %o $((v >> 8 & 255)))\\$(printf %o $((v >> 16 & 255)))\\$(printf %o $((v >> 24 & 255)))"
  done
}

# Where a kernel holds its spliced control: the control's first word, only once in the kernel.
place() {  # <family> <the word's four bytes>
  found=$(LC_ALL=C grep -obUaP "$2" "$kernels/$1/base/opcodes_$1.bin" | cut -d: -f1)
  [ "$(printf '%s\n' "$found" | grep -c .)" -eq 1 ] || { echo "$1: the control is not there exactly once" >&2; exit 1; }
  echo "$found"
}
place_sync=$(place forced_sync '\x01\x09\x00\x80') || exit 1
place_d=$(place forced_state '\x48\x09\x03\x80') || exit 1
place_f=$(place forced_state_f '\x48\x09\x03\x80') || exit 1

cursor() { journalctl -k -n0 --show-cursor | sed -n 's/^-- cursor: //p'; }

slot() {  # <log> <probe name's start>: its dwords, or = if the probe held
  got=$(sed -n "/^  $2.*:\$/{n;s/.*got  *//p;q}" "$1")
  echo "${got:-=}"
}

probe() {  # <family> <offset> <name> <w0> <w1> <w2> <w3>: one line of outcome
  family=$1; at=$2; name=$3; shift 3
  dir=$out/$(echo "$name" | tr ' :' '--'); mkdir -p "$dir/$family/base"
  cp "$kernels/$family/base/opcodes_$family.bin" "$dir/$family/base/"
  bytes "$@" | dd of="$dir/$family/base/opcodes_$family.bin" bs=1 seek="$at" conv=notrunc status=none
  since=$(cursor)
  timeout 60 "$tool" --show --kernels "$dir" "$family" > "$dir/log" 2>&1; status=$?
  messages=$(journalctl -k --after-cursor="$since" --no-pager)
  if echo "$messages" | grep -qi wedged; then echo "$name | wedged"; return 2; fi
  if [ $status -ne 0 ] || echo "$messages" | grep -qiE 'engine reset'; then echo "$name | hang"; return 1; fi
  ran=; grep -q '(the kernel ran) ok' "$dir/log" || ran=' | the copy of x is missing'
  if [ "$family" = forced_sync ]; then echo "$name | $(slot "$dir/log" 'read right') | $(slot "$dir/log" 'the loaded')$ran"
  else echo "$name | $(slot "$dir/log" r40) | $(slot "$dir/log" acc0) | $(slot "$dir/log" f0.0)$ran"; fi
}

control() {
  timeout 60 "$tool" --kernels "$kernels" forced_sync 2>/dev/null | grep -q '3 of 3 as expected' || return 1
  for one in forced_state forced_state_f; do
    timeout 60 "$tool" --kernels "$kernels" $one 2>/dev/null | grep -q '4 of 4 as expected' || return 1
  done
}

three() {  # the arguments of probe
  for run in 1 2 3; do
    probe "$@"; status=$?
    [ $status -ne 2 ] || { echo "STOP: the GPU is wedged" >&2; exit 1; }
    if [ $status -ne 0 ]; then
      control || { sleep 10; control || { echo "STOP: a control kernel fails after $3" >&2; exit 1; }; }
      return
    fi
  done
}

sync_code() {  # <code>
  three forced_sync "$place_sync" "sync $1" 0x80000901 0x00010000 $(printf '0x%x0000000' "$1") 0x00000000
}
math_code() {  # <code> <f|d>
  if [ "$2" = f ]; then
    three forced_state_f "$place_f" "math $1 :f" 0x80034038 0x28050aa0 $(printf '0x%xa461005' "$1") 0x00461105
  else
    three forced_state "$place_d" "math $1 :d" 0x80034038 0x28050660 $(printf '0x%x6461005' "$1") 0x00461105
  fi
}

control || { echo "a control kernel fails before the run" >&2; exit 1; }
echo "# controls: sync.nop allrd allwr, math.inv math.sqt"
for code in 0 2 3; do sync_code $code; done
for code in 1 4; do math_code $code f; done
echo "# without a name"
for code in 1 4 5 6 7 8 9 10 11 12; do sync_code $code; done
for code in 0 8; do math_code $code f; math_code $code d; done
