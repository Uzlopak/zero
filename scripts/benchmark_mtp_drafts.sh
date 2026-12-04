#!/usr/bin/env bash
# Run from the repository root after building zero and its shaders.
set -euo pipefail
if [[ ${1:-} == --child ]]; then
  output=$2
  frozen=$3
  shift 3
  exec > "$output"
  cd -- "$frozen"
  exec "$@"
fi
target_xmx=${ZERO_MOE_DECODE_XMX:-2}
target_workgroup=${ZERO_MOE_DECODE_XMX_WG:-64}
build_source=${ZERO_MTP_BUILD_DIR:-build}
case ${1:-} in
  '') run_dir=build/mtp-draft-sweep; counts=(0 1 2 3 4 5 6 7 0) ;;
  --confirm) run_dir=build/mtp-draft-confirmation; counts=(0 2 0) ;;
  --seven) run_dir=build/mtp-draft7; counts=(0 7 0) ;;
  --head-check) run_dir=build/mtp-direct-head; counts=(0 3 7 0) ;;
  *) echo 'usage: benchmark_mtp_drafts.sh [--confirm|--seven|--head-check]' >&2; exit 2 ;;
esac
if [[ $target_xmx != 2 ]]; then run_dir+="-xmx$target_xmx"; fi
run_dir=${ZERO_MTP_RUN_DIR:-$run_dir}
if [[ -e $run_dir ]]; then echo "benchmark output already exists: $run_dir" >&2; exit 2; fi
# Recognize inherited cooperative locks before opening another description of
# the same file, so an outer flock cannot deadlock its own child.
for path in /tmp/zero-gpu-benchmark.lock "/tmp/zero-arc140t-gpu-$UID.lock"; do
  inherited=0
  for descriptor in /proc/$$/fd/*; do
    if [[ $descriptor -ef $path ]] && flock -xn "${descriptor##*/}"; then inherited=1; break; fi
  done
  if ((!inherited)); then exec {lock_fd}>>"$path"; flock -x "$lock_fd"; fi
done
model=${ZERO_GGUF:-$HOME/models/Inkling-2-Mini-UD-Q4_K_XL.gguf}
speculator=${ZERO_MTP_WEIGHTS:-$HOME/models/inkling-2-mini-dspark/mtp.safetensors}
prompt_path=prompts/qa200.txt
IFS= read -r -d '' prompt_text < "$prompt_path" || [[ -n $prompt_text ]]
mkdir -p "$run_dir/frozen/build"
cp "$build_source/zero" "$build_source"/*.spv "$run_dir/frozen/build/"
sha256sum "$run_dir/frozen/build/zero" "$run_dir"/frozen/build/*.spv > "$run_dir/frozen.sha256"
{
  git rev-parse HEAD
  sha256sum "$build_source/zero" "$prompt_path" "$speculator"
  stat --printf='model=%n bytes=%s mtime=%Y\n' "$model"
  printf 'XMX=%s WG=%s; greedy; max_tokens=64; profile=off; order=%s\n' \
    "$target_xmx" "$target_workgroup" "${counts[*]}"
} > "$run_dir/provenance.txt"
printf 'run,drafts,decode_tps,generated,decode_steps,prompt_tokens,rounds,proposed,accepted,acceptance,accepted_per_round,draft_ms,verify_ms,ids_match\n' > "$run_dir/results.csv"
index=0
for drafts in "${counts[@]}"; do
  printf -v name '%02d-k%d' "$index" "$drafts"
  prefix=$run_dir/$name
  mode=(--no-speculative)
  if ((drafts)); then mode=(--mtp "$speculator" --mtp-drafts "$drafts"); fi
  printf 'Running %s\n' "$name"
  ZERO_MOE_DECODE_XMX=$target_xmx ZERO_MOE_DECODE_XMX_WG=$target_workgroup \
    bash scripts/benchmark_gpu_guard.sh "mtp-$name" "$prefix.log" \
      bash "$0" --child "$prefix.txt" "$run_dir/frozen" ./build/zero --gguf "$model" \
        --prompt "$prompt_text" --max-tokens 64 --trace-token-ids \
        --no-prefill-fallback "${mode[@]}"
  sed -n 's/^token_id=//p' "$prefix.log" > "$prefix.ids"
  ids_match=0
  if cmp -s "$run_dir/00-k0.ids" "$prefix.ids"; then ids_match=1; fi
  awk -v run="$index" -v drafts="$drafts" -v match_ids="$ids_match" '
    /^load_ms=/ {
      for (i=1;i<=NF;i++) {split($i,p,"="); v[p[1]]=p[2]}
      printf "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n",run,drafts,
        v["decode_tok_per_sec"],v["generated_tokens"],v["decode_steps"],v["prompt_tokens"],
        v["rounds"],v["proposed"],v["accepted"],v["mean_acceptance_rate"],
        v["mean_accepted_draft_tokens"],v["draft_ms"],v["verify_ms"],match_ids
    }' "$prefix.log" >> "$run_dir/results.csv"
  tail -1 "$run_dir/results.csv"
  index=$((index+1))
done
awk -F, -v expected="$index" 'NR>1 {if($4!=64 || $5!=63 || $6!=200 || $14!=1)exit 1; n++}
  END {if(n!=expected)exit 1}' "$run_dir/results.csv"
