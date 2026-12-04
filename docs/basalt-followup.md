# Basalt follow-up: remaining transferable decode work

Implementation and local results are tracked in [Basalt ports](basalt-ports.md).
The audit below preserves the pre-implementation comparison.

Reviewed 2026-12-04 against zero `1cb72dc`. Fetching Basalt moved `origin/main`
from `368e620c09b328626211f55bedc9c1b0ab60d281` to
`3db02816c6ee9dabe6ce3cea2dab15481bfd0eb3`.
The fetched identity is recorded in `build/basalt-followup/`.
The local checkout remains at `368e620c`, clean. This audit reads pinned source
there and the fetched history; it does not run CUDA or alter Basalt's checkout.

This is a new comparison with our implementation, not evidence of an Arc gain.
The previous [source review](basalt-inkling-strategy.md), [MTP implementation
and measurements](mtp-adaptive.md) and [XMX tuning evidence](xmx-decode-tuning.md)
remain relevant. M1 XMX has not reached vector throughput.

## First experiment: more parallel M4/M8 MoE finish

[PR #972](https://github.com/jesdga95/basalt/pull/972), merged `a7c04048`, adds
one block per row/channel range for small windows with at least two rows. Its
one-row path deliberately stays unchanged. The reported cold NVFP4 chain at
four rows falls from 188.4 to 153.6 microseconds on RTX 5080, but that includes
a deeper Gate/Up pipeline: it is not an isolated finish gain or an Arc forecast.
The later session replay reports only 0.4% for the combined final variant.

zero already fuses expert reduction, convolution and residual, with a cached
history window in `shaders/fused_moe_output.comp`. However,
`INKLING_MOE_OUTPUT_TOKEN_TILE=32` means M4/M8 normally have a single Y job:
each channel's invocation walks the active rows serially. Compare token tiles
one, two and four for M4/M8, retaining tile 32 for large prefill and the existing
M1 fused Down path. More parallel jobs repeat old reductions/history reads, so
the change is a hypothesis, not a free win.

Tests first: independent CPU convolution/reduction reference, complete output
and ring state, active counts zero through width, wraparound, nonzero past,
changed-input replay, cancellation, guards and the unsafe-ring/cursor fallback.
Every output/state slot needs one writer; inter-job inputs must come from
immutable partials or disjoint old ring slots. Compare resources and isolated
finish time, then the entire same-width target verifier and draft-plus-verify
wall time. A fixed-width verifier win does not prove live MTP beats ordinary
decode or close the M1 XMX gap.

## Larger follow-up: Down completes the stateful tail

[PR #808](https://github.com/jesdga95/basalt/pull/808), merged `ec09211c`, uses
expert grouping and a completion ticket so the final Down block for a
segment/channel range runs its finish. The implementation is in
[expert_tile.cuh](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/kernels/cuda/expert_tile.cuh)
and [Inkling experts.cu](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/models/inkling2/kernels/experts.cu).
Sums remain stored values read in fixed order; only completion is atomic.

Our M1 path already owns all selected experts for eight output channels and
fuses the tail in `inkling_moe_down_decode`. M4/M8 gathered XMX Down still
publishes partials before a separate `fused_moe_output` dispatch. That is the
remaining port opportunity. It could remove a dispatch/dependency and reads,
but atomic/fence costs and limited completing workgroups may outweigh that.

A Vulkan implementation must prove workgroup publication before a device-scope
completion atomic, visibility of all producers at the elected consumer, and
propagation of that acquire to its consumer lanes. It must not spin for another
workgroup. Replay, partial expert groups, active-row tails, inline scalar repair
and convolution dependencies across all rows require explicit tests. Keep the
current two-dispatch path as the control. This is more invasive than the first
experiment and has not been implemented here.

## Overlap and controller work need graph evidence first

[PR #700](https://github.com/jesdga95/basalt/pull/700), merged `ff40302e`, bundles
multi-row router selection/planning, controller blending, a head-softcap
epilogue, asynchronous DSpark context commit, and exclusion of cold graph setup
from policy timings. Its reported single-stream 5%-6% gains belong to the bundle
on Blackwell, not to one portable edit.

In zero, head softcap is already inside `lm_head_q8*`/`q8_int8_head`; controller
blend/RMS is fused; attention projections share dispatches; draft taps are
existing buffer references rather than three feature-copy commands. These
parts cannot be counted again as missing gains.

Two details deserve a measured audit:

- `record_compact_gate` specializes M1 and the default prefill width, whereas
  M4 uses generic `fused_loop_norm`. A four-row variant may reuse compact
  gain/forget weights or share loads across rows. The arithmetic is already
  fused; the opportunity is traffic/layout rather than deleting an unfused blend.
- `record_context` registers the drafter cache update before the target head.
  Registration order does not prove serialization: `KernelBatch` schedules
  independent dispatches by dependency depth. Inspect actual command order,
  barriers and scratch aliases before proposing overlap. Vulkan CUDA-PDL
  equivalence is not assumed. Different queues on one UMA GPU can contend for
  the same bandwidth, so a separate stream/queue is not automatically faster.

## Keep or reject the other suggestions by scope

- The 24-pair deeper pipeline from #972 is for three-plus top-eight rows.
  zero already groups experts and has M2/M4/M8 gathered kernels. Profile actual
  group-size counts and their time before copying Basalt's cutoff. Pair count
  and rows per individual expert are distinct measurements.
- [PR #783](https://github.com/jesdga95/basalt/pull/783) improves register staging
  of deep INT8 attention windows, starting at 32,768 keys. It does not explain
  our short QA200 M1 gap. Revisit for a long-context campaign with a matching
  KV format and register/SLM evidence.
- [PR #779](https://github.com/jesdga95/basalt/pull/779) fills a next projection
  during CPU-expert waits under a cache-size screen. Our UMA execution has no
  corresponding established wait interval. Previous local Gate/Up preload
  and SG16 trials showed no material gain; do not promote another prefetch
  based on Basalt's result alone.
- [PR #973](https://github.com/jesdga95/basalt/pull/973) frees oversized DFlash
  conversion allocations, increasing resident expert copies. We have DSpark
  and a different memory layout; the reported 158.9 MiB is not our saving.
- PR #690 was closed **without merging**. Use merged #808 and current source
  as implementation evidence rather than treating #690's proposal as shipped.
- Basalt's Q8_1/BF16 activation choices and native Blackwell FP4 are different
  numerical/hardware contracts. Copying them wholesale would mix a precision
  change into a layout experiment. Our numerical and verified-output gates remain.

The next recommended test is the M4/M8 finish split, then its actual verifier
and live MTP cost. Neither these source findings nor the already implemented
#1013 policy prove a new local performance gain. No engine change or benchmark
was made in this audit. PR API snapshots and fetched/source identities are in
ignored `build/basalt-followup/`; primary links above preserve the source trail.
