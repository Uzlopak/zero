# Qwen4 decode performance handoff

**Paused for feature work on 2026-12-18.** Plain decode reached **22.833 tokens/s**
on Intel Arc 140T with zero KL against fast prefill on the tested prompts.
The **23.7 tokens/s** target is still open. It requires cutting about **1.60 ms
per token**, from 43.80 ms to 42.19 ms.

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
