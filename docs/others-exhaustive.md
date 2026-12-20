# Cross-engine text inference inventory for zero

Source survey: 2026-12-20, local checkouts of Strata `1503ce9f3b2b`,
inferzero `822d6d6d8b2c`, SGLang `862486f4604d`, vLLM `82ff36623d62`,
llm.asm `59a1a8252e44`, llama.cpp `18e1bd7e5139`, and Granit/Basalt
`781d5cf59d5f`. This consolidates the more detailed source reviews in
[strata-new.md](strata-new.md), [inferzero-new.md](inferzero-new.md),
[sglang-new.md](sglang-new.md), [vllm-new.md](vllm-new.md),
[llm.asm-new.md](llm.asm-new.md), [llama.cpp-new.md](llama.cpp-new.md), and
[granit-new.md](granit-new.md). Those documents retain source-level details,
conditions, evidence, negative results and test cases. ASR and vision are in
[others-asr-vl.md](others-asr-vl.md).

This is an inventory of candidates and investigation leads, not a set of
measured zero speedups or a claim that every line in every backend has been
reviewed. Grouping by operation avoids counting the same idea from several
engines as independent wins. Priority is an initial judgment based on concrete
evidence and zero's visible gaps; current profiles may change it. Hardware,
model formats, shapes and arithmetic differ across projects.

The target is zero's Qwen4 runner on Arc 140T with hand-kept Level Zero Xe
assembly. Retain the current formats and bit-identical numerical behavior,
including operation and reduction order, routing, tie choices, seeded sampling
and persistent state. Per-token model work stays on the GPU. Arc's physical
width is SIMD8; select the logical subgroup per kernel, retain matching host
geometry and check register use and zero spills/fills. Do not propose or apply
lower-precision storage, changed model arithmetic or approximate computation
without explicit user agreement. Do not regenerate assembly from binaries.

## Initial priorities

| Priority | Candidate | Why it merits a close look | Important limitation |
| --- | --- | --- | --- |
| 1 | QSA histogram contention and threshold selection | Multiple engines provide concrete exact scan and histogram designs; zero's selector has shared atomics and a lane-zero bin walk | Preserve zero's ties, ordering, nonfinite handling and every selected cell |
| 2 | Shared prefill work for independent requests | Strata and Granit show weight reuse across independent prompt rows | Zero already has joint decode and some prompt-row scheduling; verify the actual missing path |
| 3 | Pair QSA indexer Q/K projections | Basalt shares activation reads; zero's verifier records two projections | Combined scheduling can increase register pressure or the critical path |
| 4 | Pair GDN alpha/beta projections and audit verify-state traffic | Basalt and inferzero offer concrete paired and fused dataflow | Zero already has multi-row GDN, fusion and deferred commits |
| 5 | Reuse selected sparse-attention blocks across prompt queries | Basalt builds a union with query-specific membership | Existing selection and each query's accumulation order must remain identical |
| 6 | Batch MTP proposal and follow work across sessions | Basalt shares draft weights; zero's target pass is already joint | Existing per-session RNG, proposal limits, MTP KV and acceptance must stay isolated |
| 7 | DFlash2 selector load and scratch reuse | SGLang identifies repeated predecessor/successor rows and last-use opportunities | Zero already computes the selector pairs in parallel |
| 8 | Check PLE range and DFlash2 tap metadata contracts | llama.cpp identifies silent model-compatibility hazards | Resolve actual format and supported checkpoints before rejecting anything |
| 9 | Profile exact multi-row MoE and Q6_K head layouts | Several engines offer reuse and load-scheduling alternatives | Zero already has tuned grouped experts and head kernels |
| 10 | Audit cache/queue lifetimes and batching fairness | Engines expose failure and contention cases | Zero already implements checkpoints, shared prefixes and fair draft shares |

## 1. QSA scoring and exact selection

### 1.1 Reduce histogram contention and parallelize threshold search

