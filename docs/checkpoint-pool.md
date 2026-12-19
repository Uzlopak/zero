# Row 3 checkpoint RAM sharing

Qwen4 uses one `--cache-ram` budget per sequence group. For example, two
slots sharing 144 MiB can keep two 66.5 MiB checkpoints in either slot,
or one in each. The `--ctx-checkpoints` count and named save file still
belong to each slot. A shared restore creates a local reference. Saving
the slot includes the restored checkpoint and excludes sibling-only entries.

## Lifetime and accounting

The [pool](../src/runner/checkpoint_pool.cpp) orders slot references by
last use. A lookup touches proper prefixes in increasing length. A new
end replaces shorter ends along that path in the same slot. Enforce the
slot count before evicting globally. A disk spill uses the owning slot's
layout and takes place outside the lock that protects idle admission.

The [budget](../src/runner/checkpoint_budget.cpp) tracks host allocations
by shared owner. A slice keeps the full block charged. A row segment that
still backs the live sequence stays charged after its last store eviction.
Live GPU KV pages have their own memory guard. A visual backup holds a
reservation until the sequence releases it.

One slot keeps lazy rows and its reusable recurrent allocation. Joining a
second sequence materializes lazy rows before sharing and releases the
spare. Pooled slots retain no idle spare. Multi-slot captures use temporary
host storage subject to the existing free-memory guard, then reserve the
additional bytes before publication. The retention budget excludes transient
capture, file reads, detached disk writes and metadata.

## Reproduction

Use the [replay builds and environment](agent-replay.md). Set `before` and
`after` to the frozen row 2 and row 3 build directories. Run from the
repository root with the same model, PLE and kernels. Both traces serialize
six turns across two agents. The balanced agents repeat 320-token prompts.
On the skewed trace one alternates between two histories and returns to
the first, while the other sends only 32 tokens at a time.

```sh
out=build/multi-agent-cache/3
mkdir -p "$out/traces"
"$before/qwen4_agent_replay" --fixture rotation 320 2 > "$out/traces/rotation.json"
for mode in balanced skew; do
  jq -c --arg mode "$mode" '
    .turns |= (.[0:2] as $orig | [range(6) as $i | ($i%2) as $agent |
      $orig[$agent] | .after=($i-1) | if $i==0 then del(.after) else . end |
      if $mode=="skew" then
        if $agent==0 then .tokens[1]=(if $i==2 then 999 else 107 end)
        else .tokens=.tokens[:32] end
      else . end ])' "$out/traces/rotation.json" > "$out/traces/$mode.json"
  scripts/bench_agent_replay.sh "$before" "$after" "$out/traces/$mode.json" \
    2 1024 "$out/$mode" --ram 144
done
```

## Correctness and memory

The Arc 140T runs used the row 2 Qwen4 35B-A3B weights and PLE,
NVFP4 K and V, 1,024 positions per slot, no speculation, default token
routing and 32 entries per slot. Every timed process reported zero expert
cache slots per layer, a null expert cache file and profiling disabled.
Artifacts are under `build/multi-agent-cache/3/`. The `baseline` directory
holds row 2, `initial` the first pool and `candidate` the final pool.

All 37 diagnostic turns matched independent cold runs, including full
logit bits, selected IDs and finish reasons. These covered both 144 MiB
traces, skew at 96 MiB, balanced at zero with and without disk, and
seven sampled turns at temperature 0.7 with seed 42. For sampling, append
token 1800 to turn 4 and run that child after turn 5. The three nonzero
greedy cases and sampling also matched row 2 logit files byte for byte.
With zero RAM, disk recovered four 319-token boundaries. Without disk,
all six prompts ran cold. The separate `qwen4_ram_check` compared both
sampling modes after attaching a sibling to a solo runner with lazy state.
Each compared eight tokens and nine logit vectors across cold, local and
sibling runs.

The following counts come from separate diagnostic waves without cold
verification. Capture time sums all six turns. Replay counts previously
matched tokens evaluated again, so a return after a different history
can save much more evaluation work than its replay count suggests.
Retained bytes are unique host checkpoint payload at the end of the wave.
The peak includes all tracked Level Zero host and device allocations.

