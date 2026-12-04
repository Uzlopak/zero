# Q8_0 decode using INT8 XMX

Status: M1 remains a numerical/native-kernel experiment without a demonstrated
speedup. Eligible M4/M8 heads use INT8 XMX by default with MTP;
`ZERO_Q8_HEAD_INT8=0` retains their reference. Implementation and measurements are documented in
[Q8 batched INT8 head](q8-int8-batch.md). This work follows the explicit request
to focus on Q8_0; the NVFP4/FP16 candidate remains unchanged.

## Review of the proposed M1 memory optimizations

The December 4 feedback refers to D730 in the historical `mermaid/decode.mmd`,
not a fresh measurement of every current mode. That capture uses driver
109064193, has five samples and records **7306.427 us mean, 7160.729 us median**
for the head. The quoted 7.31 ms is the mean, not the median. Its 9.52% share
also uses aggregate means. Whole-workload OA stalls cannot be assigned to this
dispatch; the SENDWR probe observes a particular XeCore/XVE/thread, not all GPU
threads or a fraction of whole-model time lost to DRAM.

| Proposed change | Current implementation | Consequence |
| --- | --- | --- |
| Split 34-byte Q8 blocks into payload and scales | `q8_codec.cpp`, GPU `split_q8_dense`, and `lm_head_q8_decode` already do this losslessly | File layout is not the shader's runtime load layout |
| Aligned vector payload loads | Shader binding 1 is `uvec4[]`; binding 2 contains two original FP16 scales per uint | No interleaved 34-byte row/block stride in the payload loads |
| Reuse the activation in SLM | The tiled M1 shader loads K2304 FP32 values once per workgroup and reuses them for 128 vocabulary rows | 254 MB of load-store-cache counter bytes cannot be labeled activation traffic |
| Fuse softcap and local argmax | Both already run in the head; only one pair per visible output tile is published for the merge | The next dispatch does not rescan all logits |
| Reuse weights across tokens | The staged M4/M8 reference already shares a four-output-row weight tile through SLM; the eligible INT8 head retains B across token pairs | Batched reuse exists and has a separate numerical/production gate |

The source is [lm_head_q8_decode.comp](../shaders/lm_head_q8_decode.comp), with
host selection/descriptors in [model_gpu_head.cpp](../src/model_gpu_head.cpp).
For padded N201024, visible N200058, K2304 and M1 the actual configuration is:

```text
PipelineSpec = {batch=1, hidden=2304, intermediate=201024,
                experts=1, weight_format=INKLING_Q8_HEAD_EPILOGUE}
workgroup = (128,1,1); logical subgroup = 8
dispatch = (1571,1,1); vocabulary tile = 128 rows
binding 0: FP32 activation; 1: aligned INT8 payload as uvec4
binding 2: packed FP16 scales; 3: FP32 logits
binding 4: softcap/visible vocabulary/partial count; 5: tile winners
```

Each SIMD8 subgroup's lanes read eight consecutive 16-byte payload panels,
a contiguous 128-byte span. Row stride is 2304 bytes, divisible by 128;
the next K iteration advances sixteen panels. This is a coalesced source-level
mapping, not a proof of the compiler's send widths, cache policy or runtime
occupancy. Scale-word accesses can repeat across lanes; inspect generated
messages and calibrated counters before treating that as physical DRAM traffic.

The activation is 9216 bytes, or 9 KiB. Once per each of 1571 workgroups gives
14,478,336 logical global activation bytes before cache reuse. Weight payload
is 463,159,296 bytes and original scales add 28,947,456 bytes. Their sum is
492,106,752 bytes. The approximate 506.59 MB modeled read count largely comes
from these weights plus workgroup-level activation loads; the model explicitly
excludes compiler load duplication and is not a hardware transaction counter.

