# Qwen4 decode performance handoff

**2026-12-20.** Single-token Q8 now uses the eight-output path for the
512 → 2048 shared-expert down projection. It reduced isolated dispatch time
by 3.9% on Intel Arc 140T. Model throughput and sampled GPU interface reads
were essentially unchanged. Q5_K and Q6_K retain their original schedules.

The **23.7 tokens/s** target is still open. The earlier 2026-12-18 run reached
22.833 tokens/s with zero KL against fast prefill on its tested prompts.

## Post-feature baseline, 2026-12-20

The control was built just before committing `27c128b`. Its JSON identifies
the working tree as `b4da4f0 dirty:1e68c682a20e`. Its unprofiled two-sample means were 597.28 PP512
and 21.280 TG128 tokens/s. The samples were 602.08 and 592.48 PP512, and
21.491 and 21.069 TG128. Use the paired measurements below to judge changes
within this session. The December 18 measurements came from a separate run.

The control used Qwen4-35B-A3B UD-IQ4_XS, BF16 engram, NVFP4 KV and resident
experts. The JSON reports zero expert cache slots, a null cache file, no
profiling and no speculation. For both arms use the same executable and
change only the kernel directory in the following command. Compare
repeated paired runs in ABBA and BAAB order, with the same fixtures and flags.

```sh
ZERO_KERNELS="$kernels" "$binary" bench -m "$model" --ple "$ple" \
  -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 -p 512 -n 128 -r 2 \
  --repeat-penalty 1.1 --repeat-last-n 64 --seed 42 -o json
```

In a separate short-prompt profile, the prime-number prompt had 41 tokens
and the trace covered 16 decode tokens. The saved graph groups rounded
per-call times by grid and reported weight size. Its totals are approximations,
while the trace aggregate is computed from the underlying GPU timings.
Run this separately and compare its output text with the control answer.

```sh
ZERO_KERNELS="$kernels" "$binary" -m "$model" --ple "$ple" \
  -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 \
  -p "List the first 50 prime numbers in increasing order and explain how you got them." \
  -n 17 --repeat-penalty 1.1 --repeat-last-n 64 --seed 42 \
  --trace decode --trace-graph "$graph_dir"
```

| Projection | Grid | Calls/token | Graph ms/token | Trace aggregate ms/token |
| --- | --- | ---: | ---: | ---: |
| Q8 2048 → 8192 | `2048x1x1` | 10 | 2.580 | |
| Q8 4096 → 2048 | `512x1x1` | 40 | 5.504 | |
| Q8 2048 → 512 | `128x1x1` | 100 | 2.169 | |
| Q8 512 → 2048 | `512x1x1` | 40 | 0.820 | **11.086 total** |
| Q5_K 2048 → 12288 | `384x1x1` | 30 | 9.315 | 9.315 |
| IQ4_XS 2048 → 512, eight routes, gate/up | `1x16x8` | 39 | 7.200 | 7.203 |
| Q6_K head 2048 → 248320 | `31040x1x1` | 1 | 5.822 | 5.822 |

The Q8 `512x1x1`, 8.9 MB projection corresponds to 4096 → 2048. Inspection
found alternating register sets for actual demand loads, surface handles set
outside the loop and no separate prefetch to remove. A subgroup owns one row,
so sharing activation loads across subgroups needs new storage and
synchronization. Splitting a wait adds an instruction without measured stall
evidence. The trace's QSA figures cover only this short context and do not
characterize long-context attention.

The isolated benchmarks compare all output bits and report live device buffer
sizes, registers, SLM, private memory and spills. The IQ4_XS fixture exercises
all 64 scale values at each position. The head fixture compares 248,320 logits.
Each CSV includes four warmup rounds and 20 alternating pairs in GPU
microseconds. Use unprofiled PP and TG for throughput decisions.