| Trace, MiB | Policy | Evaluated / replayed | Evictions / size skips | Capture ms | Restore bytes | Retained bytes | Peak bytes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Skew, 144 | Split | 1,056 / 66 | 2 / 0 | 28.21 | 0 | 69,731,712 | 21,972,371,320 |
| Skew, 144 | Pool | 737 / 65 | 0 / 0 | 20.43 | 69,731,712 | 139,463,424 | 21,972,371,320 |
| Balanced, 144 | Split | 644 / 4 | 0 / 0 | 27.08 | 264,634,368 | 139,463,424 | 21,973,556,728 |
| Balanced, 144 | Pool | 644 / 4 | 0 / 0 | 27.53 | 264,634,368 | 139,463,424 | 21,973,556,728 |
| Skew, 96 | Split | 1,056 / 66 | 0 / 3 | 0.01 | 0 | 0 | 21,832,907,896 |
| Skew, 96 | Pool | 1,056 / 66 | 2 / 0 | 36.45 | 0 | 69,731,712 | 21,972,371,320 |
| Balanced, 0 | Split | 1,920 / 1,280 | 0 / 0 | 0 | 0 | 0 | 21,834,093,304 |
| Balanced, 0 | Pool | 1,920 / 1,280 | 0 / 0 | 0 | 0 | 0 | 21,834,093,304 |

At 96 MiB the split policy skipped all captures. The pool holds one
checkpoint, so the two alternating histories evict each other before
reuse. A capture can coexist with the old snapshot until publication,
which explains the two-block peak increase. The same overlap already
occurred in the 144 MiB control. Each pooled diagnostic reconciled its
budget with the independently enumerated retained buffers and reported
zero spare bytes.

## Timing controls

For timing, discard a warmup on each build and alternate five measured
pairs per comparison. Repeat close comparisons with the build arguments
reversed. Every measured wave starts in a new process. TTFT and queue
statistics combine individual turns, while workflow and turns/s use
wave medians. Omit p95 below 100 visible first tokens. Use the same
[solo, tail and ten-agent fixtures](agent-replay.md) as row 2 with
2,048 MiB. The ten-agent run uses `--closed` and four slots. For that
chat trace the timing harness does not report individual queue waits.

On the skewed 144 MiB trace, turn 4 reused 319 tokens in every pooled
wave. Its median TTFT fell from 854.6 to 48.4 ms. Median TTFT for the
32-token agent was 459.8 and 460.2 ms. The pool finished sooner in all
ten pairs across both orders. The five additional pairs against row 0
also all favored the pool, with returning TTFT of 838.2 and 48.0 ms.

Balanced workflow time moved from 2.968 to 3.092 s in the first order
and from 2.986 to 2.900 s in the reverse order. Both policies evaluated
644 tokens every time. The direction changed with order.

The four-slot diagnostics matched every output ID and finish reason.
For unrelated requests both evaluated 7,680 tokens and retained
1,673,561,088 bytes. The ten-agent diagnostic changed as follows.

| Policy | Evaluated / replayed | Shared / local restores | Restore bytes | Evictions | Unique retained bytes | Peak bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Split | 3,294 / 1,068 | 24 / 15 | 2,611,297,408 | 28 | 1,544,693,376 | 25,485,991,532 |
| Pool | 3,608 / 1,038 | 24 / 14 | 2,587,892,736 | 13 | 2,143,985,664 | 26,044,348,740 |

