# vLLM ideas for zero

Source survey: 2026-12-20, vLLM checkout `82ff36623d`. This note reviews
current source and documentation; no zero implementation or new benchmark was
run. The older [cross-engine survey](others.md) contains a vLLM section and
some historical status checks. This note revisits them against zero's current
runner, including vLLM's Qwen4 XPU, NVIDIA and AMD paths.

The target is zero's Qwen4-35B-A3B runner on Arc 140T with Level Zero,
hand-kept Xe assembly and all experts resident during performance acceptance.
vLLM also supports Qwen4, but many of its fast paths target different model
shapes, weight formats, NVIDIA or AMD hardware, distributed execution and
serving batch sizes. Even its XPU code is generally PyTorch/Triton, not a
measured Arc 140T implementation. GPU timings and throughput from those paths
are evidence for a hypothesis, not a zero result.

Transfer the mathematical structure, load scheduling and safety invariants
where applicable; do not assume CUDA instructions, warp sizes, cache hints,
reduction order or compiler behavior map directly to Xe. Arc 140T executes
SIMD8 natively, while logical subgroup size is selected per kernel. Kernel
results must remain bit-identical to zero's established behavior. New
quantization, lower-precision state, approximate model calculations and other
numerics changes require explicit user agreement. Per-token model work,
including draft preparation, acceptance and sampling, stays on the GPU.

## Shortlist

| Priority | Candidate | Why it may matter | Relationship to zero |
| --- | --- | --- | --- |
| 1 | Tune HC projection loads, shared-memory lifetime and exact fusion | vLLM's Qwen4 CUDA kernels explicitly schedule weight loads and reuse staging storage | Zero already has fused HC and extensive 140T tuning; identify a measured gap |
| 2 | Reuse indexer keys across more query rows without sharing selections | XPU QSA code loads key tiles once for multiple queries | Zero already shares keys across pairs and keeps each row's selection |
| 3 | Allocate speculative verify rows by estimated benefit and cost | vLLM ranks survival probabilities globally, with a profiled batch budget | Zero already adapts DFlash2 width and shares a joint draft budget |
| 4 | Improve hybrid checkpoint retention and cross-component eviction | vLLM protects recent and fork states and evicts hybrid tails together | Zero already has fork placement, shared prefixes and multiple eviction policies |
| 5 | Reduce file-backed PLE staging and lifetime costs | vLLM uses fixed staging buffers and exact table sizing | Zero already reads rows on demand and overlaps some I/O |
| 6 | Shape-specific skinny projection plans | vLLM selects measured GEMM geometry per projection and row count | Zero already specializes several decode, verify and prefill kernels |
| 7 | Audit selected-attention active bounds and padding | vLLM AMD recently stopped scanning after the last live index | Zero already uses a counted, compact selected-cell list |
| 8 | Strengthen admission and asynchronous cache lifecycle | vLLM reserves headroom and recently fixed reset/transfer races | Zero already has growth reservations and checkpoint transactions |
| 9 | GPU early-exit and confidence calibration for MTP | Avoid drafting work that later cannot be worth verification | Zero already has early-exit machinery and DFlash2 calibration; verify gaps |

## 1. HC up/down: weight staging and exact fusion

vLLM's NVIDIA [small-M HC up/gate/mix kernel](../../vllm/vllm/models/qwen4_exp/nvidia/ops/cute_dsl/hc_up_gate_mix_small_m.py)
preloads weight rows into registers, stages low-rank inputs in shared memory,
and reuses the same shared allocation for gated outputs after the staged inputs
are dead. It shifts some staged rows to reduce bank conflicts and sums the four
streams in a documented order. Its comments give the trade-off: at rank 320,
weights alone take about 80 registers per thread, and additional token rows
increase register and shared-memory use. The CUDA path uses approximate
nonlinear operations, MMA and BF16/FP16 inputs; those arithmetic choices are
not zero's oracle.

