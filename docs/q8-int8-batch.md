# Q8_0 INT8 XMX for batched head projection

Status: enabled by default for eligible four/eight-row Q8_0 target heads when
MTP is requested. `ZERO_Q8_HEAD_INT8=0` retains the reference;
`ZERO_Q8_HEAD_INT8=1` also enables it outside MTP. Without MTP, unset retains
the existing implementation. M1 remains vector under this flag; the independent
`ZERO_MOE_DECODE_XMX` setting controls the earlier MoE candidate.

The original complete-model 10% objective is not established by the head-only
results below. MTP drafts still use serial M1 heads because of their Markov
dependency. The new path targets batched target verification, not those serial
draft-head calls.

## Computation and eligibility

The existing production `lm_head_q8_staged` already loads each four-column
weight tile into SLM once per workgroup and reuses it across active token rows.
This proposal adds integer matrix arithmetic rather than claiming that
cross-token weight reuse was absent.

Each token's K32 activation group is split into three signed INT8 residual
planes with an independent power-of-two scale. Two tokens occupy matrix rows
0..2 and 4..6 of an 8x32 A operand; rows 3/7 are explicitly zero. One INT8
8x8x32 cooperative multiply produces INT32 dots for both tokens. B stays in
registers across the two/four token-pair multiplies. Original Q8_0 FP16 scales
are applied per K32 before FP32 accumulation and plane reconstruction.

The production selector requires rows equal to graph width, width 4 or 8,
Q8_0 with checked finite immutable source scales, K2304, N divisible by eight,
the existing staged-head shape eligibility,
the queried signed INT8 matrix capability and the checked ANV subgroup-8
fragment layout. It uses K8/WG128. Neither logical subgroup 8 nor this dispatch
is forced on unrelated kernels or modes.

The production path reads the original split Q8 payload/scales. It does not
allocate a second 492 MB packed vocabulary head. The optional packed diagnostic
variant uses the existing lossless N8/K64 repacker, but is not required for
the production graph.

## GPU preparation, fallback and output contract

One 128-thread workgroup prepares the activation coefficients and per-token
K32 scales on GPU. It uses nearest-even rounding and the same [-80,80] base
exponent domain as the CPU numerical prototype. It ignores inactive token rows
and explicitly clears their packed coefficients/scales. Nonfinite active
inputs or unsupported exponents reject the entire batch.

A shared rejection flag is initialized on every replay. Workgroup barriers
order its reset and subgroup updates before publishing two step headers:
one enables INT8 and the other enables the unchanged reference, exclusively.
Device barriers publish coefficients, scales and headers to their consumers.
An invalid replay can therefore fall back and a later valid replay can be
admitted again without rebuilding the graph.

The recorded graph contains GPU preparation, guarded reference head, INT8 head
and, when requested, the maintained greedy partial reduction. The two heads
write the same logits buffer and receive complementary active-row counts.
The existing greedy merge ABI, tie/NaN handling and visible-vocabulary boundary
are retained. Inactive logit and ID rows remain untouched. Sampling can still
read all active visible logits.

## Tests and numerical screen

Colocated tests were written first. The batch test initially failed to build
because its API did not exist. The production integration test then failed
because the production graph did not select preparation/INT8/fallback.

The passing tests cover:

- Independent scalar Q8 decode plus FP64 dots and softcap at M4/M8, distinct
  per-token scales, signed coefficients, negative weight scales, multiple K
  partitions, both layouts, output tails, guards and inactive-row replays.
- GPU activation preparation versus the independent CPU splitter, including
  nearest-even ties, zero blocks, NaN, large/tiny exponent rejection, invalid
  values in inactive rows and recovery after rejection.
- Actual `ModelGpu::lm_head` selection, existing greedy partial/merge consumers,
  numerical error at most 2e-5, exact reference bits on rejected inputs and
  preservation of inactive outputs/IDs. The same test also runs deferred
  allocation and compact transient aliasing, as used by the model graph.

The root configure/build/CTest gates passed with 158 tests and one skipped
runtime-validation test, 159 registered in total. Logs are retained under
`build/routing-correctness/q8-production-bench-{configure,build,ctest}.log`.

