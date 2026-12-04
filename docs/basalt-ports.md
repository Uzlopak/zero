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

The Down/finish fusion and M4 controller specialization remain separate work
packages; their tests, resource results and production measurements follow here
when implemented. The finish result does not qualify either of those changes.
