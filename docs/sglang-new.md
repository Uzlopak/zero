# SGLang ideas for zero

Source survey: 2026-12-20, SGLang checkout `862486f460`. This is a review of
source and existing documentation, not a new experiment or a measured speedup
for zero. It covers both serving ideas and transferable kernel algorithms,
including ideas implemented for NVIDIA GPUs. SGLang paths below refer to the
neighboring `~/workspace/sglang` checkout.

The target is zero's Qwen4-35B-A3B runner on Arc 140T, using Level Zero and
hand-maintained Xe assembly. SGLang supports Qwen4-Exp, but many of its
implementations target CUDA, HIP, large distributed GPUs or different model
and tensor layouts. Its Qwen4 PLE code has explicit restrictions: in the
surveyed source it rejects two-batch overlap, NGRAM speculation and
speculative top-k above one. SGLang's other generic features should not be
assumed to work with Qwen4 merely because they exist in the repository.

The useful things to adapt are dataflow, arithmetic, scheduling and testing
principles, not CUDA instructions, warp sizes or benchmark results. Native
hardware execution on Arc 140T is SIMD8; logical subgroup size remains a
per-kernel choice. Preserve existing model arithmetic and output semantics,
including rounding, reduction and tie order. Quantization, approximations and
other numerics changes require explicit user agreement. Per-token model work,
including draft preparation, acceptance and sampling, stays on the GPU.

## Shortlist

| Priority | Candidate | Why investigate | Existing zero overlap |
| --- | --- | --- | --- |
| 1 | DFlash2 selector: reuse codebook rows, pipeline loads and reuse dead scratch | NVIDIA selector exposes repeated-row reuse and staging opportunities in a real hot-path candidate | Zero already has a parallel selector walk; measure first |
| 2 | Exact top-k: fast candidate filter with a provably exact overflow fallback | SGLang's NVIDIA local-top-k avoids sorting all logits in favorable rows | Zero already has an exact two-stage top-16 and sampler shortlists |
| 3 | Pack unequal speculative lengths for joint verification | Avoid computing padded rows across concurrent sequences | Zero already has joint verify and per-request draft budgets |
| 4 | Fuse PLE gate / normalization or convolution dataflow | Qwen4-specific SGLang kernels expose explicit intermediate rounding and variable-length state handling | Zero already fuses parts of PLE and has per-sequence state |
| 5 | Reduce DFlash2 context-ingest memory traffic | Fuse adjacent key/value projection post-operations and stores where exact | Zero has DFlash2 ingestion and attention kernels |
| 6 | Checkpoint placement and two-resource cache accounting | Qwen4 needs both attention KV and recurrent state at a compatible boundary | Zero already has fork placement, prefix sharing and budget tests |
| 7 | Batch-aware speculative adaptation and chunk-latency scheduling | Avoid wasting rows or delaying interactive decode as load changes | Zero has adaptive DFlash2 width, a draft budget and chunk scheduling |
| 8 | Engram I/O deduplication and page hints | SGLang gathers distinct rows and hints cold pages for prefill | Zero already issues per-row file hints and overlaps some reads |
| 9 | Queue fairness and cache-aware admission | Bounded reorder can retain prefix reuse without unbounded starvation | Zero already uses FIFO, matching and shared-prefill coordination |
| 10 | Cache identity and in-flight lifetime hardening | Multimodal inputs, shared state and asynchronous commits complicate safe reuse | Zero already validates model identity and limits visual cache reuse |

## 1. DFlash2 selector: reuse rows and stage the next load

SGLang's NVIDIA [DFlash2 selector walk](../../sglang/python/sglang/kernels/jit/csrc/speculative/dflash_select_walk.cuh)
stages codebook rows into shared memory, issues some loads ahead of their use,
and reuses storage after earlier data is dead. Its comments identify a concrete
reuse: on the first row all predecessor states are the anchor, so it loads that
predecessor once and makes the necessary local copies. It also notes one shape
where reusing dead row storage for partials lowers static shared memory from
61 KiB to 43 KiB. These are source-level design observations, not timings for
zero or the 140T. NVIDIA `cp.async`, tensor instructions and warp/CTA layouts
are not directly portable.

