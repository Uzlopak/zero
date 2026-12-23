# Granit / Basalt ideas for zero

Source survey: 2026-12-20, local `~/workspace/granit` checkout `781d5cf59`.
This is a source comparison, not a benchmark or proof of a speedup in zero.
Granit builds the Basalt inference engine. The previous [cross-engine survey](others.md)
covered an older checkout; this note focuses on additional or changed ideas and
on where zero already has the same approach. Source links beginning `../../granit/`
refer to the local checkout.

The comparison target is zero's Qwen4 runner on Arc 140T. Basalt's CUDA kernels,
NVIDIA execution geometry, memory hierarchy, weight and activation formats,
context sizes and multi-GPU configurations differ. Its numerical equivalence
claims apply to its own paths; they do not prove that a port preserves zero's
bits. Adapt the dataflow and scheduling where useful, keeping zero's current
formats and arithmetic. Approximate computation or lower-precision storage needs
explicit user agreement and is outside this shortlist. Per-token model work
stays on the GPU. Arc's physical execution width is SIMD8; select the logical
subgroup per kernel and validate its mapping. Keep hand-maintained Xe assembly
as the source of truth.

## Shortlist

| Priority | Candidate | What Granit adds | Status in zero |
| --- | --- | --- | --- |
| 1 | Batch MTP proposal work across sessions | One resident-expert draft pass reads weights for multiple slots | Joint target verification exists; proposal and MTP follow are currently per sequence |
| 2 | Pair QSA indexer projections | Q and K index projections share an input read and launch | The verify path has separate projections and an already-fused indexer post |
| 3 | Pair GDN alpha and beta projections | Two output chains consume the same input without changing either reduction | Separate Q8 projections already use adjacent weights; other GDN fusions exist |
| 4 | Share sparse attention cache loads across prompt rows | A deterministic block union carries per-query membership | Investigate for long prompts; preserve each row's selection and reduction order |
| 5 | Schedule short prefills alongside decode | Concurrent short reads share window work through a turn checkpoint | Joint prompt rows and prefill yielding already exist; identify actual coverage gaps |
| 6 | Audit checkpoint reuse and GPU buffer lifetimes | Reuse committed replies; wait for pending work before reclaim | Zero already has checkpoint placement, resume routing and lifecycle code |
| 7 | Explore shared draft-row allocation | Allocate scarce rows using per-slot confidence as well as fairness | Zero already rotates fair shares and has adaptive width machinery |
| 8 | Use packed scans where two bounded counts are needed | One integer scan produces both expert-entry and active-expert prefixes | Zero already uses this trick in QSA; its MoE scan currently has one evident count |
| 9 | Warm and size execution resources before traffic | Load lazy kernels early; account for per-slot and draft state | Verify zero's actual Level Zero module, command-list and allocation lifecycle |
| 10 | Strengthen batch identity experiments | Compare every row alone, with neighbors and under different compositions | Extend existing zero tests where coverage is missing; keep its reference independent |

## 1. Batch MTP proposal and follow work across conversations

Basalt's [0.9.0 release notes](../../granit/docs/changelog/0.9.0.md) say that,
when every expert is resident on one GPU, the slots in a batch round share a
draft pass. They read the draft-layer weights once for multiple slots and
produce the same bits as individual slot passes. A chain stops at the number
of drafts the round actually granted it. This is specifically a resident,
single-GPU result; it is not evidence that the same batching works for every
Basalt model or hardware arrangement.

Zero already combines separate sequences' target rows in
[`speculate_batch`](../src/runner/joint.cpp), with per-sequence state and a
shared target verifier. However, that function calls `s.propose(...)` in a loop
before the shared target pass and, for MTP, calls `run_block(...)` separately
for accepted rows during follow-up. Those are concrete opportunities to
investigate shared draft-layer reads. Other proposal modes have different
requirements and should not be assumed batchable by this particular mechanism.
Zero's eight-row joint limit, existing DFlash2 and GPU n-gram lookup, and the
previous decision to use a lookup stack are not reasons to switch drafters.

