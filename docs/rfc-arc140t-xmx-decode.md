# RFC Accelerating Inkling decode on Arc 140T with XMX

Status: Draft with tolerance-based numerical acceptance and performance tuning
Review disposition: The user's later instruction removes bit identity as a prerequisite; numerical and performance gates remain separate.
Date: 2026-12-04

Repository baseline: `f4c81c3`

Scope: Single-sequence token decode in Zero; prefill provides a separate comparison case.

Subsequent [model correctness corrections](inkling-model-correctness.md) replace
the routing denominator's FP16 floor, handle metadata scale zero, reject
unsupported projection scales and repair signed metadata decoding. Earlier
performance captures retain their historical settings; they do not qualify
the corrected production path without fresh confirmation.

## Proposed decision

The later [Basalt source and GitHub investigation](basalt-inkling-strategy.md)
proposes a new Q8/DSpark strategy: approximate draft-head screening with original
Q8 selected-row rescoring, measured-cost window selection, and a separately
validated DFlash 2 alternative. The [adaptive DSpark implementation](mtp-adaptive.md)
now provides opt-in production selection, proposal-aware sampling, GPU
shortlist/rescoring, regression gates and E2E comparisons. DFlash 2 remains a
separate experiment. These changes do not turn the historical XMX results
below into a completed performance goal.

Keep the current Vulkan decode path as the control. Reconcile the existing measurements with the current graph, then test one bounded hypothesis: an NVFP4 M1 Gate/Up projection using three FP16 activation planes on Vulkan XMX. Keep the existing Down kernel and its fused state update. Run numerical screening before investing in performance tuning. Introduce a SYCL or ESIMD implementation only if this experiment identifies a compiler or instruction-access limitation that justifies another backend.

Arc 140T has XMX matrix engines. However, divisibility of 2304 by 256 does not establish that XMX will accelerate single-token decode. The proposal motivating this RFC contains an incorrect mixed INT4/INT8 instruction count and assumes cache residency, memory-message support, and quantization layouts that do not follow from the hardware specifications.

The expected opportunity is workload dependent: reduce weight delivery and unpacking cost, improve occupancy, or reduce synchronization overhead. Workgroup tuning now improves the experimental XMX path; a default-path speedup over vector decode remains unestablished.

Later production measurements still show a material regression. The approximately
2–3% residual reported during tuning describes an isolated operator fixture,
not complete decode. A fresh balanced K16/WG128 production pilot with experimental
route/pack fusion reports 13.283/13.416 tokens/s, versus vector controls
14.267/14.476. See the [subsequent tuning audit](xmx-decode-tuning.md) for the
memory-path checks, rejected fusion and current limitations.

Keep the control if any tested handoff is nonfinite or exceeds the fixed `2e-5` maximum absolute-error bound, the candidate covers less than 95% of eligible NVFP4 route invocations, or complete decode fails the paired performance gates. Bit differences remain diagnostic and do not reject an otherwise valid floating-point result. Repeatable bounded outputs and an upper confidence bound showing at least 2% complete-token latency reduction would justify proceeding. Implement the experiment through failing tests, a minimal correct solution, and only then performance tuning and refactoring.

This supersedes the earlier bit-identity stop rule at the user's explicit direction. The bound is checked across the complete handoff against the vector control, with independent CPU-oracle checks retained. Encoding, bounds, guards, routing indices, writer ownership, fallback flags, and state positions remain separately checked. The original screen and benchmark evidence below retain their historical verdicts under the former rule; they are not rewritten retroactively.

The motivating material consists of two internal proposals supplied in this review conversation: “9 × 256 INT4 blocking on Xe-LPG+” and the subsequent “Vulkan cooperative-matrix M16 shader” sketch. They have no standalone public proposal URL; their external links support individual claims rather than serving as proposal identifiers.

## Original numerical screen under the superseded bit gate

The initial M1 Gate/Up experiment was rejected at gate 2 under the previous bit rule. On Arc 140T ANV with Mesa 26.3.1, the regular activation fixture produced **7,882 differing values out of the complete 9,216-value handoff**, with maximum absolute difference approximately **1.885e-6**. This passes the current `2e-5` numerical threshold. Production `ModelMoeWeights` defaults to the established vector path; the opt-in integration described below selects XMX in the actual model graph for measurement.

| Check | Observed result |
| --- | --- |
| NVFP4 operand construction | All 131,072 checked coefficients match the independent CPU codec bit for bit, covering all 256 scale bytes and sixteen nibble codes with distinct adjacent K16 scales. |
| Activation decomposition | All admitted values in zero, ordinary one-hot, regular, and `2^-40` one-hot fixtures reconstruct exactly. The `2^-80` fixture sets the rejection flag. |
| Complete handoff | Zero, both one-hot cases, and rejected-input fallback match the vector control bit for bit, including guards. The regular fixture fails byte identity. |
| Replay and ownership | Deliberately stale flags are overwritten; rejection followed by a valid row re-enters the candidate. Complementary dispatches retain the complete guarded output. |
| Candidate resources | 35 reported GRFs, zero SLM, zero spills/fills, subgroup eight. These are diagnostics, not acceptance after the numerical failure. |
| Repository gates | Configure and build succeed; 112 tests pass and one runtime-validation test skips. Three new screen tests pass as tests of the screening machinery, not as qualification of the candidate. |
| Existing Gate/Up shader | Normal SPIR-V matches a compilation of the HEAD shader byte for byte: SHA-256 `1d30445f5446c4f7e605c1fd1d87847c3372b53153503fd7dc8e272d6b23055e`. |

The fixture uses the full H=2304, I=1152, Top-8 geometry with eight synthetic expert banks and reordered routes. It is not a full GGUF/model-quality run. Coefficient preservation and activation reconstruction narrow the investigation, but do not isolate reduction order from other differences in the FP32 expression tree. Its former bit mismatch no longer blocks performance work under the current instruction.

See the [screen evidence and TDD record](../evidence/rfc-arc140t-xmx/screen/README.md), [recording module](../src/xmx_decode_record.cpp), [candidate shader](../shaders/inkling_moe_m1_xmx.comp), and [GPU screen tests](../src/xmx_decode_gpu_test.cpp). The implementation and experiment design below remain as the reproducible record of this rejected hypothesis.

## Diagnostic benchmark requested after numerical rejection

At the user's explicit request, the rejected candidate was timed without relaxing its correctness verdict. This overrides the timing stop only for diagnostic measurement, not production acceptance. The candidate includes activation packing, XMX Gate/Up, dependencies, and the conditional vector fallback; the control is the production vector Gate/Up. The numerical mismatch remains visible to Xe-Forge as `CORRECTNESS: fail` and exit code 2.

Each process used two seconds of excluded paired warmup, then 24 alternating AB/BA pairs, sixteen complete operator submissions per arm per pair, production outer GPU timestamps, and a separate host submit-to-completion timer. Initialization, weight repacking, allocation, and query readback are outside the measured host interval. No per-dispatch profiler or explicit eviction was active. Weight bytes per bank are 23,887,872; the four-bank case rotates four distinct allocations with identical fixture contents. The one-bank case is repeated reuse, not a claim that the full weight set fits L2.

| Workload | Vector GPU median, µs | Complete candidate GPU median, µs | Median paired candidate/control ratio | Observed ratio Q1–Q3 |
| --- | ---: | ---: | ---: | --- |
| One weight bank, initial | 391.56 | 557.82 | 1.4225 | 1.4007–1.4862 |
| One weight bank, confirmation | 410.22 | 551.49 | 1.3645 | 1.3317–1.4131 |
| Four rotating banks | 390.95 | 555.21 | 1.3994 | 1.3703–1.4405 |
| Forced packing fallback, one bank | 389.82 | 424.37 | 1.0540 | 1.0209–1.1176 |

