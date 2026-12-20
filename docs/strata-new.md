# Strata ideas for zero

Source survey: 2026-12-20, Strata checkout `1503ce9f3`, especially the Intel
SYCL implementation. This is a research note, not a performance result for
zero. See also [the earlier cross-engine survey](others.md), which was last
rechecked earlier and contains historical conclusions that may no longer
reflect either checkout. No experiments or code changes were made for this
survey.

The target is Qwen4-35B-A3B on Intel Arc 140T with zero's Level Zero runner and
hand-maintained Xe assembly. Strata's recent Intel work is primarily SYCL on
discrete Arc Pro B70 (Battlemage), often with a different model, quantization,
PCIe topology, runtime, batch shape and memory budget. Its timings establish
that an idea can work in that setting; they do not establish that it will work
on the 140T. Strata's “0 ULP” means parity with the particular Strata path it
tested, not automatically parity with zero.

Quantization changes, approximate attention or any other change to model
numerics require explicit user agreement. The candidates below should first be
investigated as bit-identical implementations of zero's current behavior.
Per-token drafting, sampling and model work must remain on the GPU. Follow the
repository's assembly, test, resource-usage and benchmark contracts for any
implementation.

## Priorities

| Priority | Candidate | Potential use | Status in zero |
| --- | --- | --- | --- |
| 1 | Pack prefill rows from independent requests into shared projection batches | Cold concurrent requests | Joint decode exists; multi-prompt prefill is a separate question |
| 2 | GDN recurrence with Q/K reuse across related value heads | Prompt processing | Existing kernel already shares inputs across eight state rows |
| 3 | Extend model drafts with a prompt-lookup continuation | Repetitive code, JSON and agent workloads | GPU n-gram lookup exists before the model drafter |
| 4 | Audit large device allocations for page aliasing | Reliability on affected driver/device combinations | No equivalent guard identified in this survey |
| 5 | Revisit Q6_K output-head layout and wide-row mapping | Decode and verify | Existing paired head is already fast; check current profile first |
| 6 | Evaluate size-dependent expert projection selection | Prefill | Existing grouped and packed projection paths; crossover needs current evidence |
| 7 | Tighten active-segment attention merging | Long-context decode and verify | Existing compact merge paths warrant a fresh code and profile check |
| 8 | Review indirect batched graph parameters and shared KV | Concurrent serving | Existing joint decode and shared-prefix design cover much of the goal |
| 9 | Overlap engram row I/O and pipeline initial weight loading | Startup and prompt latency | Some engram overlap already exists; startup needs investigation |

## 1. Pack independent prompts into prefill batches

Strata's [`Prefill::run_multi`](../../Strata/engine/sycl/src/prefill/prefill.cpp)
can pack eligible segments from multiple prompts into a single token batch.
Dense GEMMs, shared-expert operations and routed MoE can then reuse weights
across those rows. The source comments report **2.2–3.1× faster burst prefill**
for its opt-in `STRATA_KQP_B70_COREAD` path. Admission is independently opt-in
(`STRATA_KQP_B70_BURST_ADMIT`), and the code falls back to solo processing for
ineligible segments. The comment says that packing changes per-prompt GEMM
M-tiling; the default solo path preserves the prior per-prompt output identity.
The report is not an end-to-end zero measurement or a guarantee of matching
zero's rounding.

Zero's [joint decoding](joint-decoding.md) shares projection and expert work
across live requests while attention, DeltaNet, PLE history and acceptance remain
sequence-specific. Its server also schedules prefill pieces alongside decode
([server documentation](server.md)). Those are useful infrastructure, but they
do not by themselves establish that independent prompt pieces run together in
one prefill projection. Verify the current call graph and counters before
planning any work.

A suitable investigation would:

- Define a per-row descriptor containing sequence, position, valid length and
  the destinations for attention KV, recurrent state, PLE history and any draft
  taps. Each sequence must see only its own causal history and prior state.
- Share only operations whose row ordering and arithmetic preserve the existing
  result. Grouping by expert must not change routing, accumulation order or the
  interpretation of padded and inactive rows.
- Preserve prefix restoration, copy-on-write boundaries, cancellations,
  request limits and scheduling fairness. Include unequal prompt lengths,
  cached and uncached prefixes, arrivals during decode, and memory pressure.
- Measure actual shared GPU dispatches and each request's queue time, time to
  first token and completion latency as well as aggregate prompt throughput.
  A batching delay can improve throughput while harming interactive latency.