A feasible investigation is to group MTP sequences at the same chain depth,
run their available rows together through existing row-independent operations,
and keep the recurrent, KV and position-dependent work segmented. Regroup as
slots exhaust their individual granted lengths. The MTP follow work might also
be grouped by accepted depth, but its target residuals and per-slot state
updates must remain ordered. Check first whether the extra dispatches, scratch,
barriers and less uniform work erase the weight-reuse benefit at zero's actual
batch sizes. A small joint batch is not equivalent to Basalt's larger windows.

Validate proposals, draft logits and target logits against the existing solo
path, plus every committed state and next-token sequence. Cover unequal
positions and context lengths, one-row and maximum-width batches, mixed draft
limits including zero, different acceptance lengths, grammar and penalties,
seeded sampling and queued draws, MTP KV catch-up, cancellation, errors and
replay. A slot must not observe another slot's state. Reserve all writes before
consuming RNG or publishing tokens, as the current joint path does. Treat a
batched distribution that changes seeded token identity as a behavior change,
not as bit-identical speculation.

## 2. Pair QSA indexer Q and K projections

Basalt's [QSA verify recording](../../granit/src/models/qwen4exp/decode/verify/record_qsa.cpp)
records a paired BF16 indexer projection for a suitable single-sequence path:
Q and K consume the same mixed activation in one launch, followed by a combined
indexer post. The source distinguishes its batch-window scheduling, where the
branches are arranged differently; the paired path is not a universal rule.
The [release notes](../../granit/docs/changelog/0.9.0.md) describe the paired
projection and post as producing the same bits in Basalt.

Zero's [`verify_record.cpp`](../src/speculation/verify_record.cpp) issues
separate `dense_bf16_verify` calls for `index_k` and `index_q` from `mixed`, then a
single `qsa_keys` call for their post-processing. Thus the useful new candidate
is the projection's shared activation loads and potentially one fewer dispatch;
the post is already combined. Inspect the ordinary decode path too before
choosing a scope. Separate weight buffers and different Q/K widths can be
handled as two destinations in one kernel; do not assume weights are adjacent
or change the model file just to combine them.

Keep each output's existing K traversal, FP operations, accumulation and final
rounding exactly as before. Consider two independent accumulators per lane,
shared loads only where their indices align, and a fallback for unequal tails
or unsupported shapes. Check whether input loads already hit cache and whether
extra registers or divergent output geometry offset dispatch savings. Compare
both projections individually, the combined operation and full decode and
verify, across one and multiple rows. Test Q/K intermediates, post outputs,
scores, selected cells including ties, attention outputs and committed state.
The old scheduling lets branches run independently until their dependencies;
a paired kernel may lengthen the critical path even if it saves a launch.

## 3. Pair GDN alpha and beta, then assess larger fusions

Basalt's [GDN window kernel](../../granit/src/kernels/cuda/gdn_window.cu)
contains an `ab_pair` operation: alpha and beta maintain separate sums while
sharing a read of their input. The surrounding implementation combines
convolution, normalization, gates, recurrent update and gated normalization
for some windows. This is a useful dataflow example, not a drop-in CUDA kernel:
its formats, operations, thread geometry and rounding are different. Its
[release notes](../../granit/docs/changelog/0.9.0.md) also report replacing
bounded waits in a mid-chain path with ordinary loads after timeouts, a warning
against relying on inter-workgroup spin synchronization.

Zero's [verify recorder](../src/speculation/verify_record.cpp) dispatches
`gdn_beta` and `gdn_alpha` separately with adjacent portions of the same Q8
weight/scales allocation and the same mixed activation. Prototype a paired
projection using the current stored values and existing accumulation order;
retain separate destinations and correct scale offsets. Reusing the activation
load is the candidate, not changing activation precision or algebraically
reassociating the sums. Inspect decode as well as multi-row verification.

