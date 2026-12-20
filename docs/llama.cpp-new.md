# llama.cpp ideas for zero

Source survey: 2026-12-20, local llama.cpp checkout `18e1bd7e5`. This is a
source/documentation comparison, not a new experiment or a measured speedup
for zero. The earlier [cross-engine survey](others.md) describes the checkout
at `d3178706c` and several ideas already adopted by zero; this note revisits
those findings and newer Intel, Qwen4 and serving changes. Source links point to
`~/workspace/llama.cpp`.

The target is zero's Qwen4-35B-A3B runner on Arc 140T with Level Zero,
hand-kept Xe assembly and all experts resident during performance acceptance.
llama.cpp has SYCL and Vulkan Intel paths, plus CUDA, AMD, Metal and OpenCL
implementations. Even Intel B60/B70 results are from different GPUs, runtimes,
model graphs, layouts and precision settings; they do not establish an Arc
140T gain. A backend implementation of a generic operator also does not prove
that Qwen4 dispatches that operator.

Transfer the mathematical structure, buffer lifetime and load scheduling
where appropriate. Preserve zero's established bit-identical kernel behavior,
including accumulation, selection and tie order. Quantization, lower-precision
state, approximate attention and any other change to model numerics require
explicit user agreement. Per-token model work, including embedding, sampling,
draft preparation and acceptance, stays on the GPU. Arc 140T executes SIMD8
natively, but logical subgroup size is selected per kernel. Never regenerate
hand-kept `.asm` source from a binary.

## Shortlist

| Priority | Candidate | Source observation | Relationship to zero |
| --- | --- | --- | --- |
| 1 | Validate PLE head ranges against the model-format contract | llama.cpp now rejects overlapping head intervals | Zero checks size and bounds but does not check pairwise overlap; some tests deliberately overlap |
| 2 | QSA radix histogram replication and parallel threshold search | SYCL top-k uses interleaved histogram copies and a workgroup scan | Zero's QSA selector uses shared atomics and a lane-zero bin walk |
| 3 | Check DFlash2 target-feature metadata and tap compatibility | Recent Qwen4 fix distinguishes attention-input and HC-mean taps | Zero captures the next attention mixed read and parses target-layer IDs |
| 4 | Reuse index keys and tune tile/load mapping | New SYCL lightning indexer has vector and XMX paths | Its operator/shape is not necessarily Qwen4's; zero already reuses QSA keys across two rows |
| 5 | Reduce inactive work in short-K projections | Vulkan assigns otherwise idle groups to other output rows | Inspect zero's actual K, subgroup mapping and occupancy first |
| 6 | Evaluate command-list creation against actual reuse | SYCL waits for a stable graph before recording | Zero already records Level Zero lists and reuses several shapes |
| 7 | Tune exact multi-token routed expert execution | SYCL MMVQ supports up to eight token rows; Vulkan has fused MoE paths | Zero already has grouped multi-row and fused gate/up kernels |
| 8 | Measure speculative widths with controlled acceptance | llama.cpp has synthetic acceptance for cost studies | Zero has real speculative benchmarks, adaptive width and GPU lookup |
| 9 | GPU lookup strategies with confidence/frequency evidence | llama.cpp has multiple n-gram maps and a shared pool | Zero already uses GPU suffix scanning ahead of a model drafter |
| 10 | Audit file-cache compatibility and state publication | llama.cpp records model, projector, draft, adapter and cache compatibility | Zero already has disk/RAM checkpoints, identity and lifecycle tests |

## 1. PLE head-range overlap: format validation gap to investigate

llama.cpp's recent [Qwen4 metadata change](../../llama.cpp/src/models/qwen4exp.cpp)
rejects pairs of overlapping PLE head row ranges. Its commit explains that
metadata accidentally rounded through BF16 can still fit the total table size
while causing one head to read another head's rows. This catches a silent
model-quality problem that a table-size check alone cannot catch.

