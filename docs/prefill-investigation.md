# Prefill on Arc 140T

The baseline was the working tree at `27c128b` with the staged decode work,
including the eight-output 512 → 2048 Q8 row path. Both arms used the
Qwen4-35B-A3B UD-IQ4_XS model, the BF16 engram, NVFP4 KV, FP32 recurrent
state and all 10,240 experts resident. Only the HC output change below
passed the checks for inclusion. Other experiments ran in isolated builds.

## Results

The [recurrent HC mixer](../shaders/qwen4/hc/hc_up_mix_pack16/.text.hc_up_mix_pack16.asm)
writes the FP16 value and its FP16 rounding error directly into the two
existing projection inputs. Each native SIMD8 subgroup writes four packed
words per plane. A full 512-token chunk avoids 30 dispatches and 30 round
trips through a 4 MiB FP32 activation. This removes 120 MiB of logical reads
and 120 MiB of logical writes. The shared scratch allocation remains in use
elsewhere. The kernel uses 256 GRFs, no SLM and no spills.

The [recorder](../src/runner/prefill_record.cpp) uses this path for complete
32-token tiles with 2,048 channels and the paired recurrent rate projection.
The separate mixer and pack remain available for other shapes, tap capture,
paired requests, verification and vision. The [GPU test](../src/layers/hc_pack_test.cpp)
compares both output planes and their guard regions against the old sequence
at 32, 64, 96, 512 and 1,024 rows. On the real model, saved state, all logits
and selected IDs for the prompt and two continuation steps matched byte for
byte at 512, 552 and 2,048 tokens. The 552-token case exercised the fallback.

Unprofiled throughput used two repetitions per process in the order fused,
control, control, fused. The table gives arithmetic means and medians over
all four samples per arm in tokens/s.

| Workload | Control mean | Fused mean | Control median | Fused median |
| --- | ---: | ---: | ---: | ---: |
| PP512 | 637.63 | 648.15 | 645.48 | 648.98 |
| TG128 | 22.276 | 22.270 | 22.290 | 22.221 |

