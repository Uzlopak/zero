# Row 6b shared NVFP4 prefixes

The [server](../src/serve/backend_qwen4.cpp) can share attention KV for
a verified text fork in a multi-slot RAM cache. The [producer](../src/runner/prefix_checkpoint.cpp)
copies the completed K and V rows once into one immutable Level Zero device
allocation. It becomes a reader alongside the other branches. Attaching
an existing prefix copies zero attention KV bytes. Each branch writes
only its private tail, including the parent after publication.

The [runner](../src/runner/state.cpp) keeps the original token positions.
Recurrent state, convolution history and raw and pooled index keys stay
private. At a nested fork, the root remains shared and only the additional
rows are copied along with the mutable snapshot. Named saves materialize
one temporary host copy per root without changing the live layout or file
format. The pool charges a shared allocation once until the last reader
releases it. The producer drops its redundant references to earlier periodic
snapshots before reserving a complete replacement. Otherwise a 30,000-token
publication could miss in a 512 MiB pool even after every old entry was evicted.

The fast path needs compatible packed NVFP4 text slots in one sequence
group, with resident experts and no speculation, taps, tracing or disk cache.
Unsupported layouts and insufficient publication headroom keep the
[row 6a private path](private-kv-copy.md). No driver change or physical
page alias is required. Existing contiguous graphs handle unshared requests.
Changing a binding invalidates affected joint, combined and split graphs.

The server uses shared KV when at least one attention buffer can release
a complete mapping. The first mapping stays in each slot to preserve
recorded pointer arguments. With 2 MiB mappings and 288 bytes per row,
7,282 tokens cross that boundary. The decision uses the actual mapping
size, row stride and prefix length. At smaller sizes the server still
prefills once and restores privately. The replay-only `--force-shared-kv`
flag exercises these smaller splits.

Each head stores 144 bytes per key or value. With two KV heads, one
layer shares 576 bytes per prefix token, or 9 MiB at 16,384 tokens.
Count the full retained allocation even for a shorter prefix. A recorded
batch pins its storage until destruction, including the final queue drain.
Rows hold a weak reference to the sequence group because the group can
itself own recorded batches. Both the context and live group must match
at attachment. Rebuild commands if a captured address or bound changes.

The [append kernel](../studio/attn_prep_split_nvfp4/attn_prep_split_nvfp4.cl)
rotates at the absolute position and subtracts the boundary only when
writing KV. The [attention kernels](../studio/_opencl/attn_nvfp4_body.clh)
keep the same 64-row chunks and reduction order as the contiguous path.
QSA supplies sorted positions. Each chunk computes the split once and
keeps byte offsets in shared local memory. The two value loops consume
prefix and private rows in order. Both assembly loops fetch eight rows
at a time. Sparse attention handles four remaining rows together when
possible. Both paths finish any shorter remainder one row at a time.
Attention uses logical subgroup 8 and preparation uses logical subgroup
16 on the Arc 140T. All four use 128 GRFs with zero reported spills
and zero private memory. Arc 140T executes SIMD8 natively. The build
assembles the hand-edited Xe sources. The OpenCL files retain the
compiler controls for [paired comparisons](simd8-performance.md).

* [Append](../shaders/qwen4/attn/attn_prep_split_nvfp4/.text.attn_prep_split_nvfp4.asm)
  reuses the head's surface selection and fetches both normalization
  blocks before the reduction completes. Integer gathers align the
  original pairs for the FP32 reduction tree. Changing the tree can
  change individual RoPE bits.
* [Grouped append](../shaders/qwen4/attn/attn_prep_split8_nvfp4/.text.attn_prep_split8_nvfp4.asm)
  processes eight query heads per workgroup at eight or more tokens.
  The heads reuse the same normalization weights and sine and cosine.
  Each subgroup publishes eight consecutive head sums in one SLM store.
  The final reduction uses one native SIMD8 lane per head, preserving
  the order within each head. Each KV head still has its own workgroup.
* [Dense attention](../shaders/qwen4/attn/attn_g8_dual_nvfp4/.text.attn_g8_dual_nvfp4.asm)
  computes the first byte offset once per span. It derives rows four to
  seven from the first four offsets and advances by eight row strides.
  The prefix and tail use separate surfaces.
