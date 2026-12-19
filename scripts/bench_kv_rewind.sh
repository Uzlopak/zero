#!/usr/bin/env bash
# Run in the normal Level Zero build environment from the repository root.
set -euo pipefail
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
suite=${1:-rewind}
case "$suite" in
  rewind) targets=(qwen4_private_copy_bench) ;;
  depth)
    : "${BASELINE_DIR:?Set BASELINE_DIR to a separate row 6b build}"
    [[ -x "$BASELINE_DIR/zero" && -d "$BASELINE_DIR/ze" && ! "$BASELINE_DIR" -ef build ]] || exit 2
    targets=(zero) ;;
  *) echo "usage: $0 [rewind|depth]" >&2; exit 2 ;;
esac
cmake -S . -B build
cmake --build build --parallel 4 --target "${targets[@]}"
mkdir -p build/multi-agent-cache/7
out=$(mktemp -d build/multi-agent-cache/7/bench.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum "${targets[@]/#/build/}" build/ze/attn*nvfp4.bin >"$out/hashes"
run() {
  local file=$1
  shift
  printf 'ZERO_KERNELS=%q ' "$ZERO_KERNELS" >"$file.command"
  printf '%q ' "$@" >>"$file.command"
  "$@" >"$file" 2>"$file.log" || { tail -20 "$file.log" >&2; exit 1; }
  jq -es '.[0].runtime | .max_expert_cache_slots_per_layer==0 and
    has("expert_cache_file") and .expert_cache_file==null and .profiling==false' "$file" >/dev/null
}
if [[ $suite == depth ]]; then
  sha256sum "$BASELINE_DIR/zero" "$BASELINE_DIR"/ze/attn*nvfp4.bin >>"$out/hashes"
  for arm in a1 b1 b2 a2; do
    bin=build
    if [[ $arm == a* ]]; then bin=$BASELINE_DIR; fi
    export ZERO_KERNELS="$(realpath "$bin/ze")"
    run "$out/$arm.json" "$bin/zero" bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
      -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 -d 8192 -r 3 --seed 42 -o json
  done
  jq -es 'length==4 and (map([.model,.device,.state_precision])|unique|length)==1 and
    all(.[]; .context_depth==8192 and .seed==42 and .repetitions==3 and
      (.state_precision|startswith("NVFP4")) and
      ([.results[].test]|sort)==["pp512","tg128"] and
      all(.results[]; (.samples|length)==3 and all(.samples[]; .tokens_per_second>0)))' \
    "$out"/{a1,b1,b2,a2}.json >/dev/null || { echo "invalid depth controls" >&2; exit 1; }
  for arm in a b; do
    jq -cs --arg arm "$arm" '[.[].results[]] | group_by(.test)[] |
      {arm:$arm,test:.[0].test,median_tokens_s:([.[].samples[].tokens_per_second]|sort|(.[2]+.[3])/2)}' \
      "$out/$arm"{1,2}.json
  done
else
  for n in 7281 7282 7283 8193; do
    f="$out/rewind-$n.jsonl"
    run "$f" build/qwen4_private_copy_bench "$MODEL" "$PLE" "$n" 2 5 --rewind
    jq -ces --argjson n "$n" '
      if .[0].tokens==$n and .[0].children==2 and .[0].kv=="nvfp4" and
         .[-1].verified and .[-1].nested_resume and .[-1].joint and .[-1].released
      then [ .[] | select(.sample>0) ] else error("failed rewind verification") end |
      if (map([.sample,.retained])|sort)!=[range(1;6) as $i | [$i,false],[$i,true]]
      then error("missing paired measurements") else . end |
      group_by(.retained)[] | {prefix:$n,retained:.[0].retained,
        restore_us:(map(.restore_us)|sort|.[2]),first_append_us:(map(.first_append_us)|sort|.[2]),
        decode_us:(map(.decode_us)|sort|.[2]),copied:(map(.copy_bytes)|unique),
        pages:(map(.paged_bytes)|unique),root:(map(.root_bytes)|unique)}' "$f"
  done
fi