Zero already has GDN output fusion and multi-row kernels, so measure the
incremental opportunity before attempting a larger chain. In particular,
verify the exact conversion points, FMA order, nonlinear functions, reduction
order, ring updates and persistent recurrent state. Speculative verification
must commit only the accepted prefix, including the zero-accept case. Larger
fusion can increase live registers, duplicate inputs, restrict occupancy or
prevent overlap, and must not hide a global synchronization dependency inside
one kernel. Compare input projections and intermediate values first, then
full recurrent and convolution states, accepted/rejected paths, logits and
subsequent tokens. Measure GRFs, zero spills/fills, and projection-level time
before deciding whether the full-chain candidate is worthwhile.

## 4. Share selected sparse-attention blocks across prompt rows

The [prompt union kernel](../../granit/src/models/qwen4exp/kernels/qsa_prompt_union.cu)
builds a deterministic ascending union of selected four-cell blocks for a tile
of adjacent queries. Each cell has per-query membership bits, so K/V can be
staged once while each query still sees its own selected cells. It uses a
bounded union and falls back when the cap is exceeded. This is reuse of the
union of distinct selected sets, **not** replacement of the queries' selections
with one common selection. Its eight-query CUDA geometry and matrix operations
are not prescribed for Xe.

Zero already scores and selects QSA cells, and its selector establishes specific
ordering and tie behavior; see [`qsa_select.cl`](../shaders/qwen4/attn/qsa_select.cl)
and the [verify recorder](../src/speculation/verify_record.cpp). Determine
whether the prompt path has enough overlap between neighboring query selections
and whether its current access pattern already captures that reuse. Measure the
union size, bytes read, membership overhead, number of queries per tile and
fallback rate across realistic short and long prompts. The bitmap construction,
SLM footprint and extra launch may cost more than the saved loads.

Preserving selection sets is necessary but insufficient: keep each query's
existing cell visitation, softmax reduction and accumulation order bit-identical.
The Granit [release notes](../../granit/docs/changelog/0.9.0.md) explicitly
report that an earlier long-context prompt-attention summation order changed
greedy output, followed by a correction beyond 32,768 cells. A reorganized
matrix multiply that changes zero's rounding is not an acceptable exact port.
Test empty or partial tiles, different selections, all overlap and no overlap,
union cap boundaries, sparse/dense transitions, tie-heavy selections and long
contexts. Compare selected lists, intermediate and final attention, persistent
KV/state and continuation logits. Basalt's reported microsecond reductions for
its own union/split-D launch are hardware- and workload-specific, not an Arc
performance estimate.

## 5. Short prefill batching and decode responsiveness

Basalt's [batching design](../../granit/docs/architecture/batching.md) and
[release notes](../../granit/docs/changelog/0.9.0.md) describe batching
concurrent short prompt reads through a turn checkpoint and ensuring active
decode can progress before a deep sibling prefill. The useful idea is a shared
row pass bounded by each conversation's semantic checkpoint, not a single
shared conversation state.

Zero already permits prompt rows in
[`speculate_batch`](../src/runner/joint.cpp), and its
[joint scheduler](../src/serve/joint_schedule.cpp) has prefill yielding. Its
[prefill queue](../src/serve/prefill_queue.cpp) and existing checkpoint/resume
design also matter. Map actual entry points and eligibility before claiming a
missing feature: single prompt rows in a joint decode window do not by
themselves establish that arbitrary multi-token short prefills can be packed
together, nor that they cannot.

If a gap exists, group eligible independent rows without allowing a row to
read another sequence's KV, GDN state, position, PLE history or sampler. Stop
at each request's correct checkpoint, and publish it only after the relevant
GPU work has completed. Check chunk boundaries, partial cache hits, unequal
prompt lengths, requests with images, cancellation and failure. Measure queue
wait, time to first token, active decode inter-token latency, aggregate prompt
throughput and fairness at several concurrency levels; a throughput gain that
starves a long-running conversation is not automatically an improvement.

