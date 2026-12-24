#!/bin/sh
# The carry of a scalar addc arrives in acc0.0 only if the sum goes to element 0 of its register, and is read right
# only into element 0 (measured on the Arc 140T). Otherwise the address is right until its buffer crosses a 4 GiB
# boundary. Usage: check_ze_carry.sh FILE.asm...
set -eu
awk '
  FNR==1 { recent=0 }
  { line=$0; sub(/\/\/.*/,"",line); if (recent) --recent }
  line ~ /addc \(1\|M0\)[ \t]+r[0-9]+\.[1-9][0-9]*</ { print FILENAME ":" FNR ": addc writes its sum to an element other than .0"; bad=1 }
  recent && line ~ /(add|add3|mov) \(1\|M0\)[ \t]+r[0-9]+\.[1-9][0-9]*<.*acc0\.[0-9]+<.*:u?d/ { print FILENAME ":" FNR ": a carry is read into an element other than .0"; bad=1 }
  line ~ /addc \(1\|M0\)/ { recent=9 }
  END { exit bad }
' "$@"
