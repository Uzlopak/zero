#!/usr/bin/env bash
# Capture ordinary prefill over the supplied prompt; see export_mermaid.sh --help.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
exec "$script_dir/export_mermaid.sh" \
  --output "$script_dir/../mermaid/prefill.mmd" \
  --mermaid-profile prefill --mermaid-cache-counters "$@"