Zero's [PLE parser](../src/model/config.cpp) checks head count, nonzero sizes,
and each head's representable end, while [engram loading](../src/model/engram.cpp)
checks the largest end against the table. The parser does **not** presently
compare head ranges pairwise. However, [config tests](../src/model/config_test.cpp)
construct maximum-head-count fixtures with all offsets zero and expect them to
be accepted. That is evidence of current behavior, not proof that overlapping
head ranges are intended by the model format. Do not silently add a rejection
without reconciling the published Qwen4 format, real model metadata and these
fixtures.

An investigation should:

- Inspect real supported GGUF metadata and upstream conversion/format
  definitions to establish whether PLE heads must have disjoint ranges, or
  whether intentional sharing is valid for any supported model.
- If disjointness is a genuine invariant, add parser tests *first* for
  identical, nested and partially overlapping ranges, adjacent ranges that
  merely touch, out-of-order disjoint ranges, zero sizes and overflow. Update
  the maximum-count fixtures to use disjoint valid ranges, then return a
  descriptive `Status` on corruption.
- Validate using widened arithmetic or already-checked ends; do not make
  `offset + size` overflow while checking. Preserve existing count and table
  bounds and RAII behavior.
- If intentional overlap is legal, retain it and instead consider a diagnostic
  or a narrower validation rule backed by the actual metadata contract. The
  important result is a documented compatibility decision, not blindly
  matching another parser.

This is a correctness/compatibility lead, not a speed optimization. No real
corrupt model was loaded or reproduced during this survey.

## 2. QSA radix selection: interleaved private histograms

The new SYCL [large-k radix selector](../../llama.cpp/ggml/src/ggml-sycl/topk-radix.cpp)
uses four most-significant-byte passes over sortable floating-point keys. It
keeps eight histogram copies interleaved by bin in SLM so neighboring lanes
spread atomic increments and bank accesses. A workgroup scan finds the
threshold bucket. If the bucket contains exactly the remaining number of
winners, later digit passes are unnecessary for determining the **set**. A
separate multi-workgroup variant splits very wide rows into multiple passes;
its source says the extra launches have a device-specific break-even and the
reported tuning is for another Intel device.

Zero's [QSA selector](../shaders/qwen4/attn/qsa_select.cl) uses a shared
histogram and a lane-zero bin walk. This overlaps the candidates in
[inferzero-new.md](inferzero-new.md) and [llm.asm-new.md](llm.asm-new.md), but
llama.cpp supplies a concrete **interleaved histogram-copy layout** and an
additional exact-threshold shortcut to evaluate independently.

Crucial semantic difference: llama.cpp's generic selector explicitly returns
winning indices in no particular order and its atomic emission does not
establish zero's lower-index tie choice. Zero emits QSA cells in ascending
block order and selects the earliest equal-scored blocks. Do not port the
emission algorithm as-is. A proof for early termination must show that either
all entries within the pivot prefix are needed or that the remaining full-key
and tie rules are still resolved correctly. The extra SLM, clear/reduction
work and barriers may cost more than saved contention on a 140T.

Measure one, two, four and eight histogram copies or an equivalent mapping
under realistic score distributions, not just all-equal synthetic rows.
Evaluate the threshold scan and early termination separately. Include zeros,
nonfinite values according to zero's oracle, all-equal scores, cutoffs through
ties, short rows, maximum context, sparse/dense transition and multi-row
verification. Require identical scores, selected cells, cell order, persistent
state and next logits; check SIMD8 lane-to-word mapping, SLM banks, GRFs and
zero spills. Then compare unprofiled PP and TG.

## 3. DFlash2 feature taps: validate metadata, not just dimensions

A recent llama.cpp [Qwen4 DFlash2 fix](../../llama.cpp/src/models/qwen4exp.cpp)
records which target feature the drafter expects. The change describes the
Qwen4-35B RadixArk/incoai drafts as using mixed attention input, while another
Qwen4Exp-family target can use an HC mean; a draft-declared mode takes
precedence over a target-specific default. Its converter and runtime were
updated together. A correctly shaped but semantically wrong tap may run and
produce poor acceptance rather than an obvious error.

