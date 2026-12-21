# SyclKittens ideas for zero

Source survey: 2026-12-20, local `~/workspace/SyclKittens` checkout
`cd92a09d8b1b`. SyclKittens is a SYCL tile library and kernel collection, not
a Qwen inference engine. Its [README](../../SyclKittens/README.md) describes
GEMM, attention, normalization, RoPE, activation, decode and distributed
kernels. The supplied default AOT target is Intel Data Center GPU Max (PVC),
while some source comments and benchmarks mention Arc Pro B70. Neither is
zero's Arc 140T. This is a source review, not a new experiment or a measured
zero speedup. Source links beginning `../../SyclKittens/` point to the local
checkout.

The comparison is against zero's Qwen4, Qwen-ASR and Qwen-VL paths. Preserve
current formats, accumulation and rounding order, routing, tie behavior,
seeded sampling and persistent state. Quantization, lower-precision storage
or approximate model computation require explicit user agreement and are not
proposed. Per-token model work stays on the GPU. Arc 140T executes SIMD8
physically; choose the logical subgroup per kernel, match host dispatch and
check register use and zero spills/fills. Level Zero kernel assembly in
`shaders/` remains the hand-kept source of truth.

## Priorities

| Priority | Candidate | Source observation | Relationship to zero |
| --- | --- | --- | --- |
| 1 | Reuse loop-invariant 2D-load descriptors | Build a surface payload once and update only coordinates | Inspect current Xe assembly first; extra live descriptors cost GRFs |
| 2 | Cooperative, deduplicated prefetch | Subgroups warm distinct slices of a shared A/B or K/V panel | Zero already has load-ahead and shared operand work; profile redundancy |
| 3 | Direct projection output placement | A combined QKV GEMM can write three destination buffers directly | Zero already fuses or packs projections in several paths; preserve each sum |
| 4 | Independent output-tile traversal | Snake ordering improves locality for selected measured shapes | Zero has tuned tiled kernels; tile order must not alter reductions |
| 5 | Reuse query data and balance causal work | Attention holds Q across K/V tiles and can schedule longer causal blocks earlier | Zero already has segmented attention and shape-specific variants |
| 6 | Wide exact vector loads and stores | Normalization and rotary kernels use aligned 128-bit transfers | Zero already uses wide and packed loads; audit actual tails and alignment |
| 7 | Eliminate materialized RoPE/KV intermediates | One kernel rotates K and writes K/V in cache layout | Zero already fuses attention preparation and cache writes in paths |
| 8 | Identify remaining normalization/activation traffic | Fused residual norm and SiLU/multiply avoid intermediate passes | Zero has numerous fusions; arithmetic and rounding differ |
| 9 | Review direct-load and packed tile layouts | Register tiles encode DPAS operand mappings and transpose loads | Existing 140T assembly has established Q4_K and SLM contracts |
| 10 | Tighten benchmark diagnostics | The project records manifests, spills and paired regression trials | Zero already requires stronger end-to-end PP/TG acceptance |

## Screening status

The December 21 screens below used Qwen4-35B-A3B UD-IQ4_XS, a BF16 engram,
NVFP4 KV and resident experts on the Arc 140T. These results cover specific
implementations, not every possible application of each idea.

| Survey item | Current status |
| --- | --- |
| 1. Descriptor reuse | Q8 decode surface handles are already outside the panel loop; no redundant 2D descriptor was identified there. No new variant benchmarked. |
| 2. Cooperative prefetch | Q8 multi-row load-ahead screen: no established throughput gain; restored. |
| 3. Projection destinations | Repeated existing paired QSA/GDN screens: slower or indistinguishable; not adopted. |
| 4. Tile traversal | Q8 prefill snake-order screen: no established PP/TG gain; restored. |
| 5. Attention scheduling | Dense NVFP4 reverse-query-order screen: no established PP/TG gain; restored. |
| 6. Wide vector loads | ASR BF16 SiLU wider-load screen: bit-identical, but no full-transcription gain; restored. |
| 7. Rotary/cache writes | Qwen4 and ASR already write rotary keys directly; the existing vision fusion was benchmarked and retained. |
| 8. Register tiles and SLM | Existing packed eight-row Q8 decode trial remeasured; slower medians on all four tested projections. |
| 9. Normalization/activation fusion | Vision up/GELU is already fused; a single-token ASR gate/up/SiLU prototype did not improve transcription. |
| 10. Split reductions | The proposed atomic split-K changes reduction order and is outside the current exactness contract. |
| 11. Benchmark diagnostics | Existing trace and benchmark metadata cover the measured paths; no diagnostic change proposed. |