* [Sparse attention](../shaders/qwen4/attn/attn_qsa_dual_nvfp4/.text.attn_qsa_dual_nvfp4.asm)
  and dense attention gather eight scale bytes in one SIMD8 load. Each
  subgroup loads eight rows of eight contiguous head coefficients from
  SLM in two transactions. It issues all eight code loads before waiting
  for the scale bytes. Rows four to seven reuse the decode registers
  after the first four rows have updated each head in order. In the
  four-row remainder, lanes 4–7 repeat the first four scale addresses.

## Reproduce

Run [the benchmark script](../scripts/bench_split_kv.sh) from the repository
root in the normal Level Zero build environment. Set `MODEL` and `PLE` as
in the [row 0 setup](agent-replay-results.md#setup). Each suite builds
its executables, creates fresh fixtures and writes commands, hashes and
local results under `build/multi-agent-cache/6b/run.*`.

```bash
scripts/bench_split_kv.sh build     # Compile only
scripts/bench_split_kv.sh layers    # Dense and sparse attention, no model required
scripts/bench_split_kv.sh isa       # OpenCL controls vs hand-edited Xe, including append
scripts/bench_split_kv.sh grf       # Same assembly with 128 vs 256 registers per thread
scripts/bench_split_kv.sh fork      # Capture, attach, append, decode, cleanup and named saves
scripts/bench_split_kv.sh verify    # Cold logit comparison and sampled continuation
scripts/bench_split_kv.sh waves     # Short and long service forks, unrelated traffic
BASELINE_DIR=/path/to/row-6a/build scripts/bench_split_kv.sh controls
```

To recompute the server tables without running the model, pass the output
directory printed by `waves` or `all` to `scripts/bench_split_kv.sh --summarize DIR`.
The report checks both arms of the warmup and all five measured pairs,
including evaluated tokens, cached tokens and the number of shared slots.
It reports the median of the five per-wave medians for queue time and TTFT.
Request p95 pools individual requests and requires at least 100 per arm.
Retained bytes include committed pages and unique checkpoint allocations.

The `isa` suite builds the three OpenCL controls with `ocloc compile`
for `arl-h` in the output directory. It leaves the assembly sources alone.
The compiler control handles one head per group. To compare against a
previous split build, set `KERNEL_BASELINE_DIR` to its frozen `ze`
directory. A control without the grouped module uses the one-head grid.
Both arms use the same executable and logical rows. For append the benchmark checks the query bytes
and both packed tail buffers. For attention it compares all partials.

Use `all` with `BASELINE_DIR` to run every suite. The separate build of
`90270e7` needs `zero` and `qwen4_agent_replay` for the solo and fixed
throughput controls. The other comparisons select both paths in one
process. Run timings on an idle GPU. To reproduce the layer tests directly,
use the following commands.

```sh
cmake -S . -B build
cmake --build build --parallel 4 --target split_kv_test qwen4_ze_kv_test qwen4_split_kv_bench
ctest --test-dir build -R '^(split_kv|qwen4_ze_kv|attn_nvfp4_generated|ze_asm_attn_.*(dual|split8?)_nvfp4)$' --output-on-failure
out=build/multi-agent-cache/6b
mkdir -p "$out"
for variant in dense-1984-1 dense-1984-64 qsa-4096-1 qsa-4096-64 qsa-7281-1 \
               qsa-16384-1 qsa-16384-64 dense-1024-1-1023 qsa-4096-1-4096 qsa-16384-1-2048
do
  build/qwen4_split_kv_bench build/ze "$variant" "$out/$variant.csv" || exit 1
done
```

The [fork test](../src/layers/split_kv_test.cpp) compares every partial
byte with contiguous attention for two distinct tails at 16 boundaries,
including empty spans, poisoned slack and partial chunks. It drops the
owner before submission and abandons an in-flight replay. The
[append test](../src/layers/kv_test.cpp) checks query bits, packed
K and V, guard rows and rejected writes against the existing CPU-checked
fixture at 1, 7, 8 and 9 tokens.

## Isolated results

The [benchmark](../src/bench/split_kv.cpp) takes a mode, prefix length,
query count and optional prior private history. It uses synthetic NVFP4
rows, two KV heads and 32 runs. Sparse lists sample 512 four-token
blocks across the context plus the unfinished block. Both arms use the
same queries and logical rows. Before and after timing, the benchmark
compares all partials bit for bit.

Arc 140T, installed driver, contiguous binaries from `90270e7`. After
four warmup pairs, 24 unprofiled pairs alternate order. Times are median
host submission through GPU completion in microseconds per attention
dispatch. One submission contains 16 single-query dispatches or two
64-query dispatches. The ratio is the median paired contiguous time
divided by split time, with the observed middle half in parentheses.
Values above one favor split attention.

| Mode | Prefix | Private history | Queries | Contiguous µs | Split µs | Paired ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| dense | 1024 | 1023 | 1 | 37.99 | 32.10 | 1.18 (1.15–1.19) |
| dense | 1984 | 0 | 1 | 37.97 | 31.84 | 1.19 (1.19–1.20) |
| dense | 1984 | 0 | 64 | 2531.21 | 1593.14 | 1.62 (1.55–1.68) |
| qsa | 16384 | 2048 | 1 | 52.77 | 39.91 | 1.33 (1.32–1.34) |
| qsa | 16384 | 0 | 1 | 52.85 | 39.16 | 1.35 (1.34–1.39) |
| qsa | 16384 | 0 | 64 | 2181.21 | 1550.89 | 1.41 (1.40–1.45) |
| qsa | 4096 | 4096 | 1 | 54.75 | 41.13 | 1.33 (1.32–1.35) |
| qsa | 4096 | 0 | 1 | 45.92 | 33.75 | 1.35 (1.34–1.36) |
| qsa | 4096 | 0 | 64 | 1938.64 | 1425.80 | 1.36 (1.34–1.38) |
| qsa | 7281 | 0 | 1 | 53.02 | 39.37 | 1.34 (1.33–1.36) |

The first implementation selected a 64-bit pointer per value row. At
16,384 tokens, a single sparse query took 57.07 µs against 45.92 µs
contiguous in that run. Optimizing only prefix reads still cost about
7% with 2,048 private history tokens. Applying the same loop changes to
both spans recovered that loss. These ratios include the loop changes.
They do not isolate the effect of sharing alone.

### Hand scheduling against the OpenCL controls

The `isa` comparison holds the split layout fixed. The ratio is the
paired compiler time divided by the time for the maintained assembly.
Append uses 128 dispatches per submission at one token and 32 otherwise.
The benchmark calls a gain clear when the lower quartile reaches 1.02.

| Mode | Prefix | Private history | Queries | Compiler µs | Assembly µs | Paired ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| dense | 1024 | 1023 | 1 | 30.37 | 27.07 | 1.12 (1.12–1.13) |
| dense | 1984 | 0 | 1 | 32.03 | 29.45 | 1.09 (1.07–1.10) |
| dense | 1984 | 0 | 64 | 1498.97 | 1368.83 | 1.09 (1.08–1.11) |
| dense | 1984 | 1984 | 64 | 2777.96 | 2489.80 | 1.11 (1.11–1.15) |
| prep | 16384 | 0 | 1 | 3.62 | 3.40 | 1.06 (1.06–1.07) |
| prep | 16384 | 0 | 4 | 4.45 | 4.29 | 1.05 (1.04–1.06) |
| prep | 16384 | 0 | 7 | 4.71 | 4.54 | 1.04 (1.03–1.05) |
| prep | 16384 | 0 | 8 | 5.24 | 4.10 | 1.33 (1.32–1.35) |
| prep | 16384 | 0 | 16 | 6.80 | 4.29 | 1.56 (1.55–1.59) |
| prep | 16384 | 0 | 32 | 11.77 | 7.36 | 1.60 (1.59–1.62) |
| prep | 16384 | 0 | 64 | 17.42 | 11.41 | 1.53 (1.52–1.54) |
| prep | 16384 | 0 | 128 | 29.59 | 19.38 | 1.55 (1.50–1.60) |
| prep | 16384 | 0 | 256 | 125.92 | 125.16 | 1.01 (1.00–1.01) |
| qsa | 4096 | 0 | 1 | 41.41 | 39.11 | 1.05 (1.04–1.06) |
| qsa | 4096 | 0 | 64 | 1532.41 | 1406.62 | 1.09 (1.09–1.09) |
| qsa | 4096 | 4096 | 1 | 37.57 | 35.45 | 1.05 (1.04–1.07) |
| qsa | 4096 | 4096 | 64 | 1547.36 | 1433.62 | 1.08 (1.07–1.09) |
| qsa | 7281 | 0 | 1 | 37.69 | 35.98 | 1.05 (1.02–1.07) |
| qsa | 16384 | 0 | 1 | 38.13 | 35.25 | 1.06 (1.04–1.06) |
| qsa | 16384 | 0 | 64 | 1612.10 | 1489.05 | 1.07 (1.07–1.08) |
| qsa | 16384 | 0 | 128 | 3038.09 | 2838.78 | 1.08 (1.04–1.08) |
| qsa | 16384 | 2048 | 1 | 36.37 | 34.93 | 1.04 (1.04–1.05) |

At 8–128 tokens grouped append reached 1.33–1.60× the throughput of
the compiler's single-head control. At 256 tokens they tied. The paired
ratios were 1.09–1.12 for dense attention and 1.04–1.09 for sparse
attention. These timings exclude QSA selection, merge, fork setup
and scheduling.

### Register budget

The `grf` suite assembles the same schedule twice. In a temporary copy
it changes the register count from 128 to 256, the EU thread count from
eight to four and the end-of-thread payload register to r255. The loader
checks the expected register count, logical subgroup size, spills and
private memory in each arm. The ratio below is 128-GRF time divided by
256-GRF time. Values below one favor 128 GRFs.

| Mode | Prefix | Private history | Queries | 128 GRF µs | 256 GRF µs | Paired ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| dense | 1984 | 0 | 1 | 26.88 | 35.44 | 0.78 (0.78–0.78) |
| dense | 1984 | 0 | 64 | 1371.57 | 1935.59 | 0.71 (0.70–0.72) |
| prep | 16384 | 0 | 1 | 3.06 | 3.05 | 1.00 (0.99–1.01) |
| prep | 16384 | 0 | 4 | 4.54 | 5.45 | 0.86 (0.84–0.87) |
| prep | 16384 | 0 | 7 | 4.86 | 6.18 | 0.79 (0.78–0.79) |
| prep | 16384 | 0 | 8 | 4.10 | 4.10 | 1.00 (0.99–1.00) |
| prep | 16384 | 0 | 16 | 4.87 | 4.81 | 1.00 (1.00–1.02) |
| prep | 16384 | 0 | 32 | 6.97 | 8.10 | 0.85 (0.84–0.85) |
| prep | 16384 | 0 | 64 | 11.61 | 13.62 | 0.85 (0.84–0.86) |
| prep | 16384 | 0 | 128 | 20.99 | 24.73 | 0.83 (0.81–0.86) |
| prep | 16384 | 0 | 256 | 124.55 | 124.92 | 1.00 (0.99–1.01) |
| qsa | 16384 | 0 | 1 | 34.32 | 35.53 | 0.97 (0.95–0.97) |
| qsa | 16384 | 0 | 64 | 1538.24 | 2159.85 | 0.71 (0.69–0.72) |
| qsa | 16384 | 0 | 128 | 2831.11 | 4114.31 | 0.69 (0.68–0.70) |

An eight-row trial using separate decode registers for both halves also
lost to the four-row 128-GRF control at 64 queries. Reusing the first
half's registers let the eight-row schedule retain eight hardware threads
per EU. This version beat the four-row control on both attention paths.
Interleaving the second unpack with the first head updates tied or lost.
Reading unsigned bytes directly in the shifts moved the medians by less
than 1%. Both follow-up trials were discarded.

Increasing the workload also matters. The following Xe-Forge trials
compared larger 256-GRF tiles with the tuned eight-row 128-GRF attention
control. Each entry is the median of 24 paired control/candidate time
ratios. Dense attention used a 1,984-token prefix and QSA used 16,384.
The first trial was hand-scheduled Xe. The others used OpenCL screening
builds with `-cl-intel-256-GRF-per-thread`.

| Work per thread or subgroup | Dense 1 | Dense 64 | QSA 1 | QSA 64 |
|---|---:|---:|---:|---:|
| 16 value rows, next eight loads overlap current accumulation | 0.79 | 0.72 | 0.99 | 0.72 |
| Two keys per query load | 0.79 | 0.71 | 0.93 | 0.67 |
| Two keys and two adjacent value bytes, 64 work-items | 0.91 | 0.68 | 0.74 | 0.85 |
| Four keys decoded eight channels at a time | 0.82 | 0.77 | 1.01 | 0.75 |
| Four staged keys and two adjacent value bytes, 64 work-items | 0.95 | 0.87 | 0.89 | 0.99 |

Expanding all four keys at once spilled 64 bytes in dense attention and
224 bytes in QSA. Staging one packed word at a time eliminated the spills.
None of the larger attention tiles gave a repeatable advantage.

For append, the `grf` suite also compares the tuned one-head 128-GRF
assembly with eight heads per workgroup at each register budget. The
prefix is 16,384 tokens. Values above one favor grouping. Each entry
is the median of 24 paired one-head/eight-head time ratios.

| Appended tokens | Eight heads, 128 GRFs | Eight heads, 256 GRFs |
|---:|---:|---:|
| 8 | 1.24 | 1.25 |
| 16 | 1.46 | 1.49 |
| 32 | 1.51 | 1.28 |
| 64 | 1.43 | 1.23 |
| 128 | 1.51 | 1.25 |
| 256 | 1.01 | 1.00 |

Grouping helped at both budgets. The same work fits in 128 GRFs and
performed best at 32–128 tokens. At one token both grouped kernels lost
about 5% in screening. Dispatch keeps the single-head path below eight
tokens and uses 128 GRFs throughout.

## Server comparisons

The [paired replay](../src/bench/kv_waves.cpp) alternates the row 6a
optimized host restore and shared KV on one loaded model. It clears slot
history, checkpoint membership, old dynamic graphs and extra state pages
between waves. For a simultaneous fork the harness admits the first
producer, waits for all followers to reach admission, then starts prefill.
This keeps the work identical. Production does not delay a producer for
potential followers. A request arriving after its boundary was issued can
still perform an independent prefill. Unrelated requests retain normal
arrival order. The harness checks output IDs, finish reasons and cached
token counts, with per-request boundaries for controlled forks.

The [isolated fork benchmark](../src/bench/shared_copy.cpp) rotates among
host restore, pinned device copy and shared reads. It starts each arm from
the same fixture, times publication through the last runnable child, then
appends one token per branch including the parent. It compares all logit
bits after that append and after eight more decode steps. The first shared
wave also evicts the root, resets its producer, forks a child again and
checks the next logits after both a nested restore and a named save/load.

### Isolated forks

Arc 140T with the [row 0 model and driver](agent-replay-results.md#setup),
profiling off, all experts resident. Times are medians in milliseconds
over five rotations after discarding rotation zero. Runnable and first
append are cumulative from the start of capture. Decode is per token.
Cleanup includes eviction, parent reset and child resets. Before each arm
the benchmark returns excess pages and discards dynamic graphs. Page
counts cover committed sequence backing after the append. They exclude
the seed, weights, scratch and the separate checkpoint.

| Prefix | Children | Path | Capture | Runnable | First append | Decode | Cleanup | Pages, MiB |
|---:|---:|---|---:|---:|---:|---:|---:|---:|
| 4,096 | 1 | Host | 16.05 | 19.46 | 144.36 | 46.08 | 4.00 | 200 |
| 4,096 | 1 | Device copy | 15.19 | 18.55 | 145.60 | 46.29 | 4.02 | 200 |
| 4,096 | 1 | Shared | 12.79 | 15.78 | 142.92 | 45.68 | 23.42 | 200 |
| 16,384 | 3 | Host | 32.40 | 251.11 | 576.03 | 48.21 | 8.03 | 960 |
| 16,384 | 3 | Device copy | 33.68 | 301.46 | 672.21 | 49.01 | 7.50 | 960 |
| 16,384 | 3 | Shared | 43.62 | 162.76 | 463.35 | 47.91 | 38.87 | 640 |

At 16,384 tokens, publishing 90 MiB once removed 90 MiB of KV transfers
per child. Each child restored 148.09 MiB of other state. The total
checkpoint remained 238.09 MiB. The shared arm finished the first append
sooner in all five rotations, with large variation in page setup time.
Cleanup cost an extra 31 ms at the median. At 4,096 tokens the comparable
22.5 MiB publication released no pages and cleanup erased the small
first-append gain.

These fork timings preceded manual instruction scheduling. Repeating the
16,384-token case with the four-row assembly gave 526, 566 and 422 ms to
first append for host restore, device copy and shared reads respectively.
The eight-row kernel comparison above isolates the subsequent change.

### Correctness and short requests

The four 320-token forks, four 4,096-token forks, and five sampled turns
including a return matched the row 6a logit files byte for byte. Selected
IDs, cached and evaluated token counts, and finish reasons agreed. Cold
comparisons serialize logit reads. The cross-slot restore at 4,096 tokens
moved 88,440,832 bytes instead of 112,033,792. At 320 tokens it moved
67,899,392 bytes instead of 69,742,592. Both checks exercised the shared
path even though production would use private KV at these lengths.

Each timing comparison discards a warmup and alternates five measured
pairs. The short fork and unrelated controls use four slots and a
1,024-token context. Solo uses one slot and separate builds. The table
lists medians with the row 6a control first. The unrelated p95 pools
120 requests per arm.

| Workload | Workflow, s | Median TTFT, ms | Request p95, ms | Evaluated tokens |
|---|---:|---:|---:|---:|
| Solo | 2.060 / 2.068 | 191 / 190 | — | 355 |
| 320 shared, forced | 2.700 / 2.737 | 1,729 / 1,804 | — | 384 |
| Unrelated | 22.762 / 22.876 | 1,943 / 1,943 | 4,887 / 4,748 | 7,680 |

The 320-token comparison retained 320 MiB of state pages on both paths.
Forcing a split increased median workflow time by 37 ms, so the server
keeps the original private layout for these requests. No unrelated request
attached a shared prefix. With sharing enabled, the unrelated workflow
median was 0.5% higher and median TTFT was unchanged to the millisecond.
Request p95 was 2.8% lower across 120 requests per arm. The earlier 2.6%
p95 increase did not repeat, as in [row 6a](private-kv-copy.md#unrelated-request-latency).

### Single-slot throughput

The fixed `zero bench` control uses NVFP4, resident experts, seed 42,
PP512 and TG128. A single slot always uses the unchanged contiguous
kernels, so this measures possible regressions outside shared dispatch.
Across four launches per build with five measurements each, pooled
medians were 655.52 versus 653.68 tokens/s for prefill and 22.74 versus
22.72 for generation. The first candidate launch overlapped a CPU build.
The last two isolated pairs reversed launch order. Their prefill means
were 663.28 versus 666.06 and 669.03 versus 672.17 tokens/s. Generation
averaged 22.98 versus 23.02 and 22.93 versus 22.97 tokens/s. These runs
show no consistent speed change.

### Four agents sharing 30,000 tokens

The final sweep used eight-row attention, grouped append, a 30,720-token
context and a 400 MiB checkpoint pool per server. An earlier 512 MiB run stopped
when the private arm fell 2,129,920 bytes short of its memory reserve.
Both arms were rerun with the smaller pool, unchanged memory guard and
all experts resident. After a discarded warmup, five alternating pairs
matched output IDs, finish reasons and cache boundaries. Every wave
evaluated 30,064 tokens. Each of three followers reused 30,000 tokens.
The four private continuations each added 16 prompt tokens, above the
eight-token threshold for grouped append. Each agent generated four tokens.

| Median per wave | Private KV | Shared KV |
|---|---:|---:|
| Workflow | 57.826 s | 57.459 s |
| Time to first token | 56.749 s | 56.409 s |
| Queue wait | 54.772 s | 54.693 s |
| Committed state pages | 1,520 MiB | 880 MiB |
| State pages plus unique checkpoint allocations | 1,903.56 MiB | 1,263.53 MiB |

Shared KV finished 103–850 ms sooner in all five pairs. The difference
between workflow medians was 367 ms (0.63%). This measures the full
shared path against private restore. The [kernel comparisons](#register-budget)
isolate the effect of grouping heads. The main gain was 640 MiB less
committed state across the four slots (42%). The last row counts the
172,800,000-byte publication once. These post-wave totals exclude
weights, scratch and temporary peak allocations.