Zero's [DFlash2 config parser](../src/dflash2/config.cpp) reads the target
layer IDs and shape fields, and its [tap contract](../src/speculation/taps.hpp)
records the next attention-half HC mixed read. The existing
[tap check](../src/speculation/taps_check.cpp) compares those values with the
CPU reference. This matches the documented Qwen4-35B attention-input intent,
but the surveyed config parser does not visibly validate a declared
`feature_tap_mode`. Investigate which safetensors configs zero supports,
whether that field is present on any actual checkpoint, how the upstream
layer IDs correspond to zero's next-layer indexing, and whether absent-field
defaults are justified for the specific model.

If the format permits multiple modes, a safe first change is to parse and
explicitly reject a present unsupported mode rather than silently ignoring it;
only add another mode when requested and independently validated. Tests should
cover absent, supported, unsupported, malformed and null mode values,
multiple target layers, taps around the PLE boundary, exact-prefill and
chunked-prefill paths, snapshot restore and subsequent draft acceptance.
Compare captured taps directly, not just the model's final answer. This is a
compatibility lead; no failure of the supported local draft was demonstrated.

## 4. Intel indexer: reuse keys across heads and token rows

llama.cpp's new SYCL [lightning indexer](../../llama.cpp/ggml/src/ggml-sycl/lightning-indexer.cpp)
has a vector path that loads several key vectors into registers and reuses
them while traversing query heads. Its XMX path packs query rows, stages or
directly loads key tiles, and reuses each matrix operand across multiple token
rows. The source comments report a B60 preference for a particular FP16 tile,
with 8–19% faster four-head cases versus a smaller tile. The feature is
opt-in, shape/alignment constrained, uses an indexer embedding width tied to
its `WARP_SIZE * 8`, and may convert FP32 query operands for XMX. In the
current [Qwen4 model graph](../../llama.cpp/src/models/qwen4exp.cpp), a comment
says Qwen4's few index heads are scored through plain operations rather than
the CUDA lightning indexer. Therefore neither the reported B60 timings nor
operator availability establish a Qwen4 or 140T gain.

Zero already [shares pooled keys across two QSA query rows](../src/runner/prefill_record.cpp)
with per-row visible lengths and selection. Compare the current assembly's
key and query reloads, tile traversal, register budget and occupancy to the
vector path's reuse. An exact experiment might group more independent rows or
heads while keeping each score's FP32 multiplication, clamp, head combination
and reduction order unchanged. Do not convert operands to FP16/BF16 merely to
use XMX: that changes arithmetic and requires agreement. Matrix tiling and
parallel reductions may also change rounding even with unchanged inputs.

Validate every score and selected cell against the current path for each
query, including variable visible prefixes, partial pool blocks, tails and
ties. Check register usage and spills; a larger reuse tile can reduce
parallelism. Profile indexer cost separately and then require repeated
unprofiled PP/TG gains on the actual 140T.

## 5. Short-K matvec occupancy

A recent Vulkan change ([small-K K-quant matvec](../../llama.cpp/ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_base.glsl))
observed that when each superblock consumes a fixed thread group, rows with
only one or two superblocks leave other groups idle. Full workgroups assign
those spare groups to other output rows; partial workgroups keep the previous
path. Tests cover K = 256, 512 and 768 and partial final workgroups. The commit
does not supply a 140T Qwen4 throughput result.

This is a general occupancy idea. Zero's decode and verify kernels already
specialize by projection and use SIMD8 row ownership; its
[performance notes](simd8-performance.md) document row and token tiling.
Find a real supported projection with short K where subgroups or lanes are
actually inactive, and measure its contribution before changing dispatch. The
new work assignment must not change the order of per-row sums or assume a full
last group. Test packed Q4_K/Q5_K/Q6_K offsets, scale/min decoding, guards,
non-multiple output rows, subgroup mapping and both full and partial grids.
Keep the checked current path where assumptions do not hold.

## 6. Expert fusion and multi-token reuse

llama.cpp's [SYCL multi-token MMVQ](../../llama.cpp/ggml/src/ggml-sycl/mmvq.cpp)
extends routed MoE matvecs to up to eight token rows. Its new Vulkan
[MoE shader](../../llama.cpp/ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_moe.comp)
fuses gate/up plus activation for some shapes and separately fuses down,
routing weights and expert sum for up to eight tokens. The associated commit
reports a +5.6% geometric-mean TG128 gain over eight MoE models on an RTX
5090, with pp512 −0.8% within the stated run noise. Those are different
models and GPU paths, not a zero result.

