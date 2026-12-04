# M1 Q8_0 head: address generation, pipelining and SLM reuse

No tested candidate establishes a production win. The original
`shaders/lm_head_q8_decode.comp` is retained unchanged, with the existing
25-GRF production resource gate. The maintained benchmark and numerical
regressions remain; rejected sources are archived rather than exposed through
new runtime flags. No new end-to-end gain is claimed.

## Fixed contract and tests first

The workload is the actual Arc 140T M1 head: K2304, padded N201024, visible
N200058, original Q8_0 payload and original FP16 K32 scales, FP32 activation
and accumulation, softcap, local argmax and final greedy merge. All arms use
1571 workgroups of 128 invocations, logical subgroup8 and 128 output rows/tile.
Weights and source activations are shared immutable buffers within each process.
No activation quantization, second expanded head or precision reduction is added.
The compiler is shaderc 2026.1-1 / glslang 16.1.0-1, targeting Vulkan 1.3 with
the repository's ordinary flags. The device driver is Mesa 26.3.1,
`driverVersion=109064193`.

Before the shader changes, `fused_head_test.cpp` was extended with sparse inputs
at K256 boundaries and first/last K16 panels, followed by changed/zero replays,
full and partial output tiles and capped/uncapped cases. These passed on the
original implementation. This is a performance refactor of correct behavior;
no functional red result is claimed. Existing independent raw-Q8/FP64 dots,
legacy projection comparison, softcap ties, NaN handling, visible vocabulary,
inactive rows and ID guards remain exercised.

`q8_head_tuning_bench` uses production `KernelBatch`, pipeline creation,
dispatch/submission, diagnostics and mapped readback. The head descriptor ABI
and greedy merge match `ModelGpu::lm_head_reference`. The two module paths are
explicit; actual module hashes, subgroup and resource diagnostics are recorded.
It checks captured-reference error, every output across arms, visible greedy
winner, output/partial/ID canaries and independent original-format FP64 spot dots
including the winner. The real inputs are captured contexts 200, 201 and 202
from QA200. Every qualified timing comparison produced zero differing FP32
outputs and unchanged greedy IDs, although byte identity is not a new general
production acceptance requirement.

## Measurement discipline

The initial runs coincided with user-reported YouTube playback. Those timing
results are excluded, preserved under `build/head-m1-tuning/{self.*,address/}`
and explicitly invalidated in `CONTENDED.txt`. Their compiler and correctness
observations are separate. A later one-call A/A after GPU availability failed
the predeclared spread gate and collected no candidate timing results.

The qualified campaign uses two seconds alternating warmup, 24 AB/BA pairs,
and four consecutive complete head+merge calls averaged per arm. Every individual
call is saved separately; no outliers are removed. A/A eligibility requires the
paired median inside [0.995,1.005] and observed quartiles inside [0.99,1.01].
The qualified four-call A/A had median 0.999721, Q1 0.996110, Q3 1.002662.

The later row-pair campaign's four-call A/A failed that same spread gate, so no
row-pair candidate was timed in it. A new protocol used sixteen calls per arm
without relaxing the thresholds. Its A/A had median 0.999651, Q1 0.998284,
Q3 1.000546. These are separate campaigns, not one pooled statistical sample.
All reported times exclude setup, weight preparation, profiling and CPU oracles.
There is no cache eviction. Both repository GPU locks and the same 180-second /
4-GiB available-memory guard serialize all GPU work. Quartiles describe observed
variation, not confidence intervals. Fixed performance selection remains Q3
of candidate/control <= 1/1.02; regressions require Q1 >= 1.02.

## Variants and results

[The small result CSV](experiments/q8-head-m1-results.csv) retains every qualified
native case and the Xe-Forge result, including times, paired ratios, quartiles,
context, call count, errors, IDs and resources. Values below are candidate/control
paired medians; below one favors the candidate.

