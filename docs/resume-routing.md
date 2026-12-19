# Row 2 resume routing

The [admission path](../src/serve/sequences.cpp) can compare reusable
state across idle slots. The original token-match policy remains the
default. Set `ApiOptions::routing` to `longest_usable` to try the
longest valid boundary, or to `estimated_time` with a measured
`resume_timing` profile. The time policy falls back to the control
when no profile is supplied. The Arc measurements below are opt-in
replay parameters. They do not configure arbitrary servers.

See the [final comparisons](#final-comparisons) for the acceptance runs.
Earlier sections record the development experiments.

## How a request resumes

1. Preserve FIFO. An idle slot may extend its state only when the
   consumed sequence is a proper prefix of the incoming prompt. A
   divergent history can match thousands of tokens after the last
   reusable recurrent boundary. Reserve the final prompt token for
   selection. When multiple destinations are idle, check local snapshots
   and completed publications without changing LRU order, running GPU
   work or inspecting a busy slot. With one destination, the scheduler
   can make the restore decision directly. Diagnostic runs also probe
   that slot at admission to measure prediction error.
2. Keep the existing selection path for image requests, a pending named
   restore, a first file lookup and backends without a safe probe.
   Erasing a slot still suppresses its next automatic restore.
3. The admission decision gives the request a slot. It carries no
   borrowed checkpoint pointer. On the scheduler turn, recheck local
   and shared snapshots against the actual prompt and current state.
   A snapshot published after admission can still win here.
   Expired state falls back to the available candidates. This second
   lookup can increase or decrease the predicted cached count.
4. For estimated routing, [score the actual alternatives](../src/serve/resume_cost.cpp)
   before applying a checkpoint. Preserve a cheaper live continuation
   even when the shared registry contains a slightly longer match.
   File restores keep their original priority. The disk path uses its
   existing lookup and restore policy.

The [routing tests](../src/serve/resume_routing_test.cpp) exercise live
extension, an advanced peer, concurrent ownership, eviction between
admission and restore, erase, missing calibration, and changes in transfer
cost. The [named slot test](../src/serve/slot_control_test.cpp) checks
explicit restore priority against a longer live prefix.

The [shared registry](../src/runner/checkpoints.cpp) publishes only
materialized checkpoints. Admission scans it once per sibling group and
layout, using the identity checked at model load. It compares immutable
token histories while publication is excluded. A first-token mismatch
rules out an entry before taking a reference. A matching first token
still requires the complete prefix check. The scan copies no KV or token
buffers. Temporary references survive until the admission lock is released
so concurrent eviction cannot trigger a Level Zero free under that lock.
The [registry tests](../src/runner/checkpoints_test.cpp) check isolation
by group, layout and prompt, final-token exclusion and eviction.

## Reproduce

Use the [row 0 setup](agent-replay-results.md#setup) and export `MODEL`,
`PLE` and `ZERO_KERNELS` from the repository root. All measurements use
resident experts, NVFP4 text KV and no profiling. The local run directory
is `build/multi-agent-cache/2/`. It contains the frozen row 1 control,
intermediate builds, fixtures, raw waves, diagnostic logs and logit files.

```bash
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
out=$(mktemp -d build/route.XXXXXXXX)
run=build/qwen4_agent_replay
diag=build/qwen4_agent_diagnostics
"$run" --fixture route 160 2 > "$out/short.json"
"$run" --fixture route 3000 2 > "$out/long.json"
"$run" --fixture switch 255 2 > "$out/switch.json"
jq -c '.turns[2].tokens+=[1800]' "$out/switch.json" > "$out/reverse.json"
scripts/bench_agent_replay.sh build build "$out/short.json" 2 512 \
  "$out/short" --routing-pair token longest --closed
scripts/bench_agent_replay.sh build build "$out/switch.json" 2 512 \
  "$out/switch" --routing-pair longest estimated --closed
"$diag" "$MODEL" "$PLE" 2 4096 "$out/long.json" --longest-usable \
  --ram 0 --verify "$out/check-long" --split-seeds
for name in switch reverse; do
  for policy in longest-usable estimated-time; do
    "$diag" "$MODEL" "$PLE" 2 512 "$out/$name.json" "--$policy" \
      --verify "$out/$name-$policy" --split-seeds
  done
  cmp "$out/$name-longest-usable/logits.f32" "$out/$name-estimated-time/logits.f32"
done
```

The timing runs start two overlapping seed requests with one output
token each. The third request waits for both under `--closed`. Its
history extends one slot and diverges inside the other. The verifier
uses `--split-seeds` to hold the first slot out of admission during the
second seed, so it can read logits serially. It releases both slots
before the third request. Cold comparisons check every emitted ID,
finish reason and full FP32 logit vector.

Read turn 2 separately from the whole workflow. The paired script's
overall TTFT includes the two seed requests. For example, for the short
trace use the following command.

```bash
for variant in baseline candidate; do
  jq -s '[.[] | select(.kind=="turn" and .turn==2) |
    {cached,evaluated,ttft_ms:(.first_ms-.arrival_ms),queue_ms:(.acquired_ms-.ready_ms)}]
    | sort_by(.ttft_ms)' "$out"/short/waves.*/"$variant"/{1..5}.jsonl
done
```

## Targeted results

Each pair used alternating order, one discarded warmup and five measured
processes per build. All five returning requests per build reused the
same boundary for each comparison. Times are medians, in milliseconds.

| Case | Policy | Cached | Evaluated | Return TTFT | Whole workflow |
| --- | --- | ---: | ---: | ---: | ---: |
| 160 live, 224 matched | Token match | 0 | 240 | 732.8 | 2,353.1 |
| 160 live, 224 matched | Longest usable | 160 | 80 | 543.1 | 2,217.3 |
| 255 live, 256 saved | Longest usable | 256 | 16 | 421.9 | 1,915.5 |
| 255 live, 256 saved | Initial time estimate | 255 | 17 | 162.9 | 1,652.6 |
| Same seeds, one more prompt token | Initial time estimate | 255 | 18 | 196.7 | 1,677.0 |
| Same seeds, one more prompt token | Revised time estimate | 256 | 17 | 167.9 | 1,652.1 |

Median admission wait for the return stayed below 0.015 ms in all
six runs. Each selected route won all five pairs on returning-request
TTFT. The final pair compares the saved linear build with the revised
build, both using `--estimated-time`. To repeat that comparison, point
the paired script at those two builds, use `reverse.json` and pass
`--routing-pair estimated estimated --closed`.

A separate two-slot diagnostic tested the 4,000-token fork with a
3,000-token live extension. With checkpoint RAM disabled the control
evaluated all 4,016 tokens in 7.26 s. The longest usable policy evaluated
1,016 in 2.89 s. With 2,048 MiB enabled, the control restored a shared
2,999-token snapshot in the course of a 2.48 s return. The live route
took 2.70 s. These are individual observations. The no-checkpoint live
route and short routing fixtures passed independent cold verification.

## Timing model

The initial estimate charged each suffix token at the measured pp512
rate. The [row 1 transfers](checkpoint-transfers.md) provide local and
cross-slot copy times at 320 and 8,192 tokens. The replay profile fits
a line through each pair and uses a 0.5 ms live preference margin.
The tested multi-slot configuration already materializes snapshots
on publication, so the profile charges zero additional parking time.
A deployment with deferred capture needs its own measurements.

The linear estimate predicted 26 ms for 17 remaining tokens and took
182 ms in a diagnostic run. A separate suffix sweep showed a large
discontinuity at multiples of eight. After reserving the last selection
row, [the runner](../src/runner/prompt.cpp) processes a leading remainder
before the batched feed. The revised replay estimate charges 46 ms for
selection, 38 ms per leading row, 100 ms of setup for a nonempty batch
and the measured 653.63 tokens/s for batched rows. These values model
the observed Arc 140T configuration. The estimate excludes queueing,
concurrent GPU work and extra message splits. It does not account for
every graph shape or a change in attention regime.

On the two switch diagnostics the revised estimates were 170 and
174 ms. The observed times were 182 and 171 ms respectively. Both
choices matched the other route's complete logit file byte for byte.
The one-token difference in the two prompts changed which route
could process 16 rows in complete batches and then select the final
row. The local checkpoint itself took 3.35 ms to apply on the initial
16-token suffix. Most of the latency gap came from the following feed.

The separate one-slot calibration sweep used 128 seed tokens followed
by 39 live extensions. All 39 cached counts matched. Median absolute
error from admission through first token was 282 ms in the initial run
and 136 ms in the revised run. Applying the initial linear formula to
the revised run's observations yields 329 ms median absolute error.
The size of the residual error limits the use of absolute predictions.

Reproduce the sweep with one generated token per request. Exclude the
seed from the error calculation.

```bash
jq -nc 'reduce ([128,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,
  23,24,25,32,33,48,49,64,65,80,81,128,129,160,161,240,241,256,257,512,513]
  | to_entries[]) as $p ({n:0,turns:[]};
  .n+=$p.value | .n as $n | .turns+=[({tokens:[range(0;$n)|100+(. * 7 % 2000)],
    session_id:"80df7b09-32b9-4efe-a000-000000000001",max_tokens:1,seed:42}
    + if $p.key>0 then {after:($p.key-1)} else {} end)])|{version:1,turns}' > "$out/widths.json"
"$diag" "$MODEL" "$PLE" 1 4096 "$out/widths.json" --estimated-time |
  jq -s '[.[] | select(.kind=="turn" and .turn>0) |
    (.first_ms-.acquired_ms-.predicted_ms)|fabs] | sort | .[length/2|floor]'
```

## Whole-engine controls

The [fixed pp and tg controls](multi-agent-cache.md#reproducible-controls)
ran in candidate, control, control, candidate order with five repetitions
per process. The control was the frozen row 1 build. The candidate was
the revised build. Both used the same kernel hashes. Fixed inputs bypass
admission, so these numbers check for unrelated throughput changes.

| Build | pp512 run 1 | pp512 run 2 | tg128 run 1 | tg128 run 2 |
| --- | ---: | ---: | ---: | ---: |
| Row 1 | 651.55 | 649.40 | 22.562 | 22.546 |
| Revised | 650.07 | 651.15 | 22.521 | 22.588 |

The two-slot serial ten-agent verifier matched row 1 on all 40 turn
IDs, output sequences, finish reasons and full logits. All 40 predicted
boundaries matched actual reuse. The first request was cold and 39 used
local snapshots. Median absolute error in predicted time from admission
through first token was 158 ms. Both builds evaluated 4,134 tokens,
replayed 1,977 and copied 2,590,148,608 restore bytes. Tracked peak
Level Zero allocations were unchanged at 24,071,261,176 bytes,
including 2,390,903,800 host and shared bytes and 21,680,357,376
device bytes. This serial check excludes contention among requests.

The following comparisons measured the revised timing model before
adding shared lookup at admission. For unprofiled replay, use the
[row 1 traces](checkpoint-transfers.md)
with `--routing-pair token estimated` immediately after the output
directory. Use `--closed` for the ten-agent tool loop. Each comparison
alternates fresh processes, discards wave zero and retains five waves.
A dash indicates fewer than 100 visible first tokens.

| Trace | Routing | Workflow median (range), s | Turns/s | TTFT median / p95, ms | Request p95, ms |
| --- | --- | ---: | ---: | ---: | ---: |
| Solo | Token | 1.99 (1.94–2.08) | 2.010 | 183 / — | — |
| Solo | Estimated | 2.02 (1.91–2.08) | 1.982 | 177 / — | — |
| Ten agents, 4 slots | Token | 28.46 (27.39–30.79) | 1.405 | 5,893 / 7,978 | 9,150 |
| Ten agents, 4 slots | Estimated | 27.88 (27.14–27.95) | 1.435 | 5,402 / 7,039 | 8,402 |
| Unrelated, 4 slots | Token | 24.16 (24.00–24.43) | 0.993 | 2,023 / 3,283 | 5,327 |
| Unrelated, 4 slots | Estimated | 24.31 (24.12–24.36) | 0.987 | 2,033 / 3,363 | 5,445 |
| Unrelated, reversed | Token | 24.40 (24.01–24.70) | 0.984 | 2,031 / 3,381 | 6,019 |
| Unrelated, reversed | Estimated | 24.13 (24.06–25.09) | 0.995 | 2,047 / 3,523 | 5,469 |

The ten-agent workflow finished sooner in four of five pairs. The
control evaluated 3,294–4,236 tokens per wave and the candidate evaluated
3,294–3,608. The chat transport exposed a first token on 105 of 200 turns
per build. Request latency includes all turns. Solo evaluated 355 tokens
per wave on both builds and showed no consistent workflow improvement.

For the second unrelated run, swap the builds and pass
`--routing-pair estimated token`. Each policy saw 240 requests across
the two orders. Every wave evaluated 7,680 tokens with zero reuse.
Pooled median admission time increased from 2.3 to 7.5 microseconds.
Pooled p95 TTFT increased from 3,381 to 3,485 ms, with a slowdown in
both orders. Pooled p95 request latency fell from 6,019 to 5,469 ms.
Workflow medians switched order between runs. The measured admission
overhead alone cannot explain the difference in TTFT.

## Shared checkpoints during admission

The four-slot diagnostic replays the ten-agent tool loop with the same
40 requests, four generated tokens per turn and a 1,024-token context.
Run the diagnostic separately from timed waves. It observes the first
emitted token even when the chat API has no visible text yet.

```bash
tools=build/multi-agent-cache/1/traces/tools.json
"$diag" "$MODEL" "$PLE" 4 1024 "$tools" --closed --estimated-time > "$out/shared.jsonl"
jq -c 'select(.kind=="turn" and .predicted_cached!=.cached) |
  [.turn,.predicted_cached,.cached,.source,.acquired_ms,.restored_ms]' "$out/shared.jsonl"
"$diag" "$MODEL" "$PLE" 2 1024 "$tools" --estimated-time --verify "$out/serial" > "$out/serial.jsonl"
```

| Admission policy | Exact boundaries | Median absolute time error | Median queue wait | Evaluated tokens | Shared restores |
| --- | ---: | ---: | ---: | ---: | ---: |
| Token | — | — | 3,730 ms | 3,294 | 24 |
| Estimated, local probe | 16/40 | 914 ms | 3,896 ms | 3,608 | 24 |
| Estimated, local and shared probes | 39/40 | 1,163 ms | 4,001 ms | 3,922 | 24 |

These are individual diagnostic runs. All 160 emitted IDs and all finish
reasons matched the cold reference in each run. With shared lookup,
turn 3 was admitted at 12 ms with zero reusable tokens and finished
restore at 791 ms with 344 tokens from a sibling. The scheduler correctly
used the later publication. The remaining time error includes waiting for
other GPU work after admission. The number of initial cold requests varied
from one to three. Peak tracked Level Zero allocation rose from 25.41 to
25.58 GB across those runs. Different amounts of prefill and checkpoint
capture make this an uncontrolled comparison of memory use.

The two-slot serial verifier with shared lookup reproduced the earlier
40/40 boundary matches, 4,134 evaluations, 1,977 replayed tokens,
2,590,148,608 restore bytes and 24,071,261,176 peak tracked bytes.
All 160 full logit vectors matched the cold runs and frozen row 1 file
bit for bit. The serial comparison holds the amount of work constant.

To isolate the shared lookup, compare the frozen local-only and shared
builds with the same timing profile.

```bash
root=build/multi-agent-cache/2
scripts/bench_agent_replay.sh "$root/tuned" "$root/shared" "$tools" 4 1024 \
  "$out/peer-4" --routing-pair estimated estimated --closed
```

| Estimated policy | Workflow median (range), s | Turns/s | TTFT median / p95, ms | Request p95, ms |
| --- | ---: | ---: | ---: | ---: |
| Local probe | 28.30 (27.29–29.26) | 1.413 | 5,635 / 7,520 | 8,456 |
| Local and shared probes | 27.99 (27.78–29.71) | 1.429 | 5,568 / 7,391 | 8,485 |

Both builds evaluated 3,294–3,922 tokens per wave. Each had 105 visible
first tokens across 200 turns. Shared lookup finished sooner in two of
five pairs. Its 1.1% lower median workflow time falls within the observed
variation. This experiment supports better prediction of cached tokens.
It does not establish a throughput gain.

## Unrelated-request investigation

The original `tail` fixture starts four requests together. The next 20
each wait for the corresponding request four places earlier. The two
processes receive identical dependencies. Actual arrival times after the
first four depend on when earlier requests finish.

In the original and reversed comparisons, 11 of the slowest 12 first
tokens per policy came from the initial four-request bursts. Among the
200 later requests per build, p95 TTFT was 3,098 ms for token matching
and 3,161 ms for the initial timing policy. Across all 240 requests per
build, p95 admission time was 30 and 497 microseconds respectively.
The [scheduler](../src/serve/scheduler.cpp) serializes GPU turns. In a
separate diagnostic, one initial request acquired its slot at 0.55 ms,
finished restore at 993 ms and spent 0.01 ms in checkpoint lookup.
Small changes to admission can affect execution order. These observations
do not establish a single cause for the original 104 ms tail difference.

The revised admission path reserves one candidate array when creating the
slot group and reuses it under the admission mutex. It skips scoring when
all slots are cold and keeps the original tie-break. If there is a usable
alternative, a cheaper cold slot can now win. A one-token live match on
a 17-token prompt exercises this case because the cold feed fills two
complete batches. The [routing tests](../src/serve/resume_routing_test.cpp)
also verify that a single idle destination avoids speculative scans while
the scheduler still compares a live extension and a shared restore.

Run the original arrival pattern and a second trace with fixed offsets
independent of completion. The second trace keeps the same 24 prompts,
limits and seeds. Each group of four starts 4.6 seconds after the previous
group, with 15 ms between arrivals within a group.

```bash
prior=build/multi-agent-cache/1/traces
jq -c '.turns |= (to_entries | map(.key as $i | .value | del(.after) |
  .arrival_ms=(($i/4|floor)*4600+($i%4)*15)))' "$prior/tail.json" > "$out/schedule.json"
scripts/bench_agent_replay.sh "$root/baseline" "$root/finish" "$prior/tail.json" \
  4 1024 "$out/tail" --routing-pair token estimated
scripts/bench_agent_replay.sh "$root/finish" "$root/baseline" "$out/schedule.json" \
  4 1024 "$out/schedule" --routing-pair estimated token
```

For the fixed-seed check, add a follow-up that extends the return by
one prompt token. Both policies use temperature 0.7 and seed 42. Each
verification includes independent cold requests.

```bash
jq -c '.turns |= map(.temperature=0.7) |
  .turns += [(.turns[2] | .tokens+=[1800] | .parent=2 | .after=2)]' \
  "$out/switch.json" > "$out/sample.json"
for policy in token estimated; do
  flags=()
  if [[ $policy == estimated ]]; then flags+=(--estimated-time); fi
  "$diag" "$MODEL" "$PLE" 2 512 "$out/sample.json" "${flags[@]}" \
    --verify "$out/sample-$policy" --split-seeds > "$out/sample-$policy.jsonl"
done
cmp "$out/sample-token/logits.f32" "$out/sample-estimated/logits.f32"
```

### Isolating admission and restore costs

The first revision lives in `build/multi-agent-cache/2/finish/`. The
timed runs used the resident Qwen4 35B-A3B model, NVFP4 KV, the same
kernel hashes and no profiling. The short fork used the frozen row 0
replay as the control. Other comparisons used the row 1 control. The
candidate used `--estimated-time` throughout. The fork and switch columns
below refer to the **returning request**. Each pair starts in a fresh
process, with one warmup pair discarded per comparison.

| Case | Routing | Cached / evaluated | Median return TTFT, ms | Median workflow, ms |
| --- | --- | ---: | ---: | ---: |
| Short fork | Token | 0 / 240 | 727 | 2,314 |
| Short fork | Estimated | 160 / 80 | 543 | 2,198 |
| Switch | Token | 256 / 16 | 415 | 1,878 |
| Switch | Estimated | 255 / 17 | 158 | 1,686 |

Both returning requests and both complete workflows improved in all
five pairs. Median return admission time rose from 3 to 16 microseconds
on the fork and from 3 microseconds to 1.51 ms on the switch. Saving one
token of prefill in the switch would break a full batch. Adding one token
to the input reversed the choice in the greedy and fixed-seed checks.
The sampled four-turn logit files matched bit for bit across policies,
including the follow-up. Both also matched their independent cold runs.

The serial ten-agent check reproduced the row 1 logit file, all 160 IDs,
finish reasons, 40/40 predicted boundaries and the 24.07 GB tracked peak.
Median absolute time error was 155 ms. Under contention the diagnostic
predicted 38/40 boundaries, with 1,013 ms median absolute time error and
3,895 ms median queue wait. Turns 2 and 3 acquired 344 shared tokens
after admission. All emitted IDs and finish reasons matched. This run
evaluated 3,608 tokens, replayed 1,038, restored 2,564,775,936 bytes and
peaked at 25,530,770,944 tracked bytes. A separate unrelated run had
24/24 predicted misses, zero restores and 7,680 evaluated tokens. Its
peak was 25,410,645,840 bytes.

The original and reversed comparisons each used five measured pairs.
The first revision reduced admission p95 on the original trace from
497 to 30 microseconds. The log still showed a gap in end-to-end TTFT.
The following comparisons pool 240 requests per policy. The last row
passes the same `finish` executable for both builds and changes only
`--routing-pair token estimated`, then reverses the policies.

| Comparison | Token TTFT p95, ms | Estimated TTFT p95, ms | Token request p95, ms | Estimated request p95, ms |
| --- | ---: | ---: | ---: | ---: |
| Original arrivals against row 1 | 3,475 | 3,615 | 5,474 | 5,819 |
| Fixed offsets against row 1 | 4,016 | 4,098 | 4,301 | 4,560 |
| Original arrivals within one build | 3,451 | 3,554 | 5,697 | 5,596 |

Within one build, admission p95 was 27 microseconds for both policies.
Later requests had p95 TTFT of 3,184 and 3,152 ms. The initial burst
still dominated the overall tail. The direction of the TTFT gap reversed
between the two run orders, so the gap cannot be attributed solely to
the choice of policy.

The compiled [scheduler](../src/serve/scheduler.hpp) allocated a 24-byte
callback on the heap for every estimated restore, including misses,
while holding the GPU turn. Passing a reference to the synchronous
selector removes the allocation. The [allocation test](../src/serve/resume_routing_test.cpp)
wraps scalar C++ allocation during a miss and a shared restore with a
test model. It failed before the change and passed afterwards. The final
executable has no call to `operator new` in this method. These checks
isolate the allocation itself. They cannot establish how much of the
variation in GPU latency it caused.

## Final comparisons

The final candidate is `build/multi-agent-cache/2/direct/`. To reproduce
the previous commands, substitute `direct` for `finish` and use a fresh
output directory. Repeat each unrelated comparison with both the build
order and the policy arguments swapped. Wave zero is a warmup. Pool
waves 1–5 from the two orders by **policy**. The first directory in a
pair always writes to `baseline`, even when it contains the candidate.

On the original unrelated workload, p95 TTFT moved from 3,502 to
3,561 ms in the first comparison and from 3,445 to 3,410 ms in the
reverse comparison. The pooled difference was 16 ms (0.45%). Admission
p95 was 19.5 versus 19.8 microseconds. The 200 requests after the
initial bursts had p95 TTFT of 3,208 versus 3,189 ms. All requests
missed on both builds. Every wave evaluated 7,680 tokens and produced
96 tokens. Estimated routing finished sooner in six of ten workflow
pairs. The earlier first-token slowdown did not repeat in both orders.
Pooled full-request p95 was still 59 ms higher.

With fixed offsets, actual arrival times were within 0.45 ms of the
requested offsets on all 480 requests. First-token p95 improved by 108 ms
in the first comparison and 55 ms in the reverse comparison. The pooled
difference was 166 ms. Percentiles use the nearest rank across requests,
so pooling two runs can give a different delta from averaging their
percentiles. Workflow time includes the scripted gaps and was effectively
unchanged. Slot availability varied between waves. The fixed-offset queue
p95 includes waiting for an earlier request to finish.

| Trace | Routing | Workflow median (range), s | Turns/s | TTFT median / p95, ms | Request p95, ms |
| --- | --- | ---: | ---: | ---: | ---: |
| Original unrelated | Token | 24.35 (23.70–25.59) | 0.985 | 2,035 / 3,502 | 5,611 |
| Original unrelated | Estimated | 24.48 (23.87–24.95) | 0.980 | 2,034 / 3,517 | 5,670 |
| Fixed offsets | Token | 26.95 (26.88–27.19) | 0.891 | 2,647 / 4,215 | 4,730 |
| Fixed offsets | Estimated | 26.95 (26.89–27.09) | 0.891 | 2,565 / 4,049 | 4,569 |
| Solo | Token | 2.13 (1.90–2.18) | 1.877 | 187 / — | — |
| Solo | Estimated | 1.98 (1.88–2.18) | 2.025 | 181 / — | — |
| Ten agents, 4 slots | Token | 27.62 (26.69–28.27) | 1.448 | 5,429 / 6,978 | 8,297 |
| Ten agents, 4 slots | Estimated | 27.85 (26.63–28.72) | 1.436 | 5,511 / 7,221 | 8,357 |

Solo evaluated 355 tokens per wave and finished sooner with estimated
routing in all five pairs. The ten-agent comparison used both orders,
with 400 completed turns and 210 visible first tokens per build. The
candidate won two of ten pairs. Workflow medians were 27.64 → 27.99 s
in the first order and 27.61 → 27.62 s in the second.

One control wave and four candidate waves evaluated 3,608 tokens.
The other waves evaluated 3,294. A second cold start adds 344 prompt
tokens and saves 30 on a later turn. The median for just the 3,294-token
waves was 27.61 → 27.40 s. This breakdown helps explain the variation.
The acceptance comparison includes every wave. Row 2 can reuse a
published boundary but cannot prevent two requests starting the same
prefill before publication. [Row 5](multi-agent-cache.md#5-find-shared-prefixes-and-deduplicate-cold-prefill)
covers that case.

The short fork and switch both improved on returning-request TTFT and
workflow time in every pair. The fork avoided 160 tokens of replay.
The switch kept the live 255-token state and evaluated 17 tokens.
Median admission for the return was 19 and 31 microseconds respectively.
The same fixed-seed, follow-up and greedy comparisons passed on this
build. The separate serial tool replay reproduced the row 1 full logits,
IDs, finish reasons and peak allocation. Prediction matched all 40 cached
counts, with a median absolute error of 150 ms for elapsed time.

| Target | Control | Return TTFT, ms | Workflow, ms | Pairs won |
| --- | --- | ---: | ---: | ---: |
| Short fork | Row 0 | 746 → 533 | 2,378 → 2,206 | 5/5 |
| Switch | Row 1 | 415 → 159 | 1,879 → 1,603 | 5/5 |

Fixed `zero bench` controls ran in candidate, control, control, candidate
order with five repetitions per process. Pooled means were 641.32 → 653.68
tokens/s for pp512 and 22.524 → 22.484 for tg128. The medians were
650.91 → 653.63 and 22.530 → 22.527. These controls bypass slot selection.
The 0.18% lower mean generation rate is within the observed variation.

The concurrent diagnostic matched all output IDs and finish reasons.
It predicted 37/40 boundaries, with a median queue wait of 3,717 ms and
median absolute timing error of 974 ms after admission. The first three
followers acquired a shared 344-token checkpoint after slot assignment.
This run evaluated 3,294 tokens and replayed 1,068. Its 2,611,297,408
restore bytes and 25,410,300,368 peak tracked bytes matched the row 1
diagnostic at the same evaluated-token count. The unrelated diagnostic
again predicted all 24 misses and copied zero restore bytes.

## Decision

Row 2 is complete as an opt-in implementation. Keep token matching as
the server default and the baseline for subsequent work. The targeted
fork and switch wins repeated. The original unrelated first-token p95
gap fell from 104 to 16 ms and changed direction across run orders.
Fixed-offset p95 improved in both orders. The remaining full-request
tail difference and the ten-agent results argue against a default
change. The timing profile also excludes GPU scheduling delays. Keep
the frozen row 1 control available and require a repeatable end-to-end
gain on representative concurrent traffic before enabling this profile
by default.