Inferzero combines repeated same-bin contributions before shared atomics and
parallelizes threshold-bin search. llama.cpp's SYCL radix selector uses
interleaved histogram copies and a workgroup scan. llm.asm suggests private
histograms and special handling of uniform buckets. Zero's
[`qsa_select.cl`](../shaders/qwen4/attn/qsa_select.cl) uses shared increments
and a lane-zero bin walk; its later output placement is already parallel.
Evaluate these as separate alternatives, not additive promised gains. See
[inferzero](inferzero-new.md), [llama.cpp](llama.cpp-new.md) and
[llm.asm](llm.asm-new.md) for precise mechanisms and constraints.

Measure real score distributions and selection time across contexts and
verification widths. Compare run aggregation, one or several histogram copies,
parallel threshold scans and provably exact early termination. More SLM,
clearing, barriers or GRFs may outweigh lower contention. Preserve sortable
keys, NaN and signed-zero behavior, threshold, lower-index tie choice and
ascending cell order. Exercise all-equal rows, threshold ties, sparse/dense
transition, tails and maximum context against the existing selector and
independent reference.

### 1.2 Reuse indexer keys and pair projections

vLLM and llama.cpp provide examples of staging keys and reusing them across
heads or token rows; [vllm-new.md](vllm-new.md) and
[llama.cpp-new.md](llama.cpp-new.md) document important differences in shape,
precision and actual Qwen4 dispatch. Zero already shares some keys across rows.
Measure score-kernel bandwidth, occupancy and overlap before changing geometry.
Do not change a query's selected set or score accumulation.

Basalt's [QSA recorder](../../granit/src/models/qwen4exp/decode/verify/record_qsa.cpp)
shares the mixed input for paired Q/K index projections in a suitable path.
Zero's [verify recorder](../src/speculation/verify_record.cpp) currently
launches the two projections separately, then already combines their post.
Test sharing input loads with independent accumulators, original K traversal,
rounding and separate destinations. Include ordinary decode, multi-row verify,
unequal output widths, register usage and dependent-branch scheduling.

### 1.3 Reuse selected blocks without changing individual selections

Basalt's [prompt union](../../granit/src/models/qwen4exp/kernels/qsa_prompt_union.cu)
collects selected blocks for neighboring queries, with per-query membership.
A block can be loaded once without making all queries attend to the same
cells. First establish real overlap and union construction overhead in zero.
Its bounded fallback and membership handling are useful patterns, not Xe
launch geometry. Preserve each query's cell order and softmax/accumulation
order; Basalt's own release notes document a long-context summation-order
regression. See [granit-new.md](granit-new.md).

### 1.4 Bound sparse attention work and merges

vLLM and Strata provide examples of active bounds and merging only live
segments. Zero already has segmented attention and compact merge paths. Audit
whether its current launch or merge touches inactive segments at realistic
contexts, and whether shortening the active range changes reductions. Measure
short and long contexts, partial last segments, verification rows and dispatch
cost. A shorter loop is not necessarily faster if it adds metadata or branches.
See [vLLm](vllm-new.md) and [Strata](strata-new.md).

## 2. GDN and recurrent state

### 2.1 Pair alpha and beta projection loads

Basalt's [GDN window](../../granit/src/kernels/cuda/gdn_window.cu) calculates
two independent sums while sharing an activation read. Zero records adjacent
Q8 alpha/beta weights as separate calls in
[verify_record.cpp](../src/speculation/verify_record.cpp). A paired kernel
could share reads while keeping each sum, weight offset, scale and output
rounding unchanged. Compare standalone projections and the whole layer;
extra live accumulators may reduce occupancy. See [granit-new.md](granit-new.md).

### 2.2 Reuse Q/K across value heads and rows

Strata has GDN variants that share Q/K among related value heads and retain
inputs in registers. Zero already shares work across eight state rows, so map
the actual value-head relationship and compare the current assembly and
profile before adding another tile. Preserve recurrence update order,
convolution history, state layout and row boundaries. GRF pressure, spills and
the cost of combining or duplicating head data are part of the decision.
See [strata-new.md](strata-new.md).

