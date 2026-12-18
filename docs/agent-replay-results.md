# Multi-agent replay results for row 0

The first fork exposes a gap between a **matching prompt** and **usable
model state**. Both branches share 320 tokens with the parent. Automatic
routing evaluated all 336 tokens for each branch. A checkpoint at 320
reduced that to 16 per branch and reproduced the cold logits exactly.
This is a measurement of existing cache behavior. Row 0 leaves routing,
checkpoint placement, memory ownership and model arithmetic unchanged.

## Setup

Reproduce the [fixtures and measurements](agent-replay.md) from the
repository root. These runs used the installed driver on 18 December 2026.

- Intel Core Ultra 7 265H, Arc 140T (8086:7d51), 30 GiB unified RAM,
  Linux 7.3.4-070304-generic, Intel GPU driver 26.40.40196.8-0 and
  Level Zero loader 1.28.2-2.
- Release, GCC 15.2, native CPU enabled, arl-h kernels, mtmd linked.
  The baseline used the engine archives saved at `be7adaf` before adding
  the observers. Both runs linked the same replay client. The candidate
  left the observers off for timing. The driver wrappers were linked only
  into the separate diagnostic executable.
- Qwen4-35B-A3B UD-IQ4_XS, BF16 engram, NVFP4 keys and values for text,
  no speculation or profiling, seed 42. Replay used 1,024 positions
  per slot and 2,048 MiB total checkpoint RAM unless noted. All experts
  were loaded before replay. Fixed-input and replay JSON confirmed zero
  expert cache slots and a null expert cache file.
- The local run directory is `build/multi-agent-cache/0/`. It holds raw
  runs, commands, patches, hashes and logit files. Generate the small
  fixtures with `--fixture NAME 320 2` using the
  [deterministic generator](../src/bench/agent_fixtures.cpp).

| Input | SHA-256 |
| --- | --- |
| Model GGUF | `9ac1d6d207656af457571f7acd06896f0af1a71c40cd14ea1c99d2c1d2bd1832` |
| BF16 engram | `a58ad32bc6398722fb79ea3a67f3cce6ac43888cec3842aefd0e10d52016a68f` |
| Output of `sha256sum build/ze/*.bin` | `62489f85804c668df161ee6c5523b5c932eda76ba91b4e730ddff16b6169f378` |
| Ten-agent tools JSON | `497beb7d688e572b6c6a55f02e99ac9368b98d6875f5af77883d2585b5cb3fdb` |

## Correctness

The [fork oracle](../src/bench/agent_oracle.cpp) used two slots and 512
positions. Each row ran at temperature 0 and 0.7. Every emitted ID,
full logit vector and finish reason matched an independent cold request.
Both runs of the oracle produced identical 31,784,960-byte logit files
with SHA-256 `44a580d8ba3cebfa88d40b991335d05fcb7a557a970903a1e67c9b3aec768a80`.

| Request | Reused | Evaluated | Reason |
| --- | ---: | ---: | --- |
| P + A | 320 | 16 | Local checkpoint |
| P + B on the other slot | 320 | 16 | Shared checkpoint |
| First mismatch at index 319 | 0 | 336 | No earlier boundary |
| P alone | 0 | 320 | The saved prefix must end before the final token |

With automatic placement, a parent of length 336 saves state at 335.
The branches diverge before that point. The concurrent replay reused
zero on both slots. A separate serial `--verify` run confirmed 320
replayed tokens per child and exact cold results on all three turns.

The synthetic OpenCode history exercised the real chat template. Its
four requests reused 0, 374, 435 and 0 tokens. The local checkpoint
restore copied 66,158,592 bytes. The next extension continued live.
The compacted request shared 14 leading tokens but had no usable state.
All four turns passed the cold comparison.

### Exact request boundaries