The NVIDIA [HC down implementation](../../vllm/vllm/models/qwen4_exp/nvidia/ops/cute_dsl/_hc_down_silu_fma.py)
also has a variant that loads several weight tiles ahead of their consumption.
The SM100 [down/SiLU implementation](../../vllm/csrc/qwen4_exp/hc_down_silu.cu)
uses split-K for some shapes; its cross-cluster synchronization and tensor
instructions are NVIDIA-specific. A split-K reduction normally changes the
addition tree, so it is only a candidate if the existing ordered arithmetic
can be preserved exactly.

Zero already combines HC up and mix and has different HC down paths for
decode, verification and prefill. Its [SIMD8 notes](simd8-performance.md)
document weight reuse, 32-token tiles, staging lifetime, register pressure,
reduction-order failures and fusion trade-offs. Start from the current
per-dispatch trace: identify HC calls whose weight or intermediate reads remain
material, then compare the existing assembly's overlap and buffer lifetime to
vLLM's ideas. Potential exact experiments include:

- Issue independent weight loads early enough to hide latency while retaining
  the same operations and dependencies; prove that the loaded values and
  source buffers remain valid.
- Reuse an SLM area only after all readers finish, rather than holding two
  disjoint scratch arrays throughout a workgroup. Map logical lane-to-word
  accesses against SIMD8 hardware and banks, document the stride, and compare
  the extra barrier and occupancy cost.
- Fuse an existing epilogue or avoid writing an intermediate only if every
  rounding boundary, sigmoid approximation, FMA contraction and ordered
  stream sum matches the current kernel. Compare individual intermediate
  vectors as well as final logits.
- Evaluate separate tile shapes for single-token decode, multi-row verification
  and large prefill; a register-heavy shape can be fast in isolation but reduce
  latency hiding elsewhere.

vLLM's code reports its own B300 cache-hint and dependency-launch observations;
those percentages do not transfer to the 140T. Record GRFs, SLM, no
spills/fills, per-projection GPU time and repeated unprofiled PP/TG. Use the
same harness and fixtures for baseline and candidate.

## 2. QSA indexer: reuse keys across queries while preserving selection

The XPU [paged QSA indexer](../../vllm/vllm/models/qwen4_exp/xpu/ops/qsa_indexer.py)
loads a tile of index keys and scores it against multiple query rows and heads.
It computes the maximum visible length of a query tile to skip later key
tiles, while masking each row to its own visible prefix. It separates decode
and prefill tile shapes and handles page-table indirection. This is a useful
loading pattern independent of the Triton `tl.dot` instruction.

Zero already shares pooled QSA key loads across two queries in its exact
[paired score path](../src/runner/prefill_record.cpp). Its score and selection
run for each row, and selected cell lists are compact and ordered. Compare
whether a larger query group or a different traversal could reduce duplicate
key loads for actual model shapes and context lengths. Account for extra query
registers, reduced grid parallelism, page boundaries, SLM bank mapping and
masked tails. The output score for each query must retain zero's current
dot-product, clamp and head-sum order; using matrix instructions with a
different accumulation tree is not automatically exact.

Test short dense contexts and sparse contexts, row pairs on either side of a
visibility boundary, unequal sequence lengths, inactive rows, last incomplete
pool blocks and ties near the selection threshold. Compare score buffers,
selected indices, final state and logits, then measure selection and full PP/TG
separately. Do **not** substitute vLLM's optional MTP index-sharing behavior:
reusing one row's top-k for another row changes which keys are attended and is
an approximation requiring explicit agreement.

## 3. Active bounds for sparse attention

A recent vLLM [AMD QSA change](../../vllm/vllm/models/qwen4_exp/amd/ops/qsa.py)
scans backward within a split to find its final valid selected index and ends
the main loop there. It avoids traversing padded sentinel entries. The
associated commit changes the kernel and tests; no comparable 140T timing was
established in this survey.

This is largely covered in zero. Its [QSA attention kernel](../shaders/qwen4/attn/attn_qsa.cl)
receives a count followed by selected cells and divides the **selected** cells
among runs; the NVFP4 variants also bound counts. Thus an extra backward scan
is probably redundant. Check whether a particular multi-row or merge path
still launches empty segments or processes padding, especially around sparse
selection boundaries. Retain the same selected cells, softmax reduction tree,
segment order and empty-segment markers. Benchmark long context and small
active counts; do not replace compact metadata with an extra scan without a
measured benefit.