Zero's [selector](../studio/dflash2_select_ze/dflash2_select_ze.cl) computes all
(row, previous-state, candidate) scores in parallel, then follows the selected
path. This avoids serially recomputing each row's choice and is already tested
against the CPU reference. However, each pair reads a rank-256 predecessor,
successor and gate; the same predecessor is reused for every candidate in a
state, and each successor and gate recur across states. On row zero there is
only one live predecessor. Review actual assembly and measure the selector's
share of each speculative step before changing it.

Candidate experiments:

- Stage a predecessor or successor row once per useful reuse group, or share
  coalesced block loads across SIMD8 subgroups. Compare its extra barriers,
  SLM traffic and occupancy against repeated cache hits.
- Load a future rank segment while computing the current one, with distinct
  buffers and correct lifetime; do not assume NVIDIA asynchronous-copy behavior
  or hardware synchronization exists on Xe.
- Share `pred[r] * gate[r]` across candidates only if the product is rounded at
  exactly the same point as today's expression, with the same multiplication
  and addition order and no newly contracted FMA. This is a possible exact
  common-subexpression reuse, not permission to change the score formula.
- Overlay scratch regions only after every reader has finished. Record the
  logical lane-to-word mapping, hardware width and bank-contiguous stride for
  packed SLM loads. Confirm 128/256-GRF choices and no spills/fills.

Compare every pair score, chosen candidate, tie decision, confidence and sampled
walk with the current kernel and CPU oracle. Include multiple rows, anchor
reuse, repeated IDs, all-equal scores, extreme values and all supported draws.
The selector's sampled path accumulates a sequential probability sum: preserve
its order and random-number consumption. Check full speculation outputs and
unprofiled throughput before keeping a change.

## 2. Exact candidate filtering for top-k

SGLang's NVIDIA [local DFlash top-k](../../sglang/python/sglang/kernels/jit/csrc/speculative/dflash_local_topk.cuh)
uses lane maxima to obtain a threshold that guarantees at least K elements at
or above it. It compacts qualifying candidates and ranks that smaller set. If
candidate storage overflows, including a heavy-tie case, it falls back to an
exact radix selector. The implementation uses BF16 ordering keys, stable
position tie breaking and a zero normalization rule; it also includes
NVIDIA-specific integer carry instructions and a distributed publication path.
The useful algorithm is the **bounded fast path plus exact fallback**.

Zero already computes exact top-16 in two stages:
[dflash2_topk_ze](../studio/dflash2_topk_ze/dflash2_topk_ze.cl) keeps per-lane lists,
then repeatedly merges their heads, followed by a global merge. Its
[sampler](sampling-optimization.md) also uses shortlists and radix fallbacks.
Measure top-k independently and within DFlash2 before replacing either.
SGLang's BF16 packed key cannot simply represent zero's FP32 logits or its
248,320-token vocabulary with a 16-bit position; design an appropriate exact
key or keep scores and IDs separate.

Prove the threshold cannot exclude a genuine top-16 entry and that every
capacity overflow triggers the full exact path. Preserve the current lower-ID
tie rule, signed zero, NaN and infinity behavior as defined by zero's oracle,
not an assumed SGLang rule. Test all-equal rows, many near-threshold ties,
empty/padded ranges, non-multiple chunk sizes and the full vocabulary. Record
fallback rate on realistic logits, memory traffic, barriers, spills and total
selector time. The shortcut is useful only if common rows are cheaper after
including the fallback and merge costs.

## 3. Variable-length verification in a shared pass

