#!/usr/bin/env bash
# Measure a file-cache cold start followed immediately by a natural repeat.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo/scripts/compare_startup.sh"
model=${1:-${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}}
output=${2:-$repo/build/startup-cache-comparison}
model=$(realpath -- "$model")
mkdir -p -- "$output"
output=$(realpath -- "$output")
# Only this GGUF's clean cache pages are dropped; no global drop_caches or root.
"$repo/build/gguf_prime" "$model" --drop-cache > "$output/cold-cache.json"
jq -e '.resident_bytes_after <= 1048576' "$output/cold-cache.json" > /dev/null || {
  echo "GGUF pages remain resident; close other model users before measuring a cold start" >&2
  exit 1
}
for mode in cold repeat; do
  if [[ $mode == repeat ]]; then
    "$repo/build/gguf_prime" "$model" --resident > "$output/repeat-cache.json"
  fi
  (cd -- "$repo" && ./build/megakernel_bench --gguf "$model" \
    --dump-mermaid "$output/$mode.mmd" --mermaid-profile startup \
    > /dev/null 2> "$output/$mode.stderr")
  summarize_startup "$output/$mode.mmd" 0 "$output/$mode.json"
  jq -r --arg mode "$mode" '"\($mode) \(.startup_wall_ms) ms, RSS=\(.process_peak_rss_bytes)"' "$output/$mode.json"
done
jq -s '{cache_procedure: "File-scoped POSIX_FADV_DONTNEED with mincore check, then immediate repeat without priming; driver cache unchanged",
  cold_cache: .[0], repeat_cache: .[1], runs: {cold: .[2], repeat: .[3]}}' \
  "$output/cold-cache.json" "$output/repeat-cache.json" "$output/cold.json" "$output/repeat.json" \
  > "$output/comparison.json"