## 6. Checkpoint reuse and asynchronous lifetime audit

The [release notes](../../granit/docs/changelog/0.9.0.md) describe an idle
slot reusing a committed reply after a matching checkpoint and preserving the
turn end through tool calls. They also report a correctness fix for early
prefill returns: pending streams must drain before borrowed storage is reused.
Another fix publishes refilled cache storage only after the copies land. These
are useful adversarial cases for any stateful inference server even though
Granit's GPU memory tiers differ from zero's.

Zero already has [resume routing](resume-routing.md),
[checkpoint placement](checkpoint-placement.md) and
[multi-agent caching](multi-agent-cache.md). Audit their implementation and
existing tests before proposing another cache layer. Check that the exact token
prefix, model and runtime identity, position and draft state match; a text
match alone is insufficient. A cached reply is usable only if the committed
state and pending next token agree with the requested continuation. A
checkpoint captured before a reply and one captured after it are different
states, and rewriting or retokenizing client history can invalidate an apparent
match.

For every early error, cancellation, timeout and shutdown, follow ownership of
in-flight command lists, device copies, state buffers, borrowed scratch and
sequence slots. A buffer or slot must not be reset, published or reassigned
until all users have completed; a failed refill must not look complete. Test a
failure after submission, partial prefill, a slot reused by a different
conversation, checkpoint restore followed by sampling, and multiple pending
requests. This is an audit lead, not a claim that zero currently has a bug.

## 7. Allocate shared speculative rows with evidence

Basalt's [batching document](../../granit/docs/architecture/batching.md)
discusses finite window budgets and confidence-aware draft sharing. Zero's
[`share_drafts`](../src/serve/draft_budget.cpp) already rotates a fair allocation
of available rows and its DFlash2 width control adapts to observed acceptance.
An incremental experiment is to compare the current fairness policy with a
policy that also uses existing per-slot confidence or acceptance history when
there is genuine contention. Preserve a minimum fair share or explicit aging;
otherwise frequently rejected or new sessions can starve.

Measure accepted tokens per target pass, proposal cost, p50/p95 per-request
latency, starvation and total throughput under mixed workloads, different
contexts and changing acceptance. Do not assume calibrated confidence or
transfer a threshold between MTP, DFlash2 and n-gram proposals. A policy can
change which candidates are offered while still requiring the existing target
verification, ordered state commits and zero's seeded per-token sampling
contract. No larger row limit is implied by Basalt's own window sizes.

## 8. Packed two-counter scan: useful, already present in QSA

Basalt's [expert planner](../../granit/src/kernels/cuda/expert_plan.cu)
packs each expert's entry count into the high 16 bits and its nonempty flag
into the low 16 bits. One integer prefix scan then yields both the offset of
entries and the number of earlier active expert groups. The static bound on
pairs and a bound on the number of nonempty experts are essential: the low
half must never carry into the high half, and the high-half total must fit.
The planner's stable scatter also preserves the intended source order.

Zero already applies this mathematical trick in
[`qsa_select.cl`](../shaders/qwen4/attn/qsa_select.cl): above-threshold and
equal-threshold counts occupy separate halves of a scan value. It is not a new
optimization to port there. In contrast, the current
[`moe_group.cl`](../shaders/qwen4/moe/moe_group.cl) visibly scans rounded
expert counts for offsets; it does not obviously need an independent active
group prefix. Do not add a second counter merely to use the trick. It becomes
useful if a future GPU plan genuinely needs both prefixes and can replace two
existing scans.