### 2.3 Eliminate redundant speculative copies and preparation

Inferzero combines some gate work and writes intermediate data directly into
retained rows, reducing verify-state copies in its implementation. Zero
already defers GDN updates and commits accepted rows. Audit its actual buffer
lifetime and command dependencies for any remaining copies or standalone
passes before attempting fusion. Preserve all accepted-prefix cases, including
zero accepted drafts, multi-row segments and future continuation state. A
fused kernel must not rely on an unsafe cross-workgroup wait. See
[inferzero-new.md](inferzero-new.md) and [sglang-new.md](sglang-new.md).

### 2.4 Larger GDN fusions

Consider convolution, gate formation, recurrence, normalization and output
fusion only after isolating measurable traffic or launch costs. Zero already
has fused GDN output work; fusing everything can increase live state and
prevent concurrency. Check every nonlinear and BF16/FP32 boundary and compare
full persistent state as well as logits. Granit's CUDA cluster/thread mapping
and numeric choices are not a portable implementation. See
[granit-new.md](granit-new.md).

## 3. Hyperconnections, PLE and engram

### 3.1 HC mix, normalization and packing

Inferzero and vLLM identify opportunities to share reads and fuse adjacent
hyperconnection mix, normalization and activation-preparation passes. Zero
already has related fused operations. Inventory the actual remaining buffers
and consumers per layer, then evaluate one boundary at a time: an algebraic
rewrite can change float rounding even if the mathematical formula is the
same. Test the intermediate mix, norm, packed output and downstream logits
for all row widths; report temporary bytes, GRFs, occupancy and end-to-end
PP/TG. See [inferzero-new.md](inferzero-new.md) and [vllm-new.md](vllm-new.md).

### 3.2 PLE gate, normalization and projection scheduling

SGLang's Qwen4 kernels expose explicit intermediate rounding and segmented
state. Zero already combines some PLE operations and runs multi-row
projections. Look for actual duplicate reads, temporary writes, redundant
launches and exact allocation padding in zero; avoid assuming the other
engine's tensor layout applies. Test layer transitions, each history boundary,
sequence isolation, partial tiles and bit-identical outputs. See
[sglang-new.md](sglang-new.md) and [vllm-new.md](vllm-new.md).

### 3.3 Engram row I/O, deduplication and warming

Strata, inferzero and SGLang discuss overlapping row reads, page hints,
cache warming or avoiding duplicate row fetches. Zero already issues some
hints and overlaps parts of the pipeline. Instrument requested versus unique
rows, warm and cold page behavior, elapsed waits and actual overlap first.
Only deduplicate identical rows when request identity, ownership and output
placement are preserved. Avoid consuming CPU or page-cache bandwidth for a
warmup that does not reduce end-to-end latency. Evaluate startup separately
from resident steady state and avoid hiding expert streaming in benchmarks.
See [Strata](strata-new.md), [inferzero](inferzero-new.md) and
[SGLang](sglang-new.md).

### 3.4 Validate PLE head ranges against the real format

llama.cpp rejects overlapping PLE head ranges. Zero checks sizes and bounds,
but current [config tests](../src/model/config_test.cpp) include overlapping
fixture offsets. Establish whether the supported format permits intentional
sharing before changing behavior. If disjointness is required, validate using
checked widened arithmetic and test identical, nested, adjacent, reordered and
overflowing ranges. If it is legal, document that contract instead. This is a
compatibility investigation, not a demonstrated defect or speedup. See
[llama.cpp-new.md](llama.cpp-new.md).

## 4. Routed experts, dense projections and output head

### 4.1 Multi-row expert execution and size-dependent dispatch

