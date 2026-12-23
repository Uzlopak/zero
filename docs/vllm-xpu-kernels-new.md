# vllm-xpu-kernels ideas for zero

Source survey: 2026-12-20, local `~/workspace/vllm-xpu-kernels` checkout
`bade725bc466`. This repository is a separate Intel GPU kernel package used by
vLLM. The earlier [vLLM survey](vllm-new.md) covered the engine and some XPU
code, but did not systematically inspect this checkout's Qwen4, Xe2, sampler
and GDN implementations. This is a source comparison; no zero benchmark or
implementation was run. Source links beginning `../../vllm-xpu-kernels/` point
to the local checkout.

The target is zero's Qwen4 runner and its Qwen-ASR/VL paths on Arc 140T.
Xe2, Xe3, data-center Xe, discrete B-series devices and the 140T have different
execution resources and memory behavior. A SYCL subgroup of 16 or 32 is a
logical grouping, not a 140T physical execution width; Arc 140T executes
SIMD8. The repository also contains kernels for other models, formats and
PyTorch interfaces. Neither an available operator nor its source comments
prove it is dispatched for zero's model or faster on zero's device.

Keep zero's existing weight, activation and state formats, operation order,
selection/tie behavior, seeded sampling and persistent state. Changes to
quantization, stored precision or approximate computation require explicit
user agreement and are not proposed. Per-token model work stays on the GPU.
Hand-kept Xe assembly remains the source of truth; do not regenerate it from a
binary. Independently validate any transferred idea rather than assuming that
a similarly named kernel computes the same model.

## Priorities

| Priority | Candidate | Evidence in this checkout | Relationship to zero |
| --- | --- | --- | --- |
| 1 | Verify Qwen4 PLE hash modulo semantics | XPU hash treats mixed bits as signed before normalized remainder | Zero's current helper uses unsigned remainder; compatibility needs investigation |
| 2 | Reduce QSA selection contention | XPU top-k has replicated histograms, parallel scans and exact fallback paths | Zero's QSA selector already has exact radix, stable ties and ordered emission |
| 3 | Exploit repeated rows in QSA prefill selection | XPU groups several selection rows per workgroup and shares barriers | Zero records one workgroup per row; SLM, ordering and load balance matter |
| 4 | Stage overlapping GDN convolution windows | Xe2 tiled convolution loads a token tile plus halo cooperatively | Zero has fused GDN and multi-row kernels; inspect actual repeated loads |
| 5 | Reduce empty split-attention work for mixed-length requests | Xe2 design uses per-sequence compact work descriptors | Zero has segmented attention and compact merge; changed splits can change bits |
| 6 | Audit QSA pool and PLE speculative boundaries | Qwen4-specific XPU operators include segmented state and partial groups | Zero already has GPU pooling, selection and deferred commit |
| 7 | Explore small-M routed/shared expert scheduling | Xe2 example builds an expert tile map and shares a dispatch grid | It uses a different model and weight format; zero already groups experts |
| 8 | Check 2D-load alignment and tile prefetch | Xe2 helper documents per-head surface alignment and offset correction | Inspect zero's actual Xe assembly and allocation bounds before applying |
| 9 | Profile compact grammar/sampling masks | XPU packs ordered eligible IDs and bit masks with vector loads | Zero already has GPU sampling and grammar paths; semantics differ |
| 10 | Consider M-RoPE shape-specific dispatch | XPU supports per-token versus per-token/head grids and precomputed section boundaries | Zero already has Qwen-VL rotary preparation and tested ASR decoder |
| 11 | Review replay records and state ownership | RecoverSSM stores compact per-step recurrence records | Zero already defers and replays accepted GDN state; arithmetic must match |
| 12 | Extend exactness and safety tests | Qwen4 tests cover chunk boundaries, EOS, invalid slots and cache rings | Zero has substantial colocated tests; add only genuinely missing cases |

## 1. PLE hash: investigate a concrete signed/unsigned difference

