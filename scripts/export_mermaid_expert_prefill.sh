#!/usr/bin/env bash
# Capture packed expert prefill over the supplied prompt; see export_mermaid.sh --help.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
exec "$script_dir/export_mermaid.sh" \
  --output "$script_dir/../mermaid/expert_prefill.mmd" \
  --mermaid-profile prefill --expert-prefill --mermaid-cache-counters "$@"