Strata, llama.cpp and llm.asm expose different grouped expert projection,
gate/up fusion, row tiling and shape-based dispatch strategies. Zero already
has grouped multi-row paths and fused gate/up kernels. Profile actual routed
expert counts, uneven groups, single-token decode and supported verify/prefill
widths. Look for an unnecessary padding block, repeated weight read or an
unfavorable crossover, then change one tile or selection rule at a time.
Maintain route order, expert accumulation order, masks and Q4_K decode bit
semantics. A kernel optimized for a larger batch can regress one-token decode.
See [strata-new.md](strata-new.md), [llama.cpp-new.md](llama.cpp-new.md),
and [llm.asm-new.md](llm.asm-new.md).

### 4.2 Weight loads, scale conversion and exact reuse

llm.asm's NVIDIA assembly illustrates load-ahead, dependency scheduling and
reusing decoded weight data. Inferzero similarly explores cooperative copies
and load scheduling. These are patterns to evaluate in zero's own hand-kept
Xe assembly, not instructions to transplant CUDA SASS, warp geometry or
another format. For Q4_K preserve block offsets, scale/min bit interpretation,
nibble selection, index units, scale conversion and accumulation order.
Where packed SLM is used, record subgroup lane-to-word mapping, physical SIMD8
relationship and contiguous bank stride. Compare GRFs and spills as well as
per-projection GPU time and unprofiled throughput. See
[llm.asm-new.md](llm.asm-new.md) and [inferzero-new.md](inferzero-new.md).

### 4.3 Short-K and skinny projection occupancy

llama.cpp's Vulkan code assigns otherwise idle groups to other output rows for
some short reductions; vLLM documents skinny GEMM and load-order choices. Find
which zero projections have insufficient parallelism at their real shapes.
Distribute independent output rows or input rows without changing K-order per
output. Consider whether more groups duplicate activation or weight reads and
whether the dispatch cost outweighs occupancy. Measure each projection and
its layer, not a generic GEMM alone. See [llama.cpp-new.md](llama.cpp-new.md)
and [vllm-new.md](vllm-new.md).

### 4.4 Q6_K head and exact selection

Strata and llm.asm provide output-head layout and wide-row mapping alternatives;
SGLang describes a fast local-top-k candidate filter with an exact overflow
fallback. Zero already has a paired head and exact two-stage top selection.
Determine whether the head, logits materialization or selection is material
for each mode before changing it. Any filter must prove it cannot discard a
winner, fall back on overflow, and preserve exact ties, sampling, penalties
and grammar behavior. Evaluate current full-vocabulary results; previously
rejected draft-vocabulary trimming is not a candidate. See
[strata-new.md](strata-new.md), [sglang-new.md](sglang-new.md), and
[llm.asm-new.md](llm.asm-new.md).

### 4.5 Pack two bounded prefix counts when both are needed

Basalt's [expert planner](../../granit/src/kernels/cuda/expert_plan.cu) scans
entry counts and active-group flags together in different integer halves.
Zero already uses this technique in QSA selection; its current MoE grouping
scan does not obviously require a second prefix. Apply it only where it
replaces two real scans. Prove no low-half carry or high-half overflow,
including rounded counts, expert/row limits and stable order. See
[granit-new.md](granit-new.md).

## 5. Speculative inference and lookup

### 5.1 Batch proposal and follow work across sessions

Basalt batches MTP drafting for resident experts. Zero's
[joint runner](../src/runner/joint.cpp) shares target verification but invokes
proposal and MTP follow per sequence. Grouping sequences at the same proposal
or accepted depth might reuse draft-layer weights. Track each slot's own draft
cap, token positions, residuals, state, RNG and KV; stop work as soon as a
slot's budget ends. Check costs at zero's actual batch sizes. This does not
propose replacing zero's chosen lookup stack with another drafter. See
[granit-new.md](granit-new.md).

### 5.2 DFlash2 selector reuse and exact top-k

