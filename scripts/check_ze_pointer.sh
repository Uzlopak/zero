#!/bin/sh
# An integer instruction that changes a0.n must wait for the float instructions before it that use r[a0.n]: the two run in different units,
# and the pointer can move before the access has read it. attn_full_prefill_nvfp4 lost a score that way, once in some hundred prompts.
# Usage: check_ze_pointer.sh FILE.asm ...   Prints each missing wait; exit status 1 if there is one.
awk '
  function flush() { n = 0 }                       # n: float instructions with an indirect operand still unwaited for
  FNR == 1 { flush() }
  { line = $0; sub(/\/\/.*/, "", line) }
  line ~ /^[ \t]*$/ { next }
  {
    dist = 0; unit = ""
    if (match(line, /[{,][AFI]?@[0-9]/)) { tag = substr(line, RSTART + 1, RLENGTH - 1); unit = tag ~ /^@/ ? "" : substr(tag, 1, 1); dist = substr(tag, length(tag)) + 0 }
    if (!match(line, /\([0-9]+\|M[0-9]+\)/)) { if (dist == 1 && unit != "I") flush(); next }
    op = line; sub(/^[ \t]*(\([^)]*\)[ \t]*)?/, "", op); sub(/[ \t].*/, "", op)
    rest = substr(line, RSTART + RLENGTH); sub(/\{.*/, "", rest)
    unparsed = op ~ /^(send|dpas|sync|jmpi|goto|join|math)/
    float = !unparsed && rest ~ /:(f|hf|bf)([^a-z]|$)/
    # A wait for the k-th last float instruction covers it and all before it.
    if (dist && (unit == "A" || unit == "F" || (unit == "" && float))) { k = 0; for (i = 1; i <= n; ++i) if (at[i] > floats - dist + 1) { ++k; at[k] = at[i]; use[k] = use[i]; where[k] = where[i] } n = k }
    # Writes to a0.
    if (!unparsed && !float && match(rest, /^[ \t]*(\([a-z]+\)f[0-9.]+[ \t]+)?a0\.[0-9]+/)) {
      dst = substr(rest, RSTART, RLENGTH); sub(/.*a0\./, "", dst); first = dst + 0
      match(line, /\([0-9]+\|/); lanes = substr(line, RSTART + 1, RLENGTH - 2) + 0
      if (rest ~ /^[^:]*:ud/) { first *= 2; lanes *= 2 }
      for (i = 1; i <= n; ++i) for (s = first; s < first + lanes; ++s) if (index(use[i], " " s " ")) { print FILENAME ":" FNR ": a0." s " changes while line " where[i] " may still use it"; bad = 1; s = 99; i = n }
    }
    if (float) {
      ++floats; list = " "; t = rest
      while (match(t, /r\[a0\.[0-9]+/)) { list = list substr(t, RSTART + 5, RLENGTH - 5) " "; t = substr(t, RSTART + RLENGTH) }
      if (list != " ") { ++n; at[n] = floats; use[n] = list; where[n] = FNR }
    }
  }
  END { exit bad }
' "$@"