| Variant | Context 200 | Context 201 | Context 202 | Context 200 repeat | Live GRF |
| --- | ---: | ---: | ---: | ---: | ---: |
| Address factoring, four-call arms | 0.999962 | 0.998573 | 0.999328 | 0.999910 | 24 |
| Conditional one-panel prefetch, four-call arms | 1.000629 | 1.000571 | 1.004542 | 1.000539 | 33 |
| Prefetch plus separate epilogue, four-call arms | 0.999397 | 0.985089 | 0.999558 | 1.000640 | 28 |
| Two vocabulary rows together, sixteen-call arms | 1.007537 | 1.009770 | 1.008392 | 1.010558 | 37 |

Every row is **INDISTINGUISHABLE** under the fixed gate. The isolated 1.49%
epilogue hint at context201 did not meet it or repeat at context200. The row-pair
point estimates are 0.75–1.06% slower, not wins. Arm medians and the median of
paired ratios need not yield the same ratio. No candidate advanced to an E2E
performance claim. The conditional prefetch and epilogue also exceed the existing
25-GRF production budget; it was not relaxed to admit them. The diagnostic harness
retains a separate <=48-GRF / zero-spill ceiling, matching the broader head tests.

A fully unrolled variant failed before dispatch in the first eligible small-head
case with 161 GRF, 35 spills and 74 fills. It received no timing verdict. This
is not a measured resource count for a full-vocabulary specialization.

## What the actual ISA changed

All native candidates below use 10368 SLM bytes and no spills/fills at the
full-vocabulary specialization. Static counts include the whole head shader,
not the separate greedy merge, and are not dynamic counts or measured cycles.

| Full-vocabulary variant | Static instructions | Static SENDs | Live GRF |
| --- | ---: | ---: | ---: |
| Original | 353 | 37 | 24 |
| Address factoring | 332 | 37 | 24 |
| Conditional prefetch | 383 | 39 | 33 |
| Separate epilogue | 455 | 43 | 28 |
| Two vocabulary rows | 431 | 41 | 37 |
| Two-step manual unroll, Xe-Forge trial | 536 | 49 | 35 |

Factoring the common SLM address removes instructions but not SENDs. The separate
epilogue removes the inner prefetch condition but duplicates the calculation
body in the final panel, increasing total code. Early SEND placement alone is
not evidence of successful pipelining. The [SWSB excerpt](experiments/lm-head-q8-epilogue-swsb.isa)
shows the future payload SEND tagged `$15` and future scale SEND `$12` before
the SLM reads; the `$15.dst` wait/copy nevertheless occurs **before the current
MAC chain**. The scale token is reused across iterations, so waits must be matched
to the corresponding issue/register, not counted from token names alone.

The row-pair shader computes r and r+8 together, keeping each row's original
K accumulation order and scales. Mesa common-subexpression elimination leaves
four SLM vector loads for a pair instead of four per single row. The same 128-row
tile needs half as many K loops, so logical activation SLM reads are halved.
Weight bytes are unchanged. Extra live state, different scheduling and data-port
behavior can offset that saving; the timing result alone cannot assign a cause.
It establishes no physical DRAM limit or measured SLM-bank conflict.

Experimental sources are maintained for reproduction:
[address](experiments/lm-head-q8-address.comp),
[conditional prefetch](experiments/lm-head-q8-prefetch.comp),
[epilogue](experiments/lm-head-q8-epilogue.comp),
[full unroll](experiments/lm-head-q8-unroll.comp),
[row pair](experiments/lm-head-q8-pair.comp),
[two-step unroll](experiments/lm-head-q8-unroll2.comp).
These source experiments assume the checked K2304/M1 contract, not arbitrary K.

## Xe-Forge and xpu-kernels

The requested skills were consulted: `xpu-kernels` for memory access, register
pressure, data reuse and stage ordering; `xe-forge` for native external
measurement, source-bound trial tracking and profiling. The xpu-kernels verified
hardware is Xe2/Battlemage B50. Its Triton descriptors, 256-GRF mode and BF16
conversion recipes were not assumed valid for Xe-LPG+ Vulkan. Its ten-trial
PyTorch/Triton workflow was not launched; this is the native external workflow.