SGLang stages and reuses predecessor/successor rows in its NVIDIA selector;
zero already computes its selector pairs in parallel. Evaluate sharing
repeated predecessor, successor or gate loads and overlapping the next load,
including anchor-row repetition and scratch regions after last use. Reuse an
arithmetic subexpression only if its rounding and contraction are identical.
Test every pair score, walk result, tie and sampled choice. Separately assess
an exact bounded top-k filter with a proven overflow fallback, retaining the
full vocabulary. See [sglang-new.md](sglang-new.md).

### 5.3 DFlash2 context ingestion and tap metadata

SGLang offers examples of adjacent K/V projection and post-processing staging;
zero already implements ingestion and attention. Map actual read/write traffic
and exact conversion boundaries before considering fusion. llama.cpp's recent
feature-tap distinction highlights a separate compatibility issue: zero
captures the next attention mixed read, but the reviewed parser should be
checked against draft-declared tap metadata and the supported checkpoint's
actual contract. A correctly shaped wrong tap can lower acceptance silently.
Reject unsupported explicit metadata only after confirming the schema and
fixtures; test captured features and continuation, not just shape. See
[sglang-new.md](sglang-new.md) and [llama.cpp-new.md](llama.cpp-new.md).

### 5.4 Lookup continuation and measurement

Strata illustrates chaining prompt lookup after a model proposal. Zero already
uses GPU n-gram lookup before a model drafter. Investigate whether a safe
continuation after an existing proposal adds useful accepted rows without
additional synchronizations or redundant scans. Preserve verifier authority,
proposal order, seeded sampling and state. llama.cpp has multiple lookup
strategies and synthetic acceptance for cost studies; use controlled acceptance
to isolate overhead, then real workloads to choose. Frequency or confidence
heuristics change proposal choice, not target correctness, but must be measured
against actual extra GPU work. See [strata-new.md](strata-new.md) and
[llama.cpp-new.md](llama.cpp-new.md).

### 5.5 Variable widths, confidence and fairness

SGLang and vLLM discuss variable-length verification and adaptive row budgets;
Basalt uses confidence-based sharing in some batch policies. Zero already has
joint verification, adaptive DFlash2 width and rotating fair shares. Measure
whether existing plans pad useful rows or allocate rows to poorly performing
proposals under contention. Any new budget should include a fair minimum or
aging, preserve each sequence's random draws, and report accepted tokens per
pass, proposal cost, p95 latency and starvation, not just aggregate speed.
Do not treat distributional equivalence as zero's seeded per-token identity.
See [sglang-new.md](sglang-new.md), [vllm-new.md](vllm-new.md) and
[granit-new.md](granit-new.md).

## 6. Prefill, batching and queueing

### 6.1 Pack independent prompt rows

Strata packs eligible prompt segments into shared passes; Basalt co-reads
short prompts through a turn checkpoint. Zero has joint decode, can schedule
prompt rows and can yield prefill to active decode. Trace which independent
multi-token prompt segments actually share a projection and which still run
separately before claiming a missing capability. Each row needs its own
position, attention KV, recurrent state, PLE history and draft taps. Preserve
per-sequence causal order, prefix ownership, cancellation and output identity.
See [strata-new.md](strata-new.md) and [granit-new.md](granit-new.md).

Compare cold and cached prefixes, unequal prompts, prompt/decode mixtures and
arrivals during a long prefill. Record GPU dispatch sharing, aggregate PP,
queue time, time to first token, inter-token latency and fairness. Avoid waiting
for a batch when that harms an otherwise ready lone request.

### 6.2 Layer-major reuse across prompt chunks

Inferzero has explored retaining work from several prompt chunks at a layer to
reuse weights, with an explicit extra-memory cost. Zero already chunks prefill
and groups experts. Investigate only if the current trace shows repeat weight
traffic and a feasible bounded activation lifetime. Causal attention, GDN
recurrence, PLE rows and cache publication can constrain reordering across
chunks. Require exact intermediate and final state and verify resource costs on
the resident model. See [inferzero-new.md](inferzero-new.md).

### 6.3 Cache-aware queueing with bounded delay

