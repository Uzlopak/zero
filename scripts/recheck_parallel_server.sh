#!/usr/bin/env bash
# Re-evaluate raw server streams without rerunning the GPU or changing the archive.
set -euo pipefail
(($#==1)) || exit 2
out=$(realpath "$1");checker="$out/structured_check"
[[ -x $checker && -f $out/manifest.json ]] || exit 2
destination="$out/recheck";mkdir -p "$destination"
printf '%s\n' '{"passed":false,"reason":"incomplete"}' > "$destination/results.json"
variants=(plain mtp);[[ ! -d $out/dflash2 ]] || variants+=(dflash2)
for draft in "${variants[@]}";do for mode in serial parallel;do
  group="$out/$draft/$mode"
  for temperature in 0 0.7;do for wave in cold warm;do for who in long short;do
    case_dir="$group/t$temperature/$wave/$who"
    result="$destination/$draft/$mode/t$temperature/$wave/$who";mkdir -p "$result"
    [[ $(cat "$case_dir/status") == 200 ]]
    rg -q '^data: \[DONE\]' "$case_dir/response.raw"
    "$checker" fold "$case_dir/response.raw" | jq -ceS '
      {content,reasoning,finish,calls} | select(.finish=="stop" and (.calls|length)==0) |
      select((.content|fromjson) as $a | ($a|keys)==["reply"] and ($a.reply|type)=="string" and ($a.reply|length)<=64)' > "$result/normalized.json"
    sed -n 's/^data: //p' "$case_dir/response.raw" | sed '/^\[DONE\]$/d' | jq -sce '
      [.[]|select(.usage!=null)]|last|{usage,timings}|
      select(.usage.prompt_tokens>0 and .usage.completion_tokens>0 and
        .usage.total_tokens==(.usage.prompt_tokens+.usage.completion_tokens) and
        .usage.prompt_tokens_details.cached_tokens<=.usage.prompt_tokens)' > "$result/accounting.json"
    if [[ $wave == warm && $who == long ]];then jq -e '.usage.prompt_tokens_details.cached_tokens>0' "$result/accounting.json" >/dev/null;fi
  done;done;done
  rg -q '^zero_requests_running 0$' "$group/metrics.prom"
  rg -q '^zero_requests_waiting 0$' "$group/metrics.prom"
  if [[ $draft != plain ]];then awk '$1=="zero_draft_tokens_total"{found=1;if($2<=0)exit 1}END{if(!found)exit 1}' "$group/metrics.prom";fi
  if [[ $mode == parallel ]];then
    [[ -s $group/interleaved.txt ]]
    awk '$1=="zero_joint_batches_total"{found=1;if($2<=0)exit 1}END{if(!found)exit 1}' "$group/metrics.prom"
  fi
done;done
for draft in "${variants[@]}";do for temperature in 0 0.7;do for wave in cold warm;do for who in long short;do
  cmp "$destination/$draft/serial/t$temperature/$wave/$who/normalized.json" "$destination/$draft/parallel/t$temperature/$wave/$who/normalized.json"
done;done;done;done
for mode in serial parallel;do for temperature in 0 0.7;do for wave in cold warm;do for who in long short;do
  cmp "$destination/plain/$mode/t$temperature/$wave/$who/normalized.json" "$destination/mtp/$mode/t$temperature/$wave/$who/normalized.json"
done;done;done;done
# DFlash2 already uses a scalar 32-token prompt tail. Its serial path is the
# oracle for joint DFlash2; cross-mode Plain/MTP parity does not cover that tail.
jq -n --argjson n "${#variants[@]}" '{responses:($n*16),comparisons:($n*8+16),identical:($n*8+16),prefill_interleaved_groups:$n,passed:true,
  comparison_scope:"serial versus joint in every mode; Plain versus MTP; DFlash2 retains its existing prompt-tail behavior"}' > "$destination/results.json"
cat "$destination/results.json"