- Compare each sequence's state and logits byte for byte with the corresponding
  independent run, including chunk boundaries and the next decoded token.
  If tiling or reduction order changes results, do not enable or retain it
  without an agreed numerics change.

Use a concurrency benchmark in addition to the required single-request PP/TG
controls. Test multiple prompt sizes and arrivals with all experts resident;
report the full workload and the resident-expert JSON fields. Strata's large
burst result should not be used as an expected speedup on this iGPU.

## 2. GDN recurrence: reuse Q/K between value heads

Strata's [GDN kernels](../../Strata/engine/sycl/src/prefill/kernels.dp.cpp)
include variants for the Qwen4 geometry `S=128, HK=16, HV=32`. Two value heads
share a key head. One variant pairs those heads; a register-Q/K variant keeps
consecutive token inputs in registers. The source reports the following
`gdn_parity` B70 measurements against its baseline and existing Xe variant:

| Tokens | Baseline | Xe variant | Register Q/K | Register Q/K vs Xe |
| --- | ---: | ---: | ---: | ---: |
| 128 | 0.219 ms | 0.138 ms | 0.081 ms | 1.70× |
| 256 | 0.426 ms | 0.256 ms | 0.141 ms | 1.82× |
| 1000 | 1.627 ms | 0.995 ms | 0.613 ms | 1.62× |

The paired-head variant alone was 0.215, 0.424 and 1.592 ms respectively,
therefore close to that baseline and substantially slower than the register-Q/K
variant. The reported parity is to Strata's own recurrence. Older B70 tests in
[INTEL.md](../../Strata/docs/INTEL.md) also show that a different Xe GDN path
can *lose* end-to-end on Battlemage. Kernel-level gains do not imply a gain for
another GPU or for the whole prompt.

Zero already keeps eight recurrent rows in registers and shares key, query and
gating inputs across them; its [SIMD8 notes](simd8-performance.md) document
the exact reduction and state-update order. Compare actual loads, barriers,
register use, occupancy and subgroup mapping before treating Strata's approach
as novel. Logical subgroup 16 may be considered where appropriate, but the
140T's hardware execution width is SIMD8; the host ABI and lane-to-word mapping
must remain consistent. Account for 128 versus 256 GRF occupancy and require
zero spills/fills.

A test should compare every output and the final FP32 recurrent state, not just
selected output tokens, over short and long chunks, boundary lengths, multiple
heads, and subsequent continuation. Preserve the existing order of FP32
operations. Then profile the real model's GDN contribution and evaluate both
unprofiled PP and TG with the standard repeated resident-expert harness.

## 3. Chain lookup drafts after model drafts

Strata's [`--lookup-chain`](../../Strata/engine/sycl/src/program/generate.cpp)
looks for a prior continuation of the committed context plus MTP proposals and
appends extra lookup proposals within its verification window. It tracks
separate offered and accepted counts and has an optional policy gate. This is
not the same ordering as zero's [stacked n-gram path](../src/speculation/ngram.cpp):
zero first searches for a continuation of the current committed suffix, and on
a hit uses that draft instead of the model drafter for that window. Both still
verify proposed tokens against the target.

A GPU-side experiment could extend the current lookup to include the proposed
MTP suffix and append only within the existing verifier width and available
context. Avoid a CPU suffix automaton for per-token work. A GPU index or scan
should be selected based on measured history length and memory cost; the current
scan's behavior and history transfers are the baseline. A wider verifier is a
separate, more expensive design decision, not a prerequisite to evaluate an
extension that fits unused rows.

Check matching with overlapping occurrences, minimum suffix length, no match,
end-of-context, variable draft lengths and repeated patterns. Test the case in
which an MTP proposal is rejected before the appended lookup tokens, as well
as an accepted prefix followed by rejection within the extension. Preserve
per-sequence histories, draft state, accepted-token commit, grammar constraints,
sampling semantics and RNG behavior. Compare final states and seeded results
with the existing verification contract. Drafts are only proposals; never
accept an unverified lookup token.

Measure offered and accepted extension lengths, target passes, GPU lookup cost,
verifier width, per-request throughput and memory against current MTP, n-gram,
and stacked modes. Include repetitive code edits, JSON/tool traffic, prose and
nonrepetitive prompts. Report negative or neutral workloads as well. The
existing [feature benchmark](feature-benchmarks.md) includes an n-gram case
with no proposals, illustrating why workload-specific claims matter. No Arc
140T speedup for chaining was established in this survey.