SGLang and Granit discuss cache reuse, chunk responsiveness and protecting
active decodes during long prefills. Zero already has queueing, prefix matching
and prefill yielding. Inspect policy and instrumentation first, then compare
bounded reordering with the current scheduler. Evaluate cache hit rate,
per-request wait, TTFT, decode latency and starvation across mixed prompt
sizes and arrivals. Do not equate aggregate throughput with user-visible
latency. See [sglang-new.md](sglang-new.md) and [granit-new.md](granit-new.md).

## 7. Checkpoints, shared state and resource lifetimes

### 7.1 Hybrid checkpoint completeness

A reusable Qwen4 prefix is not just attention KV: GDN/recurrent state, short
convolutions, PLE history, token position and any required draft state must
correspond to the same committed boundary. SGLang, vLLM, llama.cpp and
Basalt all expose aspects of checkpoint placement, compatibility or eviction.
Zero already has [checkpoint placement](checkpoint-placement.md),
[resume routing](resume-routing.md), shared-prefix and disk cache machinery.
Audit against existing behavior rather than adding a second cache blindly.
See [sglang-new.md](sglang-new.md), [vllm-new.md](vllm-new.md),
[llama.cpp-new.md](llama.cpp-new.md) and [granit-new.md](granit-new.md).

Test exact prefix identity, model and tokenizer identity, positions, state
layout, sampler/grammar/penalty settings where relevant, clone/fork,
copy-on-write, eviction, restore and a subsequent continuation. A checkpoint
before a committed reply is different from one after it. Different reuse
boundaries can change numerical rounding; require zero's established identity.

### 7.2 Publish only after GPU users finish

Basalt documents errors caused by reusing borrowed storage while an early
prefill still had GPU work in flight, and by publishing refilled cache state
before copies completed. Audit zero's existing status and lifetime paths for
submission failure, cancellation, timeout, eviction, growth and shutdown.
Keep buffers, page ownership, command-list arguments and per-session state live
until their last GPU consumer completes. Test a failure after submission,
partial progress, slot reassignment and subsequent cache hits. This is a
failure-mode audit, not a claim that zero has the same bug. See
[granit-new.md](granit-new.md) and [sglang-new.md](sglang-new.md).

### 7.3 Budget all live allocations and admission headroom

vLLM and Basalt account for multiple state and scratch resources during
admission. For zero, count resident weights and all experts, per-slot KV and
recurrent state, draft stores, shared scratch, engram data, in-flight copies,
recordings and temporary growth overlap once each in unified RAM. Distinguish
reserved from live bytes and bound caches. Fail with a useful memory shortfall
rather than silently changing the benchmark's residency. Recheck existing
estimators and tests before claiming any missing accounting. See
[vllm-new.md](vllm-new.md) and [granit-new.md](granit-new.md).

### 7.4 Shared KV and indirect batch parameters

Strata uses indirect per-sequence parameters for some batches and supports
shared KV. Zero already has joint verification, shared-prefix state and
copy-on-write. Inspect whether updating descriptors or graph keys costs enough
to justify indirection. A recorded command list must not retain stale pointers
or outlive the owning sequence or workspace generation. Validate fork,
eviction, per-sequence positions and concurrent replay. See
[strata-new.md](strata-new.md).

## 8. Loading, transfers and execution graphs

### 8.1 Initial model loading and engram overlap

Strata suggests pipelining initial weight loading and overlapping file-backed
engram reads with useful work; inferzero discusses page hints. Zero already
performs some overlap and should be profiled for disk, memory bandwidth,
allocation and submission stalls separately. Bound staging, retain source
mappings until copies finish, validate offsets before upload and preserve RAII
cleanup on partial failures. Report startup, peak RAM and warm/first-request
latency separately from inference. See [strata-new.md](strata-new.md) and
[inferzero-new.md](inferzero-new.md).

### 8.2 Command-list recording, shape caches and first use

