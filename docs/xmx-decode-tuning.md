# Further XMX decode tuning

The remaining gap is not closed. In particular, a 2–3% operator gap must not
be presented as the remaining complete-model gap.

## Numerical experiments

The fixed finite maximum absolute handoff error remains `2e-5`. The new
coefficient test selects every K position with a one-hot matrix and executes
real FP16 DPAS, covering 131,072 coefficient/scale combinations. Moving K16
scaling after DPAS with the original tiny FP16 embedding fails 16,192 values.
A normal-valued embedding (`E2M1 * 2^-10`) reconstructs every numeric value
exactly, but does not establish a performance win. This mode remains in the
coefficient diagnostic, not the production operand construction.

Dropping the third activation plane passes the seven-input GPU screen,
including eightfold activation amplification, but does not establish a speedup.
Production therefore retains the three-plane representation. The independent
CPU oracle, complete handoff comparison, replay tests and guard checks remain.

## Production and harness checks

The original synthetic fixture has eight experts in CPU-visible coherent
storage. The production path has 128 experts and can use GPU-local allocations
prepared by `WeightRepack`. The benchmark now supports `--experts 128` and
`--device-local`, using that same production repacker outside the timer.
Eight selected experts span IDs 7 through 126. A separate GPU correctness case
checks this sparse expert selection against the independent CPU reference.

With K16/WG128, one bank, 24 AB/BA rounds and sixteen submissions per arm,
the following runs include route selection in both arms. The candidate fuses
three-plane packing into top-8 selection and includes conditional fallback.
Initialization, weight preparation and two seconds of warmup are excluded.

| Weight storage | Experts in bank | Vector median, us | XMX median, us | Median paired XMX/vector |
| --- | ---: | ---: | ---: | ---: |
| CPU-visible | 8 | 406.97 | 425.69 | 1.0333 |
| CPU-visible | 128 | 397.76 | 407.13 | 1.0214 |
| GPU-local | 128 | 362.24 | 375.63 | 1.0346 |

These are individual diagnostic processes, not the RFC's process-level
confirmation protocol. Neither expert spacing nor allocation type alone
explains the larger production regression.

The direct fusion comparison keeps both arms on the same K16/WG128 XMX kernel,
with 128 GPU-local experts, 32 AB/BA rounds and 32 submissions per arm.
Separate route selection and packing take 361.04 us; fused route/pack takes
372.46 us. The paired ratio is 1.0323, Q1–Q3 1.0304–1.0359. All handoff values
match exactly. Fewer dispatches are therefore not sufficient evidence of a win.
The fusion is disabled by default; `ZERO_MOE_DECODE_XMX_ROUTE_PACK=1` enables
this explicit experiment. Other values than `0` and `1` return checked errors.

The fused producer uses subgroup 8, 23 reported GRFs, 1,088 bytes SLM and no
spills/fills. It reuses the sort's workgroup barrier to acquire subgroup flags.
KernelBatch then publishes activation planes, validity and indirect fallback
arguments to their consumers. Vulkan Docs MCP confirms that indirect argument
reads require `VK_ACCESS_2_INDIRECT_COMMAND_READ_BIT` at
`VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT`; the existing batch recorder supplies
that dependency. The production test covers valid input, rejected packing,
then valid input again, with identical routes and intact output guards.

## Complete decode

A frozen production binary and shaders run QA200 with greedy output, no
speculation, 64 generated tokens and 63 timed decode steps. The balanced
vector/K16/K16/vector pilot with route/pack fusion reports:

| Run | Tokens/s |
| --- | ---: |
| Vector | 14.267 |
| K16/WG128, fused | 13.283 |
| K16/WG128, fused | 13.416 |
| Vector | 14.476 |

All 64 token IDs agree. A separate geometry pilot on the same snapshot reports
13.545 tokens/s for K4/WG128, 13.700 for K8/WG128, 13.665 for K8/WG64 and
14.612 for its final vector anchor. These are selection pilots, not confidence
intervals or full-corpus quality acceptance.