Installed Xe-Forge is 0.4.0 at
`0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc`. It has no built-in GLSL generator.
`xe-forge-skill benchmark --external-benchmark` ran the frozen C++ harness on
Vulkan and bound outcomes to saved `.comp` source hashes in a trial tree.
The external path does not use the CLI's default Triton DSL selector. Actual
backend/device are explicit in `--device vulkan`, the workload name and native
diagnostics. The tool's generic `pytorch_file` / `triton_us` state-field labels
do not indicate execution of those backends.

Trial t0 measured identical control modules: paired median 0.998500, Q1 0.995013,
Q3 1.003201, passing the same A/A gate. Trial t1 manually unrolled two K steps
and kept the ninth panel as an epilogue, retaining accumulation order. The
fused-head tests and real captured numerical checks passed. Xe-Forge recorded:

```text
Correctness: PASSED
Performance: baseline_us=7141.87, kernel_us=7156.78, speedup=none
VERDICT: INDISTINGUISHABLE
Recorded t1 (measured)
```

Its paired median was 1.001287 (Q1 0.996928, Q3 1.005434). A tool-selected
parity trial is not a production winner; none was promoted. The tree measured
only context200, and this result is not a whole-model or corpus claim.

Unitrace's installed build traces Level Zero, not Vulkan compute dispatches;
no missing launch was reported as zero work. VTune 2026.7.0 was tried separately
with `gpu-hotspots`, LSC/SLM characterization and programming-API tracing disabled.
The first attempt requested multiple passes and stopped before running the
workload. The documented `-allow-multiple-runs` retry completed two fresh
control workloads with distinct output paths. Raw OA files were collected, but
the summary reported GPU Time 0.0%, XVE Count 0 and no compute-task attribution,
while the Vulkan harness executed and qualified its GPU outputs. Therefore no
per-head LSC/SLM/stall conclusion or GPU-idle claim follows. Profiler timings
were quarantined and did not enter trial selection. No system tracing settings,
permissions or frequency controls were changed.

## Reproduction and retained evidence

Build/test from the root, freeze the original control before changing shaders,
and use fresh output names. All GPU commands below need both repository locks
and `scripts/benchmark_gpu_guard.sh`; run profiler/ISA captures separately.

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
# Capture original FP32 inputs/logits through the maintained production runner:
./build/q8_head_capture "$MODEL" prompts/qa200.txt build/head-m1-tuning/head 3
# Compile both source snapshots into separate directories, keeping this basename
# so the production subgroup policy requests logical subgroup8:
mkdir -p build/head-m1-tuning/reproduce
"$GLSLC" --target-env=vulkan1.3 -Isrc -Ishaders \
  docs/experiments/lm-head-q8-epilogue.comp \
  -o build/head-m1-tuning/reproduce/lm_head_q8_decode.spv
./build/q8_head_tuning_bench "$MODEL" build/head-m1-tuning/head-step0.bin \
  lm_head_q8_decode head-m1-tuning/reproduce/lm_head_q8_decode \
  build/head-m1-tuning/new-result.csv 16
```

The default arm call count is four; explicit 16 selects the later protocol.
CSV records per-pair arm means; companion `.calls` records every individual
GPU/wall observation. `--inspect` instead performs qualification/resources with
no timing verdict. It can be combined with `INTEL_DEBUG=cs
MESA_SHADER_CACHE_DISABLE=true` for a separate ISA run.

The native benchmark can also be the literal command passed to Xe-Forge's
`--external-benchmark`. Freeze the host binary and compile the tool-saved trial
source; preserve source/SPIR-V/binary hashes. `--kernel-name`, `--trial-id` and
`--trials-dir` bind the actual tool result, whereas `trial result` typed by hand
does not substitute for measured evidence. Raw samples, per-process guards,
launchers, hashes and the source-bound trial tree remain ignored under
`build/head-m1-tuning/`; the small result CSV, sources and SWSB excerpt above
preserve the reviewable conclusions without requiring those ignored files.

The retained production resource gate and all 172 registered root tests were
checked: 171 passed, runtime validation skipped (final CTest: 65.73 seconds).
New numerical cases are routine
tests without warmups, timing loops or cache eviction. The benchmark is manual
and not registered in CTest. No production shader or dispatch was changed.