llama.cpp considers recording only after shapes show reuse. Basalt warms some
lazy CUDA modules and sizes first-use resources; zero already records and
reuses Level Zero lists and joint-verifier shapes. Determine real recording,
lookup, cache-eviction and first-use costs. Consider a threshold, eager
preparation of common shapes or an uncached fallback only if measured. Include
all dispatch-affecting identities in cache keys and retain captured buffers
until safe. Compare cold startup and stable traffic without assuming another
runtime's graph overhead. See [llama.cpp-new.md](llama.cpp-new.md) and
[granit-new.md](granit-new.md).

### 8.3 Remove only unnecessary barriers

Inferzero reports gains from omitting barriers between independent operations
in its recorded lists. Zero already omits some and records dependent graphs.
Construct a buffer read/write and lifetime dependency graph before removing a
barrier. Distinguish queue ordering, device visibility and host readback; test
alternating sizes, poisoned scratch, replay and failure cleanup. A benchmark
without data-race checks is not sufficient. See [inferzero-new.md](inferzero-new.md).

### 8.4 Device-allocation alias investigation

Strata checks for a device allocation whose pages alias on an affected
hardware/driver path. Determine whether the cited failure mode applies to
zero's actual Arc/driver and allocation methods before adding cost to every
allocation. If warranted, build a targeted diagnostic covering boundaries,
large buffers and restoration of contents; test failure propagation rather
than terminating the process. This is a reliability investigation, not a
verified zero failure. See [strata-new.md](strata-new.md).

## 9. Assembly, attention and diagnostics

### 9.1 Instruction dependencies and memory pipeline

llm.asm provides detailed NVIDIA instruction scheduling and explicit hazard
examples. Apply the method to zero's Xe assembly: map load dependencies,
independent arithmetic, live ranges and producer/consumer synchronization;
then test one scheduling change at a time. Avoid assuming its cache policy,
warp behavior, asynchronous-copy instructions or tile sizes transfer to
140T. Inspect generated resource reports and hand-kept assembly directly.
See [llm.asm-new.md](llm.asm-new.md).

### 9.2 Attention staging and split/merge

llm.asm and llama.cpp provide examples of staging attention loads, choosing
split sizes and balancing register pressure. Zero already has optimized
segmented attention and merge operations. Check active ranges, redundant
loads, empty groups and current GRF occupancy under real contexts. Maintain
the exact order of score and output reductions and check softmax corner cases;
a mathematically equivalent tree can change bits. See
[llm.asm-new.md](llm.asm-new.md), [llama.cpp-new.md](llama.cpp-new.md) and
[vllm-new.md](vllm-new.md).

### 9.3 Sampling and decision boundaries

llm.asm emphasizes diagnostics near ties and sampling cutoffs. Verify zero's
existing argmax, top-k/top-p, penalty, grammar and seeded sampling tests cover
equal scores, signed zeros and supported nonfinite behavior. Near-boundary
logits can flip output even when average numeric error is small. A faster
sampler must preserve candidate and tie order, random draws and outputs.
See [llm.asm-new.md](llm.asm-new.md) and [sglang-new.md](sglang-new.md).

### 9.4 Batch identity and trace design

Basalt compares rows alone and with different neighbors; other engines provide
focused kernel traces and synthetic acceptance. Extend zero's existing tests
where a case is missing: slot permutations, duplicate input with distinct
state, variable lengths, partial tiles, all acceptance lengths, cancellation,
repeated replay and a subsequent continuation. Compare intermediate values and
full persistent state, not just text. Keep the CPU reference independent and
share production recording, submission and readback with GPU test and bench
executables. See [granit-new.md](granit-new.md) and
[llm.asm-new.md](llm.asm-new.md).

## 10. Decision and validation matrix

