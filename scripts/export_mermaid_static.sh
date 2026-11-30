#!/usr/bin/env bash
# Export recorded decode geometry/resources without submitting inference work.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
exec "$script_dir/export_mermaid.sh" \
  --output "$script_dir/../build/mermaid_static.mmd" "$@"