```sh
cmake --build build --parallel 4 --target iq4xs_row_bench q6k_head_bench
build/iq4xs_row_bench "$base_kernels" "$candidate_kernels" >iq4xs-row.csv
build/q6k_head_bench "$base_kernels" "$candidate_kernels" >q6k-head.csv
```

### Read traffic and memory

When throughput ties within run variation, favor a reproducible drop in
bytes read per token or in peak or retained memory. Check both latency and
correctness as usual. Track live buffers separately from traffic. Count
logical load payload from the assembly and use a separate
[hardware sampling run](inference-benchmark.md#continuous-hardware-sampling)
to see which requests reach the GPU memory interface. Use the same model,
kernel directory, resident settings, seed and penalties as above.

```sh
ZET_ENABLE_METRICS=1 ZERO_ZE_METRIC_STREAM="$prefix" ZERO_ZE_METRIC_PERIOD_NS=250000 \
  ZERO_KERNELS="$kernels" "$binary" bench -m "$model" --ple "$ple" \
  -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 -p 0 -n 128 -r 2 \
  --repeat-penalty 1.1 --repeat-last-n 64 --seed 42 -o json
tail -n 2 "$prefix"-tg128-*.csv
```

Divide each CSV's `read_bytes` by 128. The first two control samples measured
2.6955 and 2.6905 GB/token at over 99.99% coverage. These device-wide
interface counters include other GPU activity. Cache hits can serve many
logical requests without reaching that interface.

| Production call | Activation bytes requested | Distinct activation bytes | Packed weight bytes requested |
| --- | ---: | ---: | ---: |
| Q8 4096 → 2048 | 17,825,792 | 8,704 | 8,912,896 |
| IQ4_XS gate/up, eight routes | 4,194,304 | 4,096 | 8,912,896 |
| Q6_K head | 2,034,237,440 | 8,192 | 421,150,720 |

These are per-call global load payloads, excluding route indices, SLM,
stores and cache-line overfetch. For IQ4_XS the graph tags the entire
285.2 MB gate/up allocation. Only the eight selected experts supply weights.

### Trials on the post-feature baseline

**Q6_K wait split (discarded).** The first wait releases the eight
activation loads. Their replacement loads can then issue while the first
weight panel is still in flight. A second wait guards the first weight
use. All arithmetic, load addresses and buffer sizes stay unchanged.
The head still uses 256 GRFs, SIMD8, no SLM and zero spills or private
scratch. The isolated benchmark matched all 248,320 logits bit for bit.

| Unprofiled workload | Control median (range), tokens/s | Split wait median (range), tokens/s |
| --- | ---: | ---: |
| TG128 | 21.241 (20.550–21.304) | 21.439 (19.742–21.625) |
| PP512 | 579.12 (543.02–622.89) | 603.37 (547.19–629.85) |

The candidate won three of four paired decode launches in ABBA then BAAB
order, with two samples per launch. The median gain was 0.93% and the ranges
overlap. Isolated head timings varied in both directions. PP512 showed
substantial variation, so the table records the observed values without
attributing the prefill difference to the change.

The split wait measured 2.6898 and 2.6911 GB read per token at the GPU
interface. The difference from the control is within run variation.
There is no demonstrated memory saving.

For actual MTP generation, use the same resident model and kernel directories
as for plain decode. Report total generated tokens divided by elapsed time,
including prefill. The packed verifier uses `dense_q6k_m8`, so a change to
the single-token head need not have the same effect on MTP.

```sh
ZERO_KERNELS="$kernels" "$binary" bench --generate -m "$model" --ple "$ple" \
  -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 \
  --prompt-file prompts/bench-code.txt --prompt-file prompts/bench-prose.txt \
  --modes mtp --parallel 1 -c 2048 -n 32 --warmups 1 -r 2 --seed 42 -o json
```

| MTP fixture | Control tokens/s | Split wait tokens/s | Accepted/proposed per arm |
| --- | ---: | ---: | ---: |
| Code | 16.99 | 16.49 | 132/174 |
| Prose | 15.62 | 15.59 | 78/150 |

Across three paired launches (AB, BA, AB), each arm produced six timed
outputs per fixture. Token IDs matched exactly, as did the independent
packed continuation logit check. Code throughput fell 3.0% in aggregate.
The three code pairs were 17.72 → 15.79, 17.74 → 17.74 and 15.68 → 16.06
tokens/s. The initial slowdown did not repeat. Prose was down 0.2%.
There is no evidence of an MTP speedup.

### Q6_K repeat measurement

We repeated plain inference in ABBA order and MTP in BAAB order. Only
`dense_q6k_head.bin` differed between kernel directories. The table uses
total tokens divided by total time across four fresh samples per arm so
slow samples contribute their full elapsed time. The fresh TG128 medians
were 21.98 and 22.00 tokens/s.

| Workload | Original | Split wait |
| --- | ---: | ---: |
| TG128, tokens/s | 21.99 | 21.92 |
| PP512, tokens/s | 635.89 | 609.42 |
| MTP code, tokens/s | 17.31 | 16.68 |
| MTP prose, tokens/s | 15.81 | 16.15 |
| Separate GPU read samples, GB/token | 2.6935, 2.6929 | 2.6934, 2.6998 |

Both arms emitted identical MTP token IDs and accepted 88/116 code and
52/100 prose proposals. Across both sessions, each kernel won three of six
paired TG128 launches. Aggregate TG128 was 21.38 → 21.45 tokens/s across
12 samples per arm. The small difference failed to reproduce in the fresh
run, and measured reads did not decrease. Keep the original combined wait.

### IQ4_XS and shared activation trials

The IQ4_XS float-bit construction reproduced all 64 signed scales. It
replaced two instructions with two at each position. The gate/up aggregate
in the two candidate traces was 7.33 and 7.76 ms/token, compared with
7.20 and 7.04 in the surrounding controls. Keep the integer conversion.

Folding the two shifts that extract the high scale bits into one operation
removed eight instructions per 256-channel block. The eight-sample medians
were 21.090 → 21.070 TG128 and 576.90 → 585.78 PP512 tokens/s.
The plain-decode kernel does not run in PP512. The binary shrank by 128
bytes, with the same device buffers and load instructions. Its sampled
read volume was 2.6943 and 2.6937 GB/token. This did not demonstrate a
throughput or traffic benefit.

Two other trials staged activations once per eight-subgroup workgroup.
Each passed the paired output check with zero spills and private scratch.
The table gives logical activation requests per call and sampled GPU
interface reads for the entire model per generated token.

| Arm | Global activation bytes per call | SLM bytes per group | Interface reads, GB/token |
| --- | ---: | ---: | ---: |
| Q6_K head sharing | 2,034,237,440 → 254,279,680 | 0 → 8,192 | 2.6945, 2.6939 |
| IQ4_XS gate/up sharing | 4,194,304 → 524,288 | 1,152 → 5,248 | 2.6944, 2.6938 |
| Repeated control | Original loads | Original SLM | 2.6945, 2.6934 |

Both variants cut the global activation payload requested by 87.5% and
added local reads and writes. Neither reduced measured interface traffic
or the live device buffers. The results are consistent with cache reuse
in the production kernels. Keep the original loads.

### Q8 and Q5_K projection trials

Two new 16-token control traces put Q8 at 11.335 and 10.586 ms/token
and Q5_K at 9.176 and 8.801 ms/token. The largest Q8 shape was still
4096 → 2048, at approximately 5.59 and 5.23 ms/token.

The paired C++ benchmark uses the production activation packers and
rotates through at least 64 MiB of weights per shape. Each arm writes
eight independent outputs. The benchmark checks finite results, exact
bits and the output guard for every set before timing. Use the same
kernel directory for both arguments to check the harness, then substitute
a copy containing the candidate binary. Run the independent layer test
against that directory as well.

```sh
cmake --build build --parallel 4 --target decode_projection_bench \
  qwen4_ze_q8_a16_test qwen4_ze_dense_q5k_batch_test
build/qwen4_ze_q8_a16_test "$candidate_kernels"
build/decode_projection_bench "$base_kernels" "$candidate_kernels" q8 >q8.csv
build/qwen4_ze_dense_q5k_batch_test "$candidate_kernels"
build/decode_projection_bench "$base_kernels" "$candidate_kernels" q5 >q5.csv
```

Median GPU microseconds per dispatch over two runs of 20 alternating
pairs, eight dispatches per arm per pair, excluding four warmup pairs
per run. These trials left global memory accesses unchanged.

| Trial | Projection | Control µs | Trial µs |
| --- | --- | ---: | ---: |
| Q8 shift only the eight live diagonal elements | 2048 → 512 | 19.55 | 19.55 |
| Same | 512 → 2048 | 18.98 | 18.93 |
| Same | 4096 → 2048 | 131.77 | 131.66 |
| Same | 2048 → 8192 | 253.24 | 253.55 |
| Q5_K convert each header scale once per block | 2048 → 12288 | 263.12 | 262.50 |
| Q5_K pair adjacent half-vector adds | 2048 → 12288 | 261.25 | 260.68 |

The scale reuse trial removed 21 instructions per 256 channels. The
separate paired-add experiment removed 128. Neither consistently reduced
GPU time. Xe-Forge's external benchmark using the same executable also
found the Q8 diagonal and Q5_K scale reuse changes indistinguishable
on their respective largest contributors. Directly converting the upper
half of the Q5_K header failed the independent layer test and was excluded.

In an unprofiled ABBA comparison, the Q5_K scale reuse trial lost both
TG128 pairs. Across four samples per arm, total tokens divided by elapsed
time went from 21.73 to 21.47 tokens/s. PP512 went from 587.03 to 611.43
tokens/s, but this single-row kernel does not run during full-width prefill.
The trial saved 336 bytes in the kernel binary with unchanged device buffers
and memory instructions. Keep the existing Q5_K implementation.

An alternate Q8 mapping gave each SIMD8 subgroup eight output rows and
gathered their weights. The first schedule intermittently failed exact
comparison. Explicit dependency waits restored bit parity in the layer test
and two full shape sweeps. On 4096 → 2048, the revised kernel requested
2,228,224 activation bytes per dispatch instead of 17,825,792. It also read
each pair of weight scales twice. With the original grid and surplus groups
exiting early, dispatch time rose from 132–133 to 187–190 µs. Separate
GPU interface samples measured 2.6893 and 2.6881 GB/token for the control
versus 2.6872 and 2.6873 for the trial. The roughly 0.05% difference is
within prior control variation.

Reducing the grid to launch only the active subgroups still took 190.42 µs
versus 131.92 µs for 4096 → 2048. Issuing loads for two consecutive blocks
together and sharing the scale word reduced that to 183.92 µs versus
131.25 µs. Only 512 → 2048 improved consistently with the two-block loop,
both with the smaller grid and with the original grid.

We then branched to the two-block loop only for 512 → 2048. That dispatch
fell from 18.62 to 17.89 µs in isolation. Across 40 calls, the expected
saving was about 0.03 ms/token. The separate model trace measured 0.810 ms
per token for this shape, equal to the faster control trace. The shape
switch kept 128 GRFs, SIMD8 and zero spills. The binary grew by 1,840 bytes.

| Shape-specific Q8 trial | Control | Trial |
| --- | ---: | ---: |
| TG128 aggregate tokens/s, four samples per arm | 22.82 | 22.85 |
| PP512 aggregate tokens/s, four samples per arm | 653.02 | 665.46 |
| GPU interface reads, GB/token | 2.6893, 2.6881 | 2.6885, 2.6883 |

Each arm won one TG128 pair. Full-width prefill bypasses the changed
kernel. The specialized path reduces logical activation loads by 87.5%,
from 2,228,224 to 278,528 bytes per call. Across 40 calls this removes
77,987,840 bytes of requests per token. Sampled GPU interface reads
overlapped the control range.

We kept the specialization for its repeatable per-dispatch improvement
and lower activation load volume. All other shapes use the original
diagonal DPAS loop. The host grid and buffer sizes are unchanged.
`qwen4_ze_q8_a16` checks this shape with the production SiLU and up
packing flags, comparing the single row bit for bit with fast prefill
and checking prefill against the independent block arithmetic.

## What this checkpoint includes

This checkpoint builds on `57f9afc` and includes both stages of the final
comparison. The control already had the packed NVFP4 path, row and verifier
kernels, DeltaNet changes and single-list replay. The final build adds the
Q8 load pipeline and smaller activation packs. Use the final build as the
baseline when resuming tuning.

| Latest matched run | Control | Final build | Change |
| --- | ---: | ---: | ---: |
| Plain decode, TG128 | 22.687 t/s | 22.833 t/s | +0.64% |
| Fast prefill, PP512 | 650.71 t/s | 656.06 t/s | +0.82% |

These are independent tests. TG128 starts from an empty sequence. The
candidate won three of four paired decode launches and saved 0.281 ms/token.
The sample ranges overlap (22.495–22.745 and 22.704–22.978 t/s). PP512
executes the same code in both builds, so treat its difference as run variation.

The final step changed `shaders/qwen4/dense/q8_xmx_row/.text.q8_xmx_row.asm`,
`src/runner/prefill_record.cpp`, `src/layers/dense.hpp`,
`src/layers/q8_a16_test.cpp` and `src/layers/gdn_rates_test.cpp`.

## Why decode needed its own kernels

The original path used different arithmetic for single tokens and batched
prefill. Clean master measured 23.57 t/s on TG128 in an early comparison,
but that number did not establish parity with fast prefill. The objective
became to reproduce **fast prefill's FP32 logits** while recovering decode speed.

Two early experiments explain the direction. Forcing sequential arithmetic
across the model preserved decode speed but reduced PP512 from about 610 to
208 t/s. Running the prefill tiles with one live token kept PP512 near 596 t/s
but delivered only 13.94 t/s on **TG32**. The retained approach shares the
prefill arithmetic and specializes the GPU work for the number of live rows.
Small rounding changes can alter the top-eight expert cutoff and propagate
through recurrent state.

## What worked for plain decode

Each row compares a candidate with its **own** control. All rows use TG128
except the first. System load varied between sessions. For example, the same single-list binary measured
22.285 t/s when introduced and 22.687 t/s as the next control. Adding the
percentages or subtracting results from different sessions overstates progress.

| Experiment | Matched decode medians, t/s | What helped |
| --- | ---: | --- |
| Q5_K single row | 16.02 → 17.97 (+12.20%, **TG32**) | Compute only the live result using the same FP16 value and rounding-error planes as prefill. This comparison used default penalties. |
| Q8 and selected experts | 17.80 → 20.03 (+12.50%, TG128) | Each SIMD8 subgroup projects one Q8 output row. Resident IQ4_XS gate/up and Q4_K down use selected route slots directly, avoiding full expert lists after layer zero. This was the largest measured TG128 gain. |
| Q5_K loads and IQ4_XS gate/up | 19.95 → 20.41 (+2.32%) | Load the next Q5_K block as registers become free. Run gate and up on separate subgroups and share FP32 results before SiLU and multiplication. |
| Hyper-connection up and mix | 20.48 → 21.09 (+2.96%) | Project four streams concurrently and combine them through shared local memory in the original FP32 order. |
| Compact expert rows | 21.06 → 21.21 (+0.69%) | Store 512 consecutive FP16 channels per route. Two 256-byte reads replace sixteen 32-byte reads per 256 channels. |
| DeltaNet | 21.14 → 21.26 (+0.57%) | Project adjacent QKV and gate rows in one launch using existing scratch. Dispatch four groups per value head, with two state rows per subgroup. |
| Single command list | 21.749 → 22.285 (+2.47%) | Replay all 40 layers in one Level Zero list. The previous 40 lists already shared one submission. Kernel order and barriers stayed intact. All four launch pairs improved. |
| Q8 pipeline and smaller packs | 22.687 → 22.833 (+0.64%) | Load the next 256 channels into alternate registers while computing the current panel. Pack only groups covering row zero, retaining the eight-row tile stride. Only `q8_xmx_row.bin` changed among 167 kernels. |

## What failed or remained uncertain

| Approach | Result and reason to move on |
| --- | --- |
| Compact Q5_K activation sums or direct byte-to-half conversion | The sums differed at the first saved prefix (33 tokens). The conversion failed the isolated row comparison. Both failed the correctness requirement. |
| More aggressive prefetch | Fetching Q5_K panels even earlier increased GPU time. Prefetching the second Q4_K expert block measured 3.77 vs 3.76 ms/token. Neither justified a change. |
| Pair Q8 gate/up and attention K/V into fewer launches | Bitwise checks passed but TG128 fell from 21.34 to 21.25 t/s. |
| IQ4_XS cache hints and overlapping matrix work with shared-memory gathers | All 2,400 positions matched. An initial +0.73% disappeared after rebuilding, with 21.37 vs 21.38 t/s for control. |
| Move expert input packs alongside routing and overlap shared and selected projections | The schedule passed all eight prefix checks. TG128 fell from 22.679 to 22.590 t/s. |
| Replace the staged batched IQ4_XS kernel with the version from HEAD | Prefill regressed. Restoring the staged kernel raised isolated PP512 from 610.30 to 622.36 t/s. Keep checking both PP and TG. |
| Remove the final residual copy | A probe measured only 15.4 µs for 32 KiB, under 1% of the remaining time gap. The copy stays. |

## DFlash2 and verification

The **27.88 t/s** result came from a separate adaptive DFlash2 generation
test. It timed six chat prompts with 64 generated tokens each, excluding
startup and prefill. The latest plain-decode run did not remeasure DFlash2.

- **Kept** the Q8 and Q5_K kernels for verification widths two through eight.
  Generation rose from 26.30 to 27.88 t/s (+6.04%). Both builds accepted
  238 of 415 drafts in 146 steps and generated identical tokens. Plain TG128
  was effectively flat at 21.26 → 21.27 t/s.
- **Kept adaptive width.** In a separate warmed run, adaptive reached 26.42 t/s,
  a two-row minimum reached 26.16 and full width reached 24.01. Full width
  verified 900 drafts for 247 accepts, versus 415 for 238 accepts with adaptation.
- **Kept, with uncertain impact.** The later IQ4_XS verifier comparison
  measured 26.84 → 27.32 t/s with overlapping ranges and identical outputs.
  Plain TG128 moved from 21.29 to 21.19 t/s. Plain decode never launches this
  verifier, so attribution of the small regression remains unresolved.
- **Rejected** a four-block Q8 verification variant that failed bitwise
  comparison. Prefetching the next pair performed similarly to the retained schedule.

## What feature work needs to preserve

- [`packed_trunk()`](../src/runner/ze.hpp) selects the packed path for a
  full, batched NVFP4 model with prompt graphs available, whether experts
  are resident or streamed. Expert activity capture uses the diagnostic
  path. Check which path a new feature exercises before comparing performance.
- [Prompt execution](../src/runner/prompt.cpp) uses the one-row graph for
  decode and exact remainders. [Layer recording](../src/runner/prefill_record.cpp)
  keeps the first expert layer on the higher-precision input path. Later
  single-row expert projections can use physical cache slots directly.
  Graphs that submit multiple layers together retain per-layer expert
  counts for profiling. Streamed experts retain conditional execution.
- [Checkpoint identity](../src/runner/state.cpp) uses layout 7 for packed
  NVFP4 and 5 for the original mixed path. The earlier sequential experiment
  used 6. Keep incompatible recurrent states separate.
- For changes to speculative commits, check rejected suffixes as well as
  full commits. The width-two-through-eight experiment checked all 35
  width and accepted-prefix combinations and matched 480 committed rows.

## How to resume

1. **Freeze a fresh control after feature work.** Save the executable and its
   matching `build/ze/*.bin` together. This checkpoint is the reference
   for the 22.833 t/s result. Compare both builds under the same load.
2. **Check correctness first.** Run the [build and test gates](README.md#verification).
   The last run passed 337 tests. The driver could not create the hardware
   counter query pool, so `ze_metrics` skipped. The real-model
   `build/qwen4_ze_packed_check MODEL ENGRAM KERNEL_DIR [DFLASH2_DIR]` passed
   for MTP and DFlash2 continuation logits.
3. **Repeat the logit check.** Fast prefill processed five 480-token prompts
   covering prose, code, usage, technical text and web UI. The production head
   read every residual. After reset, decode consumed the same IDs one by one.
   All 2,400 vectors of 248,320 FP32 logits were finite and byte-identical.
   Eight frozen prefixes of 33–385 tokens also matched. Zero KL applies to
   these fixtures. The full comparison is a separate local check outside CTest.
4. **Measure unprofiled throughput.** Use the [benchmark contract](inference-benchmark.md).
   The last series used Qwen4-35B-A3B UD-IQ4_XS, BF16 engram, NVFP4 KV,
   FP32 recurrent state, Level Zero and GCC 15.2 Release. Set `model` to the
   first GGUF shard and `table` to the BF16 engram file. Run one GPU job at
   a time. For each launch set `binary` and `kernels` to the matching build.

```sh
ZERO_KERNELS="$kernels" "$binary" bench -m "$model" --ple "$table" \
  -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 -r 2 \
  --repeat-penalty 1.1 --repeat-last-n 64 --seed 42 -o json
```

Use ABBA then BAAB launch order, with A as control and B as candidate.
That gives eight measured samples per build. Compare medians and adjacent
launch pairs. The last Xe-Forge comparison required a favorable median and
at least three wins in four pairs. Keep raw samples and repeat close calls.

**Profile separately.** The last candidate profile spent about 10.46 ms/token
across Q8 projections, 8.42 in Q5_K, 5.59 in IQ4_XS gate/up, 5.57 in the Q6_K
output head and 3.13 in Q4_K down. It counted 2,603 MB of weights per token.
For Q8, measure each projection shape. The 4096 → 2048 projection accounted
for most of the latest Q8 gain, moving from 5.40–5.41 to 5.19–5.24 ms/token.
Use these costs to prioritize experiments and confirm any gain with PP512
and TG128. See the [earlier Xe kernel tuning guide](simd8-performance.md).

### Local evidence

The ignored `evidence/` and `build/` directories are local to the tuning
machine. The summary above is usable without them. Under
`evidence/routewave-57f9afc/`, `base.patch` captures the control,
`change.patch` the final tuning step and `candidate.patch` the full
performance diff from `57f9afc`. The directory also contains `sha256.txt`,
`timing.txt`, raw benchmark JSON, `diag-*.log`, `wide.cpp` and `wide.log`.
The wide checker reads `build/kl-57f9afc/*.ids`. Preserve the fixtures and
checker before cleaning local builds.

Earlier experiment directories under `evidence/` share the suffix `-57f9afc`.
Use `common-math` and `q5-row` for arithmetic parity, `q8-moe`, `qi`,
`hcnext` and `compact` for row kernels, `multi` and `rownext` for verification
and DeltaNet, `nextrow` for rejected trials and `rowbatch` for command lists.
