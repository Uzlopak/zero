#!/usr/bin/env bash
# Measure model mapping/loading, tensor preparation and graph setup once.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
exec "$script_dir/export_mermaid.sh" \
  --output "$script_dir/../mermaid/startup.mmd" \
  --mermaid-profile startup "$@"