## 4. Adaptive speculative budget across requests

vLLM's [adaptive verification](../../vllm/docs/features/speculative_decoding/adaptive_verification.md)
estimates each draft position's survival as a product of earlier acceptance
estimates. Draft positions from different requests compete for a total budget;
a startup cost profile chooses a budget intended to maximize expected accepted
tokens per unit time. Model-based drafts without a confidence head use an
online estimator; suffix lookup uses statistics conditioned on source, match
length and position. The feature is documented as opt-in, with attention,
graph, LoRA and pipeline limitations. Its costs are profiled at a synthetic
context length that may need adjustment for real traffic.

Zero already uses a cost-based [DFlash2 width policy](../src/dflash2/width.cpp)
with online confidence bins and decay. It has a fair per-request
[draft budget](../src/serve/draft_budget.cpp) for joint work. MTP's current
policy and the actual joint dispatch should be inspected before describing any
further gap. The distinctive vLLM idea is **marginal benefit across competing
requests**, rather than a fixed equal share or independent single-request
widths.

An experiment could assign a verified-row budget by expected marginal accepted
tokens while preserving per-request prefix order. Include fairness or aging so
a consistently high-confidence request cannot starve others. Costs should
reflect actual Arc 140T graph width, context length, route union, batch mix,
PLE I/O and memory rather than vLLM's GPU profile. If using a calibrated
estimator, count only observations actually verified; positions after the first
rejection are not independent acceptance labels for that prefix. Ensure a
bounded policy handles missing or invalid confidence and distribution shifts.

Compare fair allocation, fixed widths, zero's current adaptive policy and the
candidate on homogeneous and mixed code, prose and structured traffic. Record
per-position proposals/acceptance, target and draft time, total emitted tokens,
per-request latency, starvation and memory. Verify that changing the budget
never changes accepted-token, grammar, RNG or state-commit semantics.

## 5. MTP early exit and confidence bookkeeping

vLLM's adaptive-verification guide also describes a GPU-side early-exit option
for autoregressive drafters: stop generating further draft positions when the
next is not worth its cost. Its attention backend must tolerate device-decided
query lengths, graph shapes provide an upper bound, and the decision is made
for the batch. Zero's [DFlash2 width policy](../src/dflash2/width.cpp) selects
a verified prefix after the block drafter runs, while its MTP code already has
thresholds and conditional execution machinery; check the current graph and
measure which draft work can actually be skipped before proposing a new gate.

The possible remaining work is online calibration or a batch-aware threshold,
not merely adding an `if`. Include the cost of checking and synchronizing the
condition, the probability of wasted preparation, and the need to keep draft
state aligned with target tokens. Test early stop at every draft position,
resumption, mixed active sequences and rejection. Measure whether saved draft
time survives end-to-end noise. An earlier simple draft-on/off guard was
already tried and removed in zero, as recorded in [others.md](others.md).

## 6. Checkpoint eviction and hybrid-prefix completeness

vLLM's [hybrid coordinator](../../vllm/vllm/v1/core/kv_cache_coordinator.py)
reconciles all required cache groups to a common usable prefix. Its general
algorithm reduces the candidate hit monotonically until every group accepts
it. It also orders freed blocks by later token positions across groups, since
evicting all of one component first can destroy the entire usable hybrid
prefix while other components still retain its tail.

The [automatic-prefix-cache guide](../../vllm/docs/features/automatic_prefix_caching.md)
retains a one-turn predecessor in normal LRU when a newer recurrent checkpoint
supersedes it; older superseded states are deprioritized, while shared-prefix
junctions and branch points remain protected. The entries retain their lookup
identity until physically reused. Its optional shared-prefix checkpoint needs
compatible prefix-match granularity and other constraints.

