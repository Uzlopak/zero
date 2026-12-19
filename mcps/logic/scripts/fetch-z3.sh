#!/bin/sh
set -eu

if [ "$(uname -s)" != Linux ] || [ "$(uname -m)" != x86_64 ]; then
  printf '%s\n' 'This helper supports Linux x86_64 only; see README.md for other targets.' >&2
  exit 1
fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
archive=$(mktemp)
library_tmp=
trap 'rm -f "$archive" "$library_tmp"' EXIT HUP INT TERM
url=https://github.com/Z3Prover/z3/releases/download/z3-5.5.0/z3-5.5.0-x64-glibc-2.43.zip
curl --fail --location --silent --show-error "$url" --output "$archive"
printf '%s  %s\n' fad139a681b8cbf5bb3a26e910238235b4a7a6e4dff592e76dc15321f128740e "$archive" | sha256sum --check --status
mkdir -p "$script_dir/.z3"
library_tmp=$(mktemp "$script_dir/.z3/libz3.XXXXXXXX")
unzip -p "$archive" '*/bin/libz3.a' > "$library_tmp"
mv "$library_tmp" "$script_dir/.z3/libz3.a"
printf '%s\n' 'Z3 5.5.0 static library installed in mcps/logic-rust/.z3.'