SGLang's [ragged verification layout](../../sglang/python/sglang/srt/speculative/ragged_verify.py)
represents per-request verify lengths, prefix offsets and a total row count,
then rounds to a captured graph tier. It validates that every request has an
anchor, the sum fits the tier, and per-request limits are respected. It also
distinguishes a full-coverage padded representation from a capped one needed by
some recurrent-state consumers. This is a useful ABI and validation pattern,
not evidence that its entire implementation supports Qwen4's PLE restrictions.

Zero already batches target work across sequences and fairly distributes
available draft rows ([draft budget](../src/serve/draft_budget.cpp)); its
[joint verification](../src/speculation/verify_joint_states.cpp) maintains
separate recurrent state. Compare actual active rows against allocated or
executed padding for different per-request draft lengths. If padding is
material, a compact layout can carry per-sequence start, count and state/KV
ownership. Retain the anchor for every request and never let padding or an
inactive slot read or mutate another sequence.

Tests must cover mixed zero/nonzero draft counts, uneven widths, partially
filled graph tiers, cancellation, acceptance at each position, rejected
suffixes, independent RNG streams, grammar state, PLE history and subsequent
continuation. Validate logits and all persistent state against independent
runs. Benchmark heterogeneous arrival patterns and per-request latency as well
as aggregate throughput; compare packing and indirect-access costs with saved
projection work.

## 4. Qwen4 PLE: fused dataflow and explicit arithmetic boundaries

SGLang has a Qwen4-specific [gate/value kernel](../../sglang/python/sglang/kernels/ops/elementwise/qwen4_gate.py)
that combines a gate reduction, nonlinear transformation and value broadcast.
It explicitly reproduces intermediate BF16 rounding and disables floating-point
fusion in the combined reduction path. This is an example of a careful
fusion contract, not an instruction to add BF16 rounding to zero: its source
uses a 2,560-hidden BF16 layout while zero's supported model and arithmetic
must retain their own layout and rounding.

Zero's [PLE pipeline](../src/layers/ple.cpp) already performs independent key,
value and query work side by side, then norm, gate, norm and convolution.
Trace the current decode, chunked prefill and verification variants. Look for
an intermediate buffer that can be consumed without an additional full pass,
or a gate value that can be computed once and broadcast to the same channels.
Maintain the existing reduction tree, approximation behavior of nonlinear
functions, conversion points and rounding. A mathematically equivalent
regrouping is insufficient if it changes bits.

SGLang's [variable-length short convolution](../../sglang/python/sglang/kernels/ops/mamba/qwen4_short_conv.py)
uses per-request offsets and selects prior samples from either the current
packed token segment or that request's saved history. Its writeback handles
state slots separately. If zero packs independent prompt segments, this is a
useful indexing model, but every history and accepted-prefix update must stay
sequence-local. Test initial history, dilation boundaries, short segments,
repeated slots, partial and rejected windows, and exact state after each
segment. Preserve zero's own PLE hash and EOS semantics.

## 5. DFlash2 KV ingestion and materialization

SGLang's [fused DFlash KV materialization](../../sglang/python/sglang/kernels/ops/speculative/fused_kv_materialize.py)
combines adjacent projection/post-processing stages around key normalization,
RoPE and writes to the KV pool. Its stacked form maps work by context position,
head and layer. This suggests checking whether zero's DFlash2 context-ingest
path unnecessarily reloads projected keys, normalization weights, positions or
values, or materializes an intermediate solely for the next operation.

Zero already has DFlash2 heads, attention, ingestion and ring handling; see
[its RFC](rfc-dflash2-qwen4.md) and [implementation](../src/dflash2/ze.cpp).
Map actual kernels and bytes before assuming an extra projection pass. An Xe
fusion must preserve norm reduction order, RoPE layout and rounding, the exact
KV representation already in use, ring wrap, positions and causal visibility.
Test empty and partial ingests, window wrap, multiple layers and next-block
output against both current kernels and the reference. Stacking layers can
increase register pressure and working-set size; quantify it and require zero
spills. Measure ingest and full speculative throughput separately.

