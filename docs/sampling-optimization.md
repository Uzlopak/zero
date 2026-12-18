# GPU sampling performance on the Arc 140T

## SIMD8 follow-up for standalone typical sampling

The [native assembly](../shaders/common/typical_probe/.text.typical_probe.asm)
now issues eight independent 32-byte reads before it consumes the first
result. Each SIMD8 subgroup reads eight consecutive logits per message,
then advances 256 IDs. The mass and cutoff passes keep each lane's FP32
addition order and the original reduction tree. The cutoff pass predicates
the sum, avoiding a branch for each group of eight distances. A masked
loop handles the tail. The combined five-filter path is unchanged.

| Typical p 0.9 | Before | After | Change |
| --- | ---: | ---: | ---: |
| Median TG64 | 23.43 | 23.60 | +0.74% |
| Mean TG64 | 23.42 | 23.53 | +0.49% |
| Median PP128 | 454.39 | 457.62 | +0.71% |
| Mean PP128 | 445.89 | 456.64 | +2.41% |

These are tokens/s from [12 samples per version and phase](typical-simd8-samples.csv)
with the fully resident configuration below. The same executable ran the
two kernel directories in ABBA then BAAB order, three repetitions per
launch. Only `typical_probe.bin` differed, from SHA-256 prefix
`71092293be24` to `c36c75623ca0`. All four pairs improved mean TG64.
PP128 varied more and one baseline sample fell to 400.75 tokens/s.

In separate GPU traces on 35 captured rows, the mean time for the nine
typical dispatches fell from 1.54 to 0.68 ms. All 248,320 output scores
per row matched the general GPU path bit for bit. The loaded kernel uses
128 GRFs, 9 KiB of SLM and no spills or private scratch. The
[boundary tests](../src/runner/compact_test.cpp) include vocabulary sizes
2,055, 2,056, 2,057 and 248,320. The first eight-lane subgroup can use
the new loop at 2,056 because the tail still needs eight valid IDs.
On the code prompt described below, plain and MTP generation each matched
the previous assembly's 24 token IDs. MTP again accepted 17 of 22 proposals
with identical counts at every draft position.

### Native kernel review

Level Zero reported subgroup size 8, 128 GRFs and zero spill and private
bytes for each of the ten new kernels. The table groups them by use.

| Kernel | SLM bytes per workgroup | Assembly checked |
| --- | ---: | --- |
| `typical_probe` | 9,216 | Ordered block reads, distance bounds, masked tail |
| `sampler_compact` | 7,168 | Subgroup prefix counts, atomic reservation, 256-ID limit |
| `sampler_shortlist` | 4,128 | Bias write fence and fallback for crowded ties |
| `sampler_chain` | 34,848 | Histogram storage, reductions and global fences |
| `advanced_dry` | 0 | Per-row history bounds, breaker starts and atomic maximum |
| `sampling_report` | 2,048 | Top-token reduction and 21-entry output stride |
| `grammar_stack` | 0 | Step limits and overflow reporting |
| `synthetic_accept` | 0 | Seven thresholds and the eight prefix lengths |
| `advanced_filter`, `sampling_filter` | 2,080 each | Radix counts in the GPU comparison kernels |

