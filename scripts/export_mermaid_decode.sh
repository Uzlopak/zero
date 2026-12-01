#!/usr/bin/env bash
# Capture one decode token at the supplied prompt's context; see export_mermaid.sh --help.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
exec "$script_dir/export_mermaid.sh" \
  --output "$script_dir/../mermaid/decode.mmd" \
  --mermaid-profile decode --mermaid-cache-counters "$@"