Ratios above one mean slower execution. The quartiles describe observed variation across paired operator rounds; they are not the RFC's process-level bootstrap confidence intervals. Paired ratios need not equal the ratio of the two independently reported medians. These results establish a diagnostic operator regression, not a model throughput result. The fallback fixture is byte-identical; the other fixtures retain the known 7,882 differing handoff values per bank.

### Measured bottleneck boundaries

A separate twelve-pair timestamp profile on queue family 1 reported median dispatch times of 742.97 µs for XMX Gate/Up, 27.14 µs for packing, and 16.51 µs for the skipped fallback dispatch, compared with 494.24 µs for vector Gate/Up. Instrumentation perturbs these times; do not subtract them from the unprofiled benchmark. The XMX kernel dominates its profiled dispatch sum, so packing/fallback alone cannot account for the regression.

Separate compatible hardware-counter runs on queue family 0 reported the following main-kernel medians, in the driver's original counter units:

| Read counter | Vector Gate/Up | XMX Gate/Up |
| --- | ---: | ---: |
| Load Store Cache Byte Read | 24,118,016 | 23,956,608 |
| L3 Byte Read | 24,041,120 | 24,286,912 |
| GPU Memory Byte Read | 5,984,032 | 5,978,944 |

All twelve samples per counter were accepted by the existing counter-validity checks. Similar byte counts rule out a large increase in reported read volume as the explanation. They do not prove compute saturation: memory latency, reduced parallelism, or instruction scheduling can lower throughput at unchanged traffic. These counters are not calibrated peak-bandwidth measurements, and counter-queue timings cannot be combined with the native-queue benchmark to calculate a definitive DRAM bandwidth.

The logical matrix has only three productive activation rows out of eight, and the candidate removes the control's K splitting; these are specific hypotheses for low effective utilization, not measured XMX activity or occupancy. The prior 35-GRF, zero-spill/fill diagnostic rules out observed scratch spilling. EU/XMX activity, stall sampling, and instruction-level evidence are still needed to distinguish the remaining kernel-internal causes.

See [benchmark and profile evidence](../evidence/rfc-arc140t-xmx/benchmark/README.md), [paired benchmark](../src/xmx_decode_bench.cpp), and [separate profiler](../src/xmx_decode_profile.cpp). These measurements preceded the opt-in production integration.

## Production-graph experiment and Mermaid capture

`ZERO_MOE_DECODE_XMX=2` selects the two-way K-split candidate in the real M1 `ModelMoeWeights::record` graph for eligible NVFP4 H2304/I1152/Top-8 projections. Values `1`, `4`, `8` and `16` select the other supported experimental K splits; `0` or an unset variable keeps the control. K16 requires workgroup 128; incomplete K chains return a checked error. Unsupported shapes, Q8 weights and devices without the required matrix/layout support keep their existing paths. Invalid settings return a checked error. Down and its stateful epilogue consume the same FP32 handoff as before.

After the workgroup tuning below, the opt-in candidate defaults to 64 workitems. `ZERO_MOE_DECODE_XMX_WG=32|64|128` overrides the workgroup independently of the K split. The subgroup remains eight; neither setting changes the number of input tokens.

This integration was test-first: the new production recording test initially failed because the graph contained no XMX dispatch. The implementation then passed three complete MoE replays (ordinary input, rejected packing, ordinary input again), with maximum output difference `1.37836e-7`, identical routing, and intact output guards. Routes are produced by the real GPU router; recording does not inspect their uninitialized host contents. Kernel bounds checks precede expert-indexed loads, and graph dependencies publish routes, planes, flags and the handoff.

The candidate now reconstructs the three activation planes after K accumulation. A separate two-way K-split operator run measured vector/candidate medians of 395.45/536.48 µs; four-way splitting measured 394.03/548.67 µs. Both remain slower. These are exploratory operator measurements, not complete-model acceptance. The split candidates use 128 bytes of SLM, respectively 37/36 reported GRFs, and zero spills/fills.

Generate the diagram from actual XMX model execution, including timing and separate cache/OA counter captures:

```sh
ZERO_MOE_DECODE_XMX=2 ./scripts/export_mermaid_decode.sh \
  --prompt-file prompts/qa200.txt --mermaid-global-metrics
```

The resulting [decode diagram](../mermaid/decode.mmd) must contain `inkling_moe_m1_xmx` dispatches. Timing annotations describe this instrumented production graph; they do not establish a paired unprofiled model speedup or model-quality acceptance. The vector fallback remains a recorded conditional dispatch, so its presence alone does not establish how often packing rejected an input.

The initial [WG32 capture](../evidence/rfc-arc140t-xmx/production-graph/decode-wg32.mmd) at context 200 contains **44 XMX Gate/Up dispatches per decode**, 732 total dispatches and 673 barrier calls. Five timing samples report GPU-pass median **85.509 ms**, wall median **85.937 ms**, and mean wall throughput **11.200 tokens/s**. XMX Gate/Up accounts for **31.221%** of summed GPU-pass time; packing and the conditional fallback account for 0.353% and 0.421%. Compiler diagnostics report subgroup 8, 37 GRFs, 128 bytes SLM and zero spills/fills. This is the preserved initial capture; the maintained diagram now shows the optimized variant below.

### Measured workgroup optimization

All nine WG32/64/128 × K1/2/4 combinations passed the fixed numerical screen. The retained configuration uses WG64/K2 and one output tile per subgroup. Moving activation-matrix zero initialization outside K and reading scalar scale headers directly reduces the selected shader to 35 GRFs, 256 bytes SLM and zero spills/fills. Both readonly SSBO views retain the same binding and allocation; no weight expansion is introduced. The [Vulkan Docs MCP check](../evidence/rfc-arc140t-xmx/tuning/vulkan-docs-check.md) verifies descriptor aliasing, `LocalSizeId`, subgroup divisibility and matrix-shape requirements.

Two fresh unprofiled operator processes compare WG32 and WG64 within the same binary and paired harness, with four rotating weight banks, two seconds excluded warmup, 24 AB/BA rounds and sixteen submissions per arm. The complete candidate includes packing and conditional fallback:

| Process | XMX WG32 median, µs | XMX WG64 median, µs | Median paired candidate/control ratio | Q1–Q3 |
| --- | ---: | ---: | ---: | --- |
| Confirmation 1 | 550.08 | 422.38 | 0.7846 | 0.7613–0.8020 |
| Confirmation 2 | 560.06 | 436.27 | 0.7745 | 0.7405–0.8267 |

The paired operator reduction is approximately 22%. The unprofiled production-model pilot runs WG32/WG64/WG64/WG32 in four processes, seed 42, untimed depth 200, tg32, microbatch 64 and three repetitions. Process-mean throughput averages **12.7038 versus 13.2656 tokens/s (+4.42%)**; paired elapsed-time ratios are **0.95190 and 0.96349**. These two process pairs establish a pilot improvement of the XMX configuration, not the RFC's default-path acceptance plus confirmation protocol or full-model numerical quality.

Vector control remains faster in the fresh operator comparison: 395.77 versus 433.99 µs, paired ratio 1.0967. Forced packing fallback has ratio 1.0368. Consequently XMX remains opt-in. Larger output tiles, K64 unrolling and repaired FP16 coefficient arithmetic did not establish a further win; their sources, failures and timings remain visible in the [tuning evidence](../evidence/rfc-arc140t-xmx/tuning/README.md).