The reported `GPU Memory Byte Read` value of about 123.05 MB must remain an
**API-native counter observation**, not an established 123 MB DRAM transfer.
The [earlier calibration](../scripts/mermaid_oa_usage.md#reading-a-graph)
found a fourfold difference between Mesa 26.0.8 and Intel Metrics Discovery,
with independent CPU memory-controller measurements consistent with roughly
492 MB read per head. The feedback's capture uses Mesa 26.3.1: that driver
requires its own calibration, and this report does not silently multiply it.
The native unit/scope/description come from the Vulkan performance-counter
metadata; they do not independently validate a driver's counter equation.
L3/LSC/DRAM counter ratios therefore establish neither cache hit rate nor
amplification from misaligned loads. Different levels and replays need matching
definitions and calibration. In particular, 123.05 MB / 7.31 ms does not prove
that the shader leaves most DRAM bandwidth unused.

The 816,600 modeled output bytes are **804,096 bytes of padded FP32 logits**
plus **12,504 bytes of tile winners**, not 816 KB of temporary reduction data.
The greedy merge consumes 1563 winner pairs. Its approximately 8.7 us plus
3.7 us observed gap is about 0.016% of the 76.79 ms GPU pass. Even eliminating
that whole interval cannot materially accelerate the model. A cross-workgroup
last-arrival fusion adds publication/arrival costs and still needs parallel
head work; a single workgroup loses the existing 1571-workgroup distribution.
Omitting logits requires a distinct output contract because the current API
exposes them and sampling consumes them. Tie, NaN and visible-vocabulary
semantics also remain required; monotonic real-valued softcap alone does not
justify changing floating-point tie handling.

DP4A additionally needs integer activations. Keeping the original Q8 weights
does not make a single INT8 activation quantization numerically equivalent.
Residual planes, per-K32 original scales and numerical gates are necessary;
the existing INT8/XMX experiments below already investigate that cost.
Independent future tokens are required for batched reuse: speculative target
verification or batched sequences provide them, ordinary autoregressive M1
does not know its next input token yet. The batch path retains the full roughly
492 MB logical Q8 weight matrix, not a proven 123 MB physical matrix.

The strongest existing check is the same-allocation read-stream comparison
below: both the M1 vector head and a payload-only checksum stream deliver
roughly 69 GB/s of known useful bytes. That supports the weight-streaming
hypothesis, without establishing a hardware limit. At this snapshot's 9.52%
head share, a hypothetical 20% head latency reduction would reduce whole-pass
latency by only about 1.90%. A new precision-preserving head experiment should
therefore compare with the byte-normalized stream reference and establish a
repeatable improvement over the head control in unprofiled paired runs;
counter normalization, send/cache policy and work distribution are hypotheses
to measure, not another implementation of the already-present layout/SLM
optimizations. No new GPU run or head speedup is claimed by this review.

## Low-level follow-up: source-matched ISA and bounded trials

These hypotheses have since been tested in the [M1 tuning report](q8-head-m1-tuning.md),
including actual SWSB scheduling, a Xe-Forge external trial and separate VTune
collection. None establishes a production gain; the original M1 shader remains.

The revised feedback correctly moves past layout/SLM/argmax features already
present. Its hypotheses still need per-head evidence. In particular, M1 uses
FP32 dot/FMA with signed-byte weight conversion, not DP4A. A small live-register
count does not establish available hardware threads, outstanding SEND capacity
or low occupancy.

The existing Mesa ANV dump in `build/q8-int8-profile/isa.log` contains the M1
control as well as the INT8 experiment. Its frozen `lm_head_q8_decode.spv` and
the current built module have identical SHA256:
`b23fe18e4916d872154125a56b2055af76ecf9a533ff6964a93559b42a8ecd82`.
The source-specific inner loop is preserved in the maintained
[ISA excerpt](experiments/lm-head-q8-m1-loop.isa). This is an existing capture,
not a newly profiled run. The matching dump reports 353 static instructions,
two loops, 37 static SEND instructions and zero spills/fills. Its 128-GRF
allocation mode is separate from the reported live-register usage. Compiler
cycle estimates and static SEND counts are not measured latency or dynamic
in-flight request counts.

### Memory-level parallelism

The inner K loop issues one `load.ugm.d32x4` payload load, one scalar
`load.ugm.d32` scale load and four `load.slm.d32x4` activation loads. Some of
these independent accesses are already issued before consumption. However,
the next iteration's payload is not explicitly loaded ahead: the loop ends
with the current panel's FP32 multiply/accumulate sequence before looping.
`[[dont_unroll]]` also remains in the source. These are concrete reasons to
test software pipelining, not proof that insufficient MLP is the bottleneck.

One bounded variant keeps the next payload and scale in registers while the
current panel is calculated. It must preserve the order of the FP32 additions,
the original per-K32 scales and the final low/high reduction. Each lane handles
nine K16 panels at K2304, so a two-step unroll has a real one-panel epilogue;
it must not read a tenth panel. Inspect ISA to ensure that the compiler really
issues the next loads early rather than moving them back or adding spills.
Increasing live registers or SEND pressure can make this slower. Intel's
[prefetch discussion](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-0/prefetch.html)
supports latency-hiding experiments, but its SYCL/Max-specific intrinsics and
cache controls are not portable GLSL capabilities or evidence of ARL support.
The proposed GLSL experiment uses ordinary future loads into registers.

Logical subgroup16 is a separate candidate, not a host-only switch. The current
mapping assigns two subgroup8 reductions to each output row. A subgroup16
variant must change ownership, SLM stores, winner merge and the reduction tree
together. Required subgroup/features, guards, numerical outputs, compiler
resources and spills/fills must be checked before its paired benchmark.

### SLM addresses and traffic

For `panel = 16*t + 8*h + lane` and component-vector `j` in 0..3, the current
activation address simplifies exactly to:

```text
cache_index(4*panel + j) = 64*t + 16*j + 8*h + lane  (vec4 units)
word address for component c = 256*t + 64*j + 32*h + 4*lane + c
```

The lanes read adjacent vec4 records, not one identical address, so this is not
a broadcast within the subgroup. Other subgroups reuse the same activation
addresses, but Vulkan does not promise a single combined cross-subgroup read.
With four vector loads per inner iteration, the complete tile logically reads
1,179,648 activation bytes from SLM. Across 1571 full tiles, including the last
tile's duplicated dummy rows, that is 1,853,227,008 logical SLM bytes. This is
neither measured transaction traffic nor the 253.90 MB LSC counter. It makes
SLM/dataport service a hypothesis worth separating from global-load latency.

The [Intel SLM guide](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-0/shared-local-memory.html)
states that bank count is device-dependent and illustrates sixteen banks at
four-byte granularity. Assuming a universal 32-bank layout would be unjustified.
For a hypothetical bank count B, the source address maps to
`(256*t + 64*j + 32*h + 4*lane + c) mod B`. Under sixteen banks, scalar components
repeat banks between lanes separated by four; this alone does not establish
the serialization cost of the hardware's vector-message phases. Compare actual
vector sends with a component-major SLM layout before calling it a measured
bank conflict. Component-major storage may improve bank distribution while
increasing the number of SENDs, so both correctness and timing are required.

A lower-risk source experiment first factors out the common vec4 address:

```glsl
uint base = (panel / 16u) * 64u + panel % 16u;
// For tiled mode, the four existing vectors are at these locations:
// activation_tile[base], [base+16], [base+32], [base+48].
```

All 576 valid panel/vector combinations were independently enumerated on CPU
and match the existing expression, with maximum index 575. The existing ISA
still has multiple masks/shifts for the general indexing expressions. Explicit
factoring may simplify address generation without changing layout or arithmetic;
only recompilation/ISA comparison can establish that the generated code changes.

### L3 banks and work distribution

M1 launches 1571 workgroups of 128 invocations, with sixteen logical subgroup8
instances each. There is substantial total work; the question is resident work
and request overlap, not a shortage of launch groups. Each workgroup covers
294,912 payload bytes and 18,432 scale bytes for a full 128-row tile.
Payload row stride is 2304 bytes (36 cache lines of 64 bytes); workgroup payload
stride is 294,912 bytes (4608 lines). Both are coalesced at the subgroup loads.

Even under a deliberately simplified bank model `line_address mod 8`, row
starts alternate by four banks, but the two half-subgroups of adjacent rows
cover all eight banks. Workgroups starting at the same modulo-eight phase
do not establish bank imbalance. The real hash, physical allocation and
workgroup placement are not derived from this arithmetic. L3 duplication and
a factor-four counter equation are also not distinguishable from this address
pattern. Recalibrate current-driver bytes independently, and capture per-bank
traffic/queue observations around the isolated head before testing row padding
or workgroup permutations. Whole-model OA percentages cannot answer this.

### Multi-token and trial order

A standalone M2 vector specialization could stage two 9-KiB activations and
reuse each loaded payload/scale for two FP32 accumulators. It would also double
activation SLM, add accumulation state and change reduction/winner ownership;
it is not just changing `active_batches`. For production MTP, capacity M4/M8
and its staged/INT8 head already supply a validated batched path, including
inactive-row handling. A separate M2 path must beat that actual selected path,
not an artificial baseline that calls M1 twice. It also needs real independent
token rows; ordinary serial decode cannot amortize future unknown tokens.

The bounded order is: (1) factor SLM address generation and compare ISA;
(2) independently test one-panel-ahead register pipelining;
(3) test subgroup16 with its matching ABI/mapping;
(4) examine alternate SLM layouts or bank-sensitive ordering only if isolated
evidence supports them. Each trial retains the independent FP64/raw-Q8 oracle,
all logits and greedy/tie/NaN/guard tests, no-spill gate, and fixed real activation
fixtures. Compare unprofiled paired head timings before model throughput;
collect cache/OA/ISA diagnostics separately. No production shader was changed
and no new performance gain or counter calibration is claimed by this audit.

## Computation and numerical contract

Q8_0 stores 32 signed byte coefficients and one FP16 scale per K32 block.
That scale boundary matches the device's queried INT8 cooperative shape
8x8x32 with INT32 accumulation. The native prototype computes signed integer
dots, converts them to FP32, applies the original Q8 block scale and activation
scale, then accumulates the scaled terms. It never replaces Q8_0 weight bytes
with rounded FP16 weights. Supported integer combinations are queried on-device;
the [cooperative matrix specification](https://github.khronos.org/SPIRV-Registry/extensions/KHR/SPV_KHR_cooperative_matrix.html)
and [Intel DPAS instruction definition](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/instructions/DPAS.md)
describe the operations, not a guarantee of application performance.
The Vulkan Docs MCP check of `VkCooperativeMatrixPropertiesKHR` confirms that
M/N/K, all four component types, scope and saturating-accumulation mode must
match a reported combination. Subgroup size alone does not establish support.

Activations are divided into K32 groups. Each group chooses a power-of-two
scale with magnitude at most 127 after division. Nearest-even rounding extracts
up to four signed INT8 residual planes:

```text
x_hat = q0 * 2^e + q1 * 2^(e-7) + q2 * 2^(e-14) + q3 * 2^(e-21)
```

Coefficients remain in [-127,127]. A P-plane split bounds each group's remaining
activation error by `0.5 * 2^(e - 7*(P-1))`; this alone does not bound the matrix
output. Four planes need not represent every FP32 input exactly when values
within a group have a wide exponent range. The CPU splitter records integer
exponents, so its arithmetic also handles tiny finite input values. The native
upload prototype conservatively rejects group exponents outside [-80,80].
It has no production fallback yet.

The numerical diagnostic keeps the fixed maximum absolute output difference
2e-5 and reports greedy agreement independently. It covers the softcapped head
output; it does not relax the existing model/module tests or establish a
sequence-level quality guarantee. INT32 K32 dots cannot overflow: the largest
absolute sum is bounded by `32 * 127 * 128 = 520192`. Different K32 scales are
applied before blocks are combined in FP32.

## Real activation capture and CPU screen

An opt-in `ModelRunner` head capture retains the exact normalized M1 head input
through transient aliasing and copies its padded logits after completion. The
normal forward API still exposes the unpadded vocabulary. Captures contain
context, input token, dimensions and an identity over original Q8 bytes,
dimensions, visible vocabulary and softcap. Export refuses existing paths;
readers reject malformed/truncated/trailing data and nonfinite values.

Regression tests were written first. They reproduced missing export/capture,
activation-split and numerical-screen implementations before their fixes. GPU
tests establish unchanged visible model logits, reset invalidation and rejection
of stale head data after a prefix-only submission. CPU tests cover nearest-even
ties, zero/nonfinite inputs, signed coefficients, per-block scales, residual
error bounds, identity mismatch and binary round trips preserving FP32 bits.

The first corpus uses the actual QA200 prompt (200 tokens), ordinary vector
decode and packed prefill 64. Target head: K=2304, padded N=201024, visible
vocabulary=200058. Three consecutive contexts are 200/201/202, consuming input
tokens 74855/150579/154841. Maximum errors across all visible output rows:

| INT8 planes | Maximum added quantization error vs FP64 reference | Maximum error vs captured GPU |
| --- | ---: | ---: |
| 1 | 0.235462708 | 0.235462189 |
| 2 | 0.001754535 | 0.001752853 |
| 3 | 1.322802e-5 | 1.525879e-5 |
| 4 | 7.628426e-8 | 7.629395e-6 |

All three greedy winners agree for every plane count; nevertheless one and two
planes fail the numerical bound and are not candidates. The independent FP64
reference differs from captured GPU logits by at most 7.629395e-6. Four-plane
activation reconstruction has maximum error 2.384186e-7. These are CPU
integer-dot simulations, not GPU INT8 measurements. They select four planes
for the initial native implementation, leaving more accumulation-error margin.
Raw captures, CSV and frozen executable/shader hashes are in
`build/q8-int8-screen/` (ignored local evidence).

## Native prototype and measurement boundary

The native kernel uses subgroup 8 with a separately verified INT8 fragment
mapping. `coopMatLoad` reads a padded eight-row activation tile (four residual
planes plus four zero rows) and reads original row-major Q8 payload as a
column-major B tile. Pointer offsets and strides count uint words. K partitions
accumulate four FP32 sums, reconstruct the planes, reduce through SLM and apply
softcap. Invalid final output tiles load a valid dummy tile so every invocation
still reaches the workgroup barrier; only valid columns publish logits.

Tests compare with an independent CPU decoder/dot, exercise irregular and
negative Q8 scales, incomplete final workgroups, multiple K partitions, guards,
explicit subgroup requests and a 64-register/zero-spill ceiling. A larger
workgroup is requested only for this kernel; subgroup 8 is not forced globally.

The first real-weight run reconstructs the captured reference with zero
difference. Native four-plane output differs by at most 9.53674e-6 at K8/K16,
and by 1.33514e-5 at K1; greedy selection agrees. The initial paired timings
use 24 AB/BA rounds after a two-second alternating warm phase, driver 109064193:

| K partitions, WG128 | Baseline head us | INT8 head us | Median paired ratio |
| --- | ---: | ---: | ---: |
| 1 | 7128.958 | 8045.807 | 1.12074 |
| 2 | 7142.422 | 7825.026 | 1.09388 |
| 4 | 7109.219 | 7480.234 | 1.05010 |
| 8 | 7120.338 | 7284.739 | 1.02115 |
| 16 | 7120.312 | 7177.786 | 1.00443 |

These are diagnostic GPU **head + softcap** measurements. Both arms share the
same immutable production-uploaded payload/scales and FP32 source input. The
candidate's activation quantization/upload happens on CPU outside the timer;
neither arm includes greedy partial reduction/merge. This is an upper-bound
experiment for the proposed speedup, not a full operator or production result.
The best initial point is indistinguishable from the baseline by the harness's
quartile rule. No INT8 speedup is claimed. Raw logs/CSVs are under
`build/q8-int8-native/`.

A second frozen sweep changed only workgroup size and K partitioning. The same
capture, four-plane arithmetic, 24 paired rounds and measurement boundary apply:

| Workgroup | K partitions | Baseline head us | INT8 head us | Median paired ratio |
| ---: | ---: | ---: | ---: | ---: |
| 128 | 16 | 7160.833 | 7199.818 | 1.00278 |
| 256 | 8 | 7117.187 | 7376.536 | 1.03210 |
| 256 | 16 | 7110.495 | 7231.224 | 1.01724 |
| 256 | 32 | 7107.812 | 7227.031 | 1.01739 |
| 512 | 16 | 7105.599 | 7308.307 | 1.02939 |
| 512 | 32 | 7103.854 | 7374.765 | 1.03997 |
| 512 | 64 | 7118.932 | 7711.745 | 1.07644 |
| 128, repeat | 16 | 7129.036 | 7168.594 | 1.00300 |

Every case passed the fixed numerical gate and used no spills or fills. Larger
workgroups did not establish a speedup. The repeated WG128/K16 point remained
indistinguishable: its paired ratio quartiles were 0.97883 and 1.01400. Evidence
is retained under `build/q8-int8-wide/`.

The next TDD cycle added evenly balanced K12/WG96 and K24/WG192 reductions:
K2304 contains 72 K32 blocks, giving six or three blocks per partition.
The independent GPU test now covers 24 K32 blocks, so every new partition has
real work; it also rejects incompatible workgroup/partition combinations.
The test failed before support was added, then passed with the implementation.
The root configure/build/CTest gates passed: 155 tests passed and
`vk_validation_runtime` was skipped (156 registered), with logs in
`build/routing-correctness/q8-balanced-{configure,build,ctest}.log`.

The subsequent frozen real-input sweep retained the same timing scope:

| Context | Workgroup / K partitions | Baseline head us | INT8 head us | Median paired ratio |
| ---: | ---: | ---: | ---: | ---: |
| 200 | 128 / 16, control geometry | 7106.797 | 7322.448 | 1.01430 |
| 200 | 96 / 12 | 7099.271 | 7156.510 | 1.00792 |
| 200 | 192 / 24 | 7132.187 | 7416.172 | 1.01753 |
| 201 | 96 / 12 | 7105.859 | 7140.234 | 1.00107 |
| 201 | 192 / 24 | 7112.370 | 7174.036 | 1.00943 |
| 202 | 96 / 12 | 7105.937 | 7154.297 | 1.00205 |
| 202 | 192 / 24 | 7130.703 | 7173.958 | 1.00217 |
| 200 | 128 / 16, repeat | 7104.062 | 7177.187 | 1.00705 |

All eight comparisons were indistinguishable by the paired-quartile rule.
For the new geometries, the maximum output difference across these contexts
was 9.53674e-6; winners 150579/154841/4118 matched the baseline. Both geometries
used 39 registers and zero spills/fills. Every guard completed without a stop.
Frozen executable/SPIR-V hashes, logs, paired samples and memory reports are
under `build/q8-int8-balanced/`. Neither balanced partitions nor larger
workgroups justify enabling this prototype in production.

The original Q8 head occupies `201024 * 2304 * 34 / 32 = 492106752` bytes.
A roughly 7.1 ms pass corresponds to about 69 GB/s of useful weight bytes,
assuming one complete read per call. This is a bandwidth plausibility check,
not measured DRAM traffic: cache reuse, actual transferred bytes and other
traffic require separate profiling. INT8 XMX keeps those weight bytes intact;
it cannot reduce this byte count merely by changing the arithmetic units.

## Lossless packed-weight experiment

The next memory-access hypothesis reuses the existing N8/K64 Q8 XMX layout:
each 544-byte tile holds eight pairs of original FP16 scales (32 bytes), followed
by four 128-byte K16 panels. Each panel contains eight consecutive 16-byte
columns. Physical SIMD8 lane l owns output column l; B component j represents
K position j. Two vector loads per lane supply a K32 integer operand, and the
matching original scale is selected from its header pair. Signed coefficients
are neither rounded nor dequantized in the packing step.

The optional recorder argument changes only the candidate layout. Its bounds
checks reject incomplete packed buffers and K dimensions not divisible by 64.
The GPU regression runs both layouts against the independent CPU dot for every
supported test geometry, checks guards and resource limits, and uses the
existing CPU lossless packer. Real-weight preparation uses the production
bounded GPU `WeightRepack::xmx` path and a device-local destination.

The benchmark accepts an additional `plain|tiled` argument after workgroup size.
Only this experimental process holds a second head copy; that extra 492106752
byte allocation and its one-time preparation are outside the GPU timer. It is
not a production memory reduction. Activation preparation remains outside the
timer for both layout experiments.

The first real-weight preparation attempt failed before correctness or timing:
one vocabulary-wide repack unit exceeded the default 128 MiB staging capacity.
That failure is retained in `build/q8-int8-tiled/`. Preparation now expresses
each consecutive eight-row output tile as an independent repack unit, an
equivalent permutation with a 19584-byte grain for K2304. It retains bounded
staging rather than increasing the staging capacity to hold the whole head.

The corrected real-input sweep completed all nine comparisons with four
activation planes and passed the numerical/resource/guard gates. Each point
uses the original 24-pair protocol:

| Layout | WG / K partitions | Baseline head us | INT8 head us | Median paired ratio |
| --- | ---: | ---: | ---: | ---: |
| plain | 128 / 16 | 7113.958 | 7235.755 | 1.02189 |
| tiled | 128 / 16 | 7113.177 | 7026.588 | 0.98647 |
| tiled | 128 / 8 | 7113.281 | 7105.651 | 0.99482 |
| tiled | 96 / 12 | 7105.286 | 7075.443 | 0.99534 |
| tiled | 192 / 24 | 7120.286 | 7033.880 | 0.99069 |
| tiled | 128 / 4 | 7110.469 | 7257.187 | 1.01400 |
| tiled | 128 / 2 | 7195.000 | 7231.693 | 1.01037 |
| tiled | 128 / 1 | 7101.276 | 7277.187 | 1.01867 |
| plain, repeat | 128 / 16 | 7115.260 | 7151.328 | 1.00235 |

All verdicts were indistinguishable by the fixed rule. The best tiled point's
quartiles were 0.96872/0.99737: its median hints at an improvement but the
spread does not satisfy the predefined 2% selection rule. No complete-model
gain follows. Raw evidence and frozen hashes are under
`build/q8-int8-tiled-batched/`; final gates for that revision are in
`build/routing-correctness/q8-tiled-batched-{configure,build,ctest}.log`
(155 passed, one runtime-validation test skipped).

The next arithmetic experiment selects three instead of four residual rows.
It retains the same INT8 DPAS shape and weight layout while removing the
fourth INT32-to-FP32 conversion and scaled accumulation. The upload still
prepares four planes outside timing; the shader ignores row three when
three-plane mode is selected through the shared `SPEC_ID_BATCH_M`. This is a
numerical candidate, not an accepted precision change: every real-input
comparison must still meet 2e-5 and preserve its greedy winner before timing.

This GPU numerical screen passed for all three captured contexts at K12 and
K16. Maximum error was 1.33514e-5 at contexts 200/201 and 1.52588e-5 at context
202; greedy winners remained 150579/154841/4118. All timing points used tiled
weights and 24 paired rounds:

| Context | WG / K partitions | Planes | Baseline head us | INT8 head us | Median paired ratio |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 200 | 128 / 16 | 4 | 7104.140 | 7067.005 | 0.99194 |
| 200 | 128 / 16 | 3 | 7117.161 | 7032.318 | 0.98743 |
| 200 | 96 / 12 | 3 | 7111.562 | 7062.552 | 0.98920 |
| 201 | 128 / 16 | 3 | 7107.239 | 7031.484 | 0.98767 |
| 201 | 96 / 12 | 3 | 7189.062 | 7056.068 | 0.98560 |
| 202 | 128 / 16 | 3 | 7109.9998 | 7038.802 | 0.98661 |
| 202 | 96 / 12 | 3 | 7124.245 | 7051.432 | 0.98972 |
| 200, repeat | 128 / 16 | 4 | 7104.531 | 7074.245 | 0.99068 |

Three-plane K16 used 38 registers, versus 39 with four planes. Three-plane
K12 used 39. Every case had zero spills/fills and passed its output guard.
All eight verdicts remained indistinguishable by the fixed rule; the apparent
1.0–1.4% head-only improvement is insufficient for selecting a production path.
For example, context-202 K16 had paired quartiles 0.97821/0.99640, so it did
not satisfy the required upper quartile of at most 1/1.02. No threshold was
relaxed to admit these points.

The new precision/API tests were written first and failed to build before
implementation; both precision modes then passed the independent GPU oracle
across both weight layouts and all regression geometries. Final root gates
passed (155 tests, one skipped), recorded in
`build/routing-correctness/q8-three-{configure,build,ctest}.log`.
Frozen executable/SPIR-V hashes, per-process memory guards, logs and raw paired
samples are retained in `build/q8-int8-three/`. All guarded processes exited
successfully. The CLI's final optional argument selects `3` or `4` planes;
its default is still four.

## Separate counter and ISA diagnosis

`q8_int8_head_bench ... [--profile]` now reuses the same setup, original-byte
identity check, independent captured-reference qualification and two-second
alternating warm phase. Profiling selects a counter-capable queue and records
two AB/BA rounds per single-pass counter group. It rechecks numerical output
after profiling and writes a separate CSV schema; it emits no timing acceptance
verdict. The ordinary 24-pair benchmark remains uninstrumented.

On Arc 140T with Mesa 26.3.1 (`driverVersion=109064193`), context 200,
WG128/K16, mean API-native byte counts over two observations per counter were:

| Counter | FP32 control in plain run | Plain INT8, four planes | FP32 control in tiled run | Tiled INT8, three planes |
| --- | ---: | ---: | ---: | ---: |
| GPU Memory Byte Read | 123047264 | 123249568 | 123048384 | 123253408 |
| L3 Byte Read | 500537088 | 492726720 | 500640832 | 492580384 |
| Load Store Cache Byte Read | 253366272 | 493279488 | 255307776 | 476865280 |

These are diagnostic observations, not estimates of a population distribution.
Groups use different replays, and the profiling queue is family 0. No rejected
samples appeared. Numerical qualification remained valid. GPU memory reads are
almost unchanged, while INT8 issues substantially more load-store-cache traffic.
This supports investigating redundant operand reads and send instructions;
it does not prove a specific stall percentage or calibrated DRAM bandwidth.

The Vulkan Docs MCP check of `VkPerformanceCounterKHR` confirms that the counter
defines its unit, scope and storage type. Values here retain the API's native
byte units. The earlier Mesa 26.0.8 factor-four calibration in
`scripts/mermaid_oa_usage.md` is not silently applied to Mesa 26.3.1.

A separate `INTEL_DEBUG=cs MESA_SHADER_CACHE_DISABLE=true` replay shows actual
signed-byte `dpas.8x8 (8)` with INT32 destination. The initial tiled three-plane
kernel has 220 static SIMD8 instructions and 34 static sends, including eight
separate activation loads in the K loop and sixteen scalar SLM loads in the
K16 reduction. Static instruction counts are not dynamic execution counts.
The live-register diagnostic is 38 with zero spills/fills; the assembly's
128-register GRF allocation mode is a separate quantity. Evidence is under
`build/q8-int8-profile/`; root gates passed with 155 tests and one skipped in
`build/routing-correctness/q8-profile-{configure,build,ctest}.log`.

The first resulting refactor packs four consecutive K-partition sums into one
SLM `vec4` per output column. Eight lanes read four consecutive words each,
covering 32 SLM banks; the pairwise addition tree is preserved. Counts below
four use component loads. Existing regression tests already cover K partitions
1/2/4/8/12/16/24/32/64, both weight layouts and both precision modes, including
partial final output tiles. They passed before the refactor and the complete
root gates passed afterward. Selection still requires unprofiled measurements.

The refactor produced four `load.slm.d32x4` messages instead of sixteen
`load.slm.d32` messages. Static instructions fell from 220 to 201 and sends
from 34 to 22; the live-register count stayed at 38, with no spills/fills.
Balanced old/new processes used identical frozen harness binaries, K16/WG128,
three planes, tiled weights and the same FP32 control within every process:

| Context / repetition | Original INT8 head us | Vector-SLM INT8 head us | Original paired ratio vs FP32 | Vector-SLM paired ratio vs FP32 |
| --- | ---: | ---: | ---: | ---: |
| 200, first | 7022.760 | 7045.000 | 0.98801 | 0.98470 |
| 201 | 7065.911 | 7032.031 | 0.99376 | 0.98661 |
| 202 | 7045.963 | 7019.739 | 0.99199 | 0.98341 |
| 200, repeat | 7011.172 | 7050.000 | 0.98603 | 0.99008 |

These are separate processes with alternating old/new order, not same-process
paired old/new timings. Every process still had 24 internal FP32/INT8 pairs.
All verdicts were indistinguishable by the fixed rule, and numerical results
remained qualified. The refactor reduces generated messages but has not proved
a runtime gain. Frozen artifacts, samples and ISA are in `build/q8-int8-slm/`;
its root gates passed with 155 tests and one skipped in
`build/routing-correctness/q8-slm-{configure,build,ctest}.log`.

The next isolated refactor replaces the eight-row cooperative activation load
with direct packed-word loads for only the three/four useful residual rows.
The checked ANV SIMD8 A mapping assigns four consecutive K elements per lane
and four components per row. Unused rows are explicitly initialized to zero.
This changes neither activation coefficients nor the accumulation tree; it
targets the redundant zero-row traffic seen in the ISA and cache profile.

That active-row refactor also passed all root gates (155 tests, one skipped).
Three-plane K16/WG128 now uses 37 live registers, zero spills/fills and 17
static sends. ISA retains the same signed INT8 DPAS. Instructions rose from
201 to 208 relative to the vector-SLM-only version because the explicit byte
construction replaces loads with register operations. The isolated cache
replay reports mean candidate load-store-cache reads of 333654912 bytes,
down about 30% from 476865280 in the initial tiled three-plane profile.
Candidate GPU Memory Byte Read remains 123235392 API-native bytes, versus
123049120 for its control; L3 reads remain about 492.38 MB.

An alternating old/new process comparison retained the same frozen harness,
inputs, FP32 control and 24-pair benchmark settings. Here “old” means vector
SLM with all eight activation rows loaded, and “new” loads useful rows only:

| Context / repetition | Old INT8 head us | New INT8 head us | Old paired ratio vs FP32 | New paired ratio vs FP32 |
| --- | ---: | ---: | ---: | ---: |
| 200, first | 7035.234 | 7035.781 | 0.98418 | 0.98604 |
| 201 | 7034.140 | 7028.724 | 0.98206 | 0.98243 |
| 202 | 7036.068 | 7030.573 | 0.99009 | 0.98888 |
| 200, repeat | 7034.818 | 7032.213 | 0.98730 | 0.98347 |

Every fixed-rule verdict remains indistinguishable. The reduced sends/cache
traffic did not establish a material runtime improvement, despite unchanged
qualified numerical outputs. This strengthens the weight-streaming hypothesis
for this M1 head but does not calibrate DRAM bandwidth or prove that every Q8
projection is bandwidth-limited. Further head-only message tuning cannot be
presented as a demonstrated route to the complete-model 10% objective.
Raw samples, ISA, counter CSV, guard reports and frozen hashes are in
`build/q8-int8-active-rows/`; final root-gate logs are in
`build/routing-correctness/q8-active-rows-{configure,build,ctest}.log`.
An additional real-input check of the four-plane default at context 200 passed
with max error 9.53674e-6, the same winner, 38 registers and no spills/fills.
Its 24-pair result was also indistinguishable: 7131.406 us control versus
7047.630 us candidate, paired ratio 0.99167. See `default4.{log,csv}` in the
same evidence directory. No production dispatch was enabled by these refactors.

## Empirical M1 read-stream comparison

After the M4/M8 production experiment, a separate diagnostic tested how much
bandwidth the M1 head leaves unused. It reads the **same device-local Q8 payload
allocation** as the existing production M1 vector head. It performs only
unsigned checksum additions, without reading scales or activations or computing
dots/softcap. Every logical subgroup16 writes its own checksum, preventing
dead-code elimination without a cross-workgroup reduction.

The colocated test was written first and failed to build before its API existed.
Its independent CPU checksum covers small/partial vectors, multiple workgroups,
four block sizes, modulo-2^32 overflow, bounds rejection and output guards.
The real-weight diagnostic independently traverses original GGUF blocks while
skipping their FP16 scales and checks every GPU subgroup sum before timing.
All variants use 25 registers with zero spills/fills. Root gates passed:
159 tests passed, one runtime-validation test skipped, 160 registered. Logs:
`build/routing-correctness/q8-stream-{configure,build,ctest}.log`.

Arc 140T / Mesa 26.3.1, the same context-200 input and immutable weights,
two-second alternating warm phase, 24 AB/BA observations per process:

| Run | 16-byte chunks per invocation | Head us | Read-stream us | Head useful GB/s | Stream useful GB/s |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 4 | 7111.640 | 6649.505 | 69.197 | 69.653 |
| 1 | 8 | 7106.510 | 6736.458 | 69.247 | 68.754 |
| 2 | 16 | 7111.354 | 6715.026 | 69.200 | 68.974 |
| 3 | 32 | 7151.432 | 6704.922 | 68.812 | 69.078 |
| 4 | 32 | 7111.015 | 6700.963 | 69.203 | 69.118 |
| 5 | 16 | 7104.791 | 6710.469 | 69.264 | 69.020 |
| 6 | 8 | 7116.666 | 6741.484 | 69.148 | 68.703 |
| 7 | 4 | 7120.469 | 6646.328 | 69.112 | 69.686 |

Useful bytes are 463159296 for the payload-only stream and 492106752 for the
head's Q8 payload plus scales. These rates use known logical byte counts and
GPU elapsed time, not uncalibrated performance-counter multipliers. The stream
also writes a small checksum array; neither rate includes those output bytes.
No cache eviction, counter collection or CPU work is inside these timings.

The raw latency difference is mainly the 6.25% scale-storage overhead, not
evidence that removing matrix arithmetic would save 0.4 ms at equal bytes.
Normalizing the fastest stream to the head's byte count gives about 7.062 ms,
close to the approximately 7.11 ms head. This is an empirical reference pattern,
**not a hardware peak or strict lower bound**: different cache policies,
scheduling or a better stream could change it. Nevertheless, eight measurements
give no evidence of enough unused M1-head bandwidth to recover the remaining
whole-model MoE-XMX gap through this head's arithmetic/layout alone.

Frozen binaries/SPIR-V hashes, per-process guard reports, all samples and logs
are retained under `build/q8-head-stream/`. Reproduce with new output paths and
the standard GPU locks/guard:

```sh
./build/q8_head_stream_bench MODEL build/head-step0.bin build/stream.csv 4
```

This compares different operations and is labeled
`DIAGNOSTIC_DIFFERENT_OPERATIONS`; its timing ratio must not be reported as a
valid inference speedup.

## Reproduction

Use the repository's GPU locks and memory/time guard. After standard gates,
choose unused artifact paths:

```sh
ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 \
  ./build/q8_head_capture /path/to/model.gguf prompts/qa200.txt build/head 3
./build/q8_int8_screen /path/to/model.gguf build/head-step0.bin
./build/q8_int8_head_bench /path/to/model.gguf build/head-step0.bin 16 build/head-native.csv 128
```

Performance acceptance still requires GPU activation preparation, unchanged
fallback/greedy/visible-logit contracts, selection in the production graph,
broader fixed-token coverage and matched end-to-end comparisons. A three-position
numerical screen cannot replace those gates.
