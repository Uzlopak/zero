#!/usr/bin/env bash
# Run from the repository root in the normal Level Zero build environment.
set -euo pipefail
wave_cases=(cold-fork-320 cold-fork-30000 tail-320)
summarize_waves() {
  jq -ces --arg name "$1" '
    def median: sort | .[2];
    def request_p95: sort | if length>=100 then .[(length*0.95|ceil)-1] else null end;
    if .[0].kind!="runtime" or .[0].slots!=4 or .[0].kv!="nvfp4" or
       (.[0].runtime | .max_expert_cache_slots_per_layer!=0 or
        (has("expert_cache_file")|not) or .expert_cache_file!=null or .profiling!=false)
    then error("expected four resident NVFP4 slots with profiling off") else . end |
    reduce .[] as $r ({};
      if $r.kind=="wave" then .w=($r+{turns:[]})
      elif $r.kind=="turn" then .w.turns+=[$r]
      elif $r.kind=="summary" then .w+=$r
      elif $r.kind=="cache" then .rows+=[.w+$r] else . end) |
    ($name=="tail-320") as $tail |
    (if $tail then 0 else ($name|split("-")|last|tonumber) end) as $prefix |
    (if $tail then 24 else 4 end) as $count |
    (if $tail then 7680 else $prefix+64 end) as $tokens |
    if (.rows|map([.pair,.shared])|sort)!=[range(6) as $i | [$i,false],[$i,true]] or
      any(.rows[]; .completed!=$count or (.turns|length)!=$count or
        (.turns|map(.evaluated)|add)!=$tokens or
        (.turns|map(.cached)|add)!=3*$prefix or
        .generated!=4*$count or .workflow_ms<=0 or
        .shared_kv_slots!=(if .shared and ($tail|not) then 4 else 0 end))
    then error("incomplete wave, wrong token count or inactive KV path") else . end |
    .rows | map(select(.pair>0)) | group_by(.shared)[] |
    {name:$name,shared:.[0].shared,evaluated:$tokens,
     workflow_ms:(map(.workflow_ms)|median),ttft_ms:(map(.ttft_ms.median)|median),
     queue_ms:(map(.queue_ms.median)|median),
     request_p95_ms:(map(.turns[]|.end_ms-.arrival_ms)|request_p95),
     paged_bytes:(map(.paged_state_committed_bytes)|unique),
     retained_bytes:(map(.paged_state_committed_bytes+.pool_realized_bytes)|unique),
     prefix_bytes:(map(.shared_kv_bytes)|unique)}' "$2"
}
if [[ $# == 2 && $1 == --summarize ]]; then
  for spec in "${wave_cases[@]}"; do summarize_waves "$spec" "$2/$spec.jsonl"; done
  exit
fi
suite=${1:-waves}
case "$suite" in
  build|layers|isa|grf|fork|waves|verify|controls|all) ;;
  *) echo "usage: $0 [build|layers|isa|grf|fork|waves|verify|controls|all|--summarize DIR]" >&2; exit 2 ;;
esac
if [[ $suite != build && $suite != layers && $suite != isa && $suite != grf ]]; then
  : "${MODEL:?Set MODEL to the Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
fi
if [[ $suite == controls || $suite == all ]]; then
  : "${BASELINE_DIR:?Set BASELINE_DIR to a separate row 6a build containing zero and qwen4_agent_replay}"
  [[ -x $BASELINE_DIR/zero && -x $BASELINE_DIR/qwen4_agent_replay && ! $BASELINE_DIR -ef build ]] ||
    { echo "expected a separate baseline build" >&2; exit 2; }
fi
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
targets=(qwen4_split_kv_bench)
if [[ $suite != layers && $suite != isa && $suite != grf ]]; then
  targets+=(qwen4_private_copy_bench qwen4_kv_waves qwen4_agent_replay qwen4_agent_diagnostics zero)