Zero already shares inputs across gate/up, groups routed experts and supports
multi-row verify. Its prior [other-engine survey](others.md) records a
rejected or unhelpful expert-down/sum fusion in related 140T work. Do not
assume llama.cpp's down-plus-sum result reverses that evidence. First map
zero's current kernels and measure per-projection GPU time with identical
routing. If an exact untested reuse opportunity remains, vary one factor at a
time: weight read reuse across token rows, group size, activation gathers or
temporary stores. Preserve route order and each floating-point operation;
combining expert results in a different order violates the current contract.

The Vulkan commit also strengthens overlap checks so a fused output cannot
alias a still-live input in a device allocation. That is a useful **correctness
check** even if no fusion is adopted. Test aliases and subviews, output
lifetimes, distinct routes, tails, repeated graph replay, full intermediate
values and next logits. Require zero spills and compare both PP and TG before
retaining any change.

## 7. Intel attention staging and register pressure

llama.cpp's newer [Intel B70 Vulkan attention](../../llama.cpp/ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_cm1_flip.comp)
has a variant that distributes K and V loads across threads in one register
array, stages them together, and optionally avoids carrying the next tile in
registers. It changes subgroup distribution and SLM use for its cooperative
matrix layout. The source's shape constraints include GQA ratio 1 and FP16/BF16
K/V for the described path; those assumptions do not match every Qwen4 QSA
or zero cache mode.

The transferable question is whether sharing the lifetime/storage of K and V
loads can save registers without losing memory-level parallelism. Zero already
has [attention reuse and register tuning](simd8-performance.md), split-QSA
kernels and packed layouts. Inspect the specific hot 140T kernel, its native
SIMD8 execution, subgroup lane mapping and live-register ranges. A candidate
must preserve the exact K/V values, causal mask, softmax and ordered reduction.
Avoid adopting a different KV format or cooperative-matrix precision. Include
long/short contexts, sparse selection, tails, active segment counts and 128 vs
256 GRF performance. Benchmark real unprofiled inference rather than assuming
the B70's cache geometry.

## 8. Command-list recording and replay break-even

llama.cpp's [SYCL graph support](../../llama.cpp/docs/backend/SYCL.md) now
waits for a configurable number of stable calls before recording a graph,
because capture has a fixed cost and short-lived shapes may never amortize it.
The documented default threshold is specific to its SYCL graph implementation
and may need adjustment for small prompt batches or speculative widths.

Zero uses explicit Level Zero command lists and has reusable prefill, decode,
verification and DFlash2 graphs; its recording and replay costs are different.
Trace creation, preparation, replay count, invalidation and retained memory
for each actual width and session. If short-lived variants dominate startup or
TTFT, compare eager/one-shot execution with delayed recording using measured
break-even, while retaining zero's current exact scheduling and resource
lifetime guarantees. Account for cold and warm runs, variable context,
concurrent requests, cancellation and memory limits. This is only worth
building if zero's measurements show material setup cost.

## 9. Speculation: synthetic cost measurement and GPU n-gram options

llama.cpp's [speculative guide](../../llama.cpp/docs/speculative.md) offers
synthetic acceptance rates or mean acceptance length to measure verification
cost independently of a drafter. Its generated output is explicitly invalid
model output because accepted proposals need not match the target. For a
controlled, isolated benchmark, this can answer how much a verified width costs
and what acceptance would be required to break even. It must not be a normal
serving option or be confused with real correctness/throughput measurements.
If implemented, use a dedicated benchmark fixture, label results synthetic,
validate all arguments, keep the target's state consistent with the chosen
synthetic test method, and prevent test output from entering a user session.
Real-draft acceptance, seeded correctness and unprofiled `zero bench` remain
the acceptance evidence.