Real-weight head diagnostics assemble rows from the exact M1 head captures at
contexts 200/201/202. Repeated rows fill M4/M8. This establishes mathematical
head correctness on real activations, not an actual MTP verification trajectory.
The production staged head differs from captured M1 logits by at most
7.62939e-6; three-plane candidates differ from the staged head by at most
1.62125e-5 for K4/K8/K16 and 1.81198e-5 for K1. All greedy winners agree.
These observations do not guarantee that every future input meets the bound.

## Unprofiled operator measurements

Arc 140T, Mesa 26.3.1, driverVersion 109064193; K2304, padded N201024, visible
N200058. Every process uses the same original Q8 bytes, assembled input rows,
two-second alternating warm phase and 24 AB/BA timing pairs. Device timestamps
and host completion samples are stored separately. A median candidate/control
ratio below one favors INT8. The fixed selection rule requires upper paired
quartile at most 1/1.02; all points in the following table satisfy it.

First, CPU-prepared diagnostic inputs, head plus softcap only, no greedy merge:

| Rows | Layout | K partitions | Control us | INT8 us | Median paired ratio |
| ---: | --- | ---: | ---: | ---: | ---: |
| 4 | packed | 8 | 9782.812 | 7071.771 | 0.72137 |
| 8 | packed | 8 | 11770.989 | 7130.885 | 0.61247 |
| 4 | packed | 4 | 9517.448 | 7485.495 | 0.78052 |
| 8 | packed | 4 | 11853.021 | 7209.948 | 0.62275 |
| 4 | packed | 1 | 9477.448 | 8213.047 | 0.86524 |
| 8 | packed | 1 | 11804.635 | 7435.989 | 0.63387 |
| 4 | packed | 16 | 9853.594 | 7112.474 | 0.72750 |
| 8 | packed | 16 | 11425.651 | 7197.370 | 0.63039 |
| 4 | original | 8 | 9441.797 | 7549.036 | 0.79640 |
| 8 | original | 8 | 11528.099 | 7593.489 | 0.65887 |
| 4 | original | 4 | 9771.198 | 7583.958 | 0.78091 |
| 8 | original | 4 | 11685.208 | 7711.693 | 0.67738 |

Original-layout candidates used 49 registers at M4 and 62 at M8, without
spills/fills. Packed candidates used 45–47 / 58–60. This is not a same-process
paired packed-versus-original experiment, so the table is not a precise layout
speedup estimate. Evidence: `build/q8-int8-batch/` and
`build/q8-int8-batch-plain/`.

The second measurement uses the actual production selector in both arms,
including GPU activation preparation, guarded fallback, softcap, greedy
partials and final merge. Candidate inputs remain assembled M1 capture rows;
this is a complete head-operator comparison, not complete inference:

| Run | Rows | Control us | INT8 us | Median paired ratio | Ratio quartiles |
| ---: | ---: | ---: | ---: | ---: | --- |
| 0 | 4 | 10142.057 | 7592.578 | 0.74862 | 0.72559 / 0.77068 |
| 1 | 8 | 12050.963 | 7960.260 | 0.66093 | 0.64675 / 0.68464 |
| 2 | 8 | 11807.083 | 8061.302 | 0.67757 | 0.66828 / 0.72477 |
| 3 | 4 | 10094.375 | 7648.125 | 0.76601 | 0.75127 / 0.80028 |

All active output rows and final GPU greedy IDs agree within the fixed
numerical contract. Preparation uses 22 registers, the guarded reference 61,
and the INT8 head 49/62; all component kernels have zero spills/fills.
Frozen binaries/SPIR-V hashes, logs, paired samples and memory guards are in
`build/q8-int8-production/`.

## Additional workgroup diagnostic

A later frozen-kernel sweep retains the same M8 real-weight fixture, original
split weights, CPU-prepared coefficients, softcap and 24 alternating pairs
against the staged vector control. It changes only already-supported launch
geometry. Each process checks the fixed numerical gate and greedy winners
before measuring; this scope excludes preparation and greedy merge.

| Order | K partitions | Workgroup threads | INT8 us | Vector control us |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 8 | 128 | 7578.281 | 11819.609 |
| 1 | 8 | 64 | 7639.193 | 12007.422 |
| 2 | 8 | 256 | 7701.041 | 11877.812 |
| 3 | 16 | 256 | 7793.151 | 11689.349 |
| 4 | 8 | 512 | 7794.323 | 11786.771 |
| 5 | 8 | 128 | 7760.521 | 11594.948 |