fi
cmake --build build --parallel 4 --target "${targets[@]}"
[[ $suite != build ]] || exit 0
mkdir -p build/multi-agent-cache/6b
out=$(mktemp -d build/multi-agent-cache/6b/run.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum "${targets[@]/#/build/}" build/ze/attn*nvfp4.bin >"$out/hashes"
run() {
  local file=$1
  shift
  printf '%q ' "$@" >"$file.command"
  "$@" >"$file" 2>"$file.log" || { tail -20 "$file.log" >&2; return 1; }
}
resident() {
  jq -es '.[0].runtime | .max_expert_cache_slots_per_layer==0 and
    has("expert_cache_file") and .expert_cache_file==null and .profiling==false' "$1" >/dev/null
}
layers() {
  local dir=$1 candidate=$2 variant
  shift 2
  mkdir -p "$dir"
  local shapes=(dense-1984-1 dense-1984-64 qsa-4096-1 qsa-4096-64 qsa-7281-1
                qsa-16384-1 qsa-16384-64 dense-1024-1-1023 qsa-4096-1-4096 qsa-16384-1-2048)
  if (( $# )); then
    shapes+=(prep-16384-{1,4,7,8,16,32,64,128,256} dense-1984-64-1984 qsa-4096-64-4096 qsa-16384-128)
  fi
  for variant in "${shapes[@]}"; do
    run "$dir/$variant.stdout" build/qwen4_split_kv_bench "$candidate" "$variant" "$dir/$variant.csv" "$@"
    [[ $(wc -l <"$dir/$variant.csv") == 25 ]]
    echo "$variant"
    cat "$dir/$variant.stdout"
  done
}
if [[ $suite == layers || $suite == all ]]; then
  layers "$out" "$ZERO_KERNELS"
fi
if [[ $suite == isa || $suite == all ]]; then
  # Compile independent OpenCL controls without touching the maintained assembly.
  control=${KERNEL_BASELINE_DIR:-"$out/compiled"}
  if [[ -z ${KERNEL_BASELINE_DIR:-} ]]; then
    mkdir -p "$control"
    cp "$ZERO_KERNELS"/attn_{g8,qsa}_nvfp4.bin "$control/"
    for name in attn_{g8_dual,qsa_dual,prep_split}_nvfp4; do
      source_file="shaders/qwen4/attn/$name.cl"
      options=$(sed -n 's|^// ze-options: *||p' "$source_file")
      run "$control/$name.stdout" ocloc compile -file "$source_file" -device arl-h -options "$options" -out_dir "$control"
      mv "$control/${name}_arl.bin" "$control/$name.bin"
    done
  fi
  sha256sum "$control"/attn*nvfp4.bin >>"$out/hashes"
  control_args=("$control")
  if [[ ! -f $control/attn_prep_split8_nvfp4.bin ]]; then control_args+=(--one-head); fi
  layers "$out/isa" "$ZERO_KERNELS" "${control_args[@]}"
fi
if [[ $suite == grf || $suite == all ]]; then
  # Same instructions and work-group size. Large GRF mode also moves
  # the end-of-thread payload to the upper register bank.
  wide="$out/large-grf"
  mkdir -p "$wide"
  cp "$ZERO_KERNELS"/attn_{g8,qsa}_nvfp4.bin "$wide/"
  for name in attn_{g8_dual,qsa_dual,prep_split,prep_split8}_nvfp4; do
    cp -R "shaders/qwen4/attn/$name" "$wide/"
    sed -i -E 's/(grf_count: +)128/\1256/;s/(eu_thread_count: +)8/\14/' "$wide/$name/.ze_info"
    asm="$wide/$name/.text.$name.asm"
    sed -i -E '/mov .*r(112|127)\.0<1>:f +r(50|37|56)\.0|EOT/s/r(112|127)/r255/' "$asm"
    grep -q 'send.gtwy .*r255 .*EOT' "$asm"
    run "$wide/$name.stdout" ocloc asm -file "$name.bin" -dump "$wide/$name" -device arl-h
    mv "$wide/$name/$name.bin" "$wide/"
  done
  sha256sum "$wide"/*.bin >>"$out/hashes"
  layers "$out/grf" "$wide" "$ZERO_KERNELS" --grf256
  # Isolate the benefit of grouping heads from the cost of large GRF mode.
  for arm in 128 256; do
    candidate=$ZERO_KERNELS
    flags=()
    if [[ $arm == 256 ]]; then candidate=$wide; flags+=(--grf256); fi
    mkdir -p "$out/heads-$arm"
    for variant in prep-16384-{8,16,32,64,128,256}; do
      file="$out/heads-$arm/$variant"
      run "$file.stdout" build/qwen4_split_kv_bench "$candidate" "$variant" "$file.csv" \
        "$ZERO_KERNELS" "${flags[@]}" --one-head
      [[ $(wc -l <"$file.csv") == 25 ]]
      echo "$arm GRFs, eight heads vs one, $variant"
      cat "$file.stdout"
    done
  done
fi
if [[ $suite == fork || $suite == all ]]; then
  for spec in 4096-1 16384-3; do
    f="$out/fork-$spec.jsonl"
    run "$f" build/qwen4_private_copy_bench "$MODEL" "$PLE" "${spec%-*}" "${spec#*-}" 5 --split
    resident "$f"
    jq -es '.[-1].verified and .[-1].nested_fork and .[-1].named_restore' "$f" >/dev/null
    jq -cs '[.[]|select(.sample>0)] | group_by(.path)[] |
      {path:.[0].path,median_runnable_us:(map(.runnable_us)|sort|.[2]),
       median_appended_us:(map(.appended_us)|sort|.[2]),child_bytes:.[0].child_bytes}' "$f"
  done
fi
if [[ $suite == waves || $suite == all ]]; then
  for spec in "${wave_cases[@]}"; do
    context=1024
    ram=2048
    flags=()
    if [[ $spec == cold-fork-320 ]]; then flags+=(--force-shared-kv); fi
    if [[ $spec == cold-fork-30000 ]]; then context=30720; ram=400; fi
    run "$out/$spec.json" build/qwen4_agent_replay --fixture "${spec%-*}" "${spec##*-}" 4
    sha256sum "$out/$spec.json" >>"$out/hashes"
    f="$out/$spec.jsonl"
    run "$f" build/qwen4_kv_waves "$MODEL" "$PLE" 4 "$context" "$out/$spec.json" "$ram" 5 "${flags[@]}"
    summarize_waves "$spec" "$f"
  done
fi
if [[ $suite == verify || $suite == all ]]; then
  for name in fork return; do
    context=4608
    if [[ $name == return ]]; then
      context=1024
      build/qwen4_agent_replay --fixture cold-fork 320 4 | jq '.turns |= map(.temperature=0.7) |
        .turns += [.turns[1] | .tokens += [11,23,42] | .parent=1 | .after=3]' >"$out/$name.json"
    else
      run "$out/$name.json" build/qwen4_agent_replay --fixture cold-fork 4096 4
    fi
    f="$out/verify-$name.jsonl"
    run "$f" build/qwen4_agent_diagnostics "$MODEL" "$PLE" 4 "$context" "$out/$name.json" \
      --share-prefill --force-shared-kv --verify "$out/$name"
    resident "$f"
    jq -ces 'map(select(.kind=="verified")) | if length==1 and .[0].turns>0 then .[0]
      else error("missing verification result") end' "$f"
    sha256sum "$out/$name/logits.f32" >>"$out/hashes"
  done
fi
if [[ $suite == controls || $suite == all ]]; then
  for arm in a1 b1 b2 a2; do
    bin=build
    if [[ $arm == a* ]]; then bin=$BASELINE_DIR; fi
    f="$out/fixed-$arm.json"
    run "$f" "$bin/zero" bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
      -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 -r 5 --seed 42 -o json
    resident "$f"
    jq -c '[.results[]|.mean_tokens_per_second]' "$f"
  done
  run "$out/solo.json" build/qwen4_agent_replay --fixture solo 320 1
  bash scripts/bench_agent_replay.sh "$BASELINE_DIR" build "$out/solo.json" 1 1024 "$out/solo" --prefix-pair share share
fi
