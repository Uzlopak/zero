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