All geometries pass at maximum absolute error 1.62125e-5, with zero spills/fills
and 61 GRFs for WG64 or 62 for the other points. The existing WG128 anchors
vary by about 2.4%; the alternatives do not demonstrate a repeatable advantage
over them. Keep K8/WG128. The harness's `FASTER` label compares each INT8 point
with the staged vector control; it does not mean the new geometry beats the
existing INT8 geometry. No production dispatch change follows this sweep.

Evidence: `build/q8-batch-geometry/`, six successful guard records and the exact
launcher. Frozen benchmark executable SHA256 is
`5561f171dc902a838a2424618e3114082b9fec12d99771633f2d31691751f8a8`.

## Complete-model QA200 comparison

The same frozen production executable/shaders then ran QA200 with 64 greedy
target tokens, profiling off, ordinary MoE vector mode
(`ZERO_MOE_DECODE_XMX=0`, route/pack disabled), and matched target/draft files.
Only `ZERO_Q8_HEAD_INT8` changes between arms. Separate processes use balanced
0/1/1/0 order at three drafts and 1/0/0/1 at seven drafts. Each configuration
therefore has two observations; this is exploratory end-to-end evidence, not
the larger confirmation protocol or a new default-path acceptance decision.

| Workload | Flag 0 tokens/s | Flag 1 tokens/s | Observed change |
| --- | ---: | ---: | ---: |
| Ordinary M1, one process per arm | 14.326 | 14.384 | +0.40%, same selected vector path |
| Three drafts, mean of two processes per arm | 10.1525 | 10.2180 | +0.65% |
| Seven drafts, mean of two processes per arm | 7.3975 | 7.5175 | +1.62% |

| Requested drafts | Reference verify ms/round | INT8 verify ms/round | Accepted/proposed, both arms |
| ---: | ---: | ---: | --- |
| 3 | 179.211 | 177.728 | 34 / 82 |
| 7 | 252.2565 | 247.536 | 36 / 173 |

All ten processes completed successfully, reported prompt_tokens=200,
generated_tokens=64 and decode_steps=63, and produced identical target IDs.
The ordinary reference's IDs also match the earlier maintained
`mtp-head-after/00-k0.ids` capture. Acceptance counts and round counts remained
the same within each draft setting. This does not compare every rejected draft
prediction or establish sampling equivalence. MTP remains slower than ordinary
decode on this prompt even with the new head.

The unchanged M1 and staged-vector head SPIR-V files have identical SHA256
hashes in the earlier `q8-int8-wide/frozen` snapshot and this production
snapshot. The flag does not enable M1 INT8. Small M1 timing differences are
not attributed to an arithmetic change.

The minimum available system memory across the ten guarded model processes
was 5371297792 bytes; maximum process RSS was 942403584 bytes. All guards
report exit zero and no stop. These process measurements do not measure total
device memory and are not a memory-reduction claim.

The original model harness stopped after the first successful control process
because combined generated text/stderr prevented anchored metric extraction.
The control's intact log was recovered with validated 64-ID and summary checks;
remaining processes separated text stdout from the trace/metric log. No GPU
process failed or was restarted for that parser issue. The corrected recovery
and continuation commands are in `run-models.sh`; `model.csv`, individual logs,
`.ids`, `.metrics`, text outputs and guard JSON retain every observation.

The approximately 25–34% complete head-operator latency reduction thus becomes
only a small observed complete-model change. The original 10% objective and
the separate M1 MoE-XMX gap remain unfulfilled. Broader fixed-token coverage
and more balanced process pairs are still required before default enablement.

## Reproduction

After the standard root gates, use the repository GPU locks and 180-second
per-process memory/time guard. Choose new output paths:

```sh
./build/q8_int8_batch_bench MODEL build/head 8 8 build/batch.csv 128 production
ZERO_Q8_HEAD_INT8=1 ./build/zero --gguf MODEL --prompt "..." \
  --mtp MTP_SAFETENSORS --mtp-drafts 7 --max-tokens 64
```

The benchmark expects three captures named `build/head-step0.bin` through
`build/head-step2.bin`; export them with the maintained `q8_head_capture` tool.
The production selector defaults off until model-level nonregression and a
broader fixed-token corpus are established. M1's earlier approximately 6.6%
throughput deficit for the MoE XMX candidate is a separate result and is not
closed by an M4/M8 head-only speedup.

## Checked nonfinite-weight fallback

