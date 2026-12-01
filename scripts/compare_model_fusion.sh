#!/usr/bin/env bash
# Matched real-model greedy runs; also a Xe-Forge external benchmark adapter.
set -euo pipefail
baseline= trial= model= prompt_file= logs= max_tokens= trial_prefill_batch= profile=0 trial_first=0 expert_prefill=0 measure_prefill=0 draft=1
usage() {
  echo 'usage: compare_model_fusion.sh --baseline DIR --trial DIR --gguf FILE --prompt-file FILE --max-tokens N --logs DIR [--profile] [--trial-first] [--expert-prefill] [--measure-prefill] [--no-draft] [--trial-prefill-batch 64..1024, multiple of 64]' >&2
  exit 2
}
while (($#)); do
  case $1 in
    --profile) profile=1; shift ;;
    --trial-first) trial_first=1; shift ;;
    --expert-prefill) expert_prefill=1; shift ;;
    --measure-prefill) measure_prefill=1; shift ;;
    --no-draft) draft=0; shift ;;
    --baseline|--trial|--gguf|--prompt-file|--max-tokens|--logs|--trial-prefill-batch)
      (($# >= 2)) || usage
      case $1 in
        --baseline) baseline=$2 ;; --trial) trial=$2 ;; --gguf) model=$2 ;;
        --prompt-file) prompt_file=$2 ;; --max-tokens) max_tokens=$2 ;; --logs) logs=$2 ;;
        --trial-prefill-batch) trial_prefill_batch=$2 ;;
      esac
      shift 2 ;;
    *) usage ;;
  esac
done
[[ -n $baseline && -n $trial && -f $model && -f $prompt_file && -n $logs && $max_tokens =~ ^[1-9][0-9]*$ ]] || usage
if [[ -n $trial_prefill_batch ]]; then
  [[ $trial_prefill_batch =~ ^[1-9][0-9]{0,3}$ ]] || usage
  ((trial_prefill_batch>=64 && trial_prefill_batch<=1024 && trial_prefill_batch%64==0)) || usage
fi
baseline=$(realpath -- "$baseline")
trial=$(realpath -- "$trial")
model=$(realpath -- "$model")
prompt=$(cat -- "$prompt_file")
mkdir -p -- "$logs"
logs=$(realpath -- "$logs")
fail() {
  echo "$*; logs: $logs" >&2
  printf 'CORRECTNESS: fail\nVERDICT: FAILED_NATIVE_GATE\nDONE\n'
  exit 1
}
metric() {
  awk -v key="$2" '/^load_ms=/ {for(i=1;i<=NF;i++) {split($i,v,"="); if(v[1]==key) {print v[2]; exit}}}' "$1"
}
run_arm() {
  local label=$1 arm=$2 binary
  binary=$arm/build/megakernel_bench
  [[ -x $binary ]] || fail "missing $label executable"
  local -a command=("$binary" --gguf "$model" --prompt "$prompt" --max-tokens "$max_tokens"
                    --trace-token-ids)
  # Older frozen baselines already fail strictly. New binaries must not hide a
  # failed requested shape by timing a successful smaller-batch retry.
  if rg -q -F -- '--no-prefill-fallback' "$arm/src/model_cli.cpp"; then
    command+=(--no-prefill-fallback)
  fi
  if ((draft)); then command+=(--ngram-draft --draft-tokens 3)
  else command+=(--no-speculative); fi
  if ((profile)); then command+=(--profile-e2e); fi
  if ((expert_prefill)); then command+=(--expert-prefill); fi
  if [[ $label == trial && -n $trial_prefill_batch ]]; then command+=(--prefill-batch "$trial_prefill_batch"); fi
  {
    printf 'cwd=%s\ncommand=' "$arm"
    printf '%q ' "${command[@]}"
    printf '\n'
    sha256sum -- "$binary" "$arm"/build/*.spv
  } > "$logs/$label.manifest"
  if ! (cd -- "$arm" && "${command[@]}") > "$logs/$label.txt" 2> "$logs/$label.log"; then
    fail "$label execution failed"
  fi
  awk '/^token_id=[0-9]+$/ {print substr($0,10)}' "$logs/$label.log" > "$logs/$label.ids"
  local count generated
  count=$(wc -l < "$logs/$label.ids")
  generated=$(metric "$logs/$label.log" generated_tokens)
  [[ $count -gt 0 && $generated == "$count" ]] || fail "$label token trace length mismatch"
}
if ((trial_first)); then run_arm trial "$trial"; run_arm baseline "$baseline"
else run_arm baseline "$baseline"; run_arm trial "$trial"; fi
cmp -s -- "$logs/baseline.ids" "$logs/trial.ids" || fail 'greedy token-ID parity failed'
cmp -s -- "$logs/baseline.txt" "$logs/trial.txt" || fail 'output-byte parity failed'
rate_key=decode_tok_per_sec
if ((measure_prefill)); then rate_key=prefill_tok_per_sec; fi
b_rate=$(metric "$logs/baseline.log" "$rate_key")
t_rate=$(metric "$logs/trial.log" "$rate_key")
[[ $b_rate =~ ^[0-9]+([.][0-9]+)?$ && $t_rate =~ ^[0-9]+([.][0-9]+)?$ ]] || fail 'missing timing'
awk -v b="$b_rate" -v t="$t_rate" -v profile="$profile" -v prefill="$measure_prefill" '
  BEGIN {
    if(b<=0 || t<=0) {print "CORRECTNESS: fail\nVERDICT: FAILED_TIMING\nDONE"; exit 1}
    print "CORRECTNESS: pass"
    printf "BASELINE_US: %.6f\nTRIAL_US: %.6f\n",1e6/b,1e6/t
    if(prefill) print "TIMER: wall prefill per token; model upload excluded, identical prompt and greedy IDs"
    else print "TIMER: end-to-end decode per token; identical prompt, warmup and greedy IDs"
    if(profile) print "SCOPE: instrumented command buffer; separate from normal throughput"
    ratio=t/b
    if(ratio>1.02) printf "SPEEDUP: %.6f\nVERDICT: FASTER\n",ratio
    else if(ratio<1/1.02) printf "SPEEDUP: %.6f\nVERDICT: SLOWER\n",ratio
    else print "VERDICT: INDISTINGUISHABLE"
    print "DONE"
  }'
