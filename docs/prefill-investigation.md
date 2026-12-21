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

## Scratch reuse and compact expert grids

The next comparison used `63e2b1a` as its control on the same Arc 140T,
35B-A3B model, BF16 engram and resident experts. All candidates ran
separately. The production change is the
[scratch layout](../src/runner/prefill_scratch.hpp), also used by the
memory fit estimator.

The widest prompt graph allocates one buffer per group of disjoint
lifetimes. Each group needs only its largest member. PLE finishes before
the recurrent or attention stage, and the FFN starts after that stage.
QSA selection finishes before attention writes partial sums. The PLE
acceptance input shares only with the earlier raw key. Per-layer verifier
inputs, diagnostic cells and route counts retain their lifetimes.

At 1,024 rows with 4,096 positions, requested scratch fell from 704,088,064
to 379,029,504 bytes, saving 310 MiB. Instrumenting arena growth during
model creation and replay showed 320 MiB less device memory reserved,
including page and arena rounding. At 262,144 positions the layout saves
435 MiB per full-width workspace by calculation. This is a capacity saving.
Sampled device reads stayed near 39.3 GB per PP1024 prompt.

Serialized state, selected tokens and all logits across three continuations
matched bitwise at 32, 512, 552, 2,048 and 2,304 prompt tokens. The paired
sparse prompt check also matched independent trunk and MTP draft logits.
Unprofiled means below are tokens/s. PP1024 and TG64 used two blocks in
opposite ABBA orders with three repetitions per run, 12 samples per arm.
PP512 and TG128 used four samples per arm.

| Workload | Control | Scratch reuse |
| --- | ---: | ---: |
| PP512 | 612.97 | 650.21 |
| TG128 | 22.216 | 22.145 |
| PP1024 | 641.36 | 638.59 |
| TG64 | 21.635 | 21.783 |

One PP512 control run averaged 577.26 tokens/s. The two PP1024 blocks
changed direction, with medians of 648.83 and 630.36 across all control
and candidate samples respectively. There is no consistent speedup.

### Trials kept out of production

* **IQ4_XS compact grids.** Two or four workgroups per expert and output
  strip walked successive 64-entry tiles. The four-group version averaged
  650.56 versus 648.77 PP512 and read slightly more data. Both handled
  synthetic lists up to 1,025 entries. The old kernel needs one group per
  tile, so reducing the grid alone leaves entry 129 unwritten with two groups.
* **Explicit GPU tile list.** A GPU pass reused the dead router logits
  for expert ID, count and padded origin. This kept independent tiles
  parallel and removed a starts load from the consumer. The compiler-built
  helper and compact consumer gave 682.32 versus 682.37 PP1024. In the
  hand-tuned version each lane handled two experts, issued independent
  loads early and cleared unused descriptors in parallel. Disjoint output
  ranges eliminated both barriers and 1,664 bytes of SLM. The SIMD8
  consumer used 256 GRFs and scheduled codebook setup during the descriptor
  load. Both kernels had zero spills. The full trial averaged 614.32 versus
  622.96 PP1024 and 21.412 versus 21.291 TG64. Separate device-wide
  samples measured 39.19 versus 39.24 GB read per prompt, a difference
  of just 0.14%.
* **Dense attention.** Per-slice grids reduced segment counts from
  16/16/16/16 to 4/8/12/16 for the first 1,024 rows. The old kernel
  already exits early on empty segments. Throughput averaged 652.67
  versus 668.37 PP1024 and the ordering reversed between runs.
* **Shared expert.** The fused Q8 up projection, SiLU and Q16 pack failed
  the direct bitwise check at 16 tokens, 256 inputs and 512 outputs. The
  gate read matched, but the up value differed before quantization.
  No throughput result was accepted.

The tile-list microbenchmark alternated 31 measured pairs of 256 dependent
dispatches after warm-up, checking the result against a CPU descriptor
oracle. Xe-Forge recorded host submit-to-completion time per dispatch.
The 256-GRF trial took 2.04 µs against 2.22 µs for the compiler helper.
In a separate direct comparison at two experts per lane, 128 and 256
GRFs took 1.322 and 1.318 µs. A rebuild gave 1.311 and 1.312 µs in the
same comparison. Increasing the register budget alone gave no repeatable
advantage.

### Sharing the tile list across neighboring kernels

The compact projection consumes the same FP16 tiles and writes the same
packed down-projection input as the original. To test whether neighboring
dispatches were limiting it, the next trial built the descriptor list
alongside the shared activation pack, then used it for FP16 packing as
well as gate/up. A third trial made the Q4_K down projection consume the
same list. In each case the order lookup uses an expert-local entry,
while the packed tile address uses the absolute offset including padding.
Layer zero retained its INT16 path.

