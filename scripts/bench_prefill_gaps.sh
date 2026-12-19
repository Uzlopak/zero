#!/usr/bin/env bash
# Match token gaps to actual execution inside the prefill scheduler turn.
set -euo pipefail

summarize() {
  jq -ces '
    def p95: sort | .[(length*0.95|ceil)-1];
    def gaps:
      .first_ms as $first | .inter_token_ms |
      foreach .[] as $dt ({end:$first};
        {begin:.end,end:(.end+$dt),ms:$dt}; .);
    if (.[0].runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and .[0].kv=="nvfp4" and
        .[0].slots==3 and .[0].context==7680 and .[0].growth_window==32 then .
    else error("invalid control") end |
    [.[]|select(.kind=="turn")] as $t |
    [.[]|select(.kind=="prefill_config")] as $config |
    [.[]|select(.kind=="summary")] as $s |
    $t[2] as $arrival |
    if ($config|length)==1 and ($s|length)==1 and $s[0].completed==3 and $s[0].generated==260 and
       ($t|length)==4 and $t[3].finish=="rejected" and $arrival.generated==4 and $arrival.evaluated==7280 and
       all($t[:2][]; .generated==128 and .evaluated==32 and .first_ms<$arrival.arrival_ms and .end_ms>$arrival.acquired_ms)
    then . else error("work or overlap changed") end |
    $config[0].chunk as $n |
    ($config[0].contended//0) as $limit |
    (if $limit>0 then $limit else $n end) as $width |
    {chunk:$n,contended:$limit,diagnostic:.[0].diagnostics,turns_s:$s[0].turns_s,arrival_ttft_ms:($arrival.first_ms-$arrival.arrival_ms)} +
    (if .[0].diagnostics then
      [.[]|select(.kind=="prefill_feed" and .slot==$arrival.slot)] as $feeds |
      [$feeds[] | if has("pause_ms") then
          if .begin_ms<=.pause_ms and .pause_ms<=.resume_ms and .resume_ms<=.end_ms and .tokens==1024
          then (.end_ms=.pause_ms),(.begin_ms=.resume_ms)
          else error("invalid layer boundary") end
        else . end] as $spans |
      [$t[:2][]|gaps] as $gaps |
      if ($feeds|length)!=$arrival.prefill_feeds or ([$feeds[].tokens]|add)!=7279 or
         any($feeds[]; .tokens>$n or .end_ms<.begin_ms) or ($gaps|length)!=254
      then error("incomplete prefill or token timeline") else
        [$gaps[] as $g |
          ([$spans[] | ([.end_ms,$g.end]|min)-([.begin_ms,$g.begin]|max) | select(.>0)]|add//0) as $overlap |
          {ms:$g.ms,inside:$overlap,outside:($g.ms-$overlap)}] as $joined |
        {feeds:($feeds|length),layer_yields:(($spans|length)-($feeds|length)),
         feed_ms:([$spans[]|.end_ms-.begin_ms]|add),
         widths:([$feeds[].tokens]|group_by(.)|map({tokens:.[0],calls:length})),
         stream_intervals_during_prefill:([$gaps[]|select(.end>=$feeds[0].begin_ms and .end<=$feeds[-1].end_ms)]|length),
         full_feed_p95_ms:([$spans[]|select(.tokens==$width or has("pause_ms"))|.end_ms-.begin_ms]|p95),
         stream_p95_ms:([$joined[].ms]|p95),stream_max_ms:([$joined[].ms]|max),
         gaps_over_500_ms:([$joined[]|select(.ms>500)]|length),
         overlap_over_500_ms:([$joined[]|select(.ms>500 and .inside>0)]|length),
         residual_p95_ms:([$joined[]|select(.inside>0)|.outside]|p95)}
      end
    else {} end)' "$1"
}

if [[ ${1:-} == --summarize ]]; then
  shift
  for f in "$@"; do summarize "$f"; done
  exit
fi
adaptive=false
layers=false
if [[ ${1:-} == --layers ]]; then layers=true; adaptive=true; shift; fi
if [[ ${1:-} == --adaptive ]]; then adaptive=true; shift; fi
if (( $# )); then echo "usage: $0 [--adaptive | --layers | --summarize FILE...]" >&2; exit 2; fi
: "${MODEL:?Set MODEL to Qwen4 GGUF}" "${PLE:?Set PLE to its BF16 engram}"
export ZERO_KERNELS="$PWD/build/ze"
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
mkdir -p build/prefill-gaps
out=$(mktemp -d build/prefill-gaps/run.XXXXXXXX)
echo "Results in $out"
git rev-parse HEAD >"$out/revision"
git status --short >>"$out/revision"
sha256sum build/qwen4_agent_{diagnostics,replay} build/ze/attn*nvfp4.bin >"$out/hashes"
build/qwen4_agent_replay --fixture admission 7280 3 |
  jq 'del(.turns[3]) | .turns[2].arrival_ms=2500' >"$out/arrival.json"

wave() {
  local mode=$1 n=$2 label=$3
  local f="$out/$label-$n.jsonl"
  local width=$n limit=0
  if $adaptive; then width=1024; limit=$n; fi
  local cmd=("build/qwen4_agent_$mode" "$MODEL" "$PLE" 3 7680 "$out/arrival.json"
             --prefill-chunk "$width" --adaptive-prefill "$limit")
  local slices=false
  if [[ $label == *-slices ]]; then slices=true; cmd+=(--slices-only); fi
  printf '%q ' "${cmd[@]}" >"$f.command"
  "${cmd[@]}" >"$f" 2>"$f.log" || { tail -20 "$f.log" >&2; exit 1; }
  summarize "$f" | jq -ce --argjson width "$width" --argjson limit "$limit" --argjson slices "$slices" --argjson layers "$layers" '
    if .chunk==$width and .contended==$limit and
       (.diagnostic==false or ($layers|not) or $limit!=512 or
        (if $slices then .layer_yields==0 else .layer_yields==7 end)) and
       (.diagnostic==false or $limit==0 or any(.widths[]; .tokens==$limit) or ($limit==512 and .layer_yields>0))
    then .+{slices_only:$slices} else error("requested prefill policy was not exercised") end' | tee -a "$out/summary.jsonl"
  if [[ $mode == diagnostics ]]; then
    jq -es '[.[]|select(.kind=="turn")|[.ids,.finish,.evaluated,.cached]]' "$f" >"$f.outputs"
    cmp "$out/inspect-$baseline.jsonl.outputs" "$f.outputs"
  fi
}
baseline=1024
if $adaptive; then baseline=0; fi
if $layers; then
  for mode in inspect forward; do
    binary=replay
    if [[ $mode == inspect ]]; then binary=diagnostics; fi
    wave "$binary" 0 "$mode"
    wave "$binary" 512 "$mode"
    wave "$binary" 512 "$mode-slices"
  done
  wave replay 512 reverse-slices
  wave replay 512 reverse
  wave replay 0 reverse
  # A single worst gap is sensitive to clock changes during the run.
  wave diagnostics 512 reverse-inspect-slices
  wave diagnostics 512 reverse-inspect
else
  for n in "$baseline" 512 256; do wave diagnostics "$n" inspect; done
  if ! $adaptive; then wave diagnostics 128 inspect; fi
  for n in "$baseline" 512 256; do wave replay "$n" forward; done
  for n in 256 512 "$baseline"; do wave replay "$n" reverse; done
fi
jq -cs 'map(select(.diagnostic==false)) | group_by([.chunk,.contended,.slices_only])[] |
  if length!=2 then error("missing timing pair") else
    {chunk:.[0].chunk,contended:.[0].contended,slices_only:.[0].slices_only,mean_turns_s:([.[].turns_s]|add/2),
     mean_arrival_ttft_ms:([.[].arrival_ttft_ms]|add/2)}
  end' "$out/summary.jsonl"

if $adaptive; then
  # The same request should return to native width when both peers finish.
  jq '(.turns[0,1].max_tokens)=32' "$out/arrival.json" >"$out/drop.json"
  build/qwen4_agent_diagnostics "$MODEL" "$PLE" 3 7680 "$out/drop.json" \
    --prefill-chunk 1024 --adaptive-prefill 512 >"$out/drop.jsonl"
  jq -ces '
    [.[]|select(.kind=="turn")] as $t |
    [.[]|select(.kind=="prefill_feed" and .slot==$t[2].slot)] as $f |
    if (.[0].runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
        and .expert_cache_file==null and .profiling==false) and
       all($t[:2][]; .generated==32 and .first_ms<$t[2].arrival_ms) and
       $t[2].generated==4 and ($f|map(.tokens)|add)==7279 and
       any($f[]; (.tokens==512 or has("pause_ms")) and .begin_ms<([$t[:2][].end_ms]|min)) and
       any($f[]; .tokens==1024 and (has("pause_ms")|not) and .begin_ms>([$t[:2][].end_ms]|max))
    then {recovery_widths:[$f[].tokens],layer_yields:([$f[]|select(has("pause_ms"))]|length)}
    else error("missing width transition") end' "$out/drop.jsonl"

  # Hold another decoder live for the first pass, then drain it before the
  # cold pass. Read back only one sequence at a time.
  jq '.turns=[.turns[2]] | .turns[0].arrival_ms=0' "$out/arrival.json" >"$out/long.json"
  verify=$(mktemp -d "$out/verify.XXXXXXXX")
  build/qwen4_agent_diagnostics "$MODEL" "$PLE" 3 7680 "$out/long.json" \
    --adaptive-prefill 512 --verify "$verify" >"$out/verified.jsonl"
  jq -ces 'if (.[0].runtime|.max_expert_cache_slots_per_layer==0 and has("expert_cache_file")
      and .expert_cache_file==null and .profiling==false) and any(.[]; .kind=="verified" and .turns==1)
      and any(.[]; .kind=="verified_state" and .layer_yields==7)
    then {verified:true} else error("invalid logit control") end' "$out/verified.jsonl"
fi