Separate instrumented production Mermaid captures use the same pending token
at context 200, two excluded warmups and six samples. Vector GPU-pass median is
70.261 ms; fused K16/WG128 is 76.249 ms. Block 0 Gate/Up mean is 341.944 us
for vector and 444.748 us for XMX. Across the graph, XMX runs 44 projections
and the four Q8 projections retain their existing vector path. The candidate
has 688 dispatches versus 644 for vector; its fused producer replaces the
separate activation pack. Compiler diagnostics show zero spills/fills.
These instrumented timings do not replace the unprofiled process measurements.

A fresh balanced vector/K8/K8/vector block disables route/pack fusion. It uses
prefill batch 64 to reduce memory pressure; all arms use that same prefill
setting, and prefill remains outside decode timing. Results are 14.676,
13.677, 13.656 and 14.593 tokens/s. All four processes finish successfully,
every 64-ID trace agrees, and minimum available memory stays above 6.02 GB.
The candidate therefore remains about 6.6% lower in throughput in this pilot.
An earlier batch-256 block was stopped by the 4-GiB guard while loading its
first candidate. That incomplete block has no usable candidate comparison.

Four rotating GPU-local eight-expert banks (about 96 MB aggregate weights),
K8/WG128 and fused route/pack also remain slower than vector in the operator
harness: 361.90 versus 378.36 us, paired ratio 1.0436. Rotating allocations
is a workload variant, not proof that every access reaches DRAM. The mismatch
between synthetic operator and production kernel timing is still unresolved;
real weights, activations and surrounding graph execution remain relevant
differences. Synthetic operator results alone cannot qualify this change.

The configure/build/CTest gates after the real-weight loader report 138 passes
and one skip out of 139 tests. New coverage includes the fused producer, explicit experimental
selection, the default path retaining separate packing, sparse experts in both
allocation types, invalid settings and incomplete K chains. No default-path
speedup or RFC performance acceptance is claimed.

## First real-weight operator comparison

The operator harness now also accepts `--gguf FILE --layer 0 --experts 128`.
It borrows the original NVFP4 Gate/Up bytes, all 128 outer expert scales and
the production SiTU parameters from the checkpoint. A test-first loader checks
the tensor types, shapes, bounds and finite scales, and rejects a Q8 layer or
a missing layer. The production GPU repacker still prepares GPU-local weights.

For layer 0, K8/WG128, no route/pack fusion, 24 AB/BA rounds and sixteen
submissions per arm, vector takes 376.22 us and complete XMX takes 396.39 us.
The paired ratio is 1.0491 (Q1–Q3 1.0329–1.0663); all 9,216 handoff values
pass the unchanged bound, with maximum difference 6.70552e-7 against vector.
This timing scope excludes routing in both arms and includes the candidate's
separate activation pack and conditional fallback. It must not be mixed with
the route-inclusive table above.

Activations and the eight selected expert IDs are still controlled synthetic
fixtures. This is a real-weight operator test, not a replay of a captured
production token. The next comparison closes that input-fidelity gap for selected
production positions; complete-model results remain authoritative.

## Captured production activation and routing replay

`xmx_decode_capture` records the retained normalized FFN row and exact Top-8
IDs/weights from an opt-in diagnostic production graph. The existing GPU
regression proves retaining that row does not change model logits, checks
logical-to-physical layer mapping and rejects stale captures after reset.
Capture files preserve FP32 bits and carry position, token and layer metadata.
An FNV-1a identity binds each replay to original Gate/Up bytes, outer scales and
SiTU/route parameters; it is a reproducibility check, not a cryptographic digest.
Binary/shader provenance is separately recorded with SHA-256.