The profile columns are mean GPU milliseconds per 1,024-token prompt
across two runs in reverse order, discarding the first of four samples
in each run. The sum includes grouping, map creation, FP16 packing,
gate/up and down. Overlapping GPU durations can differ from wall time.
The throughput columns are separate unprofiled means in tokens/s, four
samples per arm with the order reversed for the second half.

| Tile-list consumers | FP16 pack | Gate/up | Down | Sum | PP1024 | TG64 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original grids | 36.64 | 249.44 | 148.44 | 438.55 | 660.60 | 22.20 |
| Gate/up | 36.53 | 249.06 | 147.02 | 436.82 | 643.79 | 21.04 |
| Pack and gate/up | 41.31 | 254.32 | 150.53 | 450.51 | 648.30 | 21.87 |
| Pack, gate/up and down | 41.90 | 264.38 | 151.50 | 462.25 | 639.67 | 21.86 |

The pack grid fell from 32,768 groups to 3,296. The old packer can reject
an empty tile with a single count read. The new packer also has to decode
the descriptor and translate the origin for the order lookup. The down
kernel already used two groups per expert and advanced by 64 entries.
Assigning those two groups to each possible descriptor instead increased
that grid from 4,096 to 6,592. All variants passed the five state and
logit checks. The experiment found no consistent benefit from extending
the list to adjacent stages. TG64 varied even though its dispatch path
was unchanged.

A final packer specialization gathered eight clamped order IDs together
and used shifts for the eight routes and 2,048 channels. It passed 16
consecutive GPU packing checks and the model comparisons. The packer
still took 41.30 versus 36.15 ms in a separate matched profile. Unprofiled
throughput averaged 638.19 versus 646.45 PP1024 and 21.83 versus 21.60
TG64. The follow-up below tests sharing conversions across routes.

For the scratch comparison use the command below with `-p 1024 -n 64 -r 3`
as well as the original shorter run. Compare against `63e2b1a` with its
own kernel directory. To exercise paired sparse continuations, build
`paired_prefill_bench` and run
`build/paired_prefill_bench "$MODEL" "$PLE" build/ze --sparse --mtp`.

## Sharing conversion and routed work across rows

The control was `c53d295`, with the 35B-A3B IQ4_XS model, NVFP4 KV and
resident experts. The experimental runners used separate kernel directories.
All throughput numbers below come from unprofiled `zero bench` runs. The
traffic measurements are separate device-wide samples in decimal GB per
prompt. They include other GPU activity.

### Convert each token once

Layer zero kept the INT16 path. For later layers a SIMD8 gather read
the FP16 pairs already rounded for each token, repeated the last valid
route in a partial tile and wrote the original DPAS layout. The extra
plane reused existing scratch. The second version also produced the
shared expert's INT16 planes from the original FP32 values in the same
dispatch. Each comparison used four samples per arm.

| Conversion | Control PP | Trial PP | Control TG | Trial TG |
|---|---:|---:|---:|---:|
| Separate dispatch, PP512 / TG128 | 658.57 | 654.37 | 22.55 | 22.15 |
| Fused with shared packing, PP1024 / TG64 | 643.14 | 653.05 | 21.47 | 22.26 |

At PP1024 the separate conversion averaged 38.99 GB read in both arms
and raised writes from 18.16 to 18.45 GB. The fused trial reduced reads
from 38.79 to 38.30 GB and increased writes from 18.05 to 18.23 GB.
Its median PP1024 fell from 657.75 to 650.65 tokens/s even as its mean
rose. Treat the read reduction as the useful observation. The timings
do not establish a consistent throughput gain.

### Route two adjacent chunks together within each layer

An isolated replay captured two real 1,024-row activation and routing
buffers at layers 1, 3, 18, 27, 38 and 39. The same resident weights
processed either two separate lists or their ordered concatenation.
Grouping, packing, gate/up and down were timed together in one recorded
submission per arm. Every output word for every token and slot matched
the original layer. With ten alternating samples per arm per layer,
total elapsed time fell 11.64% and 10.56% in two runs.

The full offline trial kept attention, PLE, GDN, routing and shared
experts at 1,024 rows, in causal order. It grouped the two sets of
routes only for the later layers' routed experts. Each half then read
its own outputs in the original slot order. No request was held waiting
for another request and no checkpoint boundary was crossed.

| PP2048 / TG64 schedule | Samples per arm | PP control | PP trial | TG control | TG trial |
|---|---:|---:|---:|---:|---:|
| Common dense attention grid | 4 | 592.22 | 579.78 | 21.81 | 21.55 |
| Original grid per chunk | 8 | 601.83 | 633.37 | 21.67 | 21.93 |

Using 32 attention segments for both chunks wasted work on the first.
Restoring its 16 segments also required binding each merge to the
matching indirect grid. With this fix PP2048 improved 5.24% by mean and
4.78% by median. TG64 medians were 21.76 and 21.74. The decode path
was unchanged. Two PP2048 counter samples per arm averaged 80.98 versus
75.35 GB read and 39.35 versus 38.85 GB written. The extra scratch
allocations totalled 258.91 MiB, excluding command lists and host buffers.