Zero already checks matching KV and recurrent/auxiliary checkpoints in
[checkpoint placement](../src/serve/checkpoint_placement.cpp), and has
[eviction policies](../src/serve/eviction_policy.cpp), immutable shared prefixes
and protection for in-use entries. Compare the current physical eviction
order and ownership across attention KV, indexer state, recurrent state,
engram history and DFlash/MTP state; a long token match is not a usable hit
without all required components. If a candidate tail-oriented policy is
considered, test it against global LRU and existing cost-aware policies with
short retries, edited last messages, deep forks, many sessions, checkpoints
held by active consumers and tight memory. Keep current and predecessor states
only when their expected benefit justifies the space. Measure usable cached
tokens, rebuild and copy time, reclaimed **physical** bytes and request tail
latency; protecting an entry forever can itself cause a capacity cliff.

## 7. PLE staging and exact allocation sizes

vLLM's XPU [host-staged PLE embedding](../../vllm/vllm/models/qwen4_exp/xpu/host_staged_embedding.py)
and NVIDIA counterpart use fixed host/device staging buffers for requested
rows. The latter notes that synchronization from the previous step protects a
buffer before it is reused. Recent Qwen4 changes fixed pinning the table to its
exact size instead of rounding up to the next power of two. Both points matter
more than the particular CUDA copy mechanism on a unified-memory machine.

Zero already [hints and reads](../src/model/engram.cpp) the selected Q8_0 or
BF16 rows, and its asynchronous reader overlaps some work. Audit whether each
staging allocation is sized to the actual live row bytes, whether duplicate
rows or file-page hints create measurable overhead, and whether a consumer can
outlive a reused buffer. Compare startup memory, per-chunk engram read time and
fresh versus warm table-page behavior. If a reusable or double-buffered staging
scheme is explored, bound its memory, retain ownership through GPU completion
and preserve error cleanup. Per-token computation remains on the GPU; this is
an I/O and buffer-lifetime investigation. The related SGLang row-dedup idea is
documented in [sglang-new.md](sglang-new.md).

## 8. Shape-specific skinny GEMM and load order

vLLM's Qwen4 NVIDIA [low-latency GEMM plans](../../vllm/vllm/models/qwen4_exp/nvidia/low_latency_gemm.py)
select per-projection geometry keyed by local `(N, K)` and row count. The
comments say its H200 plans were retained only where they beat the ordinary
linear path in both hot-cache and L2-flush measurements; other shapes fall
back. It also notes that shared expert projections may overlap routed experts,
so optimizing an isolated projection can fail to improve the critical path.
These are useful measurement practices, not configurations to copy onto Xe.

Zero already specializes Q8, Q5_K, Q6_K and expert kernels by mode and width,
and its [decode](decode-performance.md) and [prefill](simd8-performance.md)
notes record end-to-end effects. Build a current table of dimensions, row
counts, projection type, GRFs, spills, measured time and overlap for dominant
calls. Test a narrow shape only if it targets a material cost. Use consistent
per-projection timing for screening, and normal inference conditions for the
unprofiled PP/TG acceptance runs; do not add L2 eviction or timing loops to
routine tests. Preserve weight decode, operation order and output buffers.
Where independent shared and routed expert work overlaps, measure the whole
graph as well as each projection.

## 9. Admission headroom and asynchronous cache safety

vLLM's [KV cache manager](../../vllm/vllm/v1/core/kv_cache_manager.py) applies
an admission watermark to waiting or preempted requests while accounting for
allocated and lookahead blocks. Its recent history includes fixes for pending
transfers during cache resets, stale asynchronous lookups and shared prefixes
during drains. These are concrete reminders that capacity and lifetime are
separate: free bytes cannot be counted twice, and an asynchronous consumer
cannot use a page after it has been reassigned.

Zero already has [growth reservations](../src/serve/growth_reservations.cpp),
checkpoint transactions, shared ownership and memory-fitting rules. Audit
whether reservations include the complete current operation: KV/indexer
growth, per-sequence recurrent state, speculative lookahead, shared/private
copy-on-write and staging. Check cancellation, slot reuse, reset, failed copy,
concurrent restore, late completion and external memory changes. A request
that cannot obtain capacity must fail or wait without exposing partial state;
rollback must not free a shared page or overwrite an in-flight transfer.
Measure actual reclaimable physical bytes and admission fairness. These are
reliability candidates, not a claim that zero currently has vLLM's bugs.