llama.cpp also offers multiple lookup drafts: last matching n-gram, repeated
continuation maps and a bounded shared hash pool. Its guide recommends wider
windows for some MoE workloads; those defaults are not measured for zero's
bandwidth and verifier width. Zero already performs [GPU n-gram scanning](../src/speculation/ngram.cpp)
before a model drafter and caps verification width. Potential experiments are
an indexed GPU history, frequency/minimum-hit policies or a longer supported
window. Account for index maintenance, collision verification, memory,
context truncation, per-sequence isolation and all target verification work.
No CPU per-token map should be introduced. Compare repetitive code/JSON and
nonrepetitive prose, recording proposals, acceptance, cost, cache use and
end-to-end throughput. The [Strata survey](strata-new.md) covers a related
but different idea: lookup appended after model proposals.

## 10. Disk cache, compatibility and hybrid state

llama.cpp's [server documentation](../../llama.cpp/tools/server/README.md)
describes choosing disk entries only when they materially improve on the best
local/RAM match, retaining useful hybrid checkpoints near user-message
boundaries, bounding disk size and checking model, projector, drafter, adapter,
KV and RoPE compatibility. It also notes prompt and decode batch sizes need not
produce bit-identical logits in every backend. These are useful policy and
lifecycle comparisons, not evidence that zero lacks a disk cache.

Zero already documents [disk cache](disk-cache.md), [cache identity](cache-identity.md),
[checkpoint placement](checkpoint-placement.md) and shared prefixes. Audit any
remaining differences using zero's actual supported features: model and engram
identity, drafter/tap compatibility, image/vision restrictions, state/KV
layout, committed boundary and changes to runtime options. A valid hit needs
recurrent, convolution, PLE and attention state for the **same** prefix;
matching token IDs or a long KV prefix alone are insufficient. Compare restore
cost with recomputation, and test failed or interrupted writes, stale files,
concurrent readers, cancellation, disk pressure and invalid metadata. Preserve
zero's exactness and atomic-publication contracts rather than importing another
backend's assumptions.

## Other observations and exclusions

- Zero already has the main earlier llama.cpp ideas: draftless-first stacking,
  DFlash2, MTP, GPU sampling, GDN prologue fusions, ordered QSA cells, tiled
  Intel DPAS and shared-prefix/checkpoint machinery. Recheck the current path
  before treating a generic upstream feature as missing.
- Grouping a prompt's selection for multiple QSA queries, reusing another
  query's top-k, changing KV format, requantizing weights on load, or adopting
  a different attention accumulation is a numerical/model change. Such
  experiments require explicit agreement; they are not speed suggestions under
  the current contract.
- llama.cpp's recent DFlash device-access check is a useful integration test
  pattern if zero gains multiple devices. The present single-device runner
  should still validate buffer context, shape, lifetime and checked errors;
  do not infer multi-device support from another engine.
- CUDA, Vulkan and SYCL source may use exceptions, compiler-generated kernels,
  different subgroup sizes or CPU per-token work. Adapt only relevant
  algorithms to zero's C++23 `Result`/`Status`, GPU execution and Xe assembly
  rules.
- Source inspection found no new 140T end-to-end measurements. Negative or
  incomplete results in the earlier surveys remain relevant and should be
  revisited only with a specific new hypothesis.

## Evaluation and acceptance

Before implementation identify the current production baseline and supported
model format. Write colocated tests first and use red–green–refactor. Keep the
CPU reference independent; compare intermediates, outputs, persistent state
and next-step logits as appropriate. Include malformed metadata, range
boundaries, ties, partial tiles, rejected drafts, concurrent ownership,
cancellation and failure cleanup. Check host/shader ABI, subgroup mapping,
register use, zero spills/fills and comment-stripped assembly-byte equivalence.
Run the repository's CMake build and ctest gates.

Use the same model, engram, runtime options, fixture, harness, warmups and timing
settings for baseline and candidate. Run GPU jobs serially. Collect profiling
separately to locate costs; accept performance changes only on repeated
**unprofiled** `zero bench` PP and TG. Keep all experts resident with
`--expert-cache-max-slots 0`; verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as 0 and
`runtime.expert_cache_file` as null. If the model does not fit, report the
memory shortfall. Serving changes also need request latency, cache reuse,
fairness and physical memory measurements. Record neutral and negative results.
An uncached image benchmark uses a fresh image and prompt with weights already
resident.