## 1. Hoist a 2D block-load descriptor out of a loop

The optional [2D descriptor helper](../../SyclKittens/include/ops/warp/memory/tile/gl_desc.dp.hpp)
builds base, surface width, height, pitch and tile shape once, then updates
only X/Y coordinates across loads. The source says the flat intrinsic path can
re-materialize the full payload for each load, and describes the descriptor as
roughly one live GRF. Separate descriptors are needed if prefetch and demand
loads advance independently; otherwise the prefetch can clobber the current
load's coordinates. The header reports B70 attention K/V load parity for its
own paths; PVC had not been run at that point. Neither establishes 140T
correctness or a performance gain.

Zero has hand-maintained assembly, so first inspect the actual payload
construction in a hot kernel rather than assuming IGC rematerializes it. If
invariant base/pitch/shape setup appears inside the loop, consider retaining
that state and changing only coordinates. Count instructions and live GRFs;
the saved moves can cost more if additional live payloads cause spills or
lower occupancy. Measure each operand stream and prefetch independently.

Prove surface alignment, byte-versus-element coordinate units, pitch, full
allocation bounds and masked tails. Test plain, transposed or packed loads only
where zero actually uses them, including subviews, last rows, varying shape,
large offsets and guard buffers. Compare loaded bytes, intermediate projection
outputs and full continuation exactly. Do not copy inline SYCL assembly or
assume that another device's payload encoding or intrinsic is identical.

## 2. Deduplicate cooperative prefetch

### Q8 verification load-ahead screen

