# Row 5 shared prefix lookup and cold prefill

The two experiments use separate switches in the [replay harness](agent-replay.md).
`--prefix-tree` changes the shared checkpoint lookup. `--share-prefill`
coordinates concurrent requests while retaining linear lookup. The server
enables shared prefill for eligible requests by default. Replay retains
independent prefill as the control for comparisons with earlier builds.

## Reproduction

Use the [replay environment](agent-replay.md). Set `before` to the frozen
row 4 build at `c250e60` and `after` to the row 5 build. Use fresh output
directories for verification. The local measurements use Qwen4 35B-A3B,
BF16 engram, NVFP4 keys and values, seed 42, four generated tokens, no
draft, no disk cache and all experts resident on the Arc 140T.

```bash
cmake --build build --parallel 4 --target qwen4_prefix_lookup qwen4_agent_replay qwen4_agent_diagnostics
out=$(mktemp -d build/prefix.XXXXXXXX)
build/qwen4_prefix_lookup > "$out/lookup.csv"
for n in 32 320 4096 30000; do
  "$after/qwen4_agent_replay" --fixture cold-fork "$n" 4 > "$out/cold-$n.json"
done
jq -c '.turns |= map(.temperature=0.7)' "$out/cold-320.json" > "$out/sample-320.json"
jq -c '.turns += [(.turns[0] | .tokens=.tokens[:320] | .tokens[0]=42 |
  .session_id="80df7b09-32b9-4efe-a000-000000000005" | .arrival_ms=35)]' \
  "$out/cold-4096.json" > "$out/mixed-4096.json"
"$after/qwen4_agent_diagnostics" "$MODEL" "$PLE" 4 1024 "$out/cold-320.json" \
  --share-prefill --verify "$out/check" > "$out/verified.jsonl"
scripts/bench_agent_replay.sh "$before" "$after" "$out/cold-320.json" \
  4 1024 "$out/paired" --prefix-pair linear share
```

For 4,096 shared tokens use 4,608 positions per slot. For 30,000 use
30,720 positions and `--ram 512` on both builds. A first baseline attempt
with the usual 2,048 MiB checkpoint budget hit the paged GPU buffer growth
guard. The failing allocation was short by 2,158,592 bytes. Reducing the
checkpoint limit left the model, number of slots, context and KV format
unchanged.

## Lookup

The [registry](../src/runner/checkpoint_registry.cpp) indexes one verified layout.
Other layouts and admission probes use the existing scan. An admission
probe can hold readers until after it releases the queue lock. The
[compressed tree](../src/runner/prefix_index.cpp) holds weak membership
and compares every edge against immutable tokens. Only proper prompt
prefixes beyond the current live or local boundary are usable. The runner
still validates the complete layout before applying the result.

The [host benchmark](../src/bench/prefix_lookup.cpp) gives each branch a
distinct last token. It checks every hit, a late miss and an unrelated
miss against linear lookup. It measures lookup and building a fresh
registry separately. The payload is a placeholder for an already copied
segment. Five measured waves alternate order after one warmup. These
numbers measure host work only.

| Prefix | Entries | Find, linear / tree (ns) | Build per entry, linear / tree (ns) |
| ---: | ---: | ---: | ---: |
| 320 | 1 | 15 / 24 | 14 / 45 |
| 320 | 4 | 51 / 35 | 20 / 89 |
| 320 | 24 | 234 / 39 | 95 / 141 |
| 4,096 | 1 | 81 / 89 | 16 / 34 |
| 4,096 | 4 | 398 / 137 | 21 / 376 |
| 4,096 | 24 | 2,260 / 177 | 96 / 341 |
| 30,000 | 1 | 1,067 / 1,074 | 15 / 36 |
| 30,000 | 4 | 3,939 / 1,452 | 21 / 2,750 |
| 30,000 | 24 | 24,130 / 1,923 | 96 / 1,959 |

The tree checks equality on an existing edge before locating a split.
This reduced the 24-entry, 30,000-token build cost from 6,608 to
1,959 ns per entry. Linear lookup still wins for one entry. The 24-entry
long-prefix case stresses the host index in isolation. Its synthetic
payload does not model the number of full GPU snapshots that fit in RAM.

## Admission and publication

The [admission queue](../src/serve/prefill_queue.cpp) considers only
multi-slot text requests using one shared RAM registry. Runners create
that registry for compatible sibling sequences. Restore checks model
identity and state layout again under the scheduler. Explicit restores,
draft models, disk caching, vision and single-slot workloads stay outside
coordination. Eligible prompts contain 257 to 65,536 tokens.

