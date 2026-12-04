# Implementing the Basalt follow-up on Arc 140T

This continues the [source audit](basalt-followup.md). The baseline is the
tested MTP-default configuration from `bb2843e`: adaptive/Q2 drafting, two
drafts/M4 and the guarded batched Q8 head. Native CUDA mechanisms and reported
Blackwell speedups are not treated as Arc results.

## Parallel M4/M8 MoE finish

Implemented and enabled automatically: M4 finishes two tokens per channel job;
M8 finishes four. Large prefill retains 32, M1 retains its fused Down owner.
`SPEC_ID_WEIGHT_FORMAT` carries the token tile using macros shared with the host
in `specialization_ids.hpp`. Zero retains the old 32-token specialization, and
the legacy-arithmetic bit remains independent. There is no opt-in runtime flag.

Tests preceded the implementation (missing shared-ABI macro red build).
The independent CPU oracle and original GPU arithmetic cover tile sizes
1/2/4/32, every active count for M4/M8, output/partial/history guards, changed
inputs, cancellation, ring wrap, small-ring fallback and cursor wrap. Compiler
gates require subgroup eight, at most 64 registers and zero spills/fills.
The selected variants report 25 registers, zero SLM and zero spills/fills.

`moe_output_bench` uses the production shader and KernelBatch recording,
submission and mapped readback. It checks all outputs and history against a
scalar CPU convolution before timing. Each sample contains 48 dependent
dispatches, with five warmup rounds and 24 balanced forward/reverse rounds.
Inputs and history positions are fixed. These are warm operator times, including
the serial dispatch dependencies, not full-model throughput or cold weights.

| Width | Selected token tile | Median us, old → selected | Median paired latency ratio | Observed ratio Q1–Q3 |
| --- | ---: | --- | ---: | --- |
| M4 | 2 | 14.1862 → 13.4809 | 0.951830 | 0.948969–0.977457 |
| M8 | 4 | 12.7680 → 10.9299 | 0.856701 | 0.853824–0.893011 |

One-token jobs were rejected: ratios 1.20880 at M4 and 1.15871 at M8. More
workgroups are not automatically faster; duplicated reductions/history reads
and scheduling still cost time. The quartiles are observed paired variation,
not statistical confidence intervals.

The complete MTP comparison freezes executables/shaders and QA200 and runs
control/candidate/candidate/control, 64 greedy output tokens, no profiler,
with identical two-draft/M4 settings:

| Arm | First process, tok/s | Second process, tok/s |
| --- | ---: | ---: |
| Original finish | 13.093 | 12.980 |
| Selected M4/M8 finish | 13.136 | 13.118 |

All 64 IDs agree in all four processes. The mean throughput difference is
approximately +0.7%, a small pilot observation, not a statistically established
E2E gain. There is no observed regression in this pilot. The improvement is
enabled for its paired operator benefit; the original complete-model 10% goal
is not achieved by this result.

Separate `model_fusion_bench` runs exercise complete M4 verification and M8
prefill using their real production graph. The first pair was nonstationary:
even unchanged M1 time moved from 83.05 to 73.45 ms, so the apparent large total
verifier gain is not attributed to this patch. The warm paired operator screen
and unprofiled MTP comparison above are the selection evidence. Profile and
throughput boundaries remain separate.

Configure/build and CTest pass: 164 pass, one unavailable runtime-validation
skip, 165 registered, 62.30 seconds. Raw evidence is ignored under
`build/basalt-ports/`: frozen `control/`, `finish-operator.log` with every paired
sample, `finish-selected/` with immutable launcher, provenance, outputs/IDs and
six successful memory guards (including separate profiles), and
`finish-selected-{configure,build,ctest}.log`. The earlier one-token pilot stays
under `finish-perf/` and is not the selected version.

Reproduce the isolated screen after the root gates:

```sh
flock /tmp/zero-gpu-benchmark.lock \
  flock /tmp/zero-arc140t-gpu-"$UID".lock \
  bash scripts/benchmark_gpu_guard.sh finish build/finish.log ./build/moe_output_bench
```

## Compact M4 QKV controller

Implemented and enabled automatically for the existing eligible H2304/R64
three-branch controller. It reuses the tested two-token `loop_gate_prefill`
kernel at M4: two token pairs per branch share exact packed BF16 gain/forget
coefficients. The shader still produces FP32 results with the original reduction
and weighted-RMS order. Arbitrary F32 coefficients, unsupported capabilities,
other dimensions and the single-branch M4 controller retain their prior path.
No runtime opt-in is required. The rank projection stays unchanged.

The first wider trial also tiled the M4 rank projection and single-branch gate.
Those changes were removed: separate profiles showed their costs increase,
while QKV gate time decreased. Its raw evidence is under the historical launcher
directory `build/basalt-ports/controller-controller-perf/` (the doubled name is
literal). It is not the selected variant.

The selection test first failed on the old dispatch. Independent CPU and original
GPU reference comparisons now include exact compact M4 QKV, changed branch
weights and the nonrepresentable-coefficient fallback. Geometry checks require
two workgroups per branch, 512 threads, logical subgroup eight, 18,560 bytes SLM,
at most 48 registers and zero spills/fills. Configure/build and all 165 registered
CTest gates pass (164 passes, one runtime-validation skip, 63.19 seconds).