## 6. GDN replay and state lifetime: use as a comparison, not a port

SGLang's NVIDIA [GDN ReplaySSM verify](../../sglang/python/sglang/kernels/jit/csrc/attention/gdn_replayssm_verify.cuh)
uses a compact ring of updates, shared key-head work, staged checkpoint loads
and small matrix products for a BF16 checkpoint on SM100. It pipelines loads of
the next value head and reuses shared-memory buffers after their prior data
becomes dead. The design is interesting for memory-traffic analysis, but the
BF16 checkpoint, split values, matrix formulation and different arithmetic
are not equivalent to zero's FP32 recurrent state and ordered updates. Do not
adopt that representation or matrix reformulation without explicit agreement.

Zero already avoids a full state snapshot per speculative token: it retains
inputs/deltas and replays accepted updates with
[gdn_accept](../src/speculation/verify_record.cpp). Its GDN prefill also
shares input loads across multiple rows. Profile whether state loads, retained
deltas, convolution commits or synchronization actually dominate. Exact
load-ahead, reuse across related heads, and dead-scratch reuse are fair
experiments if they preserve each FP32 operation and order. The
[state-commit tests](../src/runner/tokens_test.cpp) provide a starting point;
extend them for every accepted length, repeated rejection and joint sequences.

## 7. Single-token MoE routing special cases

SGLang's NVIDIA [single-token expert alignment](../../sglang/python/sglang/kernels/jit/csrc/moe/align_single_token.cuh)
uses the fact that selected experts for one token are distinct: each selected
expert gets one padded block, and its rank can be found by comparing the small
set of IDs. Its comment reports about 4.4 µs for two previous launches versus
1.5 µs for the specialized CUDA launch in its setting. The exact dispatch and
layout are SGLang-specific.

Zero's direct single-token and verify expert kernels already differ from
prefill's grouping and route lookup; see [SIMD8 performance](simd8-performance.md).
Trace whether zero performs any general grouping, histogram initialization or
padding on the one-token route before proposing a shortcut. Keep expert
selection, tie order, per-expert accumulation and output ordering unchanged.
This idea is low priority if the direct path already avoids grouping; verify
with a profile rather than assuming a missed fusion.

## 8. Adaptive speculation by batch size

SGLang's [adaptive speculation](../../sglang/docs/docs/advanced_features/adaptive_speculative_decoding.mdx)
keeps independent exponential moving averages for batch-size ranges, uses
warmup, update intervals and hysteresis, and switches among prebuilt runtime
states only after a round completes. Its documented support is EAGLE/EAGLE3
with top-k one; it is not presented as an existing DFlash2/Qwen4 feature.

Zero's [DFlash2 width policy](../src/dflash2/width.cpp) already estimates
per-position survival from confidence and observed acceptance and uses a cost
model. Its server also budgets draft rows across live requests. A possible
extension is to record width costs and acceptance separately for relevant joint
batch-size or active-row ranges, rather than allowing solo observations to
stand in for shared passes. Compare the current policy with static and adaptive
baselines before adding complexity. A policy based only on acceptance can lose
when verify, draft or packing costs change; measure milliseconds per emitted
token and per-request tail latency. Include workload changes, warmup,
oscillation, no acceptance, heterogeneous requests, fairness and returning to a
previous width. Decisions must preserve verification and RNG semantics.

## 9. Hybrid checkpoints and memory accounting

SGLang's [hybrid checkpoint guide](../../sglang/docs/docs/advanced_features/hybrid_cache_checkpoints.mdx)
distinguishes checkpoints at request ends and observed forks from denser
chunk/interval checkpoints. A per-path cap is a soft pruning target: fork,
tail, locked and leaf states can remain. Cached attention KV alone is not a
usable hybrid prefix without its matching recurrent state. Its guide reports
B300 workload-specific examples where reduced intermediate checkpointing
lowered host writes, with a possible cost in late-fork recomputation.