Prove bounds for all supported shapes, including rounded rather than only raw
counts, maximum experts, rows and routing slots. Test all-empty, all-one-expert,
all-distinct and skewed routes, stable per-expert order, tails and capacity
limits. Compare the complete routing plan and expert outputs bit-for-bit. The
CUDA warp scan and match-any instructions are not Xe subgroup instructions;
use the chosen logical subgroup's actual lane mapping and test physical SIMD8
execution, register use and spills.

## 9. Resource preparation, memory accounting and graph reuse

Basalt keeps related union kernels in one CUDA module and provides a warmup so
lazy module loading and shared-memory setup do not land in a timed decode
window; see [the union source](../../granit/src/models/qwen4exp/kernels/qsa_prompt_union.cu).
Its [release notes](../../granit/docs/changelog/0.9.0.md) also describe sizing
per-slot state, draft stores and first-use room in advance, and falling back
when a graph cannot be created. These are operational lessons, not a reason to
copy CUDA-specific APIs or warm every possible variant unconditionally.

Trace when zero loads Level Zero modules, creates kernels, allocates scratch,
records lists and creates joint-verifier variants. Check whether a first
request or a new batch composition can still pay significant setup cost. If
so, pre-create only predictable variants under the existing memory budget, or
report startup/first-use latency separately from steady state. A shape-keyed
cache must include every property that changes dispatch, layout or lifetime;
zero's joint path already caches verifier compositions and includes the packed
trunk identity when applicable. Test eviction, re-creation, session teardown
and errors without retaining stale pointers.

Account separately for resident model weights, all experts, per-slot KV and
recurrent state, proposal stores, shared scratch, command resources and
optional caches. Use checked sizes and fail with a useful memory shortfall;
no silent switch to expert streaming for an inference benchmark. Do not treat
Basalt's device memory planner figures as measurements for unified RAM.

## 10. Batch identity and measurement discipline

Basalt's [batching guide](../../granit/docs/architecture/batching.md)
recommends comparing each row alone and with different neighbors, plus a
control pass to distinguish batch effects from nondeterminism. This is useful
as a coverage matrix for zero's existing joint and kernel tests. Exercise slot
permutations, duplicate input across independent state, different positions,
partial tails, unequal acceptance, different prompt and draft lengths, and
repeated runs. Compare row intermediates and persistent state, not just final
text; final tokens can match even when logits differ. Include a subsequent
continuation to expose state corruption. Keep the CPU reference independent of
the GPU implementation, and keep production recording, submission and readback
shared with the tests.

For a candidate implementation, write focused colocated tests first, use the
existing reference and run the prescribed CMake build and CTest gates. Compare
unprofiled `zero bench` prompt processing and token generation against the
same baseline with the same model, fixtures, settings, residency and repeated
runs. Use traces separately to locate costs and screen variants; per-kernel
wins alone are not acceptance evidence. For text and image performance runs,
all experts must be resident before timing: use `--expert-cache-max-slots 0`
and verify JSON reports `runtime.max_expert_cache_slots_per_layer` as `0` and
`runtime.expert_cache_file` as `null`. Record register counts and zero
spills/fills for changed Xe kernels, plus exactness at each numerical boundary.

## Deliberately excluded or already covered

- Granit's various weight, activation and KV precision choices are not proposed
  here. Their speed and memory figures cannot be applied to zero's current
  numerics.
- DFlash2, adaptive widths, GPU n-gram lookup, grouped MoE and shared target
  windows already exist in zero. Investigate specific missing dataflow rather
  than reimplementing these features. Draft-vocabulary trimming was previously
  rejected and is not recommended here.
- Multi-GPU layer splits, peer expert placement, CPU expert execution, expert
  streaming and eviction address a different deployment regime. They do not
  support a claim about the required resident-expert Arc benchmark.
- A distributionally correct alternative sampling rule does not automatically
  preserve zero's seeded per-token output. Changing the sampling contract would
  require a separate explicit decision.
- CUDA cluster synchronization, warp width, tensor-core tiling and reported
  CUDA timing numbers should not be transplanted as Xe implementation choices.