PP512 rose 1.65% by mean and 0.54% by median. A 608.73 tokens/s control
sample pulled down the baseline mean. Treat the speed difference as small.
The strongest evidence is lower write traffic. Separate device-wide
[hardware sampling](inference-benchmark.md#continuous-hardware-sampling)
at 250 µs intervals covered at least 99.93% of each sample. Three PP512
samples per trial were bracketed by two sets of three controls.

| GPU memory interface per PP512, decimal GB | Reads | Writes |
| --- | ---: | ---: |
| Control | 22.245 | 8.847 |
| HC direct pack | 22.265 | 8.718 |
| GDN staging | 22.246 | 8.846 |

The HC trial saved about 129 MB of writes per prompt. Reads varied within
the control range. Cache hits can serve logical loads without reaching the
memory interface. The graph still allocates the same activation scratch.

## Profiles and reuse

The short chat prompt used `prompts/prefill570.txt`. The long one used the
first 25,300 bytes of the SIMD8 notes at the baseline revision. Profiling
and diagnostic readbacks ran separately from throughput tests.

| Kernel or group | 552 tokens, ms | 7,743 tokens, ms |
| --- | ---: | ---: |
| GPU total | 1,019 | 16,132 |
| IQ4_XS joint gate/up | 201.17 | 2,546.80 |
| Q4_K expert down | 107.30 | 1,304.89 |
| Q5_K tiled | 113.25 | 1,398.71 |
| Q8/A16 | 105.69 | 1,394.71 |
| HC down | 101.44 | 1,338.33 |
| HC up/mix, main tile | 75.96 | 1,043.64 |
| Separate tiled FP16 pack | 5.87 | 84.57 |
| GDN prefill | 27.09 | 372.98 |
| Sparse attention | 0.10 | 2,117.28 |
| QSA selection | 0.02 | 70.26 |

The [overlap benchmark](../src/bench/prefill_overlap.cpp) feeds plain text
directly to the tokenizer. This gives 7,720 tokens for the long fixture.
The profile observer reads a layer's counts and selected cells before the
next layer reuses scratch. It requires separate resident layer submissions.
The tool reports adjacent pairs within a dispatch, excluding dense rows
and the unfinished four-key tail from selection overlap.

* **GDN.** Heads h and h+16 share Q/K. Replacing eight state rows with
  four rows from each head still takes 32 subgroup loads per head pair.
  Sixteen rows would need all 256 GRFs just for state. An eight-token,
  8 KiB cooperative SLM trial kept the recurrence and reduction order.
  Direct state and output tests passed. GDN GPU time rose from 23.77 to
  29.53 ms at 512 and 90.47 to 108.01 ms at 2,048. Sampled reads stayed
  flat. Retain the eight-row register kernel.
* **Routed experts.** Six adjacent full-chunk pairs across 40 layers
  averaged 180.8 common experts out of 198.7 and 196.7 active per layer.
  Combining the two lists would eliminate 25.3% of gate/up entry tiles
  and 16.1% of down entry tiles. These are counts of logical tiles.
  An isolated single-call 2,048-row graph passed state and logit checks.
  The two expert kernels fell from 800.70 to 661.09 ms, but attention
  and merge grew by 119.86 ms and several other stages also slowed.
  Four unprofiled samples per arm gave 620.58 → 591.07 PP2048 and
  22.37 → 22.27 TG128. The larger scratch requirement and 4.8% prefill
  loss rule out this approach. Keep the 1,024-row schedule and existing
  checkpoint and server yield boundaries.
* **QSA.** Selection took 0.44% of long-prompt GPU time. See the previous
  [histogram and threshold trials](performance-investigation.md#qsa-selection).
  Across 28,340 adjacent sparse query pairs, 80.57% of selected blocks
  overlapped, 41.80% were in the same 64-key chunk and 7.78% were in
  the same ordinal position. Only 3.76% of complete chunks matched in
  place. Half the pairs had different numbers of chunks per segment.
  A union would require reconstructing individual reduction order and
  causal tails. Keep independent attention and the current tie handling.
* **Independent prompts.** The production API trace paired 600 and 59
  prompt rows, then jointly selected the last two. No eligible multirow
  feed ran alone in this case. Both streams matched the unprofiled
  control. Mean time to first token was 1.425 s with zero queue wait
  for two simultaneous requests. This is a coverage check of the
  [existing scheduling](performance-investigation.md#paired-prefill).
* **Q8 and Q5_K.** The large Q8 4096 → 2048 and Q5_K 2048 → 8192 grids
  accounted for about 640 and 886 ms in the long trace. Moving the Q8
  scale wait after independent loads yielded 1.027 vs 1.025 ms on its
  hot shape. Splitting a Q5_K address wait around FP16 constant setup
  yielded 1.722 vs 1.699 ms. These are alternating isolated GPU medians.
  Both trials matched the original state and logits. Neither changed
  the logical load count. The first unprofiled sweep varied from 609
  to 637 PP512 on the control alone. A follow-up with five repetitions
  per process in Q5_K, control, control, Q5_K order gave 637.88 vs
  643.31 tokens/s by mean and 644.17 vs 642.83 by median (control vs
  trial). Retain both production schedules.

## Reproduction

Set `MODEL` and `PLE` to the GGUF and engram paths. Save the original binary
and its kernel directory before changing either one. Run from the repo root.

```bash
cmake -S . -B build
cmake --build build --parallel 4
cmake --build build --parallel 4 --target prefill_overlap_bench qwen4_parallel_trace
ctest --test-dir build --output-on-failure
git show 27c128b:docs/simd8-performance.md | head -c 25300 > build/prefill-long.txt
build/prefill_overlap_bench "$MODEL" "$PLE" build/ze build/prefill-long.txt >build/overlap.csv
build/qwen4_parallel_trace "$MODEL" "$PLE" build/paired-check --independent --context 4096 --tokens 32
args=(-m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 --seed 42)
for file in prompts/prefill570.txt build/prefill-long.txt; do
  out="build/$(basename "$file").profile"
  build/zero "${args[@]}" -p "$(cat "$file")" -n 1 --trace prefill --trace-graph "$out" 2>"$out.log"
done
ZERO_KERNELS="$PWD/build/ze" build/zero bench "${args[@]}" -p 512 -n 128 -r 2 \
  --repeat-penalty 1.1 --repeat-last-n 64 -o json >build/prefill-bench.json
jq -e '.runtime | .max_expert_cache_slots_per_layer==0 and .expert_cache_file==null and .profiling==false' \
  build/prefill-bench.json
```

Use a new parallel trace output directory on each run. For memory sampling,
use the same bench command with `-n 0 -r 3` and the metric stream environment
from [the decode notes](decode-performance.md#read-traffic-and-memory).
Sampling sets `runtime.profiling` to true.