Test-first replay coverage rejected an unbound identity and then reproduced
silent replacement of captured activations by the old synthetic fixture. The
fixed harness validates identity/shape/layer, finite values and unique in-range
Top-8 IDs before construction, uploads the supplied input/routes unchanged and
checks both GPU arms against an independent double-precision decoder at selected
output rows. Output guards and all 9216 control/candidate values are checked.
Synthetic routing logits, explicit synthetic fallback and multiple rotating
banks are incompatible with `--capture` and rejected. The complete configured
Gate/Up operator is timed, including candidate packing and conditional fallback;
router projection/selection and model capture are outside both arms.

The first recorded production corpus uses the exact QA200 prompt (200 tokens),
ordinary vector decode, packed prefill 64 and contexts 200, 201 and 202. Logical
layers 0 and 18 map to NVFP4 weight layers 0 and 6. All 128 expert matrices are
resident in GPU-local production layout; eight actual selected experts are
evaluated per case. K8/WG128, 24 AB/BA rounds, sixteen submissions per arm:

| Logical layer | Context | Vector us | XMX us | Median paired XMX/vector |
| --- | ---: | ---: | ---: | ---: |
| 0 | 200 | 353.035 | 369.557 | 1.04547 |
| 0 | 201 | 353.558 | 371.507 | 1.04432 |
| 0 | 202 | 353.599 | 370.244 | 1.04701 |
| 18 | 200 | 351.805 | 369.204 | 1.04941 |
| 18 | 201 | 356.509 | 372.747 | 1.04517 |
| 18 | 202 | 350.793 | 370.101 | 1.05177 |

All six cases pass the unchanged `2e-5` handoff bound. Maximum observed
control/candidate difference is 6.4373e-6, and every capture executes XMX rather
than the complementary fallback. The prior 4–5% operator regression therefore
persists on these captured production rows. Replaying a row in isolation still
does not recreate surrounding graph cache state, establish performance across
all model layers or qualify a default dispatch. These are diagnostic results,
not process-level confidence intervals.

Raw captures, frozen executables/shaders, fingerprints and per-round CSVs are
retained locally under `build/rfc-xmx-last10/captured-production/`. The maintained
code can recreate them with unused output paths, under the usual GPU locks and
guard:

```sh
ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 \
  ./build/xmx_decode_capture /path/to/model.gguf prompts/qa200.txt build/qa200-l0 0 3
./build/xmx_decode_bench --gguf /path/to/model.gguf --layer 0 \
  --capture build/qa200-l0-step0.bin --experts 128 --device-local \
  --splits 8 --workgroup 128 --rounds 24 --samples 16 --csv build/replay.csv
```

Capture is diagnostic and excluded from performance acceptance. After this
addition, configure/build pass and CTest reports 147 passes and one
runtime-validation skip out of 148 tests.

## Rejected contiguous K-slice/header-cache trial

One subsequent hypothesis assigned each subgroup a contiguous K slice and kept
its original K64 scale header until the next block boundary. This reduces header
reloads across K16 steps but introduces a boundary condition inside the loop and
changes the partial-sum grouping. All 148 tests passed (one runtime skip), with
the same error/resource ceilings and zero spills/fills. The coefficient diagnostic
needed separate helper names for its two included precision variants; its first
build failure was corrected before measurement.

On the captured rows, K8/WG128 remained slower: median paired ratios to vector
were 1.053–1.150. K4/WG128 regressed to 1.334–1.351 in the two sampled cases.
K16/WG128 looked more promising in isolation: 1.02191 and 1.02756 for layers
0/18 at context 200, compared with fresh original-K16 ratios 1.03740/1.03484.
Those measurements were diagnostic and did not justify promotion.

A full-production pilot then compared vector, original K8 and contiguous K16
using exactly the same host executable, frozen per-version shaders, no capture
instrumentation, no profiling, greedy QA200/64 output tokens, packed prefill 64,
WG128 and route/pack disabled. The six-process order was vector, original,
trial, trial, original, vector:

| Mode | First tokens/s | Second tokens/s | Mean tokens/s |
| --- | ---: | ---: | ---: |
| Vector | 14.527 | 14.551 | 14.539 |
| Original K8 | 13.622 | 13.536 | 13.579 |
| Contiguous/header-cache K16 | 13.678 | 13.577 | 13.628 |

The observed difference between XMX versions is approximately 0.36%, within
the spread of this pilot. The trial remains approximately 6.27% below vector;
the original is 6.60% below. Every 64-token ID trace agrees. All six processes
complete normally with minimum available system memory above 5.96 GB.
This compares the best proposed kernel/configuration combination with the
previous production candidate; it does not isolate a same-K kernel change at
model level or establish a statistically significant improvement.

The kernel change was rejected and original shader sources restored. Frozen
trial shaders, source snapshots, per-round operator measurements and the
production CSV remain under `build/rfc-xmx-last10/captured-production/`.
The production replay tools and their regression tests are retained. The goal
of closing the XMX-to-vector decode gap remains unmet; isolated operator
improvements continue to require complete-graph confirmation.

## Matching the profiling prelude to production decode

Decode profiling previously rejected `--prefill-batch`, so its context always
used the ordinary eight-row prelude while the production throughput comparison
used packed prefill 64. A regression first reproduced that rejection. Decode
profiles now accept an explicit packed prelude, and their workload identity and
timing-scope metadata record it. Existing exports without the option retain the
ordinary prelude. `export_mermaid.sh` forwards the option. The prelude remains
outside the measured decode interval.

Fresh profiles on driver version 109064193 use QA200, context 200, pending token
74855, packed prefill 64, K8/WG128 and no route/pack fusion. Timestamp-only
captures use queue family 1, two excluded warmups and four independent fixed
context samples. Both main recorded graphs contain the selected production
path: vector has 644 dispatches; XMX has 44 matrix dispatches plus their separate
pack/fallback work. These are instrumented diagnostic measurements:

| Work per decode submission | Vector ms | XMX ms |
| --- | ---: | ---: |
| Whole GPU pass, mean | 69.854 | 75.873 |
| All Gate/Up kernels, including four Q8 layers | 17.622 | 22.403 |
| Additional M1 activation packing | 0 | 0.290 |
| Additional conditional fallback dispatches, empty grids | 0 | 0.073 |

Approximately 5.144 ms of the 6.019 ms increase is localized to these Gate/Up
stages in this instrumented run. This is not a claim that profiling overhead
is absent. The block-0 kernel measures 339.831 us for vector and 415.260 us for
XMX, with compiler-reported register counts 20/34 and zero spills/fills.
Register counts do not measure runtime occupancy.

Hardware-counter captures are separate runs on queue family 0 with two fixed
context samples, because this device exposes the selected performance queries
on that queue. Their absolute timings must not be mixed with queue-1 timestamp
results. The block-0 API-reported byte means are:

| Vulkan counter | Vector | XMX |
| --- | ---: | ---: |
| GPU Memory Byte Read | 5981824 | 5987360 |
| L3 Byte Read | 24068576 | 24160064 |
| Load Store Cache Byte Read | 23953536 | 29275648 |

Thus reported external reads are nearly equal, while reported load-store-cache
reads are approximately 22% higher for XMX. A separate captured-operator run
shows the same pattern (about 21.5% higher load-store-cache reads). This supports
investigating the kernel's internal work and access pattern; it does not prove
a particular stall source or calibrated DRAM bandwidth. Keep API values native:
the prior calibration in `scripts/mermaid_oa_usage.md` names a different driver
version and must not silently be applied here.

`xmx_decode_profile` now accepts `--gguf FILE --capture ROW` and uses the same
GPU-local production repacker and replay validation as the timing harness.
It checks numerical qualification before collecting samples. Its warm phase now
matches the benchmark's two-second alternating warm phase, rather than only
eight short submissions. The initial counter-volume observations above precede
that warm-phase correction and are not an acceptance timing result. Queue,
dispatch resources, captured position and numerical error are logged explicitly.
Raw graph/counter/ISA captures are under `build/rfc-xmx-last10/context-profile/`.