## 10. Useful exactness and testing patterns

- **Visibility and boundaries.** The QSA XPU path computes tile-wide maximum
  visibility to skip work but applies per-row masks. Preserve both properties
  if changing zero's query grouping. A tile-wide maximum alone is not a causal
  mask.
- **Preserve low-level arithmetic order.** vLLM's HC kernel spells out the
  order of the four-stream sum. Zero's [tuning notes](simd8-performance.md)
  record actual failures when a seemingly equivalent HC reduction changes
  rounding. Compare the pre- and post-fusion intermediate values, not just
  generated text.
- **Fallback by proven eligibility.** vLLM uses shape- and backend-specific
  plans and falls back where unsupported. Any new zero kernel needs checked
  dimensions, aligned views, safe tails and an existing exact fallback.
- **Measure acceptance separately from correctness.** Synthetic acceptance
  lengths can isolate step cost, but they are not a correctness test or an
  actual throughput result. Keep routine tests free of timing loops and
  benchmark real prompts and actual acceptance separately.
- **Keep asynchronous ownership explicit.** In-flight buffers and checkpoint
  references must survive through the last GPU or host consumer, including on
  cancellation and error. Verify failure paths and exact publication points.

## Changes requiring a separate decision or already covered

- vLLM supports stochastic block verification with probability distributions.
  It can preserve a target distribution under its assumptions, but it does not
  automatically preserve zero's seeded token sequence or its current sampling
  contract. Treat it as a separate user decision, not a drop-in speed change.
  Its [implementation](../../vllm/vllm/v1/worker/gpu/spec_decode/rejection_sampler_utils.py)
  includes a closed-form one-hot residual case; that mathematical shortcut is
  only relevant if the associated verifier and sampling semantics are agreed.
- FLy verification explicitly permits approximate acceptance. Do not propose
  it under the current exactness contract.
- MTP QSA index sharing changes selected keys. It is not the same as reusing
  key **loads** across independently scored query rows.
- ReplaySSM for Qwen4 caches recent GDN updates and replays them from a
  checkpoint. vLLM's [guide](../../vllm/docs/features/automatic_prefix_caching.md)
  says its measured GB300 gains occur at high batch sizes, while single-request
  runs were 3–7% slower, and rings increase state memory. Zero already replays
  accepted speculative GDN updates. Persistent replay rings or different
  stored precision need a separate exactness and memory analysis.
- vLLM's AMD persistent multi-layer decode relies on GPU-specific cooperative
  scheduling and synchronization. Zero already submits recorded lists, and the
  earlier [survey](others.md) found no evidence that a persistent monokernel
  was the right 140T target. Do not introduce unbounded device spins.
- Prefix checkpoints, draftless GPU n-gram lookup, DFlash2, MTP and joint
  decoding already exist in zero. Check current code and benchmark history
  before treating a generic vLLM feature as missing.

## Evaluation and acceptance

For an implementation, write colocated tests first and use red–green–refactor.
Keep the CPU reference independent. Compare the current and candidate outputs,
intermediate values, persistent states and next-step logits as appropriate,
including partial tiles, ties, rejected suffixes, multi-request ownership and
failure cleanup. Verify host/shader ABI, subgroup mappings, register usage,
zero spills/fills and comment-stripped assembly-byte equivalence. Run the
repository's CMake build and ctest gates.

Use the same model, engram, runtime options, fixtures, harness, warmups and
timing settings for baseline and candidate. Run GPU jobs serially. Collect
profiler traces separately to locate costs, then accept performance changes only
on repeated **unprofiled** `zero bench` prompt and generation throughput. Keep
all experts resident with `--expert-cache-max-slots 0`; verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as 0 and
`runtime.expert_cache_file` as null. If the model does not fit, report the
memory shortfall. Concurrent-serving changes additionally need request latency,
fairness, cache reuse and memory measurements. Record negative and neutral
results. An uncached image benchmark uses a fresh image and prompt with weights
already resident.
