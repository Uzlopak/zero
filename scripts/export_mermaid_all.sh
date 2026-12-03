#!/usr/bin/env bash
# Export all views in sequence; measured inference views use the same prompt.
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$script_dir/.." && pwd)
output_dir=$repo/mermaid
prompt_file=$repo/prompts/qa200.txt
common=()
dry_run=0
global_metrics=(--mermaid-global-metrics)
usage() {
  echo 'usage: export_mermaid_all.sh [--gguf FILE] [--prompt-file FILE] [--output-dir DIR] [--no-mermaid-global-metrics] [--dry-run]'
  echo 'Writes startup, static, decode, prefill and expert_prefill .mmd files to ./mermaid/.'
  echo 'Decode/prefill exports execute inference; startup/static only initialize the model.'
  echo 'Inference views collect Level Zero GPU-wide workload metrics by default (five additional replays per view).'
}
while (($#)); do
  case $1 in
    --help|-h) usage; exit 0 ;;
    --mermaid-global-metrics) global_metrics=(--mermaid-global-metrics); shift ;;
    --no-mermaid-global-metrics) global_metrics=(); shift ;;
    --dry-run) dry_run=1; shift ;;
    --gguf|--prompt-file|--output-dir)
      (($# >= 2)) && [[ -n $2 && $2 != --* ]] || { usage >&2; exit 2; }
      case $1 in
        --gguf) common+=(--gguf "$2") ;;
        --prompt-file) prompt_file=$2 ;;
        --output-dir) output_dir=$2 ;;
      esac
      shift 2 ;;
    *) usage >&2; exit 2 ;;
  esac
done
if ((!dry_run)); then
  [[ -f $prompt_file ]] || { echo "Prompt not found: $prompt_file" >&2; exit 1; }
  mkdir -p -- "$output_dir"
fi
for mode in startup static decode prefill expert_prefill; do
  command=("$script_dir/export_mermaid.sh" "${common[@]}" --output "$output_dir/$mode.mmd")
  case $mode in
    startup) command+=(--mermaid-profile startup) ;;
    decode|prefill) command+=(--mermaid-profile "$mode" --mermaid-cache-counters --prompt-file "$prompt_file") ;;
    expert_prefill) command+=(--mermaid-profile prefill --expert-prefill --mermaid-cache-counters --prompt-file "$prompt_file") ;;
  esac
  if [[ $mode == decode || $mode == prefill || $mode == expert_prefill ]]; then command+=("${global_metrics[@]}"); fi
  if ((dry_run)); then printf '%q ' "${command[@]}"; printf '\n'
  else "${command[@]}"; fi
done