## 4. Detect aliased pages in large device allocations

Strata's [guarded allocation](../../Strata/engine/sycl/include/strata/sycl_queue.hpp)
checks large device allocations for aliased pages and retries behind spacers;
its [Intel notes](../../Strata/docs/INTEL.md) describe an observed `xe` driver
failure in which two 2 MiB pages of a large allocation map to the same physical
memory. Strata uses a 32 MiB threshold and says the startup check normally
costs under 0.5 seconds in its setting. These values and the claimed driver
behavior need independent confirmation on zero's exact driver and allocation
patterns; they should not be treated as a general property of Level Zero.

First identify which zero allocations are single device allocations versus
virtual-memory mappings or intentionally shared physical pages. Then devise a
destructive write/read check that runs only on newly allocated, uninitialized
memory and restores or initializes all locations it touches. It must distinguish
intended aliases from unintended ones and handle offsets, partial pages, small
allocations and arithmetic overflow. Tests should inject alias and allocation
failures; a real-device diagnostic can establish whether the defect reproduces.

If a guard is justified, bound retries and propagate a descriptive `Status` on
failure. Avoid unbounded allocation pressure or silently returning suspect
memory. Measure startup cost and peak memory, and document which driver/device
combinations benefit. A debugging diagnostic may be more appropriate than a
default guard if the issue cannot be reproduced on the 140T.

## 5. Q6_K output head and wide projection layouts

Recent Strata commits include a Q6_K planar wide-32 head and associated exact
kernel variants ([`native_mmvq.dp.cpp`](../../Strata/engine/sycl/src/kernels/cuda/native_mmvq.dp.cpp)).
Its Intel notes report a B70 Q6_K projection improving from 44.7 to 26.5 µs for
one column and 64.5 to 46.2 µs for four, followed by 3.5–4.2% decode gains on
a different model. Those measurements are not for zero's head or the 140T.

The earlier [survey](others.md) recorded that zero's head already read roughly
417 MB in 6.7 ms, near its measured memory bandwidth at that time. Zero now
has a paired Q6_K head with a [byte-parity test](../src/layers/head_test.cpp),
so first profile the current head in plain decode and multi-row verification.
Revisit a planar load-time repack or alternative row mapping only if a current
per-projection measurement identifies headroom. Include repack startup and
memory costs, coalescing, subgroup mapping and zero-spill verification. The
repack must preserve weight values and the exact reduction order; per-row and
full-logit byte comparisons are required. If the head is already near the
bandwidth limit, prioritize other work.

## 6. Expert path selection by batch shape

Strata's [Intel notes](../../Strata/docs/INTEL.md) report that its fused int8
expert prompt path beats an FP16 chain at some group sizes but stops winning as
rows per expert grow. Other grouped XMX and prompt-attention trials regressed
on the same B70. Zero already has grouped and packed expert machinery and its
own per-projection measurements. Review current dispatch thresholds and
observed per-expert row distributions before proposing another path.

An exact selector between existing, bit-identical implementations could use
format, dimensions and group size. A fixed rule based on representative
measurements is simpler to validate than runtime calibration; calibration also
needs to account for warmup, clock variation, startup cost, reproducibility and
cache invalidation. Do not select based on B70 thresholds. Compare each
projection separately and then the full unprofiled PP and TG workloads. Do not
introduce new activation or weight quantization, or use a numerically different
path, without explicit agreement.

## 7. Merge only active attention segments

The earlier Strata survey identified `ATTN_MERGE_ACTIVE`: avoid processing
inactive split-attention chunks. This may matter at long contexts or where the
number of live selected segments changes. Zero now has several attention merge
variants, including [a compact merge test](../src/layers/attn_merge_q16_compact_test.cpp),
so inspect current dispatch and profiling rather than assuming the old survey's
statement that all 32 segments are always loaded still applies.

Any new merge must preserve the order and rounding of active contributions,
handle zero, one, partial and maximum active counts, and never read stale
partials. Include sparse and dense selection, long contexts and speculative
rows. Measure the actual merge contribution first; the extra dispatch logic
may cost more than skipped reads.

## 8. Indirect batches and shared KV