A waiting request lends its immutable token span until cancellation or
admission. An active producer keeps a bounded copy, at most 256 KiB,
because the request passed into admission can otherwise expire. The
[selector](../src/serve/waiting_prefix.cpp) compares ordered token IDs.
The earliest eligible producer wins. It has one target, a common prefix
of at least 256 tokens that leaves one token for selection on both sides.
A new arrival cannot request a boundary the producer has already passed
or issued to the GPU. A producer never waits to collect other requests.

When admission chooses a producer it also checks requests already in
the FIFO. Followers sleep without a lease, GPU turn or cache lock.
An unrelated arrival behind a follower still observes FIFO ordering.
To bound the extra wait, the Arc experiment allows 300 ms of setup plus
3 ms per shared token, capped at 120 seconds from queue entry. Cancellation
withdraws a split that has no remaining followers if the feed has yet to
be issued. Client liveness checks run outside the admission mutex.

The [session](../src/serve/generate.cpp) splits an actual prefill feed
at the agreed position. It keeps existing periodic checkpoints on the
way. A successful capture uses the ordinary registry and pooled byte
budget. The producer wakes followers after the scheduled checkpoint
call, before processing its private suffix. Each follower performs
ordinary lookup and revalidation. A timeout, cancellation, failure,
eviction or skipped snapshot can send it back through independent
prefill. No device pointer crosses slots. Each follower still restores
private device KV rows from host memory.

The [queue tests](../src/serve/prefill_flight_test.cpp) include three
followers completing while their producer is still generating, a group
already in the queue, late arrivals, a short accidental match, mismatched
registries, timeout, cancellation before and during prefill, a skipped
checkpoint and a failing capture.

## Correctness and transfer cost

For verified, simultaneous token prompts the [replay verifier](../src/bench/agent_replay.cpp)
admits the first two requests concurrently and serializes model execution
so that a second decode cannot overwrite shared logit scratch. The first
request publishes for the second. Remaining requests run in file order.
The test clears all slots before each independent cold request.

On the final build all 12 turns matched the row 4 logit files byte for
byte, with identical selected IDs and finish reasons. These were the
320- and 4,096-token greedy groups and a 320-token group at temperature
0.7 with seed 42. The sampled check enabled the tree as well. In each
group, one follower restored from a peer and two restored locally.
Separate concurrent diagnostics checked IDs and finish reasons across
25 requests, including the long and mixed groups. Those runs do not
read full logits concurrently.

The table reports actual evaluated tokens and Level Zero copy counters
from those separate diagnostics. The first value in each pair is row 4.

| Four requests unless noted | Evaluated | Device to host, bytes | Host to device, bytes |
| --- | ---: | ---: | ---: |
| 32 shared | 192 / 192 | 0 / 0 | 0 / 0 |
| 320 shared | 1,344 / 384 | 279,643,648 / 69,742,592 | 0 / 209,227,776 |
| 4,096 shared | 16,448 / 4,160 | 448,808,448 / 112,033,792 | 0 / 336,101,376 |
| 4,096 shared plus unrelated | 16,768 / 4,480 | 518,540,160 / 181,765,504 | 0 / 336,101,376 |
| 30,000 shared | 120,064 / 30,064 | 2,923,714,432 / 600,670,848 | 0 / 1,206,585,216 |
| 320 sampled | 1,344 / 1,024 | 279,643,648 / 209,564,416 | 0 / 69,742,592 |

In the long diagnostic the producer evaluated 30,016 tokens, and each
follower evaluated just its private 16-token suffix. No shared tokens
needed replay. Peak tracked Level Zero allocations fell from 25,899,511,048
to 25,767,938,680 bytes. The three restores still copied 1.21 GB back to
the device. This is the copy cost to revisit in row 6a.

The short sampled burst illustrates the timing limit. One feed had
already been issued when another producer formed. Two waiters reached
the 1,260 ms deadline, and only one found the new checkpoint when its
scheduler turn arrived. An earlier diagnostic reused all three. No
artificial collection delay was added to the first request.

## Paired timing

The unprofiled comparisons use the [row 4 settings](checkpoint-placement.md)
with independent processes, one discarded warmup and five alternating
measured pairs. Median workflow time includes all requests. First and
last TTFT are the minimum and maximum among the four siblings per wave,
then the median across waves. The fifth request in the mixed trace
arrives after 35 ms with an unrelated 320-token prompt. Each pair of
values lists the baseline then the candidate.

| Four slots | Workflow, s | First TTFT, s | Last TTFT, s | Evaluated tokens per wave |
| --- | ---: | ---: | ---: | ---: |
| 320 against row 4 | 4.638 / 3.191 | 1.104 / 1.181 | 4.486 / 3.034 | 1,344 / 384 |
| 320 against row 0 | 4.681 / 3.559 | 1.121 / 1.188 | 4.532 / 3.419 | 1,344 / 384–704 |
| 4,096 plus unrelated | 31.775 / 11.346 | 24.601 / 7.635 | 30.765 / 9.876 | 16,768 / 4,480 |
| 30,000 against row 4, 512 MiB | 225.786 / 61.322 | 217.063 / 58.884 | 225.629 / 61.166 | 120,064 / 30,064 |