`q8_xmx_row` already sets its four stateful surface handles outside its
panel loop and pipelines demand loads; these are not the library's 2D-load
payloads. The [existing audit](performance-investigation.md#projection-screens)
did not find a separate prefetch stream to deduplicate. The related
`q8_xmx_verify` has a separate multi-row loop. A hand-edited trial issued
the next panel after the current DPAS operands were consumed, without
changing the accumulation or output layout. It skipped the final read.

The Q8/A16 layer test passed with 128 GRFs, SIMD8 and no spills, including
verification widths 2–8, partial output tiles and a single 64-channel panel.
In separate profiled MTP runs, `q8_xmx_verify` used 559.97 ms control versus
556.02 ms trial over 127 decoded tokens; the outputs and accepted drafts
matched. These are aggregate profiled dispatch times, not throughput.

Four unprofiled code-prompt MTP launches, in control/trial/trial/control
order with three 128-token samples per launch, averaged 38.96 / 38.96 /
38.81 / 39.28 decode tokens/s. All runs used NVFP4 KV, resident experts
and no profiling; all accepted 92 of 108 drafts. The difference did not
establish a gain, so the production assembly was restored. Raw JSON and the
trial assembly are in `build/sycl-q8-*.json` and `build/sycl-q8-trial/`.
No inference about other prefetch mappings or projection shapes follows from
this result.

In [bf16_gemm.dp.cpp](../../SyclKittens/kernels/gemm/bf16_gemm.dp.cpp), each
subgroup prefetches an assigned portion of the A/B workgroup panel instead of
every subgroup warming all of it. The library's
[prefetch primitives](../../SyclKittens/include/ops/warp/memory/tile/global_to_register.dp.hpp)
include both a small cooperative region and an experimental wider prefetch.
The [GQA forward kernel](../../SyclKittens/kernels/attention/gqa_forward.dp.cpp)
similarly divides upcoming K/V tiles between subgroups. These are cache-warming
hints: their timing does not itself establish that data is available or make
an otherwise missing memory dependency safe.

Zero already overlaps several weight, activation and SLM loads with DPAS;
[SIMD8 tuning notes](simd8-performance.md) document both successful and
unsuccessful schedules. Inspect the current hot assembly and cache/stall
profile for redundant prefetch addresses or late loads. If multiple subgroups
request the same panel, map disjoint logical subranges to participating
subgroups and compare demand-load behavior with no prefetch, existing prefetch,
and one or more measured look-ahead distances. A wide prefetch may read more
unused bytes or evict useful data; results depend on the 140T cache hierarchy,
shape and whether weights are already warm.

Prove that every required value still comes from a correct demand load, and
that prefetch addresses are valid even at tails and after descriptor movement.
Keep accumulation unchanged. Verify logical lane mapping, physical SIMD8,
GRFs, zero spills/fills and performance for short and long loops. For packed
SLM loads, document the subgroup lane-to-word mapping, its relationship to
hardware width, and the bank-contiguous stride.

## 3. Direct destinations for paired or combined projections

### Paired verification projection recheck

Zero's [packed recorder](../src/runner/prefill_record.cpp) already writes
QKV and its gate directly to their consumers, and uses `gdn_rates` to project
both recurrence rates. The older non-packed verifier records separate QSA
Q and K projections. Two older OpenCL-compiled paired projection probes
were rerun with the [existing paired harness](performance-investigation.md#projection-screens).
It checked both outputs byte for byte for widths 2–8, alternated the arms,
and reported median host submit-to-completion time per projection pair.

The 256-GRF paired QSA form was 8.1–13.4% slower than separate launches;
its paired GDN form was 5.5–9.4% slower. The 128-GRF narrower QSA form
changed time by −1.1% to +1.5%, without a consistent win. The accompanying
128-GRF GDN trial spilled 320 bytes and was 139–170% slower. The packed
recorder's existing `gdn_rates` is a different implementation and remains
in use. These are isolated projection screens, not end-to-end throughput;
the failed or tied forms were not adopted. The local samples and resource
reports are `build/sycl-projection-pair*.csv` and `.log`. These old probes
were used only to screen the idea; any retained kernel would require the
repository's hand-kept Xe assembly and full acceptance checks.

The [QKV GEMM example](../../SyclKittens/kernels/gemm/qkv_gemm.dp.cpp)
accepts a weight matrix transposed once and can either write one combined
output or route complete output-column tiles directly to three contiguous Q,
K and V buffers. It relies on Q/K/V widths being multiples of its tile width,
uses BF16 input and output and FP32 accumulation, and requires compatible row
shapes. Those assumptions do not establish compatibility with zero's Qwen4
projections or numerics.

The transferable idea is to write a projection tile directly into the next
consumer's correct destination, eliminating an otherwise necessary split or
copy. Zero already has fused QKV-related paths, multi-row kernels and direct
packed destinations. Its QSA indexer still records separate Q and K projection
calls in [verify_record.cpp](../src/speculation/verify_record.cpp), a candidate
already discussed in [granit-new.md](granit-new.md). Qwen-ASR's
[encoder](../src/qwen-asr/encoder.cpp) and Qwen-VL's
[block input](../src/qwen-vl/block.cpp) also already record combined QKV
work. Trace actual buffers and consumers before adding another kernel.

Preserve each destination's existing accumulation, conversion and rounding
point; a combined matrix tile, change to BF16 or reordered K reduction is not
a bit-identical optimization by default. Support unequal widths, tail tiles,
consumer alignment and safe non-aliasing. Count startup packing, additional
resident weight bytes, saved copies, execution time and occupancy. Test every
projection output, tails and following attention or recurrence.

## 4. Tile traversal and cache locality

### Q8 prefill snake-order screen

`q8_xmx_a16` launches independent 16-token by 512-output-row workgroups.
The production traversal varies token tiles within an output band. A
hand-edited trial reversed token-tile order in alternate output bands so
the band boundary reused the adjacent activation tile. It preserved each
tile's operations and weight traversal. The Q8/A16 layer test passed,
including a 40-token, 1,032-output case with partial tiles in both grid
dimensions; assembly validation passed and resources stayed unchanged.

Four unprofiled `zero bench` launches on Arc 140T with resident experts,
NVFP4 KV and three samples per launch gave the following mean tokens/s:

| Launch | Control | Trial | Trial | Control |
| --- | ---: | ---: | ---: | ---: |
| PP512 | 657.13 | 655.57 | 662.32 | 665.20 |
| TG96 | 22.45 | 22.37 | 22.38 | 22.39 |

Every JSON report confirmed zero expert-cache slots, a null cache file
and profiling off. Neither result establishes a gain. The original tile
order is restored; `build/sycl-snake-*.json` and
`build/sycl-snake-trial/q8_xmx_a16.asm` retain this local screen. This
does not rule out a different ordering for a different projection or shape.

SyclKittens' [GEMM](../../SyclKittens/kernels/gemm/bf16_gemm.dp.cpp) includes
a snake-shaped workgroup traversal for selected shapes and uses different
prefetch depths by shape. The comments explicitly restrict snake traversal to
measured shapes, with a specific padded exception, rather than claiming it is
universally better. The QKV example also varies workgroup shape with the number
of row tiles. Such tuning on PVC cannot be copied as 140T thresholds.

For zero, examine whether neighboring independent output tiles reuse the same
weights or activations in cache and whether the existing scheduler preserves
that locality. Try a tile permutation only where each output tile is wholly
independent and keeps exactly the same per-output K traversal and accumulation.
For grouped experts, preserve expert-to-row mapping and final route order;
reordering independent tile dispatch is not permission to reorder routed sums.

Verify the permutation is bijective over all live tiles, including partial
last groups, non-divisible dimensions, padded grid slots and zero-work shapes.
Test no missing or duplicate writes with poisoned output and guards. Measure
per-projection GPU time, cache traffic, register use and full PP/TG, including
small decode and multi-row prefill. Extra integer indexing or padding can erase
cache gains.

## 5. Query reuse, causal load balance and attention shapes

### Dense NVFP4 causal query order screen

`attn_g8_nvfp4` already keeps the eight query heads in local memory across
the K/V loop. A hand-edited trial reversed the independent query workgroups
within each dense attention slice, putting later and longer causal rows
first. Each token still used its original query, position and partial-output
location. The NVFP4 attention test passed byte-for-byte comparisons against
the all-cells sparse kernel, plus widths 1, 3 and 7 with guarded unused rows;
the assembly check passed. The kernel retained SIMD8, 128 GRFs and no spills.

Unprofiled resident-model PP512/TG96, three samples per launch in
control/trial/trial/control order, averaged 655.98/22.32, 655.97/22.39,
649.25/22.37 and 658.07/22.40 tokens/s respectively. All JSON reports
showed zero expert-cache slots, a null cache file and profiling disabled.
This did not establish a gain, so the original query order was restored.
The local trial and samples are in `build/sycl-attn-trial/` and
`build/sycl-attn-*.json`. This screens dense NVFP4 attention at the chosen
prompt length; it does not cover sparse attention or other devices.

The [GQA forward example](../../SyclKittens/kernels/attention/gqa_forward.dp.cpp)
loads Q into registers once for the K/V loop and reverses the order of causal
query blocks so larger blocks are scheduled earlier. It chooses some tile and
workgroup shapes based on sequence length, batch and causal mode. The code
also uses a particular online attention reduction and reports numerical
comparisons with tolerance. It is not a Qwen4 sparse-attention implementation.

Zero already has counted selected cells, split attention, compact merges and
query/key reuse. Check whether a current kernel reloads identical Q or K/V
operands within a workgroup, whether long causal tiles form a scheduling tail,
and whether a different independent-query launch order helps. Only reorder
**independent query workgroups**; retain each query's causal visibility,
selected cells, K/V traversal, partition and softmax/merge order. Changing
partitioning, online-softmax rescaling or XMX arithmetic can change bits.

Test zero/one/full attention segments, sparse and dense transitions, ragged
last tiles, mixed request lengths, verify rows and long contexts. Measure
actual query tile occupancy and total attention and end-to-end time. Do not
adopt the example's `seq_q`, subgroup or GRF values from PVC as a rule.

## 6. Wide vector loads, stores and normalization

The Qwen4 `swiglu` baseline already loads and stores `float4` per work-item.
In contrast, [`hc_norm`](../shaders/common/hc_norm.cl) assigns each lane
elements 128 floats apart, accumulating in a fixed order and then reducing
logical groups of 16. Consecutive lanes already access consecutive floats;
a wider per-lane load would need a redistribution that preserves each lane's
existing reduction order and handles the tail. No such exact variant has
yet been benchmarked.

In the 127-token MTP control trace above, `verify hc_norm` took 2.53 ms and
`draft hc_norm` 5.07 ms of 3,681 ms reported GPU time. That is a scoped
profile of those dispatches, not a comparison of vector-load variants or a
measurement of all normalization in the model.

For ASR, the source-level `asr_decoder_silu` processes four adjacent BF16
values per lane, but the installed assembly issued separate 16-bit loads.
A hand-edited trial fetched two dwords per lane for each of the gate and up
vectors, then kept the existing SiLU and BF16 rounding instructions. An
exhaustive control comparison covered all 65,536 BF16 gate patterns with
varied up values; one- to three-row lane permutations and output guards also
passed. The trial used SIMD8 and 128 GRFs without spills or private memory.

On the JFK audio fixture, four unprofiled full-transcription launches in
control/trial/trial/control order, each with one first and three warm runs,
had warm mean wall times of 1,040.88 / 1,058.62 / 1,042.25 / 1,046.95 ms.
All transcripts and generated-token counts matched. A separate 50-sample
cached-step screen favored the trial, but that did not translate into a
repeatable full-transcription gain. The production kernel was restored.
Local samples and the trial assembly are in `build/sycl-asr-transcribe-*.jsonl`,
`build/sycl-asr-silu-v2-*.jsonl` and `build/sycl-asr-silu-trial/`.

The [RMSNorm](../../SyclKittens/kernels/norm/rmsnorm.dp.cpp) and
[LayerNorm](../../SyclKittens/kernels/norm/layernorm.dp.cpp) examples load and
store aligned 128-bit vectors, distribute one row over several subgroups, and
combine subgroup partials in SLM. LayerNorm accumulates both sum and sum of
squares. The source notes register pressure in a one-subgroup-per-row variant.
This offers a load and resource-mapping idea, not a proof of equivalent
normalization arithmetic. In particular, variance formulas and subgroup
reduction trees can change output bits.

Zero already has optimized normalization and packing for Qwen4 and separate
ASR/VL norm implementations. Compare their existing assembly and layouts
before changing vector width or adding scratch. Independent contiguous loads
can be widened only with proven alignment, no overread and unchanged element
interpretation. Preserve the current sum order, epsilon, reciprocal/square
root, conversion and residual operation. For ASR and vision include their
own BF16/FP32 boundaries and both LayerNorm and RMSNorm where actually used.

Test aligned and unaligned views, dimension and vector tails, alias rejection,
zero inputs, extreme values and repeated replay. Measure the whole norm plus
its next consumer; a wider isolated load may increase GRFs or require an
extra layout pass.

## 7. Rotary preparation and cache writes

The production [`attn_prep_nvfp4`](../shaders/qwen4/attn/attn_prep_nvfp4.cl)
already normalizes and rotates Q/K and writes K and V into their cache rows.
The same MTP control trace attributed 6.39 ms to verification and 1.98 ms to
draft `attn_prep`, out of 3,681 ms reported GPU time. No separate cache-copy
dispatch was identified in this path, so there is no new Qwen4 candidate
comparison. ASR's `asr_decoder_norm` likewise rotates and writes K directly,
while its QKV projection writes V to cache. Vision's `vl_rope_interleave`
already rotates Q, places K in the attention layout and packs V. Its earlier
[resident benchmark](../src/qwen-vl/pipeline.md#fused-attention-and-layernorm-on-arc-140t)
measured median image encoding of 293.64 → 270.30 ms for 1,200 patches and
248.96 → 226.50 ms for 1,024 patches. Those measurements cover several
related fusions, not RoPE alone. The FP32-cache path still needs its own
audit.

SyclKittens has a [fused Q/K rotary kernel](../../SyclKittens/kernels/rotary/rotary_qk.dp.cpp)
and a [rotary K plus KV-cache write](../../SyclKittens/kernels/rotary/rope_kvwrite.dp.cpp).
The latter loads aligned eight-BF16-element chunks, applies rotary to K and
writes K and V in cache order. It uses precomputed BF16 trigonometric inputs
and BF16 outputs and synchronizes its queue in the launcher. These details
are not automatically compatible with zero's rotary precision, KV layouts,
queue semantics or exactness.

Zero already combines attention preparation, rotary and cache writes in
multiple kernels, and its vision path has additional position semantics. Audit
the actual remaining intermediate copies and duplicate trig loads for Qwen4,
ASR and VL rather than assuming a fusion is missing. Direct placement is useful
only if the output position, head layout, stride, cache ownership and final
rounding match exactly. Preserve first-position handling for pooled QSA keys
and per-axis visual positions.

Test per-head alignment, context boundaries, cache growth, partial rows,
multiple sessions, visual/text transitions and long rotary positions. Check
that command-list dependencies order producer and consumer without an
unnecessary host queue wait; a cache write must complete before publication.
Compare state and subsequent logits, not just rotary output.

## 8. Register tiles, DPAS operands and packed SLM

### Packed Q8 row layout screen

The earlier eight-row Q8 decode trial repacks each eight-row group into
contiguous panels and keeps FP32 accumulation order. Its existing paired
benchmark was rerun twice against the current control on Arc 140T. It
reconstructed the original packed weights and checked every output bit and
the output guard before and after timing. Both arms used SIMD8 and 128 GRFs,
with no spills or private memory. Each run has 160 measured GPU-event
samples per arm and shape, alternating order after four warmup rounds.

| Projection | Run 1 control → packed median | Run 2 control → packed median |
| --- | ---: | ---: |
| 2,048 → 512 | 20.49 → 24.86 µs | 19.55 → 21.11 µs |
| 512 → 2,048 | 18.30 → 18.51 µs | 17.99 → 18.30 µs |
| 4,096 → 2,048 | 132.08 → 133.02 µs | 131.87 → 132.70 µs |
| 2,048 → 8,192 | 252.72 → 257.35 µs | 253.14 → 258.39 µs |

These are per-projection GPU timings, excluding the weight repack. The
packed arm did not win any median, so it was not promoted to full-model
testing. The raw samples are `build/sycl-q8-packed*.csv`, with resources in
the corresponding logs. This confirms only these shapes and this specific
layout; it is not a general verdict on packed SLM or block-load mappings.

The library separates register-tile layouts, block loads and matrix operations
in [register tile layout](../../SyclKittens/include/types/register/rt_layout.dp.hpp),
[global-to-register loads](../../SyclKittens/include/ops/warp/memory/tile/global_to_register.dp.hpp)
and [tile MMA](../../SyclKittens/include/ops/warp/register/tile/mma.dp.hpp).
It includes plain, transposed and transformed/VNNI load forms to prepare
operands for DPAS, as well as a shared-tile indexing abstraction. This is a
useful way to trace whether a transpose or pack could be performed by an
existing load form instead of a separate materialization.

Zero's hand-kept Xe kernels already have device-specific operand packing,
SIMD8 execution, load scheduling and Q4_K decoders. Compare only the actual
source and destination byte layouts in a measured hot path. The Q4_K decoder
must continue to document block offsets, packed scale/min bits, nibble
selection and index units. At FP16 SLM packing, `channel / 2` is the word index
and `channel & 1` the half selector. At packed SLM loads record logical
subgroup lane-to-word mapping, its relationship to hardware width, and the
stride that keeps bank accesses contiguous. A generic swizzle, subgroup-16
layout or transpose from the library is not automatically bank-efficient or
correct on the 140T.

Test individual loaded words, lane mapping, all supported tails and complete
per-projection results. Verify that changing the load does not change the
order or representation of DPAS operands. Measure unpack/address instructions,
SLM traffic, GRF usage and occupancy as well as per-projection GPU time.

## 9. Normalization and activation fusion: find the actual remaining pass

In the packed Qwen4 [prefill and verification recorder](../src/runner/prefill_record.cpp),
the shared expert uses `q16_pack` mode 7 to compute SiLU(gate) × up and
produce the next projection's input. In the 127-token MTP control trace,
all verification `q16_pack` calls together took 15.27 ms of 3,681 ms
reported GPU time; this includes more than the SiLU operation. A separate
draft `swiglu` accounted for 0.92 ms. These measurements do not identify a
remaining profitable exact fusion, and no new variant was benchmarked here.
The ASR decoder still has a separate `asr_decoder_silu` dispatch; its
wide-load screen above did not improve complete transcription. A subsequent
single-token prototype projected gate and up in one workgroup, rounded each
to BF16, and applied the existing SiLU expression before the down projection.
It matched the separate kernels and the paired decoder's state on the
tested model. A hand-scheduled surface-handle change failed the exactness
check and was discarded; the correct prototype was screened as assembled
from its initial baseline, not accepted as a hand-tuned kernel.

Four unprofiled full JFK transcription launches, control/prototype/
prototype/control, each with three warm samples, averaged 1,052.86 /
1,057.42 / 1,086.73 / 1,057.03 ms wall time. All output transcripts and
token counts matched. The prototype was slower in this screen and was
removed. Sources and samples remain under `build/sycl-asr-gate-prototype/`
and `build/sycl-asr-gate-*.jsonl`.

Vision's
`vl_mlp_up_fused` already computes GELU in the up projection and emits the
down projection's FP16 input. Its [earlier paired screen](../src/qwen-vl/mlp.md)
matched final outputs exactly and measured separate/fused medians of
5.604/5.645 ms and 5.595/5.643 ms at 1,200 patches, and 18.862/18.080 ms
and 18.856/18.229 ms at 4,096 patches. These are historical isolated MLP
measurements, not a new inference result. A new ASR fusion remains untested.

A repeat of the vision MLP screen used the existing captured inputs and
outputs, with the separate `vl_mlp_up` assembled from its hand-kept source.
For each arm the harness checked the complete output against the capture and
timed 21 resident, unprofiled graph replays. In separate/fused/fused/separate
process order, medians were 4.572 / 4.187 / 3.879 / 4.564 ms for 1,200
patches and 17.483 / 13.494 / 14.661 / 17.102 ms for 4,096 patches. These
are MLP timings, not full inference, and the fused path was already the
production choice. Configure with `-DZERO_BUILD_QWEN_VL_TESTS=ON`, then build
the benchmark and its non-runtime dependencies with
`cmake --build build --parallel 4 --target vision_mlp_bench`.
Raw samples are under `build/sycl-vl-mlp-*.csv`.
An earlier zero-byte separate-arm file records the failed attempt before
the missing benchmark kernel was assembled; it contains no sample.

SyclKittens' [SiLU multiply](../../SyclKittens/kernels/activation/silu_mul.dp.cpp)
combines activation and multiplication in one streaming pass. Its norm
examples can optionally add and emit a residual. Zero already has fused
expert gate/up, SiLU and packed consumer paths; the
[SIMD8 notes](simd8-performance.md) document several. Check whether a real
ASR, VL or Qwen4 graph still materializes an otherwise avoidable intermediate
and whether its next consumer can use the result directly.

The library example computes BF16 inputs, FP32 activation and BF16 output.
Zero's current boundary may be FP32 or may round between operations. Preserve
the existing operation sequence, exponential implementation, intermediate
rounding and final residual order. Compare intermediate values and output for
extremes, zero, tails and alias conditions. A faster isolated fused operation
is insufficient if it causes repacking, extra registers or slower downstream
kernels.

## 10. Split reductions and synchronization: useful negative evidence

SyclKittens' [GEMM split-K path](../../SyclKittens/kernels/gemm/bf16_gemm.dp.cpp)
adds parallel K partitions to increase occupancy on small-output shapes and
combines partials with FP32 atomics. That changes summation order and atomic
completion order can vary; it is **not** a bit-identical zero optimization as
written. The decode and attention examples also use split/merge and online
softmax strategies that can change reductions. Zero already has split
attention and must preserve its established partition and merge arithmetic.
Only test load scheduling or ordering of independent output work without
changing the existing arithmetic tree unless a numerics change is agreed.

Some library headers retain CUDA-style names or commented/stubbed barriers;
the Intel-specific implementations and device capabilities must be read
before assuming a primitive exists. A `prefetch` is not a completion fence,
and a subgroup barrier does not synchronize a whole workgroup. Avoid
unbounded inter-workgroup spin protocols. Validate uniform barrier reachability,
producer/consumer lifetime and safe cancellation on every chosen 140T path.

The [benchmark documentation](../../SyclKittens/benchmarks/README.md) also
reports that its multi-GPU collective harnesses can fail or hang on a specific
two-discrete-B70 setup; they assume a different topology. Multi-GPU
collectives and remote XeLink cache policies are outside the current single
140T target. Do not treat those source paths as a validated local feature.

## 11. Benchmark and diagnostic practices

`ZeBatch` records launch geometry, subgroup, GRF, SLM, spills and estimated
occupancy for trace graphs. `zero bench` reports the selected kernel directory,
device, raw samples, profiling and expert-residency settings. The projection
screen above additionally reports private memory and checks output guards.
These are already sufficient to record the evidence used by these trials;
no new diagnostic path was introduced or benchmarked. Device-event screens,
traces and unprofiled model throughput remain separate measurements.

SyclKittens' [benchmark suite](../../SyclKittens/benchmarks/README.md) builds a
base and candidate, records device/toolchain manifests, runs multiple trials,
reports spills and refuses to treat an empty selection as a successful run.
Those are useful audit practices. Some suites also describe selecting a
fastest-of-three result; zero should keep its own repeated baseline/candidate
method rather than adopting the most favorable sample as acceptance.

For zero, add diagnostic instrumentation only if existing tools do not
already capture the required facts: kernel name and model shape, selected
layout, subgroup mapping, GRFs, spills/fills, dispatch count, temporary and
peak memory, input/output bytes and baseline/candidate identity. Keep hardware
profiling separate from unprofiled performance runs. Check that the selected
kernel actually handles the target shape; a generic library example is not
proof of production dispatch.

## Coverage and exclusions

- The checkout does not provide a directly matched Qwen4, Qwen-ASR or Qwen-VL
  engine in the paths surveyed. Its QKV and decode examples are Llama-oriented;
  use them as source-level hypotheses rather than a model compatibility claim.
- BF16 tensor examples, different attention reductions, split-K atomics and
  approximate math do not authorize a change to zero's precision or results.
  The proposed use of BF16 in this note refers to the source example's format,
  not a new zero format.
- The generic library contains training/backward, distributed collectives and
  multi-tile work that are not immediate single-device inference candidates.
  No throughput number in the repository establishes a gain on Arc 140T.
- The narrower [vllm-xpu-kernels survey](vllm-xpu-kernels-new.md) separately
  covers a related 2D surface alignment issue. Surface-base alignment and
  hoisting an invariant descriptor are distinct: a cached descriptor is still
  wrong if its base, bounds, coordinates or allocation lifetime are wrong.

## Validation and performance acceptance

This note proposes investigations, not implementations. For a candidate,
write focused colocated tests first and follow the prescribed CMake build and
CTest gates. Compare intermediate values, complete outputs, persistent state
and next-step logits against zero's current path and independent CPU reference
as appropriate. Test partial tiles, alignment, guards, state rollback, command
replay, cancellation and ownership. Validate host/shader ABI, logical
subgroup mapping, GRFs, zero spills/fills and comment-stripped assembly-byte
equality.

Compare baseline and candidate using the same model, fixtures, settings,
harness and repeated runs. Collect traces separately, and accept performance
changes on unprofiled `zero bench` prompt and generation throughput. For text
and image runs keep all experts resident before timing, use
`--expert-cache-max-slots 0`, and verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as `0` and
`runtime.expert_cache_file` as `null`. Use a fresh image and prompt for an
uncached image test. If the resident model does not fit, report the shortfall.
Add separately scoped ASR, vision, concurrent-request or startup tests where
those are the actual target; per-kernel timings alone do not prove a win.
