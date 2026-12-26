#!/bin/sh
# Sends every opcode number the disassembler does not name to the GPU, one at a time: in the built kernels forced_state
# and forced_state_f the spliced control is replaced by the words of a `mov`, an `add` or a `mad` with the number as
# their opcode (r40 is the destination; r16, r17, r18 the sources). The kernels fill acc0 and zero f0.0 before, and
# store r40, acc0, f0.0 afterwards. The floating-point forms run twice. EXPECT GPU RESETS. After every failed run the
# unpatched kernel runs, and the sweep stops if that fails.
# usage: scripts/studio_opcodes_numbers.sh [ze_opcodes]    after scripts/studio_build.sh with STUDIO_KERNEL=_opcodes
# Output, a line a run: <number> <form> | <r40> | <acc0> | <f0.0>; `=` for r40 means what the control `mac` gives, for
# acc0 and f0.0 what the kernel had put there.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tool=${1:-$here/build/ze_opcodes}
kernels=$here/build/studio/_opcodes
out=$kernels/numbers
[ -x "$tool" ] || { echo "build ze_opcodes first" >&2; exit 1; }

# The numbers `iga64 -p=12p71` decodes: each has its own probe.
known=" 1 32 33 34 35 36 37 39 40 41 42 43 44 45 46 47 49 50 56 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 82 88 89 90 91 93 96 97 98 99 100 101 102 103 104 105 107 108 110 111 112 113 114 119 120 121 122 "

family() {  # <form>: the kernel it runs in
  case $1 in d2|w2|d3) echo forced_state ;; *) echo forced_state_f ;; esac
}

bytes() {  # <word>...
  for word; do
    v=$((word))
    printf "\\$(printf %o $((v & 255)))\\$(printf %o $((v >> 8 & 255)))\\$(printf %o $((v >> 16 & 255)))\\$(printf %o $((v >> 24 & 255)))"
  done
}

words() {  # <form> <number>: the four words, the number in the low seven bits of the first
  w0=$((0x80030900 | $2))
  case $1 in
    d2) bytes $w0 0x28050660 0x06461005 0x00461105 ;;   # add :d <- :d, :d
    w2) bytes $w0 0x28050550 0x05461005 0x00461105 ;;   # add :w <- :w, :w
    d3) bytes $w0 0x28040668 0x060e1004 0x12051104 ;;   # mad :d
    f2) bytes $w0 0x28050aa0 0x0a461005 0x00461105 ;;   # add :f <- :f, :f
    f3) bytes $w0 0x280402a8 0x020a1004 0x12051104 ;;   # mad :f
    fh) bytes $w0 0x28060a90 0x00461005 0x00000000 ;;   # mov :hf <- :f
    hf) bytes $w0 0x280509a0 0x00561006 0x00000000 ;;   # mov :f <- :hf
  esac
}

# Where each kernel holds its spliced control: the first word of its `mac`, the only one in the kernel. The later words
# can hold a newline, which grep cannot search across.
place() {  # <family>
  found=$(LC_ALL=C grep -obUaP '\x48\x09\x03\x80' "$kernels/$1/base/opcodes_$1.bin" | cut -d: -f1)
  [ "$(printf '%s\n' "$found" | grep -c .)" -eq 1 ] || { echo "$1: the control is not there exactly once" >&2; exit 1; }
  echo "$found"
}
place_d=$(place forced_state) || exit 1
place_f=$(place forced_state_f) || exit 1

cursor() { journalctl -k -n0 --show-cursor | sed -n 's/^-- cursor: //p'; }

slot() {  # <log> <probe name's start>: its dwords, or = if the probe held
  got=$(sed -n "/^  $2.*:\$/{n;s/.*got  *//p;q}" "$1")
  echo "${got:-=}"
}

probe() {  # <form> <number>: one line of outcome
  kernel=$(family "$1"); dir=$out/$2-$1; mkdir -p "$dir/$kernel/base"
  cp "$kernels/$kernel/base/opcodes_$kernel.bin" "$dir/$kernel/base/"
  at=$place_f; [ "$kernel" = forced_state ] && at=$place_d
  words "$1" "$2" | dd of="$dir/$kernel/base/opcodes_$kernel.bin" bs=1 seek="$at" conv=notrunc status=none
  since=$(cursor)
  timeout 60 "$tool" --show --kernels "$dir" "$kernel" > "$dir/log" 2>&1; status=$?
  messages=$(journalctl -k --after-cursor="$since" --no-pager)
  if echo "$messages" | grep -qi wedged; then echo wedged; return 2; fi
  if [ $status -ne 0 ] || echo "$messages" | grep -qiE 'engine reset'; then echo hang; return 1; fi
  ran=; grep -q '(the kernel ran) ok' "$dir/log" || ran=' | the copy of x is missing'
  echo "$(slot "$dir/log" r40) | $(slot "$dir/log" acc0) | $(slot "$dir/log" f0.0)$ran"
}

control() {
  for one in forced_state forced_state_f; do
    timeout 60 "$tool" --kernels "$kernels" $one 2>/dev/null | grep -q '4 of 4 as expected' || return 1
  done
}

# The sweep is worth something only if it sees what known instructions do.
control || { echo "a control kernel fails before the sweep" >&2; exit 1; }
for case in "d2 64" "d2 72" "fh 97" "hf 97" "f2 64"; do
  set -- $case
  echo "known $2 $1 | $(probe "$1" "$2")"
done

for form in d2 w2 d3 f2 f3 fh hf; do
  number=0
  while [ $number -lt 128 ]; do
    case $known in *" $number "*) number=$((number + 1)); continue ;; esac
    result=$(probe $form $number); status=$?
    echo "$number $form | $result"
    [ $status -ne 2 ] || { echo "STOP: the GPU is wedged" >&2; exit 1; }
    if [ $status -ne 0 ] && ! control; then
      sleep 10
      control || { echo "STOP: a control kernel fails after $number $form" >&2; exit 1; }
    fi
    case $form in f*|hf) if [ $status -eq 0 ]; then
      again=$(probe $form $number) || true
      [ "$again" = "$result" ] || echo "$number $form again | $again"
    fi ;; esac
    number=$((number + 1))
  done
done