The refreshed QA200 diagram executes WG64 in the real production graph: grid `(72,8,1)`, 576 workgroups per eligible projection, 44 XMX projections per decode, 732 dispatches total and 673 barriers. Five instrumented samples report GPU-pass median **76.731 ms**, wall median **77.084 ms**, mean wall throughput **12.958 tokens/s**, and XMX Gate/Up share **26.281%**. D10 reports median **429.062 µs**, p95 **435.833 µs**. These are fresh instrumented observations; the separate unprofiled AB/BA pilot supports the model-performance comparison. Global OA and cache measurements remain separate replays.

The final configure/build/CTest gates report **131 passes and one skip out of 132 tests**, covering all eighteen supported WG/K/output-tile combinations, coefficient preservation, independent references, replay, guards, production GPU routing and checked failure for an unsupported workgroup. The fixed error bound is unchanged.

## Difference from the current implementation

| Area | Present implementation at the baseline revision | Change proposed here |
| --- | --- | --- |
| Device and pipeline setup | Matrix-shape queries, subgroup feature checks, explicit per-kernel subgroup selection, and resource diagnostics | Reuse them; add a candidate to the existing selection and resource tests. |
| Weight preparation | Lossless NVFP4/Q8_0 reordering into K64 panels with K16 payloads | Reuse the same bytes and scale metadata; no new model format or persistent expanded weights. |
| Prefill | Expert-bucketed XMX, activation residual planes, small-job handling, and FP32 fallback | No production change in this proposal. Prefill remains a regression check. |
| M1 Gate/Up | Packed vector arithmetic with FP32 activations; joint Gate/Up projection and SwiGLU output | Compare against the explicit M1 XMX candidate below, including activation packing and fallback costs. |
| M1 Down | Packed projection, ordered expert reduction, and optional ShortConv/residual epilogue | Retain it for the first candidate so the experiment isolates Gate/Up. |
| Integer XMX | Existing experimental INT8 helpers, fragment tests, and megakernel variants | Reuse as research references. Approximate activation quantization is outside production acceptance for this RFC. |
| Measurement | Existing inference benchmark, hotspot reporting, resource tests, and historical A/B experiments | Establish a current control and apply explicit comparison and stop rules. |
| Native backend | Production Vulkan engine | No backend addition unless a specific Vulkan limitation survives the initial experiment. |

The new engineering work is an M1 projection, its dispatch integration, and its proof against the existing control. Enabling XMX, requesting subgroup eight, repacking weights, and separating prefill from decode are already implemented. The current MoE XMX dispatch requires `rows > 1`; merely removing that condition would inherit compaction, packing, and matrix-row assumptions intended for batches. See [MoE dispatch](../src/model_moe.cpp), [weight repacking](../src/model_moe_pack.hpp), and [resource gates](../src/decode_resources_test.cpp).

## Verification of the hardware claims

