#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$root/tests/agentic/calc.hpp" "$work/calc.hpp"
cxx=${CXX:-c++}
"$cxx" -std=c++23 -fno-exceptions -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check"
if "$work/check" bug; then
  echo 'oracle accepted the broken fixture' >&2
  exit 1
fi
if "$cxx" -std=c++23 -fno-exceptions -DCHECK_FEATURE -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check" 2>"$work/compile.log"; then
  echo 'feature oracle accepted a missing function' >&2
  exit 1
fi
cat > "$work/calc.hpp" <<'CPP'
#pragma once
#include <vector>
inline int sum_positive(const std::vector<int>& values) {
  int n = 0;
  for (int v : values) if (v > 0) n += v;
  return n;
}
inline int count_even(const std::vector<int>& values) {
  int n = 0;
  for (int v : values) if (v % 2 == 0) ++n;
  return n;
}
CPP
"$cxx" -std=c++23 -fno-exceptions -DCHECK_FEATURE -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check"
for task in bug feature repair; do "$work/check" "$task"; done
echo 'agentic fixture checks passed'