All five long waves on each build evaluated exactly the token counts
shown. The observed workflow ranges were 224.521–226.126 seconds and
60.746–61.734 seconds. Sharing reduced median elapsed time by 72.8%.

Shared prefill won every short and mixed pair. The 320-token workflow
finished 31.2% sooner than row 4 and 24.0% sooner than row 0. For the
row 4 comparison the first visible token among siblings cost an extra
77 ms, while the last arrived 1.45 seconds sooner. Across both short
comparisons nine of ten candidate waves evaluated the prefix once.
One evaluated it twice. In the mixed trace median queue time for the
unrelated request fell from 24.710 to 8.740 seconds and its TTFT fell
from 31.157 to 11.147 seconds. FIFO still makes that request wait.

## Controls

Use the [row 4 control traces](checkpoint-placement.md) with one slot
for solo, four slots for unrelated requests and four slots with
`--closed` for ten agents. Each row has its own row 4 control. The tree
comparison uses independent prefill. The shared prefill comparison uses
linear lookup. Each runs with a 2,048 MiB checkpoint budget.

| Workload and option | Workflow, s | Median TTFT, ms | p95 TTFT, ms | p95 full request, ms |
| --- | ---: | ---: | ---: | ---: |
| Ten agents, tree | 27.996 / 27.634 | 5,436 / 5,428 | 7,330 / 7,054 | 8,451 / 8,155 |
| Ten agents, shared prefill | 28.162 / 26.645 | 5,436 / 5,050 | 7,314 / 7,229 | 8,284 / 8,262 |
| Solo, shared prefill | 2.150 / 2.116 | 187 / 189 | — | — |
| Unrelated, shared prefill | 24.131 / 23.952 | 2,043 / 2,037 | 3,268 / 4,021 | 5,272 / 5,925 |
| Unrelated, reverse order | 24.090 / 24.001 | 2,038 / 2,027 | 3,265 / 3,256 | 5,422 / 5,221 |

The tree comparison had different numbers of concurrent cold misses.
Evaluated tokens ranged from 3,294 to 4,236 for linear and 3,294 to
3,608 for the tree. A 1.3% workflow difference cannot isolate the effect
of lookup. With shared prefill the ten-agent workflow finished 5.4%
sooner and won all five pairs. It evaluated 2,887 to 2,976 tokens,
compared with 3,294 to 3,608 for its independent control.

Solo evaluated 355 tokens in every wave. Each workflow generated 16
tokens across four sequential requests. Median TTFT for the cold
320-token prompt, exact repeat and two short branches was 1,146,
48, 228 and 155 ms respectively with the row 5 build. The one-slot
path cannot share prefill.

The unrelated trace uses 24 distinct first tokens. Both builds evaluated
7,680 tokens every time. The first comparison showed a 653 ms increase
in p95 request latency. Reversing the starting order gave a 201 ms
decrease. Across both orders, with 240 requests per build, p95 TTFT
was 3,268 / 3,266 ms and p95 full request latency was 5,318 / 5,351 ms
(+0.6%). The result is sensitive to individual waves. Removing one
pair at a time moved the full request p95 difference between −71 and
+608 ms. The initial slowdown did not repeat, and the measurements
cannot establish a reliable change in tail latency.

The [fixed benchmark](multi-agent-cache.md#reproducible-controls) ran
pp512 and tg128 with five samples per process. The first four processes
ran in row 4, row 5, row 5, row 4 order. Four more reversed that order.
The first block's mean prefill was 1.2% lower on row 5. The second block
averaged 648.95 and 650.00 tokens/s. All 20 samples per build are included
below, including the three low samples from the first row 5 process.

| Tokens/s | Row 4 mean / median | Row 5 mean / median |
| --- | ---: | ---: |
| pp512 | 649.59 / 651.75 | 646.13 / 651.10 |
| tg128 | 22.528 / 22.544 | 22.535 / 22.549 |

## Decision

Enable shared prefill by default for eligible multi-slot text requests.
Keep linear lookup as the server default.
The tree helps large synthetic registries, but the ten-agent replay
did not isolate a lookup gain. Use `--share-prefill` in replay for
concurrent cold forks. For row 6a, compare device copies against
these same published boundaries, including the 1.21 GB in host-to-device
restores for the three long-prefix followers.

The local artifacts are under `build/multi-agent-cache/5/`. The
`baseline/sha256` and `final/sha256` manifests identify the executables.
`kernels.sha256` and `traces.sha256` identify the other inputs. See
`final/results/` for timings, `final/diag/` for counters and
`final/verify/` for logit comparisons.