**Local model follow-up:** This difference does not affect the current
Qwen4-35B-A3B GGUF: its valid token IDs and multipliers cannot set bit 63,
and the GGUF reference uses unsigned remainder. The existing hash test
covers the model boundary and synthetic high-bit cases. See the detailed
[model and reference audit](performance-investigation.md#ple-row-ids).
Recheck the bound and format contract for other models.

The XPU [Qwen4 PLE ID kernel](../../vllm-xpu-kernels/csrc/xpu/qwen4_exp/qwen4_exp_ops.cpp)
computes the XOR/multiply hash using defined unsigned 64-bit wraparound, then
bit-casts the resulting bits to signed `int64_t`, takes a signed remainder and
adds the positive head size if the remainder is negative. Its
[tests](../../vllm-xpu-kernels/tests/qwen4_exp/test_qwen4_exp_ops.py) cover
wraparound, EOS and cross-request history.

Zero's [`qwen4_ple_rows`](../src/model/ple_hash.cpp) computes the same kind of
wrapped hash in `uint64_t` but applies **unsigned** `% p.sizes[h]`. When the
high bit is set, signed-normalized remainder and unsigned remainder are not
generally equal. This source-level difference is real; it is **not yet proof
that zero is wrong**. The implementations may target different upstream model
contracts or conversions. Determine the authoritative Qwen4 model and engram
format, tokenizer IDs, multipliers, vocabulary sizes, exact reference version
and actual local model behavior before changing either path. Existing
[zero hash tests](../src/model/ple_hash_test.cpp) document current behavior.

A useful investigation should:

- Create explicit vectors whose mixed value has the high bit clear or set,
  including exact negative multiples and non-power-of-two head sizes. Compare
  intermediate hash bits and row IDs with the pinned model implementation and
  real metadata, not just generated text. Check the `INT64_MIN` boundary
  without relying on signed overflow or an invalid division.
- Test EOS at the current/prior position, sequence start, context crossing a
  chunk boundary, multiple gram lengths, head offsets, overflow and separate
  requests. Resolve whether the first EOS itself contributes normally before
  older tokens are replaced; compare code at the exact boundary.
- Keep existing supported model behavior unless the format evidence justifies a
  change. If multiple contracts exist, select by documented model metadata or
  reject unsupported inputs with a checked error; do not infer a mode from one
  convenient sample. Update independent references and fixtures only after the
  intended contract is established.

The XPU kernel also shows a GPU implementation with per-token/per-head work and
request-local context. Zero currently calls its host helper in
[`prompt.cpp`](../src/runner/prompt.cpp), [`ze.cpp`](../src/runner/ze.cpp),
[`speculate.cpp`](../src/speculation/speculate.cpp), and
[`joint.cpp`](../src/runner/joint.cpp), then obtains file-backed engram rows.
Moving hash work to GPU could align with the per-token GPU contract, but the
CPU-side file read needs row IDs: a naive device-to-host readback and wait may
cost more than it saves. Investigate the complete hash-to-row pipeline and
ownership, including file residency, while preserving GPU execution of
per-token model work. Do not silently add CPU model computation or claim a
speedup from the hash kernel alone. The XPU kernel's repeated binary search
and 64-bit division per head may be expensive on 140T.

## 2. QSA selection: histogram structure, row grouping and exact fallback

The substantial XPU [top-k implementation](../../vllm-xpu-kernels/csrc/topk_per_row.cpp)
is intended for generic top-k, not specifically zero's QSA selector. It
contains several useful independent ideas:

- Multiple interleaved SLM histogram copies spread contention; the source
  uses different copy counts for row length and available SLM. Clearing and
  merging more counters has a cost.
- Threads own portions of the histogram, compute local prefix information and
  participate in finding a threshold, rather than a single lane walking every
  bucket.
- Short rows can keep a bounded number of input elements in registers across
  histogram and emission, avoiding a second read. Longer rows fall back to
  rereads. Its comments explicitly measure the occupancy/loads trade-off.
- Several nearby rows can share a workgroup and barriers; the source discusses
  causal prefill rows with similar lengths. Each row still has independent
  scores and output.
- A small threshold candidate bucket can be ranked directly; overflow takes a
  finer or multi-step exact fallback. Scratch previously used for one stage can
  be reused only after all readers finish.
- For heavily concentrated buckets it aggregates repeated same-bin updates
  within a subgroup, and has special handling for equal keys. Its comments
  report that some cache hints did not improve the tested workload.

Zero's [`qsa_select.cl`](../shaders/qwen4/attn/qsa_select.cl) uses four exact
8-bit radix passes, shared atomics, a lane-zero threshold walk, and a final
ordered scan that keeps the first equal-scoring blocks and emits selected
cells in ascending order. It already packs above/equal counts into one scan.
The XPU generic top-k explicitly permits unspecified output ordering in some
paths and uses different key and tie semantics. **Do not copy its emission,
FP16-based bucket mapping or fallback as-is.** Any coarse classification
would need a proof that full original keys and zero's tie ordering are resolved
exactly, including NaNs and signed zero. No reduced-precision model values or
approximate selection are proposed.

Evaluate histogram replication, threshold search, register residency and
multi-row workgroups independently before combining them. For grouped rows,
ensure inactive rows and fallback decisions cannot make barriers divergent;
separate per-row histograms and final ordered emission. Test short and long
contexts, all-equal scores, concentrated and realistic distributions, equal
keys at the cutoff, partial blocks, maximum context and mixed segment lengths.
Compare cells byte-for-byte, then attention and continuation state. Tune the
actual 140T subgroup mapping, SLM consumption, GRFs and spills. Earlier
[inferzero](inferzero-new.md) and [llama.cpp](llama.cpp-new.md) notes already
identify related histogram ideas; this repository adds concrete grouped-row,
register-resident and candidate-overflow implementations to inspect.

**140T follow-up:** Four histogram copies have already been screened and
were inconsistent; parallel threshold search did not improve full-model
PP and TG in the long-context follow-up. Neither is an established win.
Run aggregation was subsequently tried in handwritten SIMD8 assembly.
It passed the selector reference screen with 128 GRFs and 2,208 bytes of
SLM. At 24,576 tokens and one row the broad-score control and trial were
111.90 and 112.42 µs; all-equal scores were 195.52 and 135.30 µs.
Four unprofiled model launches (control, trial, trial, control; two samples
each) gave PP512 means of 503.22, 489.75, 532.19 and 471.49 tokens/s and
TG96 means of 19.75, 20.59, 21.25 and 20.24 tokens/s, after 4,096 context
tokens. All experts were resident and profiling was off. The variation and
overlapping samples do not establish an end-to-end gain, so the trial was
not adopted. Raw results are under `build/qsa-run-aggregation/`. See also
the earlier [selection measurements](performance-investigation.md#qsa-selection).

## 3. Tiled GDN convolution: cooperative halo loads

The Xe2 [tiled causal convolution](../../vllm-xpu-kernels/csrc/xpu/gdn_attn/xe_2/chunk_causal_conv1d_tiled_xe2.hpp)
handles a tile of eight tokens and stages the input window plus convolution
halo in SLM. Work-items cooperatively load features, prefetch ahead, compute
multiple feature elements, and the final tile writes the persistent state. It
also has optional Q/K normalization and request/checkpoint metadata. These
are implementation options for its supported shapes and arithmetic; its
logical subgroup 16 and tile dimensions are not mandatory on 140T.

Zero already has GDN convolution, multi-row verification and deferred commit;
see [verify_record.cpp](../src/speculation/verify_record.cpp) and
[its GDN tests](../src/layers/gdn_prefill_test.cpp). Profile whether adjacent
rows repeatedly fetch the same halo in the current production kernels. If
so, prototype cooperative reuse without changing the order of per-output taps,
bias, activation or BF16/FP32 conversions. Do not fuse normalization unless
its reductions and rounding remain identical. Explicitly document logical
lane-to-word mapping, physical SIMD8 and bank-contiguous strides for packed
SLM loads. Compare halo loads saved against barriers, shared memory, GRFs and
occupancy.

The current [convolution](../shaders/qwen4/deltanet/conv.cl) retains its
three previous values in registers as it advances through tokens, loading
each new value once per channel. Staging that same serial window in SLM
would not remove repeated halo loads. A cooperative tile would need a
different token-parallel mapping, whose traffic, barriers and occupancy must
justify it while preserving each output's arithmetic order.

Test chunk lengths below, at and above the token tile, unequal sequences,
sequence boundaries, initial/empty history, partial tiles, checkpoint positions,
every accepted speculative prefix and later continuation. Verify convolution
outputs and ring state, then full GDN state and logits. The XPU prefill code
also uses a chunked matrix formulation in
[chunk_gated_delta_rule_kernels_xe2.hpp](../../vllm-xpu-kernels/csrc/xpu/gdn_attn/xe_2/chunk_gated_delta_rule_kernels_xe2.hpp);
that can regroup floating-point recurrence and is not an exact replacement
without proof and user agreement for any numerical change.

## 4. Speculative recurrence replay and PLE convolution state

The XPU [RecoverSSM kernel](../../vllm-xpu-kernels/csrc/xpu/gdn_attn/gated_delta_rule_recoverssm.hpp)
keeps a checkpoint read-only while recording per-step correction, normalized
key and decay data for accepted-prefix replay. Its comments describe its own
replay as exact under its state contract. Zero already preserves and commits
accepted GDN work; see [inferzero-new.md](inferzero-new.md) and
[verify_record.cpp](../src/speculation/verify_record.cpp). Compare the actual
saved bytes, repeated computation and state writes rather than adding a second
replay mechanism. Prove that any replay expression uses zero's exact original
multiply/add order, FMA behavior, intermediate rounding and initial state;
the same recurrence written algebraically can yield different bits.

XPU's [Qwen4 PLE convolution](../../vllm-xpu-kernels/csrc/xpu/qwen4_exp/qwen4_exp_ops.cpp)
has decode, segmented prefill and speculative modes, plus a separate
writeback path. It distinguishes missing initial states, padded/invalid slots,
accepted prefix and indirect token mappings. Zero's
[`ple_conv_decode.cl`](../shaders/qwen4/ple/ple_conv_decode.cl) already fuses convolution,
SiLU, residual contribution and history shift for decode, and its verifier
has separate history commit. The XPU operator rounds the convolution to BF16
before activation; zero's path uses its own FP32 operations. It is a useful
state-lifetime and test reference, not a numerically compatible port.

Compare history bytes for zero accepted drafts through the maximum width,
empty/padded segments, indirect rows, missing initial state, overlapping input
and output, cancellation and next-token continuation. Ensure separate
workgroups cannot overwrite history that another still reads; preserve zero's
ordering and ABI. Include shape and alias checks as checked `Status` returns.

## 5. Compact split plans for mixed-length attention

**Paired dense prefill trial:** A host dispatch experiment assigned each
sequence slice its own dense grid and passed that grid to the existing
handwritten merge kernel. It passed the uneven-prompt continuation checks
in `paired_prefill_bench --edges`. In two alternating launches per arm,
two samples per shape, paired prefill at 288+312 rows averaged 606.5 and
645.3 tokens/s for the control versus 646.0 and 655.3 for the candidate;
at 30+29 rows the controls averaged 290.2 and 286.8 versus 278.3 and 286.8.
Results varied by shape and launch, without a consistent improvement, so
the change was not adopted. All experts were resident; profiling was off.
The saved patch and raw timings are under `build/vllm-pair-compact/`.

The XPU [group split-K design](../../vllm-xpu-kernels/docs/group_split_kv_design.md)
describes a compact list of `(sequence, tile start, tile count, split index)`
for mixed-length decode. A planner partitions only the live tiles and avoids
launching empty workgroups; the reducer consumes the same explicit per-sequence
split counts rather than recomputing a different heuristic. The design calls
out a concrete 33-tiles/8-splits mismatch where a mismatched reducer would drop
a live contribution. The document is a design description; confirm its actual
entry-point and default dispatch before treating it as available or measured.

Zero already splits attention and has compact merge work; see
[`attn.cpp`](../src/layers/attn.cpp),
[`verify_record.cpp`](../src/speculation/verify_record.cpp) and
[compact merge tests](../src/layers/attn_merge_q16_compact_test.cpp). The
safe first experiment is to compact dispatch of **existing partitions** or
skip known-empty ones while keeping every live partition and merge order.
Evenly repartitioning keys changes floating-point summation and is not assumed
bit-identical. Do not copy the other package's Python/CPU per-token planner;
prepare any token-dependent model work on the GPU and preserve zero's host
scheduler's legitimate request-level metadata responsibilities.

Validate exact coverage with no overlap, stale/empty partials, zero and one
live split, the 33/8 case, mixed sequence lengths and windows, ragged tails,
segment reuse, graph replay, cancellation and poisoned scratch. Measure
planner/descriptor overhead, empty groups, GPU utilization and total latency
for realistic joint batches as well as a single request.

## 6. QSA visibility, compression and first-position invariants

The checkout has explicit Qwen4 kernels for visible compressed blocks, expanding
selected block indices, cache-row stores and pooling completed raw-key groups;
see [qwen4_exp_ops.cpp](../../vllm-xpu-kernels/csrc/xpu/qwen4_exp/qwen4_exp_ops.cpp)
and [its tests](../../vllm-xpu-kernels/tests/qwen4_exp/test_qwen4_exp_ops.py).
A query is bounded by both its logical position and sequence length. Complete
blocks are expanded and a partial causal tail is treated separately. The
compressor can gather some keys from the current chunk and earlier ones from a
state ring, while recording the **first** position of a pooled group, including
three-axis positions where applicable.

Zero already combines its QSA raw-key write, ordered pooling, normalization
and rotary work in [`qsa_keys.cl`](../shaders/qwen4/attn/qsa_keys.cl), and
selects ordered cells in [`qsa_select.cl`](../shaders/qwen4/attn/qsa_select.cl).
This source is most useful as an independent boundary and segmentation audit,
not as a reason to split zero's fused path into more launches. Compare the
pooling accumulation order and output formats before adapting any part; XPU
stores pooled BF16 and zero's code uses its own FP32 path.

Exercise a group entirely in a new chunk, crossing a chunk or ring boundary,
multiple requests with different start positions, incomplete groups, visual
M-RoPE positions, restored checkpoints and every speculative acceptance
length. Compare raw keys, pooled keys, first positions, selected cells and
future logits. Guard invalid slots and metadata using zero's existing status
and ownership contracts. Profile before adding a precomputed visibility
buffer that might cost more than the arithmetic it saves.

## 7. MoE tile maps, shared dispatch and tail handling

The Xe2 [routed plus shared expert example](../../vllm-xpu-kernels/csrc/xpu/grouped_gemm/xe_2/moe_shared_fused_decode_xe2.cpp)
constructs an expert-major tile map, gathers rows, submits routed tiles and a
shared-expert panel in one grid, performs an activation step, then finalizes
in a later kernel. For small route sets it derives stable rank and distinct
expert positions from the staged IDs. Its grid reserves an upper bound for
routed tiles; the source explicitly keeps surplus routed groups from being
misclassified as shared-expert work.

This particular example is Qwen3.5/3.6 with FP8 weights, not zero's Qwen4
weight formats, and its six-kernel sequence is not a single fused kernel.
Zero already groups expert routes, fuses gate/up in some cases and uses
specialized small/multi-row paths. Inspect live routed counts, blank tiles,
gather traffic, shared expert launch scheduling and per-projection GPU time.
A unified launch is worth testing only when it preserves each path's exact
weight decode, arithmetic and final accumulation order and does not increase
inactive work or GRFs. Use the existing formats and all-resident model.

Test one repeated expert, all distinct experts, skewed and empty experts,
non-multiple tile sizes, maximum routes, expert order and shared/routed output
boundaries. Initialize or poison unused map entries and check that inactive
groups cannot read the shared panel. The separate Xe3 grouped GEMM code is a
source of layout ideas, not proof of Xe2/140T performance or permission to
adopt its lower-precision data formats.

## 8. Block-2D surface alignment and loading pipeline

The Xe2 [block-2D alignment helper](../../vllm-xpu-kernels/csrc/xpu/attn/xe_2/collective/block_2d_align.hpp)
describes a 64-byte surface-base requirement for its load/store path. Per-head
slices with awkward byte strides can be misaligned even if the allocation is
aligned. Its solution rounds the base down, widens the surface and adds the
remainder to the contiguous coordinate. The comments distinguish BMG and PVC
behavior; they do not prove the same behavior on 140T or on every Xe load
instruction.

Audit actual 140T assembly, surface descriptors, base alignment, pitch,
coordinate units and hardware constraints for any zero kernel that issues
block-2D loads. This is especially relevant to uncommon head widths and
subviews, including vision. Do not round a pointer before its allocation or
widen a surface past valid memory: prove the allocation and every accessed
coordinate, or select an existing safe fallback. Test head-zero and later
heads, subviews, unaligned strides, first/last rows, tails and guard regions.

The XPU [attention mainloop](../../vllm-xpu-kernels/csrc/xpu/attn/xe_2/collective/chunk_prefill_mainloop.hpp)
also prefetches Q/K/V tiles with explicit producer/consumer synchronization.
Inspect zero's load stalls and dependency schedule before attempting a similar
pipeline. Preserve each query's current traversal and accumulation, use the
actual Xe memory instructions and test barrier convergence and resource
pressure. The source's cache hints and Xe2 policy numbers are not 140T tuning
results.

## 9. Ordered eligible-token compaction and sampler specialization

The XPU [compact sampling mask kernel](../../vllm-xpu-kernels/csrc/xpu/sampler/compact_sampling_mask_kernels.hpp)
processes fixed-size contiguous waves, vector-loads full chunks with scalar
tails, uses a workgroup scan for ordered eligible IDs, and combines neighboring
nibbles into packed mask bytes. Inactive rows are explicitly zeroed. The
[other sampler kernels](../../vllm-xpu-kernels/csrc/xpu/sampler/topk_topp_sampler_kernels.hpp)
specialize random-only, top-k, top-p and combined cases.

Zero already has GPU sampling and grammar paths, including guarded passes in
[verify.cpp](../src/speculation/verify.cpp). First determine whether generating
or consuming a compact eligibility mask is a measurable cost and whether the
mask represents the same grammar/penalty semantics. A list of finite logits is
not automatically identical to zero's grammar-valid token set. A vectorized
scan must preserve token ID order, top-k/top-p boundaries, tie behavior,
nonfinite handling and every seeded RNG draw. Do not replace zero's sampling
contract with the XPU sampler's contract.

Test empty and full masks, odd vocab sizes, word and subgroup boundaries,
unaligned views, inactive rows, overflow capacity, grammar state transitions,
multiple requests and near-equal logits. Include the mask generation, scan,
sampling and final selection in timing, plus end-to-end generation. Check
logical subgroup mapping and tail stores for SIMD8 hardware.

## 10. ASR and vision: rotary and attention geometry

The generic XPU [multimodal rotary kernel](../../vllm-xpu-kernels/csrc/xpu/sycl/multimodal_rope.cpp)
precomputes section boundaries, selects per-axis cosine/sine pointers, and
uses either a workgroup per token or a workgroup per token/head depending on
shape. It has separate contiguous and interleaved section handling and
vectorized cases. This provides a concrete occupancy hypothesis for short
vision sequences and decoder preparation.

Zero already has [vision rotary recording](../src/qwen-vl/vision_rope.cpp),
vision-aware decoder preparation and ASR decoder kernels. Compare actual head
counts, position sections, strides, table contents and operation order before
trying a second geometry. The XPU kernel's lookup-table precision and
logical subgroup 32 cannot be assumed to reproduce zero's exact sin/cos or
rounding. Test temporal/height/width changes, repeated and asymmetric grids,
text/image transitions, section edges, long positions, odd tails and
query-versus-key head counts. Benchmark the complete vision or ASR stage,
not just the rotary launch. The repository does not establish a direct
Qwen3-ASR frontend or Qwen-VL tower optimization beyond these reusable
primitives; see [others-asr-vl.md](others-asr-vl.md) for broader coverage.

## 11. What not to copy blindly

- The package contains many FP8, MXFP4 and other precision-specific kernels.
  They are not proposals to change zero's model precision or approximate its
  outputs. Some generic top-k paths use a coarse FP16 bin as an internal
  partition; only an independently proven exact full-key result would even be
  eligible for comparison with zero's selector.
- The chunked GDN matrix algorithm, alternative softmax trees, reordered
  splits, fused epilogues and other algebraic rearrangements can alter bits.
  Identical mathematical formulas or another project's tolerance tests do not
  establish zero's bit-identical contract.
- The checkout uses PyTorch, SYCL and exception-based checks. Zero's engine
  requires C++23, explicit `Result`/`Status`, checked factories and no
  exceptions; adapt the concept, not its host API or error handling.
- The source includes Xe3 specializations and SG16/SG32 kernels. Choose a
  logical subgroup and host launch mapping per zero kernel while respecting
  physical SIMD8 execution and zero spills/fills.
- The XPU PLE n-gram hash and zero's GPU **draft** n-gram lookup are different
  features. Do not conflate an embedding-row hash with speculative suffix
  matching.

## Validation and acceptance

This survey proposes investigations only. For an implementation, write focused
colocated tests first, use red–green–refactor and run the prescribed CMake build
and CTest gates. Compare against the current GPU path and the independent CPU
reference as appropriate, including intermediate values, route/cell order,
state, next logits, partial rows, rejected drafts, invalid metadata and
asynchronous lifetimes. Check host/shader ABI, subgroup lane mapping,
register usage, zero spills/fills and comment-stripped assembly-byte equality.

Use the same model, fixtures, options, harness and timing settings for
baseline and candidate. Profile separately to locate costs, then accept a
performance change only on repeated **unprofiled** `zero bench` prompt and
generation throughput. For text and image inference, all experts must be
resident before timing: use `--expert-cache-max-slots 0` and verify JSON
reports `runtime.max_expert_cache_slots_per_layer` as `0` and
`runtime.expert_cache_file` as `null`. Use a fresh image and prompt for an
uncached image test. If the resident model does not fit, report the shortfall.
Add appropriate mixed-request, startup or ASR benchmarks where those are the
actual target; do not infer their results from a single kernel trace.