The [boundary trace](agent-replay.md#gpu-sweep) used two slots and
8,194 positions. Identical repeats of 255, 256 and 257 tokens reused
0, 255 and 256 tokens respectively. Repeats of 1,023, 1,024 and 1,025
tokens reused 1,022, 1,023 and 1,024 tokens. Each request generated a
single token so the committed state ended at the exact prompt length.

Extending one live sequence revealed three growth steps. All four
buffers per attention layer start with one 2 MiB page per slot. The
table excludes these initial mappings.

| First position needing another page | Newly mapped pages | Cumulative added MiB | Buffer |
| ---: | ---: | ---: | --- |
| 4,097 | 10 | 20 | Raw index keys at 512 bytes per position |
| 7,282 | 20 | 60 | NVFP4 keys and values at 288 bytes each per position |
| 8,193 | 10 | 80 | Raw index keys |

Across both slots the final 120 committed pages used 240 MiB of
320 MiB reserved. Of those pages 60 held attention keys or values.
The separate chat alignment test edited 17 messages. A start at
271 restored 264 tokens. Starts at 272 and 273 both restored 272.

### Common-prefix sweep

The [fork sweep](agent-replay.md#gpu-sweep) recorded 54 cases. All 41
successful cases used every requested slot. The parent and matching
branches emitted identical IDs and finish reasons across successful
fan-outs. The other 13 hit a memory guard with all experts resident.
Each process used a context of prefix length plus 20 positions per slot.

Each cell gives **tokens reused per child / peak application Level Zero
MiB**. A negative MiB value is the shortfall at the first failed guard.
It depends on available system memory and gives a lower bound on the
extra headroom needed to complete the run.

A separate eight-slot control with a 320-token prefix and a fixed
1,024-position context was short by 551,800,832 bytes at sequence
creation. The successful short eight-slot cases below used much
smaller contexts.

| Prefix | 2 slots | 4 slots | 8 slots |
| ---: | ---: | ---: | ---: |
| 7 | 0 / 19520 | 0 / 20033 | 0 / 20889 |
| 8 | 0 / 19520 | 0 / 20009 | 0 / 20986 |
| 9 | 0 / 19520 | 0 / 20009 | 0 / 21010 |
| 255 | 0 / 20240 | 0 / 21382 | 0 / 23715 |
| 256 | 0 / 20240 | 0 / 21382 | 0 / 23643 |
| 257 | 0 / 20264 | 0 / 21383 | 0 / 23643 |
| 1023 | 0 / 21043 | 0 / 22931 | −544.6 MiB |
| 1024 | 0 / 21043 | 0 / 22955 | −584.7 MiB |
| 1025 | 0 / 21043 | 0 / 22907 | −609.3 MiB |
| 4096 | 0 / 21181 | 0 / 23175 | −611.8 MiB |
| 7281 | 0 / 21363 | 0 / 23505 | −703.1 MiB |
| 7282 | 0 / 21363 | 0 / 23481 | −790.5 MiB |
| 7283 | 0 / 21363 | 0 / 23506 | −563.7 MiB |
| 8191 | 0 / 21622 | 0 / 23950 | −699.2 MiB |
| 8192 | 8192 / 21194 | 8192 / 23070 | −442.3 MiB |
| 8193 | 8192 / 21218 | 8192 / 23118 | −467.8 MiB |
| 16384 | 16384 / 21505 | 16384 / 23541 | −600.7 MiB |
| 40000 | 32768 / 22732 | −11.4 MiB | −57.6 MiB |

With four children, moving the fork from 8,191 to 8,192 removed 32,764
replayed tokens. At 8,193 each child replayed one token. Even a full
hit has a cost. Restoring the four branches at 8,192 copied 514.9 MiB.

At 40,000, each of two children reused 32,768 tokens, replayed 7,232
and evaluated its 16-token suffix. The run evaluated 54,512 tokens
including the parent and copied 476.2 MiB on restore. The four-slot run
stopped at paged buffer growth on the first child. The eight-slot run
stopped during sequence creation. No run switched to streamed experts.
Extending each of the four child suffixes to 5,000 tokens with 45,004
positions per slot also hit the growth guard on the first child. It
was short by 1,753,088 bytes at that allocation.

Separate two-slot `--verify` runs at 8,192, 16,384 and 40,000 compared
the parent and both children with fresh cold requests. All nine matched
on all 36 full FP32 logit vectors, emitted IDs and finish reasons. The
concurrent sweep returned the same IDs and finish reasons. Serial
verification restored both children locally, so the copy measurements
above come from the concurrent runs.

| Prefix | SHA-256 of the 11,919,360-byte logit file |
| ---: | --- |
| 8,192 | `82782ce5e6cd474bf81cca279e6448cc74c180ce5063ce03ed159c71ebde83e8` |
| 16,384 | `a7d7cc1269922f1b1468ae0d7755478948813525456999b7eab766acf7988c27` |
| 40,000 | `9819bb7fa39ce74ae2b54e29f0c6d36f53419b86bbb48d70ca2381971b681545` |

## Throughput controls

The [fixed-input command](multi-agent-cache.md#reproducible-controls)
ran twice per build in candidate, baseline, baseline, candidate order.
Each cell contains a five-repetition mean in tokens/s. An earlier pair
overlapped weight hashing and was excluded. Generation differed by less
than 0.1% across the two means. The prefill variation warrants caution
when interpreting small changes.

| Build | pp512 run 1 | pp512 run 2 | tg128 run 1 | tg128 run 2 |
| --- | ---: | ---: | ---: | ---: |
| Baseline | 636.80 | 647.55 | 22.486 | 22.554 |
| Candidate | 653.04 | 654.04 | 22.523 | 22.545 |

The following generation and rotation controls replace the early runs
that overlapped CPU work. Each ran alone with the frozen executables.
Generation ran candidate first, then baseline. Each configuration used
one warmup and five samples. The command selected resident experts and disabled profiling.
Its JSON records backend arguments without the fixed benchmark's
expert-file field. All 70 measured requests matched in finish reason
and token IDs across builds.

| Plain generation | 1 slot, tokens/s | 2 slots | 4 slots |
| --- | ---: | ---: | ---: |
| Code baseline | 20.15 | 25.02 | 28.97 |
| Code candidate | 20.09 | 24.91 | 28.39 |
| Tool baseline | 15.41 | 17.12 | 18.81 |
| Tool candidate | 15.31 | 17.26 | 17.07 |

Forced rotation returned identical IDs and cache boundaries over five
waves. All cold requests reused zero. All same-slot and cross-slot
requests reused 320 of 321 input tokens.

| Median TTFT in ms | Cold | Same slot | Cross-slot |
| --- | ---: | ---: | ---: |
| 2 slots baseline | 942.7 | 87.3 | 87.6 |
| 2 slots candidate | 942.2 | 89.4 | 87.5 |
| 4 slots baseline | 1,710.1 | 184.8 | 144.6 |
| 4 slots candidate | 1,705.1 | 186.4 | 197.0 |

The first four-slot pair showed gaps in tool generation and cross-slot
TTFT. Two additional isolated pairs ran in baseline, candidate,
candidate, baseline order. All token IDs, finish reasons and rotation
boundaries matched. Aggregate generation across 15 timed samples per
build was 17.47 versus 17.48 tokens/s. The three individual baseline
rates were 18.81, 17.66 and 16.14. Candidate rates were 17.07, 17.11
and 18.33. The initial slowdown did not repeat consistently.

| Four-slot rotation | Cold median, ms | Same-slot median, ms | Cross-slot median, ms | Cross-slot median per run, ms |
| --- | ---: | ---: | ---: | --- |
| Baseline | 1,819.2 | 184.8 | 173.3 | 144.6, 207.1, 175.1 |
| Candidate | 1,749.4 | 182.1 | 192.7 | 197.0, 194.3, 160.9 |

The pooled cross-slot median over 60 requests per build was 19.3 ms
higher on the candidate. Both repeats favored the candidate. Track
this variation in the next routing comparison.

## Fixed arrivals

The [paired timing runs](agent-replay.md#paired-timing) used alternating
build order, one discarded warmup and five fresh processes per build.
Workflow time is the median and range across waves. TTFT and request
duration pool the individual requests across measured waves. Only
requests with a visible first token contribute to TTFT. A dash means
fewer than 100 observations.

| Workload | Build | Workflow median (range), s | Turns/s | TTFT median / p95, ms | Request p95, ms |
| --- | --- | ---: | ---: | ---: | ---: |
| Solo, 1 slot | Baseline | 2.17 (2.12–2.27) | 1.842 | 201 / — | — |
| Solo, 1 slot | Candidate | 2.14 (2.01–2.20) | 1.871 | 191 / — | — |
| Solo, 4 slots | Baseline | 2.09 (2.02–2.21) | 1.917 | 180 / — | — |
| Solo, 4 slots | Candidate | 1.99 (1.86–2.11) | 2.013 | 170 / — | — |
| Unrelated, 4 slots | Baseline | 24.66 (23.93–25.15) | 0.973 | 2,058 / 3,521 | 5,655 |
| Unrelated, 4 slots | Candidate | 24.39 (24.31–25.29) | 0.984 | 2,057 / 3,376 | 5,412 |
| Ten agents, 4 slots | Baseline | 29.37 (28.76–29.46) | 1.362 | 9,831 / 21,929 | 27,995 |
| Ten agents, 4 slots | Candidate | 29.16 (28.17–31.18) | 1.372 | 9,432 / 22,989 | 28,279 |

Each solo wave evaluated 355 tokens for four requests. All 120 unrelated
requests per build missed the cache as intended. Each wave evaluated
7,680 tokens. Neither solo responsiveness nor unrelated-agent p95
latency showed a slowdown in this comparison.

The fixed ten-agent burst produced 105 visible first tokens in 200
requests per build. Its p95 TTFT rose by 1.06 s while its median fell
by 399 ms. The candidate finished sooner in two of five pairs.
Admission order varied, with 3,406–4,258 prompt tokens evaluated per
baseline wave and 3,406–3,964 per candidate wave. Retain the burst as
a separate tail check for future routing changes.

## Ten agents on four slots

The [paired timing script](../scripts/bench_agent_replay.sh) used the
`tools` fixture with `--closed`, a fresh process for each wave and
alternating build order. Discard wave zero. Each of the five measured
waves per build completed 40 turns and generated 160 tokens. Request
lengths, output counts and finish reasons agreed. The timing client does
not inspect logits.

| Build | Workflow median (range), s | Turns/s | Tokens/s | Median visible TTFT (range), s | Slowest agent, s |
| --- | ---: | ---: | ---: | ---: | ---: |
| Baseline | 28.39 (27.26–28.99) | 1.409 | 5.635 | 5.52 (5.42–5.95) | 28.32 |
| Candidate | 28.15 (27.63–29.77) | 1.421 | 5.684 | 5.58 (5.37–6.08) | 28.08 |

The table shows medians across waves. TTFT uses each wave's median
among the 21 turns with a visible stream delta. The other 19 reached
the four-token limit before the chat parser emitted a delta. The
slowest agent column uses the maximum sum of request durations per
conversation in each wave, excluding tool delays.

Automatic admission changed the amount of work even with fixed input.
Out of 18,420 prompt tokens, the baseline evaluated 3,294–3,608 per
wave and the candidate evaluated 3,294–3,922. The candidate finished
sooner in two of five pairs. The 0.86% difference in median workflow
time is inside the observed spread. There is no consistent winner.

## Diagnostic observations

These are single runs of the candidate with observers enabled. Use them
to locate work. Only the paired timing runs above measure relative speed.
All 40 turns produced identical IDs and finish reasons on two and four
slots. They also agreed with a separate serial two-slot `--verify` run.
That run compared all 160 emitted logit vectors against cold requests
bit for bit. Its saved FP32 file has SHA-256
`f53bf848bf09c966cc39b8bf9cb728057c8345b0c539b75e76d0d1f5ac4a42d3`.

| Slots | Median queue / first token, ms | Local / shared restores | Evictions | Evaluated / replayed tokens | Median MiB per restore | Total restore MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 5,090 / 5,946 | 38 / 1 | 1 | 3,294 / 1,114 | 63.7 | 2,483.0 |
| 4 | 3,785 / 5,529 | 12 / 24 | 34 | 4,236 / 978 | 66.8 | 2,360.9 |

Replay here is the overlap with the selected live slot or scripted
parent that the engine had to evaluate again. It cannot see all
possible matches in other slots. The four-slot run evaluated 942 more
tokens overall despite a smaller measured overlap.

| Slots | Logical / unique / pinned cache MiB at end | Paged state MiB | Host / device MiB at peak | Combined peak MiB |
| --- | ---: | ---: | ---: | ---: |
| 2 | 2,173.2 / 1,977.9 / 7.3 | 160 | 2,185.8 / 20,700 | 22,885.8 |
| 4 | 1,903.7 / 1,673.5 / 22.0 | 320 | 2,020.4 / 22,496 | 24,516.4 |

Pinned bytes are included in unique bytes. The peaks measure application
Level Zero allocations, including model weights. They exclude driver
internals, ordinary heap allocations and file cache. Each run ended with
no outstanding tracked allocations. Both layouts had zero shared device
mappings. The shared restores above refer to host checkpoint reuse.

With fixed arrivals all 40 requests arrived within 636 ms. Both slot
counts again matched the serial oracle on all IDs and finish reasons.
These diagnostic medians include every first emission. The timed client
only sees deltas released by the chat parser.

| Fixed burst | Median queue / first token, ms | Local / shared restores | Evictions | Evaluated / replayed tokens | Total restore MiB |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 slots | 14,322 / 15,258 | 33 / 4 | 4 | 3,278 / 1,104 | 2,353.7 |
| 4 slots | 14,818 / 16,644 | 19 / 20 | 24 | 3,406 / 1,180 | 2,488.5 |

The four-slot admission case completed both 128-token generations while
a late 320-token prompt ran on slot 2. A fourth request cancelled after
one token. The token client rejected the over-context request before
taking a lease.

The [near-limit chat run](agent-replay.md#long-tails-and-admission)
used 40,512 positions per slot. The two 40,023-token prompts arrived
300 and 350 ms after launch, before either short request emitted a token.
Both short requests stopped naturally after 31 tokens. One long request
completed, the other cancelled at its first token. The API rejected
the oversized request without acquiring a slot. Tracked allocations
peaked at 24,747 MiB.

The second admission run delayed the large requests until both short
requests were decoding. Their first tokens appeared at 0.45 and 1.39 s.
At 2.00 s a 40,023-token request took slot 2. At 2.05 s a 4,119-token
request took slot 3 and cancelled after one emission. Both active
requests completed 128 tokens, though the longest gap between their
tokens reached 2.72 s. The large prompt finished at 87.04 s. The server
then rejected the oversized request before leasing a slot.

In the four-slot skew test, all five 8,192-token inputs exceeded their
128 MiB checkpoint slices. The 512 MiB global budget ended entirely
unused. All twelve requests completed with zero reuse. In a separate
cold fork, four simultaneous 4,096-token prefixes required 16,448
evaluations including their suffixes. No branch reused another's work.

The seven-turn `vision` replay used two slots, FP32 KV and
`mmproj-F16.gguf`. The same red image went to different slots. The
remaining cases changed color, reversed image order, repeated an image
and returned to text. All seven matched cold IDs, logit bits and finish
reasons. Six extra controls fed the exact 45 or 63 expanded token IDs
back to the same slot without an image. All six reused zero tokens
and matched the corresponding cold text IDs, logits and finish reasons.
The small test images exercise
cache identity only. Grounding accuracy is outside this check.

The two-slot `pressure` run used `--ram 192`. Repeat it with
`--disk DIR` twice, keeping the same private directory across restarts.
Each run had ten RAM evictions, nine completed requests and three
one-token cancellations. IDs and finish reasons matched in all cases.
The disk metrics below are sampled before shutdown drains pending writes.

| Pressure run | Evaluated | Reused | Disk restores | Bytes read | Bytes written |
| --- | ---: | ---: | ---: | ---: | ---: |
| RAM only | 4,272 | 0 | 0 | 0 | 0 |
| Empty disk directory | 4,272 | 0 | 0 | 0 | 700,945,130 |
| Restart | 12 | 4,260 | 12 | 841,672,140 | 0 |

The largest detached payload staged for the disk writer was 67.0 MiB
on the first run and zero on restart. The largest request-end heap
samples were 330.6 and 239.5 MiB respectively. Staging is part of
the heap and can finish between samples.

The two-slot `churn` run kept the 192 MiB RAM budget and disabled disk
spill. Across 120 requests it completed 90, cancelled 30 after one token,
evicted 118 checkpoints and evaluated 42,720 tokens. Grouping by 12
scripted turns, the highest request-end Level Zero sample was
22,110,565,176 bytes in both the first and last groups. The corresponding
heap samples grew by 472,048 bytes. The wave peak was 22,114,675,896
tracked bytes, with 140,717,824 unique checkpoint bytes retained at the
end. This run showed bounded allocations over ten cycles.

### Other short GPU checks

| Fixture | Observation |
| --- | --- |
| Solo | One and two slots produced the same IDs and finish reasons. The repeat, extension and edit each restored 319 tokens. |
| Automatic rotation | Four returns restored 319 tokens each, two from shared checkpoints and two from local ones. |
| Cold fork | Both children evaluated all 336 tokens. |
| Skew | With `--ram 128` on two slots, each of the three long prompts exceeded the 64 MiB slice and skipped capture. |
| Unrelated | All six requests missed despite identical suffixes. |

## Decision

Row 0 is complete. Keep the replay harness and frozen engine baseline for the next
[acceptance loop](multi-agent-cache.md#acceptance-loop-for-every-row).
The isolated pp, tg, solo and unrelated-request tests showed no
repeatable regression. The paired ten-agent workflow ranges overlap.
Use the results as controls without claiming an inference speedup.

Carry three observations forward. First, the 8,191-token fork repeats
the entire prefix even though the next length reuses it in full.
Second, four equal checkpoint slices can leave the entire RAM budget
idle under skew. Third, both the cross-slot TTFT spread and fixed-burst
p95 need to stay visible in subsequent comparisons. A successful
two-slot 40K run does not imply capacity for four simultaneous branches.
Keep the refusal cases in the sweep with their original contexts and
resident expert settings.
