#!/usr/bin/env bash
# Qwen4-35B-A3B, 338-row visual prompt, 16 streamed slots, expert capture off.
set -eu
dir=${1:?pass the directory containing vision.mmd, prefill.mmd and decode.mmd}
awk '
  /^  summary/ {summary=($0 ~ /vision: 300 tokens,/ && $0 ~ /images=1 .* projected=1 /)}
  /^  subgraph b[0-9]+s[0-9]+\["vision.block\./ {
    name=$0
    sub(/^.*vision.block\./,"",name)
    if (name+0 != blocks+0) exit 1
    blocks++
  }
  /^    b[0-9]+d[0-9]+\["/ {
    split($0,a,"\"")
    split(a[2],b,"<")
    count[b[1]]++
    total++
  }
  END {
    if (!summary || blocks!=27 || count["vl_patch_conv_post"]!=1 ||
        count["vl_qkv_packed64_slm"]!=27 || count["vl_mlp_up_fused"]!=27 ||
        count["vl_mlp_down"]!=27 || count["vl_merger_bias_finite"]!=1) {
      print "FAIL vision trace" >"/dev/stderr"; exit 1
    }
    print "PASS vision",total,"recorded dispatches"
  }' "$dir/vision.mmd"
for phase in decode prefill;do
  if grep -qE '^    b[0-9]+d[0-9]+\["vl_' "$dir/$phase.mmd"; then
    echo "FAIL vision kernel in $phase trace" >&2
    exit 1
  fi
  awk -v phase="$phase" '
    function check(ok,what) {if (!ok) {print "FAIL",phase,what >"/dev/stderr"; failed=1}}
    /^  summary/ {summary=($0 ~ (phase ": " (phase=="decode"?2:338) " tokens,"))}
    /^  subgraph b[0-9]+s[0-9]+\["layer [0-9]+"/ {
      layer=$NF+0
      seen[layer]++
    }
    /^    b[0-9]+d[0-9]+\["/ {
      key=$0
      sub(/^.*\["/,"",key)
      sub(/<br.*/,"",key)
      count[layer,key]++
      total++
    }
    END {
      decode=(phase=="decode")
      check(summary,"unexpected fixture or token count")
      check(total>0 && total<=(decode?1130:1452),"dispatch count " total)
      for (i=0;i<40;i++) {
        check(seen[i]==1,"layer " i " missing or repeated")
        check(count[i,"expert_plan"]+count[i,"expert_pool_plan"]==1 && count[i,"moe_sum"]==1,"routing in layer " i)
        if (decode && i>0) {
          check(count[i,"moe_iq4xs_row"]==1 && count[i,"moe_q4k_row"]==1 &&
                !count[i,"moe_group"] && !count[i,"expert_lists"] && !count[i,"moe_tile_f16"] &&
                !count[i,"moe_iq4xs_joint"] && !count[i,"moe_q4k_f16"],"row projections in layer " i)
        } else if (decode) {
          check(count[i,"moe_iq4xs_a16"]==1 && count[i,"moe_q4k_f16"]==1,"A16 first layer")
        } else {
          check(count[i,"vision_expert_rank"]==1 && count[i,"moe_group"]==1,"prefill ranking in layer " i)
        }
      }
      if (!failed) print "PASS",phase,total,"recorded dispatches"
      exit failed
    }' "$dir/$phase.mmd"
done