Two further source trials were rejected, leaving the original production shader:

- Omitting initialization of unused matrix rows removed five instructions from
  the target ISA (308 to 303; one loop, zero spills/fills) but did not improve
  the six captured replay cases. Ratios remained approximately 1.043–1.057.
- Twofold strip mining exposed consecutive K iterations to the scheduler while
  retaining accumulation order. All tests passed, but two captured cases still
  measured ratios 1.04690/1.05270. The ISA grew to 452 instructions and two DPAS
  instructions per loop body; no production promotion was justified.

The inactive-row experiment added a retained independent GPU regression: three
observed rows are compared with a direct CPU K32 product while other rows are
unspecified, positive, negative, infinity or NaN. It pins the probe's logical
subgroup to eight and checks guards. This verifies the target's row mapping;
the source argument relies on per-component undefined-value semantics and
independent matrix rows in the
[SPIR-V specification](https://registry.khronos.org/SPIR-V/specs/unified1/SPIRV.html#_validity_and_defined_behavior)
and [cooperative matrix specification](https://github.khronos.org/SPIRV-Registry/extensions/KHR/SPV_KHR_cooperative_matrix.html).
The production shader still initializes all rows. Trial sources, shaders, ISA
and raw results remain under `inactive-row-trial/` and `unroll2-trial/` in
`build/rfc-xmx-last10/`.

After restoring the original production shader, configure/build and all final
gates pass: 148 tests passed and one runtime-validation test skipped out of
149. The packed-prelude profiling option, captured profiling support and
inactive-row regression are retained; neither rejected kernel trial is enabled.

## Additional profiling reproduction

Under the usual GPU locks and guard, with separate destinations:

```sh
ZERO_MOE_DECODE_XMX=8 ZERO_MOE_DECODE_XMX_WG=128 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 \
  ./build/zero --gguf /path/to/model.gguf --dump-mermaid build/decode-xmx.mmd \
  --mermaid-profile decode --prompt-file prompts/qa200.txt --prefill-batch 64 \
  --mermaid-samples 4 --mermaid-warmup 2
./build/xmx_decode_profile --counters 8 128 --gguf /path/to/model.gguf \
  --capture build/qa200-l0-step0.bin
```

## Kernel-test and timing reproduction

After the standard configure/build gates, numerical checks include:

```sh
./build/xmx_decode_coeff_test
./build/xmx_decode_route_pack_test
./build/xmx_decode_gpu_test 16 128 1 sparse-local
./build/model_moe_xmx_decode_test --sparse
./build/model_moe_xmx_decode_test --route-pack
```

Serialize GPU work with both repository locks and the maintained memory/time
guard. The representative operator comparison is:

```sh
flock /tmp/zero-gpu-benchmark.lock \
  flock /tmp/zero-arc140t-gpu-"$UID".lock \
  bash scripts/benchmark_gpu_guard.sh xmx-local build/xmx-local.log \
  ./build/xmx_decode_bench --experts 128 --device-local --route-pack \
    --splits 16 --workgroup 128 --rounds 24 --samples 16 --csv build/xmx-local.csv
```

Add `--control-workgroup 128 --rounds 32 --samples 32` to isolate fusion against
the same XMX kernel instead of vector. Raw local trial logs and CSVs are under
`build/rfc-xmx-last10/`; these ignored artifacts are not clean-checkout
dependencies. The maintained sources and commands above recreate the tests.

For the real-weight run, omit `--route-pack`, use `--splits 8`, and add
`--gguf /path/to/Inkling-2-Mini-UD-Q4_K_XL.gguf --layer 0 --experts 128
--device-local`. The input row and expert selection remain synthetic as
described above. `./build/xmx_decode_real_weights_test` verifies the loader.