State snapshots, all logits and selected IDs over three steps matched
bitwise at 32, 512, 552, 2,048 and 2,304 tokens. Only the last two
exercised the paired path. An additional unprofiled run with a repetitive
token stream also matched at both long lengths. This was an offline
single-sequence experiment within the dense attention range.

### Giving the expert packer more work per subgroup

The IQ4_XS joint projection and Q4_K down projection already use 256
GRFs. The packer uses 128. Following the [SIMD8 tuning notes](simd8-performance.md),
the wider hand-written variants kept eight rows live and increased the
channels processed per loop. Native SIMD8 stayed fixed. The 256-GRF
variants used four hardware threads per EU instead of eight.

Xe-Forge ran the native Level Zero harness with alternating eight-dispatch
replays. These are medians in microseconds per pack at 2,048 rows. Each
row has its own matched control. The FP16 tests exclude the conversion.

| Input | Channels per iteration | GRFs | Control µs | Trial µs |
|---|---:|---:|---:|---:|
| Preconverted FP16 | 32 → 64 | 128 → 128 | 1,652.54 | 1,651.60 |
| Preconverted FP16 | 32 → 128 | 128 → 256 | 1,651.24 | 1,708.14 |
| Original FP32 | 32 → 64 | 128 → 256 | 1,896.77 | 1,918.58 |

An initial strided FP32 conversion failed at the first packed word
and was discarded. Contiguous conversion followed by packing passed.
All timed kernels had zero spill and private bytes, matched the reference
tiles and preserved the guard region for 32, 64, 72, 128, 512, 1,024
and 2,048 rows.

In the full paired graph, the 256-GRF direct packer matched all five
state and logit checks. Four unprofiled samples per arm gave 658.20
versus 654.56 PP2048 and 22.64 versus 22.70 TG64 for 128 versus 256 GRFs.
The separate counters measured 75.35 versus 75.32 GB read and 38.85
versus 38.99 GB written. Keep the 128-GRF packer for this schedule.

### Routing adjacent chunks in the runner

The [runner](../src/runner/prompt.cpp) now uses the 128-GRF schedule for
the first two 1,024-token chunks of an eligible NVFP4 35B-A3B prompt.
The call must start at position zero, contain at least 2,048 tokens
and have no leading exact remainder. Any later chunks use the existing
schedule. Separate calls stay separate. Paged sequences, sparse transitions,
streamed experts, visual prompts, speculation, observation and layer yields
keep their existing paths.

The [paired graph](../src/runner/prefill_adjacent.cpp) borrows attention
partials for routed outputs and the expired PLE key for down inputs.
Only one additional copy of each half's independent normalized state,
gates and shared output is needed. This reduces extra device scratch
from the prototype's 258.91 MiB to 199.77 MiB. The graph stays cached
for the runner's lifetime. Its size is independent of KV context length.

`--fit` reports the optional graph separately from the required base
estimate. The runtime checks free memory including the cgroup limit before
recording, allowing for scratch, command lists, engram rows, headers and
the memory reserve. If memory is tight, the runner processes the original
chunks independently, keeping all experts resident.

Against `c53d295`, the final runner averaged 597.34 versus 576.89 PP2048
(+3.54%) and 21.45 versus 21.70 TG64 (−1.13%) over four unprofiled
samples per arm. The two TG comparisons went in opposite directions.
One stalled control invocation produced no samples and was rerun.
Separate counters averaged 76.49 versus 82.02 GB read and 39.64 versus
39.93 GB written over two samples per arm. A 30,720 MiB reserve exercised
the fallback with all experts still resident.

Two chunks produce 16,384 routes across 256 experts, averaging 64 per
expert. In the six-pair overlap capture, the 39 later layers averaged
397.8 logical gate/up tiles per pair, or 64.4% of their 64-entry capacity.
Routing is uneven. The saved pair totals cannot predict how many partial
tiles would combine across four or eight chunks. That calculation requires
per-expert counts across all of those chunks. Neither larger schedule has
been benchmarked here.

Use the real-model check to compare one call against separate calls on
the same runner. It requires the paired graph to have been created and
compares the saved state, logits and selected IDs at 2,048 and 2,304 tokens.

```bash
cmake --build build --parallel 4 --target qwen4_ze_prefill_exact_check
build/qwen4_ze_prefill_exact_check "$MODEL" "$PLE" build/ze --adjacent
build/zero bench -m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4 \
  --expert-cache-max-slots 0 -b 2048 -p 2048 -n 64 -r 2 \
  --repeat-penalty 1.1 --repeat-last-n 64 --seed 42 -o json >build/adjacent.json
jq -e '.runtime | .adjacent_expert_prefill=="on" and .max_expert_cache_slots_per_layer==0 and
  .expert_cache_file==null and .profiling==false' build/adjacent.json
```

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
