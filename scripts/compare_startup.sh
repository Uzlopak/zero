#!/usr/bin/env bash
# Apply the same file-cache procedure before each startup capture.
set -euo pipefail

summarize_startup() {
  local diagram=$1 prime_seconds=$2 destination=$3
  local startup_wall_ms allocations peak_rss
  startup_wall_ms=$(sed -n 's/.*startup_wall_ms=\([0-9.]*\).*/\1/p' "$diagram")
  allocations=$(sed -n 's/.*<br\/>allocations=\([0-9]*\) pipelines=.*/\1/p' "$diagram")
  peak_rss=$(sed -n 's/.*process_peak_rss_bytes=\([0-9]*\).*/\1/p' "$diagram")
  awk -F '<br/>' '/^  p[0-9]+\["/ {
    node=$1; sub(/\[".*/, "", node); sub(/^  /, "", node)
    name=$1; sub(/^  p[0-9]+\["/, "", name)
    split($3, timing, " "); split($4, faults, " ")
    calls=$2; sub(/^calls=/, "", calls)
    sub(/^inclusive_ms=/, "", timing[1]); sub(/^self_ms=/, "", timing[2])
    sub(/^minor_faults=/, "", faults[1]); sub(/^major_faults=/, "", faults[2])
    sub(/[^0-9].*/, "", faults[2])
    printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n", node, name, calls, timing[1], timing[2], faults[1], faults[2]
  }' "$diagram" | jq -Rn '[inputs | split("\t") |
    {node: .[0], name: .[1], calls: (.[2] | tonumber), inclusive_ms: (.[3] | tonumber),
      self_ms: (.[4] | tonumber), minor_faults: (.[5] | tonumber), major_faults: (.[6] | tonumber)}] |
    group_by(.name) | map({key: .[0].name, value: {
      calls: (map(.calls) | add), inclusive_ms: (map(.inclusive_ms) | add),
      self_ms: (map(.self_ms) | add), minor_faults: (map(.minor_faults) | add),
      major_faults: (map(.major_faults) | add), nodes: map(.node)}}) | from_entries' |
    jq --argjson prime "$prime_seconds" --argjson wall "$startup_wall_ms" \
      --argjson allocations "$allocations" --argjson rss "$peak_rss" \
      '{prime_seconds: $prime, startup_wall_ms: $wall, allocations: $allocations,
        process_peak_rss_bytes: $rss, phases: .}' > "$destination"
}

main() {
  local repo model= baseline= candidate= output= order=baseline-first cache=warm
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
  while (($#)); do
    (($# >= 2)) || { echo "Missing option value" >&2; return 2; }
    case $1 in
      --model) model=$2 ;; --baseline) baseline=$2 ;; --candidate) candidate=$2 ;;
      --output) output=$2 ;; --order) order=$2 ;;
      --cache) cache=$2 ;;
      *) echo "Unknown option: $1" >&2; return 2 ;;
    esac
    shift 2
  done
  [[ -f $model && -x $baseline && -x $candidate && -n $output ]] || {
    echo "usage: compare_startup.sh --model FILE --baseline EXE --candidate EXE --output DIR [--order baseline-first|candidate-first] [--cache warm|cold]" >&2
    return 2
  }
  command -v jq >/dev/null || { echo "jq is required" >&2; return 2; }
  [[ -x $repo/build/gguf_prime ]] || { echo "Build the gguf_prime target first" >&2; return 2; }
  [[ $cache == warm || $cache == cold ]] || { echo "Invalid cache procedure" >&2; return 2; }
  model=$(realpath -- "$model"); baseline=$(realpath -- "$baseline"); candidate=$(realpath -- "$candidate")
  mkdir -p -- "$output"
  output=$(realpath -- "$output")
  local labels=(baseline candidate)
  if [[ $order == candidate-first ]]; then labels=(candidate baseline)
  elif [[ $order != baseline-first ]]; then echo "Invalid comparison order" >&2; return 2; fi
  local label executable prime
  for label in "${labels[@]}"; do
    executable=$baseline; [[ $label != candidate ]] || executable=$candidate
    # Keep priming outside startup and in its own process: forked children must
    # not inherit a 17.6 GB RSS high-water mark from the comparison orchestrator.
    if [[ $cache == cold ]]; then
      "$repo/build/gguf_prime" "$model" --drop-cache > "$output/$label-cache.json"
      jq -e '.resident_bytes_after <= 1048576' "$output/$label-cache.json" > /dev/null || {
        echo "GGUF pages remain resident; close other model users before measuring a cold start" >&2
        return 1
      }
      prime=0
    else prime=$("$repo/build/gguf_prime" "$model"); fi
    awk '/MemAvailable/ {if ($2 < 4194304) exit 1}' /proc/meminfo || {
      echo "Startup measurement requires 4 GiB MemAvailable" >&2; return 1;
    }
    (cd -- "$repo" && timeout 180 "$executable" --model "$model" --dump-mermaid "$output/$label.mmd" \
      --mermaid-profile startup > /dev/null 2> "$output/$label.stderr")
    summarize_startup "$output/$label.mmd" "$prime" "$output/$label.json"
    jq -r --arg label "$label" '"\($label) \(.startup_wall_ms) ms"' "$output/$label.json"
  done
  local procedure="MAP_POPULATE entire read-only GGUF in an isolated process before each capture; driver cache unchanged"
  if [[ $cache == cold ]]; then
    procedure="File-scoped POSIX_FADV_DONTNEED with mincore check before each capture; driver cache unchanged"
  fi
  jq -s --arg model "$model" --arg procedure "$procedure" '{model: $model,
    cache_procedure: $procedure,
    runs: {baseline: .[0], candidate: .[1]}}' \
    "$output/baseline.json" "$output/candidate.json" > "$output/comparison.json"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