Intel lists Arrow Lake-H with eight Xe cores, 128 XMX engines, and 8 MB L2. Its comparison with Meteor Lake-H also identifies changes to ray tracing and cache capacity. XMX is therefore a real addition, but describing the suffix “+” as meaning *exactly* reactivated XMX oversimplifies the changes and does not establish how the silicon was enabled. Intel uses the description “Xe + XMX.” [Intel CES 2025 presentation, slide 12](https://download.intel.com/newsroom/2025/client-computing/Intel-CES2025-Performance-Preview-Keynote.pdf#page=12)

Arc 140T belongs to the Xe-LPG+ generation, rather than the Xe2 generation of Arc 140V. The issue supplied with the proposal has a misleading Xe2 title; it is a report about subgroup identification and backend policy, not an instruction-set specification. [Intel GPU issue 1402](https://github.com/IGCIT/Intel-GPU-Community-Issue-Tracker-IGCIT/issues/1402)

Hardware execution width and Vulkan logical subgroup size are separate quantities. Zero has kernels that map one output column to each of eight lanes and also supports logical subgroup 16 for other kernels. Changing a subgroup request requires validating the shader mapping and generated instructions; it does not turn the device into Xe2. See [subgroup selection](../src/vk_subgroup.cpp), [subgroup validation](../src/vk_subgroup.hpp), and [packed decode mapping](../shaders/inkling_moe_decode_tile.glsl).

The llama.cpp restriction is real but specific to architecture and driver. In the inspected source, Intel Xe2 is allowed, and integrated Xe1 is allowed with Intel's proprietary Windows driver. Mesa Xe1 is excluded by that predicate. Consequently, “all non-Xe2 devices disable cooperative matrices” is too broad. This policy does not constrain Zero's own Vulkan backend. [llama.cpp capability predicate at the inspected revision](https://github.com/ggml-org/llama.cpp/blob/59b716523f1ba73be12a9f0f51eb4c072b7fa523/ggml/src/ggml-vulkan/ggml-vulkan.cpp#L18598)

## Correct DPAS arithmetic

The following table is derived from the pinned Intel compiler specification, not measured instruction counts on Arc 140T. In its notation, A is Src2, B is Src1, M is repeat count, N is execution size, and K is depth times operations per channel. Lines 75–84 select four operations when either integer source is eight bits. Applying that rule to Src1 u4/s4 weights and Src2 s8 activations gives K32 at depth eight, conditional on support for that combination. The specification separately warns of platform restrictions. [Intel compiler DPAS semantics and operand restrictions](https://github.com/intel/intel-graphics-compiler/blob/da9290e62ae1ad93d9ee4071888f146c2e9e0a47/documentation/visa/instructions/DPAS.md#L75)

| Spec-derived operand case | K per depth-eight step | Steps per K256 | Steps per K2304 |
| --- | ---: | ---: | ---: |
| INT8 × INT8 | 32 | 8 | 72 |
| Src1 u4/s4 × Src2 s8, if supported | 32 | 8 | 72 |
| INT4 × INT4 | 64 | 4 | 36 |
| FP16 × FP16 | 16 | 16 | 144 |

These are reduction steps for one output microtile, assuming a supported operand combination. They are not counts for a whole projection, execution cycles, or necessarily the number of source-level matrix API calls after compilation. Larger output tiles require additional microtiles. Scale boundaries can require splitting operations further.

Unpacking four-bit weights into INT8 registers selects the INT8 case; storage width does not confer K64. The mixed row applies the documented source-precision rule and does not assert universal native mixed-precision support. Zero checks Vulkan FP16 8×8×16 and INT8 8×8×32 properties; historical Arc 140T logs record those shapes and SIMD8 pipelines. Native depth/repeat/width for the new candidate still require its own machine-code inspection. No native u4/s4-by-s8 instruction has been measured for this RFC. [Preserved capability log](../evidence/rfc-arc140t-xmx/snapshot/build/prefill16-simd8/scheduling/slm/parity.log)

The Gate/Up input width 2304 is nine K256 blocks. The Down input width is 1152, which is four K256 blocks **plus K128**. Both widths divide exactly by K16, K32, and K64. Thus a smaller panel can eliminate the Down tail without padding to K256. The proposed N64 and N128 output blocks both divide 2304 and 1152; that arithmetic alone does not determine the best tile size.

## The actual quantization and memory layout

The checkpoint filename contains Q4_K_XL, but the repository's documented checkpoint uses NVFP4 and Q8_0 expert tensors. Choose kernels from tensor metadata. See [benchmark format reporting](inference-benchmark.md) and [weight loading](../src/model_moe.cpp).

| Format | Stored block | Consequence for an XMX path |
| --- | --- | --- |
| Q4_K | 256 values in 144 bytes, including two FP16 factors and packed scale/min metadata | Preserve subgroup scales and affine minimum correction. One FP16 scale per K256 is a different quantizer. |
| NVFP4 | 64 values in 36 bytes, with four scale bytes and 32 payload bytes | Preserve each K16 scale and the E2M1 value mapping. The nibbles are floating-point codes, not signed INT4 coefficients. |
| Q8_0 | 32 values in 34 bytes | Preserve each K32 FP16 scale and signed payload. |

These layouts are defined in the local [Q4_K codec](../src/q4k_codec.hpp), [NVFP4 codec](../src/nvfp4_codec.hpp), and [Q8 repacker](../src/model_moe_pack.hpp).

NVFP4 can map its significands to exact doubled integer magnitudes `{0, 1, 2, 3, 4, 6, 8, 12}` with signs and a compensating factor. That fits INT8, but it does not directly fit signed INT4 or unsigned INT4 for the complete signed set. Zero already contains this mapping in [the experimental INT8 XMX helper](../shaders/nvfp4_xmx_int8.glsl). Quantizing activations to INT8 introduces a separate numerical change. Different K16 scale products must remain separate, or be reconciled explicitly, before combining integer products.

For Q4_K, an affine weight `w = d*s*q - dmin*m` also contributes a correction proportional to the activation sum for that scale group. A raw integer dot product without the correction changes the result. See [the decoder](../shaders/q4k_dequant.glsl).

The arithmetic `256 × 8 × 4 bits = 1024 bytes` is correct for payload alone. Eight Q4_K blocks occupy 1152 bytes with metadata. The same coefficient count in the current NVFP4 layout also occupies 1152 bytes. Zero already reorders NVFP4 into K64 panels with eight columns, requiring 288 bytes per panel, and Q8_0 into corresponding panels. This is a lossless permutation performed during setup. [Existing repackers](../src/model_moe_pack.hpp)

DPAS requires particular register layouts; a single universal “four bytes along K” rule does not cover every precision. Repacking can reduce runtime shuffles, but generated code must establish what remains. [Intel DPAS operand layouts](https://github.com/intel/intel-graphics-compiler/blob/da9290e62ae1ad93d9ee4071888f146c2e9e0a47/documentation/visa/instructions/DPAS.md)

ESIMD 2D loads require explicit device support, legal dimensions, alignment, pitch, and transform settings. The API's 2048-byte maximum does not make every smaller rectangle legal or guarantee a single hardware message. A 1 KB request can span multiple cache lines. Probe `has_2d_block_io_support` and validate compilation on Arc 140T; retain ordinary block or contiguous loads when unavailable. [Intel ESIMD memory API](https://github.com/intel/llvm/blob/f83652e8ad3b5b2767785ce055d5c12dae770f09/sycl/doc/extensions/supported/sycl_ext_intel_esimd/sycl_ext_intel_esimd_functions.md#load_2d---load-2d-block)

## Review of the proposed Vulkan shader

The proposed 16×16 workgroup tile is a plausible GEMM experiment for a custom quantizer with one weight scale per output column and K256 block. It is not a correct implementation of the checkpoint's NVFP4 or Q4_K layouts, and its M16 memory accesses cannot serve M1 decode directly.

### Subgroup and device setup

`requiredSubgroupSize = 8` is a valid request when supported and enabled for compute. It selects a logical execution contract, not an instruction-selection guarantee. `VkCooperativeMatrixPropertiesKHR` reports dimensions, operand/result types, scope, and saturation; it has no subgroup-size field. Query subgroup-size support separately. [Khronos matrix properties](https://docs.vulkan.org/refpages/latest/refpages/source/VkCooperativeMatrixPropertiesKHR.html)

Subgroup size control is core in Vulkan 1.3, so enabling the EXT extension name is not mandatory when using the core functionality. Enable the required features, check the supported range, stage mask, and workgroup subgroup limit, then attach the required-size structure. If full subgroups are requested, check `computeFullSubgroups` and the X-dimension requirement. [Khronos subgroup size control](https://docs.vulkan.org/refpages/latest/refpages/source/VK_EXT_subgroup_size_control.html)

With subgroup 8, the proposed 32-invocation workgroup contains four subgroups and can cover four 8×8 microtiles. Switching that shader unchanged to subgroup 16 leaves only two subgroups and breaks its output coverage. Its local X size of eight also conflicts with the full-subgroup X-dimension rule for size 16. A subgroup-16 variant needs its own mapping and launch geometry.

Zero already queries the FP16 8×8×16 and INT8 8×8×32 combinations, including accumulator types and scope, and attaches the required subgroup-size structure. See [device capability checks](../src/vk_device.cpp) and [pipeline creation](../src/vk_pipeline.cpp). Confirm actual driver properties on each tested system; a report from one Windows or Mesa version is not a guarantee for every installation. Verify DPAS in generated machine code rather than inferring a one-to-one mapping from the GLSL call.

### Compilation and numerical errors

A local compilation probe using shaderc 2026.1-1 and glslang 16.1.0-1, targeting Vulkan 1.3, rejected the supplied shader because `[[unroll]]` lacked `GL_EXT_control_flow_attributes`. Adding that extension produced SPIR-V. This establishes frontend acceptance only; it does not establish pipeline validity, correct output, or performance. [Khronos loop attributes](https://github.com/KhronosGroup/GLSL/blob/main/extensions/ext/GL_EXT_control_flow_attributes.txt)

| Probe | Pinned frontend and target | Result |
| --- | --- | --- |
| Supplied shader with `[[unroll]]` | shaderc 2026.1-1; glslang 16.1.0-1; `--target-env=vulkan1.3` | Compilation fails without the control-flow extension. |
| Same source with `GL_EXT_control_flow_attributes` | Same versions and target | SPIR-V generation succeeds; pipeline validity and execution remain untested. |

The emitted SPIR-V requires `Int8`, `StorageBuffer8BitAccess`, `StorageBuffer16BitAccess`, `VulkanMemoryModel`, and `CooperativeMatrixKHR` capabilities. The host checklist must therefore cover the corresponding features, including `shaderInt8`, `storageBuffer8BitAccess`, `storageBuffer16BitAccess`, `vulkanMemoryModel`, and `cooperativeMatrix`, rather than merely enabling two extension names. The two small storage-buffer element types account for the storage requirements. [Khronos storage extensions](https://github.com/KhronosGroup/GLSL/blob/main/extensions/ext/GL_EXT_shader_16bit_storage.txt)

| Finding | Required correction |
| --- | --- |
| `scale[tile_n * 9 + blk]` is multiplied across the entire 8×8 accumulator | Apply the correct scale to each output column. For equal integer sums of 256 and column scales 1 and 2, the expected outputs are 256 and 512; the proposed scalar multiplication produces 256 for both. |
| INT8 activations have no declared quantization scale | Define their units. To reconstruct real activations, include their scale, and zero-point correction when applicable. Per-row or per-group activation scales must also follow their own boundaries. |
| `int(nibble) - 8` is labeled signed INT4 | This is offset-binary decoding. Two's-complement signed INT4 requires sign extension, for example `q = u < 8 ? int(u) : int(u) - 16`. NVFP4 instead requires its floating-point code mapping. |
| One weight scale is assumed for each K256 block | Use this only for that custom format. Preserve the checkpoint's K16 NVFP4 scales or Q4_K scale/min groups and corrections. |
| All sixteen activation rows are read, and M is unused for bounds checks | Require complete M16 tiles explicitly or implement masked staging and stores. M=8 and M=1 are not safe inputs to this shader as written. |

INT8 multiplication here accumulates into INT32; conversion and scaling then accumulate into FP32. That conversion is legal cooperative-matrix syntax. It is not an INT8 matrix operation with a native FP32 accumulator.

Column-major B loading is appropriate for weights stored as `[output_column][K]`. Prefer flat shared arrays to make offsets and bounds explicit: load A at `((sg_id / 2) * 8) * 256 + k_step`, and B at `((sg_id % 2) * 8) * 256 + k_step`, each with stride 256. The proposed row-array expressions compile with the tested frontend; the flat representation makes the complete backing allocation visible. Fragment component ownership remains implementation dependent, so `gl_SubgroupInvocationID` is not a portable column index for applying scales. Use a validated target-specific mapping or a scaled store/reload epilogue. [Khronos cooperative matrix GLSL specification](https://github.com/KhronosGroup/GLSL/blob/main/extensions/khr/GLSL_KHR_cooperative_matrix.txt)

### Staging and decode claims

Both `shA` and `shB` contain 4096 one-byte elements, for 8 KiB of logical staging altogether. Query the actual shared-memory limit and inspect the compiled allocation. Sharing allows reuse between subgroups, but adds writes, reads, and two workgroup barriers per K256 block. In this 2×2 arrangement each staged operand panel serves two subgroups. Compare against direct register loading and unpacking; neither approach is universally faster. Unrolling all nine outer blocks can also increase code size and register lifetimes.

The claim “one uint is 64-byte aligned” confuses payload size with address alignment: one uint is four bytes. Coalescing across invocations depends on their collective addresses. The quoted prefill performance superlative therefore needs measured evidence, even after correctness is repaired.

`dotPacked4x8EXT` computes four eight-bit products, not eight four-bit products. It requires `shaderIntegerDotProduct`; check the acceleration property for the actual signedness combination as well. Four uints per lane represent sixteen INT8 values; nine iterations cover 144 values per lane, or 2304 across sixteen lanes. That coverage needs an explicit K partition, output ownership, reduction, unpacking, and scale handling. [Khronos integer dot product GLSL](https://github.com/KhronosGroup/GLSL/blob/main/extensions/ext/GLSL_EXT_integer_dot_product.txt), [Vulkan acceleration properties](https://docs.vulkan.org/refpages/latest/refpages/source/VkPhysicalDeviceShaderIntegerDotProductProperties.html)

A packed integer-dot GEMV is therefore a useful additional experiment, not an automatic exact replacement for the existing FP32-activation NVFP4 path. Quantizing those activations changes its numerical contract. Compare it with the current packed FP32 vector kernels under both subgroup 8 and a correctly mapped subgroup 16 variant.

## Why decode differs from prefill

For one sequence, each selected expert receives one token row. Eight selected experts have eight different weight matrices, so they cannot fill the M dimension of one ordinary shared-weight GEMM. They can provide independent jobs for scheduling. Multiple token rows help XMX only when they use the same expert, as in expert-bucketed prefill or a suitable multi-sequence workload.

Zero explicitly selects its batched XMX path only when `rows > 1`. For the target shape and top-eight routing, decode can use `inkling_moe_gate_decode` and `inkling_moe_down_decode`, subject to capability checks. These kernels read the packed weights using vector arithmetic; the Down kernel can combine expert reduction and the stateful epilogue. A replacement must include those functions in its comparison. [MoE dispatch selection](../src/model_moe.cpp)

The existing [FP16 XMX shader](../shaders/inkling_moe_xmx.comp) uses an 8×16 activation fragment and a 16×8 weight fragment. Its multiple activation planes help preserve FP32 input information. A direct switch to one FP16 plane or quantized INT8 activations would change accuracy. The repository already has [XMX experiments](../shaders/moe_xmx_megakernel.comp) and [fragment tests](../shaders/xmx_int8_simd8_map.comp); their existence does not establish a production M1 advantage.

An XMX decode experiment can investigate smaller native repeat counts or productive use of matrix rows for activation decomposition. A generic M8 implementation padded with seven unused token rows must account for the wasted work. Vulkan matrix shapes and ESIMD instruction access may differ, which is a reason for a contained native experiment if Vulkan proves limiting.

## Cache and bandwidth model

A single FP32 activation row of width 2304 is 9216 bytes; sixteen rows occupy 144 KiB. These fit within an 8 MB capacity, but capacity is not residency. Neither the proposal nor the current engine establishes a mechanism to pin these allocations in L2. Cache hints do not supply a residency guarantee. Activations also change between layers and loop passes.

For hidden width H=2304 and expert intermediate width I=1152, one expert has `3*H*I = 7,962,624` Gate, Up, and Down coefficients. At 36 bytes per 64 values, an all-NVFP4 expert occupies 4,478,976 bytes. Eight selected experts require 35,831,808 bytes, or about **34.17 MiB per MoE invocation**, before routing and other tensors. This is a format-based calculation; mixed Q8_0 experts increase it.

For a 12-block core traversed three times, the same assumption gives an order-of-magnitude estimate of **1.20 GiB of expert-weight reads per generated token** if every selected matrix is fetched once per invocation from DRAM. This conditional estimate excludes boundary blocks, dense projections, the LM head, KV traffic, and repeated kernel reads. It is not a measured DRAM count. Read the actual loop bounds, passes, and formats from GGUF metadata; sharing stored weights does not remove their repeated execution. [Model configuration](../src/model_weights.cpp)

At M1, the order-of-magnitude useful arithmetic intensity is `2 / (36/64) = 3.56` FLOPs per stored NVFP4 weight byte, counting a multiply-add as two operations. The 36-byte denominator already includes the four scale bytes; it assumes each block is read once with full byte utilization and excludes other traffic. For Q8_0, `2 / (34/32) = 1.88` FLOPs/byte, about half as much. Repeated reads and unused cache-line bytes reduce effective intensity, while cache reuse changes the DRAM denominator. This supports bandwidth-plausible, not bandwidth-proven. XMX does not reduce weight bytes by itself.

Use the lower-bound model `t_gpu >= max(bytes_from_DRAM / effective_bandwidth, operations / effective_compute_rate)` and measure both inputs. Kernel scheduling, dependencies, and synchronization add costs. More XMX utilization helps only to the extent that arithmetic or associated instruction overhead limits the current execution.

## Existing evidence and its implications

The following are historical observations from the preserved workspace. Each belongs to its recorded revision, fixture, and timing boundary. They guide experiment selection; they do not replace a fresh control at `f4c81c3`. The table is preserved verbatim in the [evidence snapshot](../evidence/rfc-arc140t-xmx/snapshot/docs/historical-evidence.md). Its original `build/` links identify provenance; the snapshot mirrors the selected files for a clean checkout. See the [archive inventory and limitations](../evidence/rfc-arc140t-xmx/README.md).

| Evidence | Observed result | Implication for this proposal |
| --- | --- | --- |
| [M1 hotspot report at 363c44c](../build/decode-hotspots-363c44c/report.md) | Gate/Up 17.917 ms, 23.95% of the GPU pass; Down 9.544 ms, 12.76%; the two attention-projection families together 22.08%; LM head 9.76% | Gate/Up is a justified first target. Recheck these shares on the current graph and each context depth. |
| [Further M1 MoE trials](../build/moe-further/report.json) | Selected address-carry Gate and Down changes improved repeated native tests, while whole-model comparisons remained indistinguishable. Cooperative input/weight SLM variants were slower. | Existing vector tuning is substantive. Do not restart a generic SLM or address-arithmetic sweep without a new mechanism. |
| [Q8 decode comparison](../build/q8-moe-decode/summary.json) | Packed SIMD8 Q8 Gate and Down improved by paired ratios about 1.079 and 1.154; NVFP4 controls tied. SLM-free Q8 alternatives were slower. | Treat format-specific winners separately. Removing SLM is not inherently an improvement. |
| [Dense decode follow-up](../build/dense-decode-next/report.json) | Candidate reverted after rotating-weight and representative-model regressions; the production baseline was restored | A warm matrix win or a result within an old 2% slowdown band is insufficient. Representative-workload nonregression is required. |
| [M8 versus M16 XMX analysis](../vulkan-asm.md#what-the-experiments-actually-showed) | Original M16 reduced L3 reads from 2.637 to 1.748 GB but kept external reads near 191 MB and increased diagnostic layer time from 27.57 to 38.88 ms. Fresh M16 did not beat M8 in matched runs. | Cache-level traffic reduction, matrix size, and lower register usage cannot establish a token-latency win. These are prefill-layer results, not M1 measurements. |
| [M16 pair resource log](../build/prefill16-simd8/scheduling/pair/resources.log), [preload log](../build/prefill16-simd8/scheduling/pair-preload/resources.log) | These later local logs record resource-gate failures, including 69 and 77 GRFs against the trial's 64-GRF limit | The earlier CPU-only status in the scheduling README and assembly document is incomplete. Compilation is not qualification. |
| [SLM timing CSV](../build/prefill16-simd8/scheduling/slm/candidate-bench-first-verified.csv), [M8 control CSV](../build/prefill16-simd8/scheduling/slm/baseline-bench-first-verified.csv) | The later verified-label files contain 21 layer samples per arm; medians are 40.54 versus 27.55 ms. Reverse-order files also favor M8. | Shared decoded weights have already been explored in prefill. These local CSVs are evidence against assuming a win, not full-model acceptance or a conclusion about M1. |

The old hotspot shares imply an order-of-magnitude Amdahl illustration: halving Gate/Up alone would save about 12% of GPU time, or roughly 1.14× GPU throughput before added packing and host costs. This assumes the old attributed share remains applicable and all other costs stay fixed. It is not a current measured ceiling or forecast. The same report records a Vulkan/Level Zero LM-head counter discrepancy, so its GPU-memory byte column must not be used as a calibrated DRAM ceiling.

When carrying a historical result forward, retain the source/SPIR-V hashes, dispatch identity, model formats, queue family, correctness coverage, timing boundary, and arm order. The [preserved decode gap audit](../evidence/rfc-arc140t-xmx/snapshot/build/decode-gap-audit/report.json) also identified query-reset flush overhead in instrumented runs. Separate profiling from acceptance timing. Evidence preservation is mandatory gate 0 below, rather than a later recommendation.

## First kernel hypothesis

Hypothesis: for NVFP4 M1 Gate/Up, matrix arithmetic over three activation residual planes can reduce unpacking/vector arithmetic overhead enough to pay for one activation-pack dispatch and different K scheduling. This changes computation rather than merely renaming the existing vector path. It leaves selected weight bytes unchanged and does not assume reduced DRAM traffic.

### Shape and host shader contract

| Parameter | Initial candidate |
| --- | --- |
| Eligibility | M=1, H=2304, I=1152, Top-8, packed unsharded NVFP4 weights, supported FP16 XMX shape, and validated Arc 140T ANV fragment mapping |
| Launch | Local size `(32,1,1)`, required subgroup 8, four subgroups per workgroup; grid `(72,8,1)` |
| Output ownership | One subgroup owns four Gate and four Up columns for one route; four subgroups produce sixteen intermediate channels per workgroup |
| Matrix operation | A: FP16 8×16; B: FP16 16×8; product: FP32 8×8 |
| K traversal | 144 K16 panels, grouped by the existing K64 weight layout; retain each K16 scale |
| Activation scratch | Three FP16 planes for one 2304-element row, 13,824 payload bytes, plus a validity word and allocator alignment |
| New production-path work | One activation-pack dispatch, its visibility dependency, and candidate Gate/Up; no expert compaction or weight repack on replay |
| Down and state | Existing Down kernel, route order, reduction, ShortConv, residual, and history publication |

The grid follows from `1152 / (4 channels * 4 subgroups) = 72` workgroups per route. It deliberately removes the current sixteen-chain K split for this first comparison. That increases each subgroup's serial K work and can lose latency hiding; a smaller invocation count is not evidence of a win.

Use the existing [FP16 splitting helper](../shaders/inkling_fp16_parts.glsl) to construct `x = high + middle*2^-12 + low*2^-24`, checking exact representability. In each A fragment, rows 0, 1, and 2 hold those planes and rows 3 through 7 are zero. Each B column holds one existing decoded NVFP4 Gate or Up K16 panel. Reuse the existing scaled-weight construction only after checking its finite range and reference error on the selected format. Three of eight matrix rows carry useful values; the other five are overhead.

The decomposition's admitted-input error budget is **zero**, independently of the projection's `2e-5` oracle bound. Three planes reuse the existing checked representation and fallback machinery; this is not a claim of a universal 33-bit mantissa. Two binary16 planes need not retain all 24 FP32 significand bits and have a smallest scaled subnormal quantum of `2^-36`; the third extends that quantum to `2^-48`. For example, `2^-40` can be represented by the third plane but not by the first two. Three planes still do not cover every FP32 exponent: the existing test deliberately rejects `2^-80`. A fourth plane would extend the quantum to `2^-60`, consume more matrix rows, and still not cover all FP32 values. It is not justified before measuring the three-plane rejection rate. The actual pack flag, an independent exact reconstruction check on admitted finite inputs, and explicit signed-zero/nonfinite tests determine eligibility. See [the existing packing test](../src/model_moe_test.cpp) and [the splitting helper](../shaders/inkling_fp16_parts.glsl).

For each K16 panel, perform one matrix multiply with zero accumulator, reconstruct its three output planes in the existing explicit FP32 FMA order, then add the reconstructed panel to the projection sum. Retain the current Gate/Up global scale and SwiGLU expression. On the validated SIMD8 mapping, lanes 0 through 3 own Gate columns and lanes 4 through 7 own matching Up columns. Store exactly one FP32 handoff value per route/channel. Do not sum different experts into a shared matrix.

This operation order differs from the vector kernel's K chains. The Vulkan specification permits implementation-dependent operation order and internal precision for `OpCooperativeMatrixMulAddKHR`; the Vulkan Docs MCP confirms this in “Precision and Operation of SPIR-V Instructions.” Byte identity with the vector FMA tree is not guaranteed. Reduction order, scaled-weight narrowing, intermediate precision, denormal handling, and residual-plane recombination can change rounding. A finite `1e-7` handoff difference passes the current threshold; an error above `2e-5` does not. [Vulkan SPIR-V environment](https://docs.vulkan.org/spec/latest/appendices/spirvenv.html#spirvenv-precision-operation)

Test K16 scale preservation independently before the projection: for all nibble codes and finite scale encodings admitted by the candidate, compare decoded coefficients against the independent codec. Keep the existing lossless-format tests and distinct adjacent K16 scales with one-hot activations. Then require finite complete handoff values with maximum absolute error at most `2e-5` against the control, and retain the independent CPU-reference bound. Guards, route indices, state positions, and writer ownership remain exact structural checks. Differing floating-point bytes alone no longer stop tuning.

Keep the existing input and output buffers: binding 0 remains the original FP32 activation row, binding 1 the packed weights, binding 6 the FP32 `SituHandoff`, and bindings 8/9/10 the parameters, routes, and Gate scale. For a separate candidate module, bind the three planes at binding 12 and their validity word at binding 11. A direct pipeline needs at least thirteen storage bindings; production `KernelBatch::add` already supplies sixteen and validates the device limits, so the recorded screen reuses that contract. The original FP32 row remains available to the fallback. This candidate layout does not change the ABI of the existing shaders.

The pack dispatch overwrites all planes and the flag on every replay. The recorded compute dependency publishes both to the candidate. A nonzero flag causes a uniform candidate-workgroup return; a complementary fallback handles that row using the original input. The predicates must select exactly one writer of each handoff element. The existing compute dependency then publishes `SituHandoff` to Down. No cross-workgroup polling or new producer/consumer atomic protocol is needed.

Reuse shared specialization-ID macros and the existing checked pipeline factories. Keep the existing path for Q8_0, other shapes, reduced draft routing, sharded weights, unsupported capabilities, and failed packing. Resource or pipeline-creation failures must remain explicit; they must not silently make a benchmark measure the control while claiming to measure the candidate.

### Ordered experiment gates

0. **Preserve evidence before implementation.** Verify the [tracked snapshot manifest](../evidence/rfc-arc140t-xmx/SHA256SUMS), retain the historical table verbatim, and resolve its original paths through the mirrored archive. Selected reports, resource logs, timing CSVs, and harness-source snapshots are now preserved. Before the numerical screen, add its fixtures and a buildable harness to maintained test/tool targets, with source revision and shader hashes. Archived old scripts have absolute workspace dependencies and are provenance, not a clean-checkout build path. Gate 0 passes only when the new screen can be built from tracked sources and the selected historical evidence remains readable without `build/`.
1. **Establish the control.** Freeze the current revision, tree diff, fixture or model identity and formats, SPIR-V, driver, runtime overrides, and active graph. The numerical stage uses the production vector projection on the same recorded fixture. After numerical acceptance, reconcile historical hotspot attribution with a current separate profile and retain fresh unprofiled model benchmarks at depths 0, 256, and 2048 when within capacity. Do not spend the model timing budget on a candidate already rejected numerically.
2. **Screen numerical behavior through red–green tests.** First add failing tests for dispatch and packing/fallback contracts; then implement the minimal candidate. Preserve the existing lossless-decomposition/format checks, exact guards and routing indices. Require finite values and maximum absolute handoff error at most `2e-5` against the vector control, plus the independent CPU-reference bound. Cover zero, cancellation, alternating signs, scale extremes, nonrepresentable activations, reordered experts, and replay. Record bit differences diagnostically; reject only failed numerical or structural gates.
3. **Check resources and dispatch.** Verify required subgroup eight, actual DPAS, register and SLM statistics, zero spills/fills, grid and output ownership, fresh pack flags, and intended fallback execution. The source control budget is at most 24 GRFs and 512 bytes SLM for NVFP4 Gate/Up, or 32 GRFs and 512 bytes for Q8_0. Record measured current-control values in gate 1; these source limits are not measurements. The candidate's initial 64-GRF ceiling is deliberately generous (about 2.7× the NVFP4 control limit) and permits 256 bytes of Gate/Up SLM for the retained WG64 variant (tested variants are bounded by four bytes times workgroup size times output-tile count, at most 1024 bytes). It is an experimental stop limit, not a performance or occupancy target. [Existing resource contracts](../src/decode_resources_test.cpp)
4. **Compare complete Gate/Up.** Time packing, dependencies, candidate, and any fallback together. Include both cached and rotating real expert sets with identical routing. Keep all failed arms and separate host completion from GPU timestamps.
5. **Validate the model.** Check complete visible logits, greedy IDs, KV/ShortConv state, reset/replay, and unchanged prefill dispatch. Then run the complete decode benchmark with profiling disabled. Integration costs and regressions decide adoption.

Only after these gates pass should a second trial alter subgroup size, output geometry, K scheduling, or staging. Change one mechanism per trial. K128/K256 grouping must retain all K16 scales; Down remains out of scope for the first candidate. An ESIMD trial needs a documented missing Vulkan shape or adverse generated instruction sequence, plus a complete interop-cost comparison.

### Required TDD sequence

Each implementation package follows **red → green → performance tuning/refactoring**. The first implementation does not begin with a tuned shader and tests written afterward.

1. **Red:** Add colocated tests for the new behavior in the owning modules. Exercise dispatch eligibility and descriptor count, admitted-input reconstruction, K16 scale boundaries, exactly one handoff writer, rejected-input fallback, stale-flag prevention on replay, and complete output guards. Keep the CPU reference independent. Record the expected failure against the current implementation; a missing toolchain, unrelated compile error, or unsupported test device is not the intended red result. Do not write a failing test that demands DPAS reproduce an arbitrary FMA reduction by assumption: the equivalence screen measures that feasibility and must report a valid negative result.
2. **Green:** Implement the smallest candidate and host integration that satisfy those behavioral tests. Run numerical screening with the production dispatch/submission/readback modules. Stop on a failed fixed tolerance or structural test; do not increase the tolerance to accommodate an optimization. The user's removal of bit identity is implemented as an explicit contract change with a failing test first. Add a regression test for any defect discovered while implementing the solution.
3. **Performance:** Only after green and resource gates pass, establish candidate timing and change one scheduling or layout mechanism per trial. Keep correctness tests fixed; use separate benchmark runs for warmups, rotating weights, and timing samples. A faster kernel that violates the fixed numerical or structural contract is a failed trial.
4. **Refactor:** With tests green, simplify successful code while preserving the same ABI and numerical expression trees. Rerun affected correctness/resource checks, and repeat performance comparisons when the refactor changes generated code, dispatches, allocation, or synchronization. Keep a clean negative result rather than integrating a tie or regression.

Use the existing test owners [model_moe_test.cpp](../src/model_moe_test.cpp), [model_moe_pack_test.cpp](../src/model_moe_pack_test.cpp), and [decode_resources_test.cpp](../src/decode_resources_test.cpp); add a colocated candidate-specific test module if the screen would otherwise overload those responsibilities. Routine CTest cases remain short and deterministic, without timing loops, warmups, or cache eviction. Implementation, correctness fixes, and tuning all retain the repository's exception-free checked-error contracts.

## Decisions and remaining measurements

| Question | Decision in this RFC | Evidence still required |
| --- | --- | --- |
| Which component comes first? | NVFP4 M1 Gate/Up; retain Down and all other model paths | Current profile confirming a material share at the tested depths |
| Which layout and tile? | Existing K64 weights, K16 matrix steps, subgroup eight, four subgroups per workgroup | Numerical feasibility, actual resource allocation, and complete dispatch latency |
| Which output contract? | Finite handoff within `2e-5` and existing module-level numerical bounds; exact structural invariants | Full handoff error metrics, independent references, state and model validation; bit differences are diagnostic |
| What INT8 error is acceptable? | No additional activation-quantization error is accepted by this RFC | A separate proposal can reuse the fixed 32-prompt corpus but must ratify explicit agreement and drift limits, as sketched below; it cannot relax this RFC's tests |
| How much speedup justifies integration? | At least 2% repeated complete decode latency reduction at the primary depth, plus demonstrated nonregression at the other depths and prefill workloads | Fresh paired samples and uncertainty estimates under the protocol below |
| When is a backend added? | Only after a specific Vulkan limitation and an interop-inclusive win | ISA/shape evidence, correctness, memory ownership, and end-to-end timing |

The remaining items are measurements and pass/fail results, not unspecified architecture choices. A negative numerical result or a timing tie is a valid outcome: retain the existing kernel and record why the hypothesis failed.

Level Zero supplies device execution and memory management; it does not by itself generate a DPAS kernel. A native backend also needs a compiler route, buffer ownership, synchronization, and error propagation compatible with Zero. Compare the complete Vulkan-to-native-to-Vulkan handoff if mixed execution is proposed.

## Correctness and acceptance

Write colocated tests before an implementation change. Use an independent CPU reference and the production dispatch, submission, and readback path. Cover NVFP4 and Q8_0, both reduction widths, scale boundaries, all eight routing slots and their order, zero and extreme activations, replay, output guards, fallback selection, and the fused state update. Include Q4_K only if that format is actually added to the candidate path.

For acceptance on the default decode path, require finite complete Gate/Up handoff values within maximum absolute error `2e-5` against the frozen control and retain the independent CPU-reference check. Existing module-level numerical tests apply to downstream floating-point state and visible logits; a local handoff bound does not establish a model-level error bound. Check discrete route indices, state positions, guards and ownership separately. Report maximum absolute and relative errors, differing-element counts, and nonfinite values. Byte identity is a diagnostic rather than a prerequisite. INT8 activation quantization remains a separate algorithmic proposal; it cannot silently expand these bounds.

For model validation, use fixed input-token replay as well as greedy generation. Cover at least 32 fixed prompts, including the existing QA200 and stress570 cases, with 256 continued decode steps each within model capacity. Measure errors in every visible logit vector and final KV/ShortConv state, then reset and replay using the existing numerical test contracts. Report greedy-ID agreement and divergence positions. Fix corpus token IDs and hashes before comparing arms; a different greedy continuation must not cause later numerical comparisons to silently use different inputs.

For each retained candidate, inspect subgroup mapping, registers, SLM, DPAS instructions, and zero spills/fills. Keep host subgroup requests consistent with the shader ABI and shared specialization IDs. Preserve the `SituHandoff` SSBO publication and acquisition contract, including uniform abort behavior if a fused producer/consumer design is used. Retain the `Result`/`Status` error model and exception-free C++. Add candidate-specific resource checks without raising the existing control-kernel limits. Limit initial incremental GPU scratch to 16 KiB for the shared three-plane row and validity flag, including buffer alignment; permit no persistent expanded-weight copy or per-expert activation duplication.

Run the repository gates after implementation:

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

Use the existing [inference benchmark contract](inference-benchmark.md). For example, run each revision from the repository root with the same model, seed, context depth, repetitions, batching, power settings, driver, and output policy:

```sh
./build/zero-bench -m /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  -p 0 -n 128 -d 256 --seed 42 -r 5 -o json \
  > build/rfc-decode-baseline.json
```

Run the candidate with the identical arguments and a separate output filename. Use depth 256 as the primary case, depths 0 and 2048 as secondary cases when supported, and prefill lengths 200 and 570 with the same physical capacity in both arms. Record all decisions before running the comparisons. The historical throughput in the benchmark documentation is context, not a contemporaneous control.

Collect at least twelve independently warmed process pairs per configuration, with six AB and six BA pairs in alternating order. Each process retains the five repetitions and their raw elapsed times. For each pair, form `r = candidate mean seconds per token / control mean seconds per token`; report the median paired ratio and a 95% percentile bootstrap interval using 20,000 fixed-seed resamples of the twelve process pairs. Process pairs, rather than individual tokens, are the resampling units. Preserve every valid pair; record thermal, power, or external-workload interference and rerun the complete affected block instead of dropping slow samples selectively. Serialize device work with the existing benchmark lock.

The primary performance gate requires a median ratio at most 0.98 and an interval upper bound at most 0.98, followed by a second independent balanced confirmation block. Secondary decode and prefill cases require demonstrated nonregression: median ratio at most 1.00 and interval upper bound at most 1.00. An interval crossing 1.00 leaves nonregression unresolved. Predeclare whether to allow one extension to 24 process pairs; if still unresolved, retain the control instead of repeatedly sampling until a pass appears. A result within a 2% slowdown band does not qualify as nonregression. These are proposed acceptance thresholds, not existing measured outcomes.

The 2% value is a conservative **acceptance margin**, not the smallest detectable effect. The entire interval must establish that margin, so a point estimate of 2% normally will not pass; a larger effect or lower variance is needed. The initial twelve pairs cannot guarantee statistical power. The primary case needs at least 24 process pairs (48 process launches) across the initial timing comparison and independent confirmation if it passes; an allowed extension can raise that to 36 pairs (72 launches). Secondary configurations each start with twelve additional pairs and may extend once to 24. Freeze this budget before timing; these counts exclude diagnostic, numerical, and warmup-only runs.

Report packing and fallback dispatch counts, candidate eligibility by format/layer, fallback frequency, incremental memory, and startup cost. Reject a default-path candidate that silently loses eligibility, adds a new weight repack on replay, or regresses representative fallback workloads. A driver or fallback mismatch invalidates the run rather than becoming a slow sample of the intended candidate.

At primary depth 256, require the candidate to execute at least 95% of statically eligible NVFP4 route invocations, with the packing/numerical fallback handling at most 5%. Count eligibility from control metadata before representability checks: M1, target shape, Top-8, packed unsharded NVFP4, and supported device mapping. Do not remove rejected rows from the denominator. One selected route in one Gate/Up invocation is one unit, rather than one workgroup. Report both this ratio and the statically eligible share of all Gate/Up routes so Q8 exclusions remain visible. Dispatch logs or screen-only instrumentation must verify execution; correctness from always running the fallback cannot pass. Forced-invalid test fixtures are exempt from the 95% workload floor, but still require exact fallback and separate nonregression checks.

Collect diagnostic traces in separate runs. The existing diagnostic command is:

```sh
./build/zero --profile-hotspots \
  --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf --steps 32 \
  > build/rfc-decode-hotspots.txt
```

Its modeled traffic is not a hardware bandwidth counter, and its profiling workload differs from `zero-bench`. Use it to locate costs, not to substitute for the throughput comparison. [Hotspot measurement implementation](../src/model_hotspots_report.cpp)

Adopt a candidate only after correctness, resource, memory, and paired performance gates pass. Report kernel device time, complete token latency, tokens per second, memory overhead, and setup cost separately. A faster isolated dot product or higher XMX occupancy is insufficient. Preserve rejected and indistinguishable results with their exact scope, rather than turning a local gain into a model-level claim.

## Shape of a separate approximate proposal

Reuse the fixed 32-prompt corpus and token replay protocol instead of inventing a new corpus merely for INT8. The unresolved decision is the allowed difference from the exact control. An illustrative proposal could require at least 99.9% teacher-forced top-1 agreement across all 8192 decode positions, at least 99% within each prompt, maximum absolute visible-logit drift of 0.01 at every position, and normalized RMS drift at most 0.001. Define normalized RMS as `RMS(candidate - control) / max(1, RMS(control))`, over the same visible vocabulary. Exact routing/fallback safety and all state invariants still apply.

These are concrete starting values for review, **not approved thresholds for this RFC**. State tie-breaking and measure agreement at identical input prefixes; also report free-running first-divergence positions and complete continuations, because teacher-forced agreement does not guarantee identical generation. Ratify the limits before approximate timing, evaluate near-tie cases explicitly, and supplement the existing corpus if it lacks relevant activation/scale coverage. An approximate candidate must not replace the exact control through a tolerance change in the current tests.

## Outcome sought

The first implementation should establish whether the specified M1 Gate/Up XMX geometry can preserve the production output contract and improve complete decode latency after packing. If either test fails, retain the current vector implementation and document the limiting numerical or execution behavior. K256 alignment and a native backend remain subsequent hypotheses requiring specific evidence.