Separate instrumented full-model runs, eight samples each, show aggregate M4
QKV gate time across 24 calls changing from 2.255286 to 1.608789 ms. M4 whole
verification changes from 154.801266 to 154.221923 ms; unchanged M1 changes from
68.675435 to 68.623306 ms. These are profiles with the `model_fusion_bench` raw
eight-token prefix, not live MTP throughput. They support localizing the change
to the QKV controller, not attributing the entire model time to that kernel.

A separate frozen QA200/64-token live MTP ABBA comparison uses the same settings
as the finish experiment, with the selected finish present in both arms:

| Arm | First process, tok/s | Second process, tok/s |
| --- | ---: | ---: |
| Original M4 QKV gate | 13.045 | 13.151 |
| Compact M4 QKV gate | 13.194 | 13.214 |

All 64 IDs agree across all four processes; the launcher and all six guarded
processes, including the separate profiles, exit zero. The mean throughput
difference is approximately +0.8%, still a small pilot rather than a statistical
E2E acceptance claim. Source tests and phase evidence support enabling this
specific specialization; the rejected rank/single-branch changes are not enabled.
Raw evidence is in `build/basalt-ports/controller-selected/`, with final gate
logs `controller-selected-{configure,build,ctest}.log` in its parent directory.

## Down/finish fusion: implemented, slower, default off

The candidate is implemented for eligible nongathered NVFP4 M4/M8 XMX windows.
`ZERO_MOE_WINDOW_FINISH=1` selects it for comparison; unset/zero retains the
faster separate finish. Invalid settings fail explicitly. This is a negative
experiment, not a gain hidden behind an opt-in. The two positive specializations
above remain automatic. M1, Q8 experts, large/gathered prefill and unsupported
epilogues keep their existing paths.

The existing compact dispatch resets one completion ticket per 64 channels.
An XMX producer contributes eight completion units per valid route; each FP32
repair producer contributes one per eight-channel tile. The terminal positive
arrival owns all 64 channels for every active token. Zero-work producers cannot
elect a second consumer. Routing-order sums remain stored FP32 values; no float
atomics or cross-workgroup polling are used. The tail reads old history before
appending current values and handles cursor wrap. Eligible ticket storage is
144 bytes per H2304 scratch, allocated only when the experiment is requested.

Device-scope release/acquire publication covers the Partials SSBO and the
completion atomic. The post-election workgroup barrier propagates the acquire
to consumer lanes. Non-private accesses preserve inter-invocation ordering;
explicit barriers provide availability/visibility. This follows the
[Khronos memory-scope specification](https://github.com/KhronosGroup/GLSL/blob/main/extensions/khr/GL_KHR_memory_scope_semantics.txt),
also consulted through Vulkan Docs MCP. Arithmetic/error handling is unchanged.

Independent tests use top-eight routing from 128 experts, FP64 dots on original
NVFP4 rows, CPU sigmoid/selection/convolution, all M4/M8 active counts, shared
and distinct expert groups, short jobs, input and handoff repair, changed-input
replay, inactive outputs, state/guard preservation and cursor wrap. Selection
tests cover default-off, explicit one/zero and invalid flags. A SPIR-V test
checks both compiled producers' handoff loads/stores are non-private. This
structural check supplements numerical checks; numerical agreement alone cannot
prove synchronization. The initial fixture incorrectly used the M1-only routing
interface; it was corrected to exercise real multi-row routing before the
missing-shader red screen and subsequent green implementation.

| H2304/K1152 shader, M4 and M8 | Registers | SLM bytes | Spills / fills |
| --- | ---: | ---: | --- |
| XMX Down plus finish | 54 | 4 | Zero |
| FP32 repair plus finish | 25 | 260 | Zero |

The first fusion saves 44 finish dispatches in M4, but the separate profiles
show Down+finish costs increase. Frozen QA200/64-token ABBA wall times are:

| Version | Control tok/s | Candidate tok/s | Meaning |
| --- | --- | --- | --- |
| Initial terminal atomic reloads | 13.262 / 13.240 | 12.974 / 13.033 | Approximately 1.9% slower by means |
| Acquire propagated by WG barrier | 12.970 / 12.600 | 12.905 / 12.812 | Large process drift; no gain established |
| Explicit nonprivate handoff/history | 13.015 / 12.645 | 12.815 / 12.784 | No win; separate profiles also regress |

For the last trial, instrumented M4 whole verification changes from 154.293121
to 157.594912 ms, and M8 from 239.386407 to 259.698952 ms. Unchanged M1 is
68.584888 versus 68.713807 ms in those profile processes. These timings are
separate from live MTP. Reducing dispatch count did not offset the publication,
finish and changed kernel resource costs. Occupancy was not measured, so the
register count alone is not claimed to explain the regression.

Every four-process greedy comparison preserves all 64 target IDs. Evidence,
frozen binaries/shaders, launchers and guard records are in `window-perf/`,
`window-barrier/` and `window-nonprivate/` under `build/basalt-ports/`. The
default-off selector was then regression-tested: configure/build and CTest pass,
166 passes and one unavailable runtime-validation skip, 167 registered, 63.54
seconds. Final logs are `window-final-default-{configure,build,ctest}.log`.
No complete-model 10% gain or MTP advantage over ordinary decode is established.