**DRY window correction.** The [breaker pass](../shaders/common/advanced_dry/.text.advanced_dry.asm#L420)
records the latest relevant start of any breaker ending in a token. Zero
means no match. Otherwise the byte holds the start index plus one, capped
at eight. The host retains at most one window plus seven extra tokens, so
every [row start](../shaders/common/advanced_dry/.text.advanced_dry.asm#L57)
is between zero and seven. A breaker applies exactly when its byte exceeds
the row start. This keeps the original one-byte allocation per token and
two dispatches. The [regression tests](../src/runner/advanced_test.cpp)
cover a breaker crossing the left boundary, overlapping patterns in either
order and two matches ending at different byte offsets within one token.

A separate randomized check compared 2,520 verification rows with
single-row GPU decoding, using two to eight rows and variable-length token
strings. Every score matched bit for bit.

The [DRY correction measurements](dry-window-samples.csv) used all five
filters and fully resident experts with the settings below. Only
`advanced_dry.bin` changed, from SHA-256 prefix `e8d2f33e5a21` to
`c86dfbff8ebf`. Across 12 samples per version in ABBA then BAAB order,
median TG64 was 22.21 before and 22.85 tokens/s after. Median PP128 was
414.64 and 421.40 tokens/s respectively. Both versions ran more slowly
than in the earlier measurements below. Run-to-run variation was large,
so these measurements do not establish a speedup. Fixed-input timing uses
the default breakers. The multi-token boundary case is covered separately
by the verification tests.

## Fully resident filter update

**All five filters averaged 24.00 tokens/s with every expert resident.**
The slowest of six TG64 measurements was 23.90 tokens/s. Typical sampling
alone averaged 23.43 tokens/s, with a minimum of 23.34. All measurements
used the Arc 140T, Qwen4-35B-A3B UD-IQ4_XS, its Q8_0 engram, FP32 state
and a single sequence on 2026-12-18.

| Selection | PP128 before | PP128 after | TG64 before | TG64 after | TG change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Temperature and top-p | 467.02 ± 2.44 | 460.15 ± 11.44 | 23.94 ± 0.04 | 23.92 ± 0.05 | −0.1% |
| Typical p 0.9 | 459.18 ± 9.18 | 463.83 ± 5.19 | 22.85 ± 0.05 | 23.43 ± 0.05 | +2.5% |
| All five, default order | 436.71 ± 26.49 | 458.91 ± 9.58 | 22.47 ± 0.06 | 24.00 ± 0.06 | +6.8% |

Values are means and sample standard deviations in tokens/s. The two
builds ran in both orders, three repetitions per invocation, without
profiling or speculation. The [72 individual measurements](resident-filter-samples.csv)
include the first repetition of every process. Each JSON report recorded
a zero expert slot limit, no streaming file and no expert reads. The
baseline executable had SHA-256 prefix `fbeab5641f90` and the candidate
`3763840f0203`. Both ran with their matching kernel directories.

The all-filter result is close to the sampled control. The difference
of 0.08 tokens/s is too small to conclude that enabling filters makes
decoding faster. PP128 varies more between runs and does one selection
per prompt. TG64 does one per token and better isolates filter cost.

### What changed

- In the default order, [one GPU path](../shaders/common/sampler_compact/.text.sampler_compact.asm)
  applies DRY while finding the maximum, then gathers the tokens that
  meet min-p. Top-k preserves the maximum, so its intersection with min-p
  is unchanged. For up to 256 gathered tokens per row, the GPU applies
  top-k, typical and XTC locally. It restores the original per-lane
  addition order and token-ID tie order after the parallel gather. If
  any row exceeds 256 candidates, the entire batch uses the existing
  exact selection kernels after DRY. Custom orders keep the general path.
- [Standalone typical sampling](../shaders/common/typical_probe/.text.typical_probe.asm) splits
  the histogram across 128 workgroups. Three rounds suggest a cutoff.
  Exact FP32 sums check that suggestion and narrow the bounds until the
  crossing distance is known. The original tie blocks resolve equal distances.
- [DRY history](../src/runner/advanced.cpp) of up to 1,024 token IDs travels
  in the control buffer already bound to the GPU. This removes a separate
  transfer per token for short windows. Larger histories use device memory.

The [comparison test](../src/runner/compact_test.cpp) checks the optimized
paths against the general GPU graph bit for bit, including ties, masked
rows, several winning IDs in one lane, eight-row batches and the 256-to-257
candidate transition. The [independent reference](../src/runner/advanced_test.cpp)
also checks changes between inline and longer DRY histories.

A separate GPU comparison against the pre-change implementation matched
every score bit for bit across 226 eight-row batches with 12,289 scores
per row. It varied the filter settings, seeds and DRY history lengths.

For [real generation](generation-benchmark.md), both builds used the
176-token [code prompt](../prompts/bench-code.txt), seed 42, a 256-token
context and fully resident experts. Plain and MTP ran separately to stay
within the memory guard. With typical alone and with all five filters,
each mode reproduced all 24 baseline token IDs. MTP also matched at every
draft position, accepting 17 of 22 proposals in each case.

### Reproduce with all experts resident

Set `MODEL` and `PLE` as in the [run guide](../README.md#run-qwen4).
Run each build with its matching `ze` directory. Repeat in reverse build
order and compare the `results[].samples` fields.

```bash
resident_filters() {
  build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
    -p 128 -n 64 -r 3 --seed 42 --temp 0.7 --top-p 0.9 -o json "$@"
}
resident_filters
resident_filters --typical-p 0.9
resident_filters --dry-multiplier 0.8 --dry-penalty-last-n 512 \
  --top-k 40 --min-p 0.05 --typical-p 0.9 \
  --xtc-probability 0.5 --xtc-threshold 0.1
```

## Earlier filter measurements

The rest of this report covers the previous implementation, which served
as the baseline above. It includes a comparison with disk-backed experts.

**Default `zero bench` averaged 24.40 tokens/s for TG128** and 671.66
tokens/s for PP512 on Qwen4-35B-A3B UD-IQ4_XS. Five unprofiled repetitions
used greedy decoding, seed 0 and all experts resident. TG128 ranged from
24.27 to 24.48 tokens/s. The earlier 19 tokens/s results used a disk-backed
expert cache limited to 96 slots per layer.

### All experts resident

The following measurements use the [historical resident benchmark](expert-streaming.md#direct-io-versus-buffered-reads-with-eight-workers)
settings of `-p 128 -n 64 -r 3 --seed 42`. Each entry is the mean and
sample standard deviation in tokens/s. Sampled runs use temperature 0.7
and top-p 0.9. The [individual measurements](sampling-residency-samples.csv)
also include the default run and the cache comparison below.

| Selection | Build | PP128 | TG64 |
| --- | --- | ---: | ---: |
| Greedy | Optimized | 458.12 ± 11.13 | 24.44 ± 0.09 |
| Temperature and top-p | Optimized | 463.34 ± 7.31 | 23.94 ± 0.05 |
| Typical p 0.9 | Original | 455.32 ± 2.77 | 20.45 ± 0.01 |
| Typical p 0.9 | Optimized | 462.08 ± 7.19 | 22.83 ± 0.05 |
| All five, default order | Original | 450.81 ± 0.97 | 19.43 ± 0.24 |
| All five, default order | Optimized | 455.74 ± 4.93 | 22.43 ± 0.10 |

Typical sampling gained **11.6%** over its original implementation and
remained 4.6% below the sampled control. All five filters gained **15.4%**
and remained 6.3% below that control.

### What accounted for the earlier 19 tokens/s?

The same optimized executable ran each pair with identical synthetic
inputs, seed 42, temperature 0.7 and top-p 0.9. Only the expert slot
limit changed. Zero keeps all expert weights resident by default. With
96 slots per layer it reads missing experts from disk during inference.

| Selection | Repetitions | 96 slots | All resident |
| --- | ---: | ---: | ---: |
| Temperature and top-p, TG32 | 4 | 19.64 | 23.92 |
| With typical p 0.9, TG32 | 4 | 19.07 | 22.85 |
| Temperature and top-p, TG64 | 3 | 17.66 | 23.94 |

On TG32, residency accounted for a 4.28 tokens/s difference even with
the extra filters off. Adding typical sampling with all experts resident
cost 1.07 tokens/s. The disk-backed TG64 runs read 934, 724 and 724
experts. The longer replay therefore still incurred frequent misses after
the first repetition. This cache holds expert weights and is independent
of [RAM prompt checkpoints](disk-cache.md).

### Before and after with 96 expert slots per layer

Each value is the mean of four unprofiled [fixed-input runs](inference-benchmark.md)
in tokens/s on 2026-12-18. PP128 reads 128 prompt tokens and makes one
selection. TG32 makes 32 selections. The control uses temperature 0.7,
top-p 0.9 and no extra filters. The last column compares each new result
with the new control. The [112 individual measurements](sampling-optimization-samples.csv)
include the first repetition.

| Filters | PP128 before | PP128 after | TG32 before | TG32 after | TG change | TG vs control |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Control | 206.26 | 204.60 | 19.68 | 19.64 | -0.2% | +0.0% |
| Typical p 0.9 | 202.47 | 206.19 | 17.13 | 19.07 | +11.3% | -2.9% |
| Top-k 40 and min-p 0.05 | 206.51 | 207.04 | 19.25 | 19.63 | +1.9% | -0.1% |
| DRY 0.8, window 512 | 205.34 | 206.27 | 18.72 | 19.11 | +2.1% | -2.7% |
| XTC 0.5, threshold 0.1 | 207.33 | 205.25 | 19.29 | 19.43 | +0.7% | -1.1% |
| All five, default order | 204.66 | 205.10 | 16.48 | 18.75 | +13.8% | -4.5% |
| All five, alternate order | 200.74 | 204.51 | 16.15 | 18.30 | +13.3% | -6.8% |

The first TG run read 526 experts in every case. The next three read
110, 109 and 109. Excluding that first run, typical sampling went from
18.11 to 20.04 tokens/s and the new control averaged 20.68. Every PP run
read 598 experts. The small differences for XTC and prefill are within
the variation seen across runs. Four samples do not establish a speedup
for those cases.

The default order is DRY, top-k, min-p, typical and XTC. The alternate
order is DRY, typical, XTC, top-k and min-p. They can select different
tokens. Both comparisons preserve the requested order.

### How the GPU finds the cutoff

- **Typical sampling** used to scan the entire vocabulary for each of
  31 distance bits. The [new search](../shaders/common/sampler_chain/.text.sampler_chain.asm)
  computes mass and expected shifted logit together. On dense rows it
  uses a 32-bin histogram to propose distances. Only the original FP32
  additions, in the same lane order and reduction tree, decide whether
  a probe crosses the target. Each probe moves the bounds to actual token
  distances. A poor suggestion costs extra probes, with bisection available
  until the interval closes. The original token-ID order resolves ties.
- **Sparse rows** stay in local memory if every lane has at most 32
  finite scores. The GPU retains all of them in order. A fixed cap on the
  number of eligible tokens would be unsafe. On some captured TG rows
  more than 200,000 tokens contributed to the typical prefix at p = 0.9.
- **Top-k and min-p** share a [shortlist](../shaders/common/sampler_shortlist/.text.sampler_shortlist.asm)
  when adjacent. Each of 256 lanes finds its maximum over a disjoint
  set. The kth largest maximum guarantees at least k tokens at or above
  that score. The GPU gathers candidates that meet both bounds,
  including ties at either threshold. It ranks by score and token ID.
  If k or the candidate count exceeds
  256 it uses full radix selection. A filter between top-k and min-p
  keeps them separate.
- **DRY and bias** spread independent updates across workgroups. The
  advanced path skips the initial vocabulary scan when bias is off.
  XTC retains its original random draw and threshold comparison.

The new kernels use native SIMD8, 128 registers and no spills. They need
34,848 bytes of local memory for the chain and 4,128 bytes for the shortlist.
They add no CPU selection step or per-token score readback.

#### Separate profiling run

A diagnostic build captured 35 logit rows before filtering from one
fixed-input run. Replaying the same rows against both sets of kernels
gave bit-identical scores. Mean GPU dispatch time for typical p = 0.9
fell from 7.421 to 2.147 ms. Top-k 40 with min-p 0.05 fell from 2.155 to
0.874 ms. These timings isolate the filter kernels. The throughput table
above uses the normal unprofiled executable with no capture or replay.

### Ideas checked in local engines

| Checkout and source | What transfers to Zero |
| --- | --- |
| vLLM `de5288c690`, `vllm/v1/sample/ops/topk_topp_triton.py` | Group maxima give a safe bound. Use a short list when it fits and an exact fallback on overflow. |
| Granit `007731b70`, `src/kernels/cuda/sampler_tail.cuh` | Process the surviving candidates locally. Its typical sampler sorts a small list and uses double-precision entropy, which changes Zero's arithmetic. |
| Strata `51c71e19b`, `engine/src/kernels/cuda/sampler.cu` | Split candidate discovery and verify the full distribution against a reference. Zero keeps its original reduction tree. |
| InferZero `e029e511`, `tools/sampler.h` | Check whether a prefilter is sufficient. Zero uses a bound based on actual maxima so it needs no temperature-based tail assumption. |
| llm.asm `6ea47ec`, `00-engine/kernels/sm86/dense/sampling.asm` | The host heap limits top-k storage. A heap in score order would change how Zero accumulates typical mass. |

### Reproducing the comparison

Both builds used Qwen4-35B-A3B UD-IQ4_XS with the Q8_0 engram, FP32
attention KV and recurrent state, and one sequence. The disk-backed
runs used 96 packed expert slots per layer and 16 readers. The frozen executables had SHA-256 prefixes
`4286a44ca818` and `fbeab5641f90`. Each ran with its own matching
kernel directory. The final chain and shortlist binaries had SHA-256
prefixes `d1832d9d228c` and `dd4a655d5654`, respectively.
Run the same commands on each build, one at a time,
with `MODEL` and `PLE` set as in the [run guide](../README.md#run-qwen4).

```bash
# Default resident PP512 and TG128
build/zero bench -m "$MODEL" --ple "$PLE" -o json

# Resident PP128 and TG64. Add the filter flags defined below to compare builds.
build/zero bench -m "$MODEL" --ple "$PLE" -p 128 -n 64 -r 3 --seed 42 \
  --temp 0.7 --top-p 0.9 -o json

# For the resident TG32 comparison, omit --expert-cache-max-slots 96.
bench_filters() {
  bash scripts/benchmark_gpu_guard.sh "$1" "build/$1.log" build/zero bench \
    -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 96 \
    -p 128 -n 32 -r 4 --seed 42 --temp 0.7 --top-p 0.9 -o json "${@:2}"
}
dry=(--dry-multiplier 0.8 --dry-penalty-last-n 512)
topk=(--top-k 40 --min-p 0.05)
typical=(--typical-p 0.9)
xtc=(--xtc-probability 0.5 --xtc-threshold 0.1)
all=("${dry[@]}" "${topk[@]}" "${typical[@]}" "${xtc[@]}")
bench_filters baseline1
bench_filters typical "${typical[@]}"
bench_filters combined "${all[@]}"
bench_filters reordered "${all[@]}" --samplers dry,typical_p,xtc,top_k,min_p
bench_filters dry "${dry[@]}"
bench_filters xtc "${xtc[@]}"
bench_filters topk "${topk[@]}"
```

### Correctness checks

The [bitwise comparison test](../src/runner/sampler_chain_test.cpp) uses
the original GPU kernels as the baseline for 521, 4,353 and 248,320
scores per row. Cases include all-masked rows, equal scores, concentrated
winners, shortlist overflow and probabilities near either endpoint. The
[independent CPU test](../src/runner/advanced_test.cpp) also checks
sampler ordering, history and reconfiguration of one recorded graph.

A separate stress check ran the original and new GPU chains on all 120
permutations of the five filters, reusing one recorded command list.
All 960 rows of 12,289 scores each matched bit for bit.

The code prompt produced the same 24 token IDs before and after
optimization in plain and MTP decoding for typical alone and both five-filter
orders. MTP accepted 17 of 22 proposals each time, with matching counts
at each draft position. This prompt produced the same continuation across
the three configurations, so the score comparisons provide stronger
evidence for the filter behavior than the generated text alone.

To reproduce the token check, run this command on each build with
`"${typical[@]}"`, `"${all[@]}"` and the alternate order above.
Compare `samples[].requests[].token_ids`, `accepted_at` and `proposed_at`
between builds for each configuration.

```bash
build/zero bench --generate -m "$MODEL" --ple "$PLE" \
  --expert-cache-max-slots 96 -c 2048 --prompt-file prompts/bench-code.txt \
  --modes plain,mtp -n 24 --warmups 0 -r 1 --seed 42 --temp 0.7 --top-p 0.9 \
  -o json "${typical[@]}"
```