The pooled memberships represented 3,199,874,560 logical bytes.
Sharing brought actual retention below 2,147,483,648 bytes. The busier
slots were able to retain more histories, increasing physical usage.
The extra cold start in this diagnostic matches the [row 2 observation](resume-routing.md#final-comparisons)
that simultaneous requests can start before a common checkpoint is
published. The pool does not coordinate these misses.

Unprofiled `zero bench` ran pp512 and tg128, five repetitions per
process. Two rounds ran in pool, split, split, pool order and then
split, pool, pool, split order. The four pp512 process means favored
the split build by 1.30, 1.72, 20.71 and 1.81 tokens/s respectively.
Keep all samples, including the third pair's low of 591.73 tokens/s.

| Build | pp512 mean / median, tokens/s | tg128 mean / median, tokens/s |
| --- | ---: | ---: |
| Split | 649.84 / 652.80 | 22.528 / 22.506 |
| Pool | 643.46 / 647.22 | 22.530 / 22.546 |

| Workload | Policy | Pairs | Workflow median, s | Turns/s | TTFT median / p95, ms | Request p95, ms | Queue median, µs |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Skew, 144 MiB | Split | 10 | 4.981 | 1.205 | 746.7 / — | — | 3.1 |
| Skew, 144 MiB | Pool | 10 | 4.126 | 1.454 | 484.7 / — | — | 3.1 |
| Skew, original control | Row 0 | 5 | 4.856 | 1.236 | 715.4 / — | — | 2.6 |
| Skew, original control | Pool | 5 | 4.060 | 1.478 | 474.0 / — | — | 3.1 |
| Balanced, 144 MiB | Split | 10 | 2.977 | 2.015 | 64.9 / — | — | 3.5 |
| Balanced, 144 MiB | Pool | 10 | 3.030 | 1.980 | 66.9 / — | — | 3.6 |
| Unrelated, four slots | Split | 5 | 24.427 | 0.983 | 2,044 / 3,683 | 5,839 | 3.2 |
| Unrelated, four slots | Pool | 5 | 24.133 | 0.994 | 2,021 / 3,331 | 5,344 | 3.1 |
| Ten agents, four slots | Split | 10 | 27.811 | 1.438 | 5,520 / 7,614 | 8,614 | — |
| Ten agents, four slots | Pool | 10 | 27.821 | 1.438 | 5,460 / 7,355 | 8,381 | — |
| Solo, four turns | Split | 20 | 1.961 | 2.040 | 174.5 / — | — | 3.5 |
| Solo, four turns | Pool build | 20 | 2.050 | 1.951 | 176.4 / — | — | 3.4 |

### Solo investigation

All 20 solo pairs ran the same 355 evaluated prompt tokens per wave.
No pool is created for one slot. The pool build took 4.5% longer by
workflow medians and lost 13 of 20 pairs. The median paired difference
was 36 ms. Individual paired differences ranged from −266 to +251 ms.
Median cold TTFT moved from 1,012 to 1,081 ms and the first exact
repeat from 47.6 to 48.1 ms.

Five additional diagnostic pairs after warmup isolated the first turn.
Median capture took 11.52 and 10.84 ms. The interval from restore to
first token excluding capture took 1,090 and 1,138 ms. Median apply time
on the exact repeat was 3.36 and 3.39 ms. The measured difference is
concentrated in prompt processing. These observations do not identify
a cause within prefill.

To separate process startup from later conversations, concatenate six
copies of the four-turn solo fixture. Add the zero-based copy index to
the first token of every prompt, preserve parent links within each copy
and make every turn after the first depend on the preceding turn. Run
with one slot and the same 1,024-position context.

| Six conversations | Workflow median, s | Turns/s | TTFT median / p95, ms | First cold TTFT median, ms | Later cold TTFT median, ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Split | 10.628 | 2.258 | 148.1 / 861.0 | 1,056 | 848.1 |
| Pool build | 10.599 | 2.264 | 147.8 / 881.2 | 1,015 | 850.3 |

These five pairs evaluated 2,130 tokens per wave. The direction of the
cold-start difference reversed and the later cold prompts were within
3 ms. The longer run did not reproduce the short workflow slowdown.

### Fixed prefill follow-up

A fifth pair ran the frozen split build first and the pooled build second.
Both used the original five-repetition command, identical kernel hashes
and identical CMake settings. Both reported resident experts and profiling
disabled. The raw files are in `build/multi-agent-cache/3/investigation/fresh/`.

| Unprofiled runs | Split pp512 | Pool pp512 | Split tg128 | Pool tg128 |
| --- | ---: | ---: | ---: | ---: |
| Follow-up pair, tokens/s | 631.76 | 657.98 | 22.460 | 22.419 |
| All five pairs, tokens/s | 646.22 | 646.36 | 22.514 | 22.508 |

One pair accounted for 81% of the original four-pair prefill deficit.
The follow-up showed a similarly low rate on the other build. Including
all 25 samples per build puts mean prefill within 0.03%. The original 1%
gap is consistent with run-to-run variation. This comparison cannot
identify the cause of the slow samples. The [fixed benchmark](../src/bench/bench.cpp)
resets a single sequence before timing and makes no checkpoint captures.

## Decision

**Row 3 is accepted.** Use the frozen `candidate` build as the row 4
baseline. The skewed workflow finished 17.2% sooner. Sustained solo and
ten-agent workflow medians were within 0.3%, and the fixed prefill gap
reversed in the follow-up. The four-turn solo median was 4.5% slower
over 20 pairs. That result remains unexplained and is an accepted
trade-off. Retain the short solo control alongside the sustained run
to detect any recurrence. No checkpoint or GPU tuning was applied to
the measured build after the comparison.