A later regression exposed an additional eligibility condition in the opt-in
path. With a positive-infinity Q8 scale, positive coefficients and unit input,
the reference produces positive infinity and softcaps it to a finite value.
The INT8 decomposition instead multiplied zero residual-plane dots by infinity,
producing NaN. The new colocated regression failed with that exact difference
before the correction. The measured checkpoint's scales are finite, so this
case does not explain its earlier performance or low MTP acceptance.

The production loader now checks the original immutable output-head scale bits
once and records a finite-scale proof in `ModelMatrix`. Unknown or nonfinite
scales retain the reference graph; they are not rejected as invalid model data.
This adds no per-token scan or extra weight copy. Independent CPU tests cover
both signs of infinity/NaN, maximum finite values, signed zero, subnormal scales
and incomplete blocks. Loader and production-selection tests check that valid
heads retain their INT8 eligibility.

Final root gates passed with 160 tests and one skipped runtime-validation test
(161 registered): `build/routing-correctness/q8-finite-{configure,build,ctest}.log`.
A fresh complete-head M8 diagnostic on the real finite checkpoint still selects
the optimized graph and passes the numerical/greedy gates, with zero spills:
12164.140 us reference versus 7924.088 us INT8, paired ratio 0.65798 with quartiles
0.64170/0.68593. The scope includes GPU preparation, guarded heads, softcap and
greedy partial/merge work, using assembled captured M1 rows. This confirms
eligibility after the guard change; it is not another complete-model result.
Evidence and frozen hashes are under `build/q8-finite-head/`.

## Rejected inactive-pair optimization

The shader originally computes all two-token INT8 matrix pairs even when
some output rows are inactive. Expanded tests first exercise full/two/full/
one/odd/zero/full active-row replay sequences against independent CPU dots,
including preservation of inactive outputs. All three targeted batch tests
pass before changing the shader. The benchmark now accepts an optional final
`ACTIVE_ROWS` argument, checks only active logits against captured/reference
values, and checks inactive output guards separately.

A uniform conditional that skips wholly inactive pairs initially increases
the real K2304 M8 executable to 65 GRFs. The existing 64-GRF resource gate
rejects it, without spills or a device failure. The ceiling is not relaxed.
A second variant confines the branch to M4: it passes the full correctness
suite and uses 50 GRFs versus the control's 49; M8 remains at 62. All have
zero spills/fills. This M4-only variant is then timed with the same frozen
benchmark executable and production head scope: GPU preparation, guarded
heads, softcap, greedy partials and final merge. Weights and assembled M1
capture rows are identical in both variants.

Each shape uses baseline/candidate/candidate/baseline process order, with two
observations per variant and 24 alternating vector/INT8 head pairs in each
process. Times below are the per-process median INT8 head durations in us:

| Graph rows / active rows | Existing shader | Skip-pair shader |
| --- | --- | --- |
| 4 / 2 | 7533.776, 7540.859 | 7759.531, 7622.213 |
| 4 / 4 | 7647.916, 7590.755 | 7702.005, 7707.396 |
| 8 / 8 | 7976.198, 8029.271 | 7955.547, 8003.802 |

There is no observed advantage for the intended M4 partial workload, and no
M4 full-workload improvement. The variant is discarded without advancing to
complete-model timing. The harness's `FASTER` label compares each INT8 head
with the staged vector control, not the skip-pair variant with the existing
INT8 shader. This experiment is consistent with the earlier bandwidth result;
it does not itself measure stall causes or prove a hardware limit.

The production shader is restored byte-for-byte (SPIR-V SHA256
`5548e2055d2d8ce00dd7b413c8d976a4b4b67e66acdf5fcf66560f3d507ba0f6`).
Only the expanded tests and partial-row benchmark support are retained.
All twelve benchmark processes pass their numerical, greedy and guard checks
and exit normally without memory stops. Evidence is in
`build/q8-active-pairs/`: failed resource gate, focused/full tests, both
rejected shader sources and SPIR-V, frozen snapshots, exact launcher, raw
paired CSVs, `results.csv` and guard records. The benchmark executable hash
is identical in both snapshots:
`c5ff4f50e60f5e3eaa4b92c9eefbd974351074f8e28f22b0f06a914b5dfdcf89`.
The restored final tree passes root configure/build/CTest: 160 tests passed,
one runtime-validation test skipped. Logs are
`build/q8-active-pairs/final-{configure,build,ctest}.log`.