Zero already explored observed fork, turn-end, tail, spacing and capped
placement in [checkpoint placement](checkpoint-placement.md), and implements
compressed prefix indexing, shared immutable KV and in-flight deduplication in
[multi-agent caching](multi-agent-cache.md). Do not build a duplicate radix
cache. Instead use SGLang's trade-off as an audit of current policy under
session counts above active concurrency: compare usable prefix length rather
than mere token match, retained states per path, capture/restore bytes,
checkpoint eviction and cold recomputation. Treat soft protection and in-flight
references explicitly.

SGLang's [hybrid memory guide](../../sglang/docs/docs/advanced_features/hybrid_model_memory.mdx)
separately accounts for recurrent-state slots and KV tokens. Its B300 trace
shows a sharp reuse cliff when a fixed split leaves too little KV, but that
ratio is not transferable to zero's dynamically allocated unified memory.
Check whether zero's current budgeting exposes both bottlenecks and counts a
shared physical allocation once. Measure running and idle sessions, scratch,
lookahead, prefix copies, pinned checkpoints and external memory changes. A
request must not be admitted based on KV capacity alone if its recurrent state
or safe restore cannot fit.

## 10. Cache-aware queueing and chunk latency

SGLang's [bounded LPM admission](../../sglang/python/sglang/srt/managers/schedule_policies/bounded_lpm.py)
limits longest-prefix matching to a bounded queue window. Its separate
[opportunity estimate](../../sglang/python/sglang/srt/managers/schedule_policies/lpm_opportunity.py)
uses a queue-only proxy for interference, explicitly not predicted savings,
and checks namespaces. Crucially, the implementation disables this particular
bounded policy for Mamba/hybrid caches and several other configurations, so it
is not an established Qwen4 optimization. SGLang also bounds repeated chunk
skips and has a [profiled dynamic chunk sizer](../../sglang/python/sglang/srt/managers/scheduler_components/dynamic_chunk_sizer.py)
for pipeline parallelism; it fits a latency model and can fall back to a fixed
chunk when profiling fails.

Zero currently coordinates FIFO waiters and matching in-flight producers in
[prefill_queue.cpp](../src/serve/prefill_queue.cpp), and supports chunked
prefill alongside decode. If traces show avoidable cache churn or long decode
pauses, test a small bounded reorder or adaptive chunk choice against FIFO,
with an explicit maximum delay/aging rule and actual usable hybrid checkpoint
cost. Do not use SGLang's attention-only capacity proxy unchanged for GDN
states. Revalidate matches at admission and preserve prompt scope and request
priority. Cancellation, failed producers, starvation, memory pressure,
long/short mixtures, fairness and progress after a failed estimate all need
coverage. Report p50/p95/p99 TTFT and inter-token latency as well as aggregate
throughput and reuse; optimize neither at the unreported expense of the other.

## 11. Engram page hints and duplicate rows

SGLang's [Qwen4 PLE embedding](../../sglang/python/sglang/srt/models/qwen4_exp.py)
uses distinct row IDs and page hints for certain large file-backed prefill
gathers, then stages the distinct rows in one buffer. Its comments motivate
this for GPUs that fault pageable host pages individually. This is backend- and
memory-model-specific. Zero already computes PLE rows and in
[engram.cpp](../src/model/engram.cpp) hints every requested row before reading
them. It also overlaps reads with GPU work in some paths.

Measure repeated row frequency within and across prefill chunks, number of
page hints, read calls, cold row faults, memory and elapsed I/O. If duplicates
are common enough, an exact load-time or prefill I/O experiment can group
identical requested rows, read each distinct row once and scatter bytes back in
original order. This is I/O coordination for already determined rows; do not
move per-token model computation to the CPU. Handle row range checking,
duplicate output positions, end-of-sequence hash resets, cancellation and I/O
errors. Compare a fresh prompt with weights resident, warm and cold engram
pages separately; deduplication can cost more than cached reads. Do not assume
a CUDA UVA or page-fault path behaves like 140T device memory.