| Class | Prove correctness with | Measure before choosing |
| --- | --- | --- |
| QSA / attention | Scores, exact selection and ties, per-row attention, KV/state, continuation | Context distribution, selector and full-layer time, PP/TG, SLM and GRFs |
| GDN / PLE / HC | Intermediate boundaries, every accepted prefix, recurrent and convolution state, next logits | Bytes and dispatches saved, projection time, occupancy, full model |
| MoE / head | Exact routes, packed decode, accumulation order, logits, ties and sampling | Per-projection GPU time, routed shapes, unprofiled PP/TG |
| Drafting / batching | Solo-versus-joint IDs, logits, draws, segment isolation, state and cancellation | Accepted tokens per pass, proposal cost, p95 latency, fairness and memory |
| Cache / loading | Identity, ownership, failure cleanup, last GPU use, restore and continuation | Hit rates, queue time, startup, first-use and peak/live memory |

Write focused colocated tests first and follow the repository's build and fast
CTest gates for an implementation. Use the same harness, inputs, model,
settings and expert residency for baseline and candidate. Use traces in
separate runs to identify costs, then accept performance only on repeated
unprofiled `zero bench` prompt processing and token generation. All experts
must be resident before timing: use `--expert-cache-max-slots 0` and verify
JSON reports `runtime.max_expert_cache_slots_per_layer` as `0` and
`runtime.expert_cache_file` as `null`. If the model does not fit, report the
shortfall; do not switch to streaming. Concurrency and startup claims also need
appropriate separate benchmarks.

## Exclusions and evidence limits

- All existing quantization and lower-precision ideas in source engines remain
  outside this inventory's proposed speed changes unless the user explicitly
  requests them. CUDA tensor-core instructions, warp scheduling and numerical
  choices do not establish an Arc 140T speedup.
- DFlash2, MTP, GPU n-gram lookup, joint verification, grouped experts,
  checkpoints and several fusions already exist in zero. The relevant work is
  a demonstrated gap or better measured implementation, not re-adding a name.
- Previous discussion chose a lookup stack and rejected draft-vocabulary
  trimming. This inventory does not reverse those decisions. Probabilistic
  rejection sampling or a different seeded sampling contract needs a separate
  explicit decision even if a distribution is theoretically equivalent.
- The engine-specific documents record original measured settings and negative
  results. Those results are hypotheses for zero, not interchangeable speed
  claims. Source links and surveyed revisions describe the local checkouts.

## Additional specific leads from the source reports

### MTP early exit before unnecessary draft work

vLLM describes device-side early exit for autoregressive drafting. Zero already
has MTP thresholds and conditional execution, and an earlier simple on/off
guard was tried and removed. Trace the existing graph to determine whether it
still computes positions that cannot enter the verifier, then evaluate an
online or batch-aware threshold only if it can skip real work without a host
synchronization. Test a stop at every draft position, mixed active sequences,
resumption, rejection and MTP state catch-up. Compare end-to-end throughput,
not just the skipped dispatch. See [vllm-new.md](vllm-new.md).

### Retain useful hybrid checkpoints without stranding memory

vLLM reconciles cache groups to a common usable prefix and discusses keeping a
recent predecessor while deprioritizing superseded tails. Zero already has
checkpoint placement and eviction policies. Compare current physical eviction
order with a tail-aware or predecessor-aware policy under edited last turns,
short retries and forks. A long retained KV tail has little value if the
matching recurrent state was evicted; protecting too much can create a capacity
cliff. Measure usable cached tokens, rebuild cost, physical bytes reclaimed
and request tail latency. See [vllm-new.md](vllm-new.md).

### Overlap one greedy step with token delivery

llm.asm optionally submits the next greedy step while the host delivers the
current token. Zero already has GPU selection and asynchronous scheduling, so
first measure the actual gap between completion, detokenization, stop checking,
emission and the next submission. If that gap matters, any lookahead must wait
for in-flight work before session reuse, never commit or expose an extra token
after EOS or a stop string, and account for wasted work on cancellation.
Include slow and disconnected clients, output limits, grammar, errors and
multiple slots. Do not extrapolate its greedy-only behavior to sampling or
speculation. See [llm.asm-new.md](llm.asm-new.md).