Strata's B70 work includes device-side indirect slot descriptors and bucketed
graphs in [its batched dispatch interface](../../Strata/engine/sycl/include/strata/sycl_batch_indirect.hpp),
and a shared KV pool. The intent is to reuse recorded graphs as live slots and
batch shapes change. Its verification code also stages some penalty history
asynchronously. These are scheduling and memory-management ideas, not evidence
that zero's command lists need replacement.

Zero already has joint target passes, [shared immutable KV prefixes](../src/runner/kv_prefix.hpp),
private tails, checkpoint placement and slot scheduling. Inspect current graph
recapture, host wait and dispatch costs on real multi-request workloads. Only
prototype indirect descriptors if those costs are material. Descriptors must be
published before use and stay valid through completion; slot reuse, cancellation,
compaction and shared-prefix lifetimes need explicit tests. Ensure invalid or
inactive slots cannot index another request's state. Compare saved host time,
GPU indirection overhead, memory and TTFT with the existing scheduler.

## 9. Engram I/O overlap and initial model loading

Strata's Intel notes attribute part of a prompt improvement to reading the first
PLE rows beside layer 0. They also report a B70 cold expert-cache fill improving
from 76.2 to 18.8 seconds by pipelining file-order reads and device copies.
This discrete-GPU result cannot be assumed on unified memory or a different
storage stack.

Zero already reads engram rows while earlier GPU work runs in parts of
[speculation](../src/speculation/speculate.cpp), and has an asynchronous
[engram reader](../src/runner/ze.cpp). Trace the first prompt chunk and each
relevant prefill/decode path for a remaining avoidable wait. Verify input and
buffer lifetimes on failure and cancellation; token-dependent engram lookup
must still use the correct preceding history. For startup, measure cold and
warm loading separately, break down file I/O, packing and GPU transfer, and
check whether ordering or overlap helps without doubling resident memory. These
are load/latency experiments, not substitutes for resident-expert inference
benchmarks.

## Other findings and limits

- **DFlash2 and ordinary draftless lookup are already implemented.** The
  earlier [cross-engine survey](others.md) records these as done. Rebuilding
  them from Strata is not a new improvement.
- **Memory fitting and bounded device waits are already addressed in broad
  terms.** Zero accounts for `MemAvailable` and `GPUReclaim`; see
  [memory fitting](memory-fitting.md). The earlier survey records no
  host-dependent kernel spin-waits. Recheck any new synchronization design
  rather than adopting Strata's spin protocol.
- **Prompt checkpointing and shared prefixes already exist.** Strata's tail and
  message-boundary checkpoints motivated earlier work; compare with zero's
  present [checkpoint placement](checkpoint-placement.md) and
  [multi-agent cache](multi-agent-cache.md) before proposing a duplicate.
- **Do not copy discrete-GPU expert streaming conclusions into the benchmark
  baseline.** The repository requires all experts resident for performance
  acceptance. If the model does not fit, report the shortfall.
- **Do not assume subgroup size from hardware execution width.** Strata's SG16
  ideas may be useful, but the 140T executes SIMD8; measure each kernel and
  retain matching host/shader lane mappings.
- **Do not port Strata's alternate quantization, approximate attention or
  reduced-precision recurrence as a speed suggestion.** They are outside the
  current authorization. Existing formats can be maintained and tested under
  their established contracts.
- Strata's code uses SYCL and may use C++ exceptions; zero requires C++23,
  explicit fallible results, no exceptions, and hand-kept assembly. Adapt the
  algorithm and tests to zero's architecture instead of copying source blindly.

## Evaluation and acceptance

For an implementation, write colocated tests first, use red–green–refactor,
then run the repository's CMake build and ctest gates. Compare bitwise output
and persistent state against zero's current path and its independent CPU
reference as appropriate; inspect boundary cases, cancellation, failure cleanup,
register usage and spills. Run one GPU job at a time.

Use the same model, engram, prompts, executable options, timing settings and
harness for baseline and candidate. For every inference performance claim,
use repeated **unprofiled** `zero bench` PP and TG runs with
`--expert-cache-max-slots 0`; verify JSON reports
`runtime.max_expert_cache_slots_per_layer: 0` and
`runtime.expert_cache_file: null`. Use separate profiler runs to locate costs,
not as acceptance evidence. Multi-request changes additionally need a
representative concurrent server benchmark with per-request latency, batching
and cache behavior reported. For image work, an uncached image means a fresh
image and prompt while model weights remain resident. Record failures and
regressions alongside gains.