## 12. Identity, isolation and asynchronous lifetime

SGLang's [request identity code](../../sglang/python/sglang/srt/managers/req.py)
combines explicit cache namespaces with multimodal identities, and its
[unified-memory design](../../sglang/docs/docs/advanced_features/unified_memory_design.mdx)
warns that a request-table entry can be reused after a forward releases it.
Later asynchronous consumers, including speculative state commit, must use the
slots resolved for that forward rather than re-reading a newly assigned row.
These are useful design checks for zero's growing concurrent server.

Zero already has [cache identity](cache-identity.md), compatible-token checks,
shared-prefix ownership and tests for slot reuse. Audit the complete key and
lifetime at each future cache boundary: model and engram identity, text and
multimodal content, positions, state layout, compatibility options and intended
sharing scope. A session ID is a routing hint, not proof of content equality or
a credential. Where zero intentionally excludes visual prefixes from automatic
sharing, preserve that limitation until equivalent identity and state tests
exist. Add tests for cancellation and slot reuse while GPU commands or
checkpoint copies are in flight, plus failed publication and stale references.
Hold ownership until the last consumer completes and publish snapshots only when
KV and recurrent state describe the same committed boundary.

## Other findings and exclusions

- SGLang has generic sparse sampled verification for a very specific
  tensor-parallel CUDA case ([eligibility checks](../../sglang/python/sglang/srt/speculative/dflash_sparse_verify.py)):
  the support must exactly represent the target top-k and it excludes several
  logit edits and sampling features. Zero is single-device and already has
  [sampling specializations](sampling-optimization.md); transfer the idea of
  proving eligibility and retaining a full fallback, not the distributed
  implementation or an approximate vocabulary restriction.
- SGLang offers threshold-based acceptance and multiple sampling strategies.
  They must not be substituted for zero's accepted-token, distribution and
  seed contracts without an explicit decision. Existing draft outputs are
  proposals and must still be verified.
- GPU hash computation for SGLang's Qwen4 PLE does not establish a useful
  replacement for zero's file-backed engram I/O. Evaluate its full dataflow,
  synchronization and storage format; preserve zero's per-token GPU contract
  for model work and its established I/O path.
- Recurrent checkpoint compression, lower-precision state, tensor-core replay
  reformulations and approximate sparse attention alter stored values or model
  arithmetic and are outside the present authorization. Existing formats can
  still be tested for functional correctness.
- CUDA graph capture, TMA, `cp.async`, warp shuffles, distributed collectives
  and CUDA-specific block geometry do not translate directly to hand-written
  Xe. Study their data dependencies and memory reuse, then design for Intel's
  hardware and the existing Level Zero ABI.

## Evaluation and acceptance

For an implementation, write colocated tests first and use red–green–refactor.
Keep the independent CPU reference independent; compare kernel outputs, all
persistent states and next-step logits against zero's current path as
appropriate. Check ties, malformed inputs, cancellation, request ownership,
partial and rejected windows, sparse and dense attention, subgroup mappings,
register use, zero spills/fills, and comment-stripped assembly equivalence.
Run the repository's CMake build and ctest gates.

Use the same model, engram, runtime options, prompts, harness, warmups and
timing settings for baseline and candidate. Run GPU jobs serially. Profile in
separate runs to identify costs, then accept performance changes only on
repeated **unprofiled** `zero bench` prompt and generation throughput. Keep
all experts resident with `--expert-cache-max-slots 0`; verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as 0 and
`runtime.expert_cache_file` as null. If the model does not fit, report the
memory shortfall. Concurrent-serving changes additionally need realistic
request arrival, cache and latency measurements; report negative results and
memory costs alongside throughput. For image inference, an uncached image means
a fresh image and prompt with weights already resident.
