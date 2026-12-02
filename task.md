# Zero-Copy LLM Inference Engine

## Active milestone — continuous bounded startup loading

Work in `/home/aras/workspace/zero-startup-stream`, branch
`perf/startup-stream`, from frozen `ec117e0`. Optimize expert weight loading on
the Arc 140T without changing packing or inference arithmetic. Keep the two
128 MiB staging slots bounded, retire per-slot command/descriptor/parameter
resources with timeline semaphores, and batch Gate/Up and Down through a
physical-layer completion boundary. The user's priority is continuous loading
without the periodic 7–8% pauses. Preserve the synchronous preparation APIs
and a synchronous fallback when timeline semaphores are unavailable.

Test slot reuse, mixed shader batches, odd scale boundaries, error rollback and
resource destruction before implementation. Compare allocation strategies on
the actual machine; retain one bounded slab of allocation lookahead if eager
whole-model reservation regresses. Do not select upfront whole-model allocation
or increase the staging memory budget. Use a 256 MiB preferred slab, with larger
individual SSBOs receiving exact backing through the same lookahead worker.
Allocation workers must join before their arena/context is destroyed, return
checked errors, and preserve exact planned
binding offsets and shared buffer ownership.

Require configure/build/full serial CTest, every real quantized tensor against
the independent CPU packer, and byte-identical visible logits for ordinary and
packed prefill plus two M1 continuations against the frozen baseline. Measure matched file-cache cold
startup pairs in both arm orders with `scripts/compare_startup.sh --cache cold`;
keep ordinary model load measurements separate from diagnostic startup traces.
Timestamp actual terminal progress frames to verify maximum mid-load pauses;
report total-time variation without making smoothness depend on a speedup claim.
Create one milestone commit after correctness and the progress checks pass.
Keep raw trials, binary/shader hashes and comparison evidence in
`build/startup-stream/`. Leave the original workspace and its edits untouched.

### Captured streaming results and current validation state

The selected streaming policy retains two 128 MiB input slots, with separate
command buffers, descriptor pools and parameter records. Timeline values retire
each slot before reuse. Gate/Up and Down jobs share the input ring and complete
at the physical-layer boundary, including failed initialization. Integer packing
and all inference shaders are unchanged. Allocating one preferred 256 MiB slab
ahead also covers larger individual SSBOs with exact-sized backing. The first
allocation is synchronous; only the next planned backing is prepared ahead.

Actual terminal frames were captured through a PTY and timestamped by the C++
helper `build/startup-stream/progress_stamp.cpp`. Both arms used file-scoped
cache drops checked with mincore, the same `hi` prompt and one generated token.
During `Loading weights`, excluding initial 0% setup, the observations were:

| Terminal progress metric | Frozen baseline | Selected streaming |
| --- | ---: | ---: |
| Longest interval between rendered frames | 490 ms | 216 ms |
| Intervals over 250 ms | 8 | 0 |
| Longest interval including initial 0% setup | 490 ms | 272 ms |

These are real completed-byte updates, with the original 80 ms terminal redraw
throttle. No animated or estimated progress was added. One capture pair is
evidence of improvement, not a guarantee of zero delays on every disk/cache
state. Raw frames and derived statistics are in `smooth/*-progress.{tsv,json}`.

A separate candidate-first diagnostic startup pair gives 11,272.318 ms baseline
and 9,491.971 ms selected. Earlier larger-slab variants had mixed ordinary-load
results; a universal startup speedup has not been established. The acceptance
priority is avoiding the periodic pauses. `smooth/profile/` retains this pair.

The weight backing allocation total is exactly 17,263,355,904 bytes in both arms.
The policy changes nine large allocations into 52 smaller planned backings;
it does not duplicate weights. Total cumulative Vulkan allocation bytes increase
by only 16,384 bytes for the second slot's parameter buffer. Process peak host
RSS in this profile is 317,665,280 versus 317,730,816 bytes; this excludes unmapped
Vulkan backing and is not a total physical-memory measurement. There are still
149 submissions; staging bounds preclude reducing this to 24 without a different
upload design. Extra tensor splits increase dispatches from 294 to 318.

Upfront single-slab and upfront nine-slab reservations took roughly 14–15 s and
were rejected. A 512 MiB-per-slot trial reduced submissions to 56 but is also
excluded: the user did not want a larger staging budget. Original 128 MiB
staging, bounded lookahead and smaller allocation requests are selected.

After GPU access resumed, configure/build and all 85 serial CTests passed on
the final selected streaming implementation in 44.85 s. A missing-router test
first demonstrated an invalid-device cleanup abort, then passed after arena
teardown was ordered before destruction of the context moved into the runner.
All 194 real quantized tensors (17,466,402,816 source bytes) were rechecked on
the final slab policy and matched the independent CPU packer. Ordinary
M8 plus packed prefill with 64 active rows and default capacity 256 preserved
all visible logits and two M1 continuations byte for byte. The existing parity
helper's `64` argument enables packed prefill; it does not explicitly request
a capacity-64 graph. Both logits and token IDs were rechecked against the frozen
baseline on the final allocation policy; all match. Resumed validation logs,
outputs and binary/shader hashes are in `build/startup-stream/resumed/`.

### CPU-only in-place expert permutation

The user's same-address proposal is implemented as an isolated CPU prototype in
`src/weight_repack_inplace.{hpp,cpp}`. It accepts a writable final-sized span and
preserves the NVFP4/Q8_0 XMX bytes without creating another tensor. It is not
connected to production Vulkan preparation. The CPU test target has no Vulkan
or `zero_core` linkage and can run while the user owns the GPU.

The operation has two steps. Whole 36/68-byte records are permuted into tile and
column order by walking disjoint cycles. Each cycle saves its first record
before overwriting it. Then an eight-record tile is snapshotted before scales
and payload panels are redistributed within that same tile. Gate/Up must include
both source planes in the record permutation; a tile-local overwrite of the raw
GGUF layout would destroy other tiles' future inputs.

Scratch is a per-expert visited bitset plus a 544-byte tile and a 68-byte saved
record. For rows=768, K64-blocks=32 and Gate/Up, this is 6,756 bytes, reused across
experts. The test compares 104 deterministic shape/format fixtures against the
independent out-of-place packers, including 768/1536-row Gate/Up and 2048-row
Down shapes, malformed dimensions, overflow and neighboring byte guards.
CPU-only CTest and AddressSanitizer/UndefinedBehaviorSanitizer checks pass.

For a future GPU implementation, build cycle descriptors once per shape, then
assign each disjoint cycle to a subgroup with its saved record held in registers.
Each lane owns the same word position through its cycle. A separate local-tile
packing pass must first cache all eight records, synchronize the workgroup,
and only then overwrite that tile. A compute storage dependency separates the
record permutation from tile packing, and publication to inference follows the
last pass. This GPU schedule remains a design, not validated shader code.

Direct disk reads require final weight memory with a compatible cached,
HOST_VISIBLE mapping. Use the same allocation for CPU loading and GPU weights;
never write into the read-only GGUF mapping. Publish completed host writes before
GPU access and keep CPU writes disjoint from ranges still in use by the GPU.
Selecting/mapping compatible memory and checking CPU/GPU synchronization remain
hardware validation work. A mapped final allocation may raise process RSS
accounting without adding another physical copy of the weight allocation.

In-place storage removes the staging allocation, but does not inherently remove
the repack read/write traffic. The proposed two-pass GPU schedule adds another
full read/write pass relative to the existing one-pass out-of-place kernel.
Do not claim a speedup from disk versus memory bandwidth alone. Compare it with
the current bounded pipeline only after byte-exact GPU checks pass.

Automated GPU work has stopped for the user's manual test of the validated
streaming loader. In-place GPU loading remains unimplemented and is not enabled
in the testable binary. CPU checks:

```sh
cmake -S . -B build
cmake --build build --parallel 2 --target weight_repack_inplace_test
ctest --test-dir build --output-on-failure -R '^weight_repack_inplace$'
```

We are building a zero-copy LLM inference engine from scratch in C++20, without ggml or llama.cpp. The end-to-end goal is **60+ tokens/sec** on `Inkling-2-Mini-UD-Q4_K_XL.gguf`, which uses the `inkling2_loop` architecture with a 128 × 1.8B sparse MoE, Top-8 routing, a 3× looped core, and DSpark speculative verification.

This is my third attempt. The previous two started with separate, unfused kernels and never reached a single-dispatch Megakernel. Step 1 starts with **one persistent Megakernel and exactly one `vkCmdDispatch` per transformer MoE layer**. Defer the GGUF parser, tokenizer, and any unfused baseline until after this milestone.

Follow the [repository instructions](AGENTS.md) for implementation, validation, and Git workflow.

## Target hardware and Linux stack

| Component | Specification |
| --- | --- |
| CPU/SoC | Intel Core Ultra 7 265H (Arrow Lake-H) |
| GPU | Intel Arc 140T (Intel(R) Graphics (ARL), `vendorID = 0x8086`, `deviceID = 0x7d51`), Xe-LPG+, 8 Xe Cores, 64 XVEs, 128 XMX Engines, 8 MiB L2 cache |
| Memory | 32 GB unified RAM, dual-channel DDR5-5600, 89.6 GB/s theoretical peak bandwidth |
| OS and driver | Linux kernel 7.3.4, Xe KMD, Mesa 26.0.8 (ANV), Vulkan 1.4.335 |

## Step 1 — Single-dispatch MoE benchmark

Run one complete MoE layer pass in **under 0.65 ms** for `M = 4` DSpark verification tokens, `hidden = 2048`, `moe_intermediate = 768`, 128 experts, Top-8 routing, and `Q4_K` weights. Supply the real model tensors as pre-extracted raw fixtures so the benchmark can run before the GGUF parser exists.

In `--bench-suite`, report minimum, median, and p95 layer latency and the bandwidth metrics below. Use the measured `M = 4` layer latency and an assumed 48 logical layers to project against the **under 31 ms** goal. Verify the executed layer count during GGUF integration. Report projected throughput against **65+ tokens/sec** and state the assumed number of tokens emitted per verification pass.

### Weight traffic and the DRAM budget

An expert stores `3 × 2048 × 768 × (144 / 256) = 2,654,208` weight bytes, or 2.654 MB (2.531 MiB). At `M = 4` there are 32 token–expert pairs. For each fixture and batch size, count distinct experts `U` across all Top-8 selections in one layer dispatch during untimed validation. Keep routing fixed for the timed repetitions and report `U` once per row. Each `M = 1`, `4`, or `8` case in the suite has its own count. For example, 25 distinct experts represent 66.36 MB (63.28 MiB) of packed weights and about **0.741 ms** if every weight is read once from DRAM at 89.6 GB/s. The **0.65 ms** target allows at most 58.24 MB of DRAM traffic at peak, so that example needs at least 8.12 MB of weight traffic to be served without a DRAM read even before other traffic.

Report `U × 2,654,208 / elapsed_seconds` as modeled unique-expert weight bandwidth and `M × 8 × 2,654,208 / elapsed_seconds` as effective token–expert bandwidth, converted to decimal GB/s. The second counts weight reuse across tokens. Report measured DRAM bandwidth and its share of the 89.6 GB/s peak when counters are available. A comparison of the two modeled rates quantifies token reuse, while attributing traffic to L2 requires counter evidence.

### Batch-size specialization and spill diagnostics

Expose `BATCH_M` as `layout(constant_id = SPEC_ID_BATCH_M) const uint BATCH_M = 4u;` using the shared specialization ID header. Create pipelines for the batch sizes used by the selected mode from the same SPIR-V module before timing. In `--bench-suite`, compare the supported values among `1`, `4`, and `8` using the same model weights, the first `M` tokens from one fixed fixture, and the same warmup and cache-eviction procedure. Report latency per layer, latency per input token, and the number of distinct routed experts for each value. `M = 4` is the primary DSpark acceptance case. [Khronos specialization constants guide](https://docs.vulkan.org/guide/latest/mapping_data_to_shaders.html#specialization-constants)

Check register use, spill and fill counts, scratch bytes, and workgroup shared memory for each pipeline in a separate diagnostic run. Use `VK_KHR_pipeline_executable_properties` with `VK_PIPELINE_CREATE_CAPTURE_STATISTICS_BIT_KHR` when available, or inspect the ANV compute shader assembly with `INTEL_DEBUG=cs`. Use compiler evidence to confirm spills, since batch size also changes SLM use and expert reuse. [Vulkan pipeline executable statistics](https://docs.vulkan.org/refpages/latest/refpages/source/vkGetPipelineExecutableStatisticsKHR.html) · [Mesa Intel debugging options](https://docs.mesa3d.org/envvars.html#intel-debug)

### Resident workgroup grid

Request `subgroupSize = 16` via `VkPipelineShaderStageRequiredSubgroupSizeCreateInfo` and pass matrix dimensions through SPIR-V specialization constants with distinct IDs. Check the total per-workgroup shared memory against the device's `maxComputeSharedMemorySize` before creating each pipeline. Include routing and reduction storage in that total. [Vulkan compute shared memory limit](https://docs.vulkan.org/refpages/latest/refpages/source/VkPhysicalDeviceLimits.html)

Cap the grid at `min(64, num_subslices * floor(slm_per_subslice_bytes / allocated_slm_per_workgroup_bytes))`. Use the physical SLM budget per subslice and the compiled workgroup allocation, including padding and hardware allocation granularity. With 8 subslices and a 64 KiB budget per subslice, allocations of exactly 16 KiB and 32 KiB give SLM-only ceilings of 32 and 16 workgroups, respectively. Account for register usage, subgroup count, and workgroup slots before selecting the grid. Report the actual grid for each batch size. [Intel Shared Local Memory guide](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-0/shared-local-memory.html)

Report the compiler's shared-memory byte count and the rounded hardware allocation separately. Mesa's pre-Xe2 Intel allocation rounds a 17–18 KiB workgroup to 32 KiB. At a 64 KiB budget per subslice, that is two workgroups per subslice and an SLM-only ceiling of 16 across eight subslices. Use the rounded allocation for grid sizing and the `M = 4` hardware gate. [Mesa Intel SLM allocation source](https://sources.debian.org/src/mesa/25.0.7-2%2Bdeb13u1/src/intel/common/intel_compute_slm.c/#L55)

Start each supported specialization at **two workgroups** with the bounded Stage 3 barrier. Before trying a larger grid, require **100 consecutive successful stress dispatches** at two workgroups on the same shader build, specialization, and target stack. Then try larger grids within the resource bounds and verify each with an untimed correctness check. This is an empirical check of progress. Apply the bounded barrier at every grid size. [Vulkan shader scopes](https://docs.vulkan.org/spec/latest/chapters/shaders.html) · [Khronos workgroup forward-progress discussion](https://github.com/KhronosGroup/Vulkan-Docs/issues/2233)

On a barrier abort, report the attempted grid and discard any in-progress timing series. For unpinned runs, fall back to the last passing smaller grid and start a fresh warmup before measuring again. Fail the case if two workgroups abort. Report the grid used for accepted timing. Skip and report any specialization that exceeds the per-workgroup memory limit or has a resource ceiling below two workgroups.

### Stage 1 — RMSNorm and Top-8 routing

Each workgroup independently computes FP32 `RMSNorm(x)`, Top-8 expert selection, and softmax weights for all `BATCH_M` tokens. Use the FP32 normalized values for routing. Store the projection activations as `shared uint x_norm_packed[BATCH_M][1024]` with `packHalf2x16` and read them as FP32 with `unpackHalf2x16`. The packed activation array uses **4 KiB (`M = 1`), 16 KiB (`M = 4`), or 32 KiB (`M = 8`)** per workgroup. Keep routing data local so projections can start without a grid barrier. [GLSL packing and unpacking functions](https://docs.vulkan.org/glsl/latest/chapters/builtinfunctions.html)

#### SLM access and subgroup reductions

- **Subgroup reductions.** Accumulate RMSNorm sums of squares and projection dot products in FP32 registers, then use `subgroupAdd()` wherever a sum spans lanes. Keep the reduction converged and contribute zero for masked elements. If a sum spans multiple subgroups, use `subgroupElect()` to store one partial per subgroup in SLM and synchronize the workgroup before combining the partials. Include that storage in the occupancy calculation. Check compute-stage support for `VK_SUBGROUP_FEATURE_ARITHMETIC_BIT` and enable `GL_KHR_shader_subgroup_basic` and `GL_KHR_shader_subgroup_arithmetic` in GLSL. [GLSL subgroup operations](https://docs.vulkan.org/glslext/latest/glslext/khr/GL_KHR_shader_subgroup.html) · [Vulkan subgroup support](https://docs.vulkan.org/guide/latest/subgroups.html)
- **Contiguous packed loads.** In Stage 2, start with `x_norm_packed[m][k_base + gl_SubgroupInvocationID]` so SIMD16 lanes read consecutive 32-bit words. Avoid lane-to-lane strides of 16 or 32 words, which map to one bank under Intel's documented 16-bank, 4-byte model. For four words per lane, `k_base + lane + 16 * j` for `j = 0..3` keeps each scalar load contiguous across lanes. Treat a `uvec4` per lane as a tuning candidate. Inspect ANV's generated loads and compare timing and register usage before adopting it. Stage 3 reads its FP16 SwiGLU input directly from the SSBO. Apply the same layout to any SLM reads needed for its reductions. [Intel SLM bank-conflict guide](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-2/shared-local-memory.html)

### Stage 2 — Fused Q4_K Gate, Up, and SwiGLU

Workgroups claim `(expert_group, output_tile)` work items through `atomicAdd(global_work_counter, 1)`. Group tokens by active expert and reuse each loaded `Q4_K` weight tile across the routed tokens with register blocking specialized for `BATCH_M`.

#### Data movement and L2 residency

- **Direct CPU/GPU access.** Allocate each Step 1 buffer for weights, inputs, outputs, and scratch from a memory type with `HOST_VISIBLE | HOST_COHERENT | DEVICE_LOCAL` that matches the buffer's `memoryTypeBits`. Load fixtures directly into the mapped final buffers. After dispatch, record `vkCmdPipelineBarrier2` for the mapped readback ranges with source `VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT` / `VK_ACCESS_2_SHADER_WRITE_BIT` and destination `VK_PIPELINE_STAGE_2_HOST_BIT` / `VK_ACCESS_2_HOST_READ_BIT`. Submit with a fence and wait for completion before reading the mapped outputs. Use zero staging buffers and zero `vkCmdCopyBuffer` calls. Report an unavailable compatible memory type as unsupported. [Vulkan unified memory guide](https://docs.vulkan.org/guide/latest/memory_allocation.html#transfer) · [Vulkan host readback synchronization](https://docs.vulkan.org/guide/latest/synchronization_examples.html#cpu-read-back-of-data-written-by-a-compute-shader)
- **Register fusion.** Keep normalized projection inputs in SLM. Accumulate Gate and Up in FP32 registers in the same inner loop, using the same activation load for both. Compute `silu(gate) * up` in registers and store the fused result as the first projection output. Omit separate Gate and Up buffers.
- **FP16 SwiGLU handoff.** Store `BATCH_M × 8 × 768` SwiGLU values in a tightly packed `std430` `float16_t` SSBO. This is the only intermediate tensor shared between Stages 2 and 3, at **12 KiB (`M = 1`), 48 KiB (`M = 4`), or 96 KiB (`M = 8`)**. Enable `storageBuffer16BitAccess` and use `GL_EXT_shader_16bit_storage`. Read the handoff immediately after the Stage 3 acquire and convert to FP32 for Down accumulation. Aim to keep the handoff in the Arc 140T's 8 MiB L2 and report cache and DRAM counter evidence when available. [Vulkan 16-bit storage feature](https://docs.vulkan.org/refpages/latest/refpages/source/VkPhysicalDevice16BitStorageFeatures.html) · [GLSL 16-bit storage](https://github.com/KhronosGroup/GLSL/blob/main/extensions/ext/GL_EXT_shader_16bit_storage.txt)

#### Q4_K weight layout for Gate, Up, and Down

Each little-endian `block_q4_K` stores 256 weights in **144 bytes**. Read the packed block directly with aligned 32-bit or vector loads in GLSL and dequantize into FP32 inside the projection. [Reference `block_q4_K` definition](https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-common.h)

| Byte offset | Field | Encoding |
| ---: | --- | --- |
| 0 | `uint16_t d` | Binary16 scale for the eight group scales |
| 2 | `uint16_t dmin` | Binary16 scale for the eight group minima |
| 4 | `uint8_t scales[12]` | Eight 6-bit scales and eight 6-bit minima |
| 16 | `uint8_t qs[128]` | Packed 4-bit weight values |

For group `g` in `0..7` and index `i` in `0..31`, read `qs[(g / 2) * 32 + i]`. Take the low nibble for even groups and the high nibble for odd groups. Decode the group scale and minimum from `scales` using the following bit layout. The reconstructed weight is `(d * scale) * q - (dmin * min)`. [Reference Q4_K decoder](https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-quants.c)

| Group | `scale` | `min` |
| --- | --- | --- |
| `g < 4` | `scales[g] & 63` | `scales[g + 4] & 63` |
| `g >= 4` | `(scales[g + 4] & 15) \| ((scales[g - 4] >> 6) << 4)` | `(scales[g + 4] >> 4) \| ((scales[g] >> 6) << 4)` |

**Worked scale/min test vector.** Test `scales = {0x45, 0x8A, 0xC3, 0x0F, 0x12, 0x23, 0x34, 0x3F, 0xA1, 0xB2, 0xC3, 0xD4}` in both the CPU and GPU decoder checks. In group order `0..7`, require scales `{5, 10, 3, 15, 17, 34, 51, 4}` and minima `{18, 35, 52, 63, 10, 11, 12, 13}`. For `g = 6`, the high two minimum bits come from `0x34 >> 6 = 0`, so the minimum is `12`.

**FP16 accuracy.** Under round-to-nearest in the normal binary16 range, a storage conversion has relative unit roundoff `2^-11`. For a Down dot product with weights `w_i` and activation errors `delta_i`, the absolute contribution is bounded by `sum_i(abs(w_i) * abs(delta_i))`. The first FP16 handoff also propagates through Gate, Up, and SwiGLU. Keep the measured `max_abs_err < 1e-2` gate against the independent FP32 reference for both storage conversions combined. [Floating-point error model](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/43CA701BA29251B5790C653E66F46197/S0962492922000022a.pdf/div-class-title-mixed-precision-algorithms-in-numerical-linear-algebra-div.pdf)

##### Xe ISA and register usage

- **32-bit indices in the inner K loops.** Use `uint` element indices relative to the bound SSBO range, in `uint` or `uvec4` units for packed weights. Check index and stride arithmetic for overflow. Keep file and descriptor byte offsets in 64-bit host types such as `VkDeviceSize`. Bind aligned tensor ranges within `maxStorageBufferRange`, with descriptor offsets respecting `minStorageBufferOffsetAlignment`. [Vulkan descriptor buffer offsets](https://docs.vulkan.org/refpages/latest/refpages/source/VkDescriptorBufferInfo.html) · [Vulkan storage buffer limits](https://docs.vulkan.org/refpages/latest/refpages/source/VkPhysicalDeviceLimits.html)
- **Hoisted Q4_K coefficients.** Before the inner loop for each 32-weight group, compute FP32 `eff_scale = d * float(scale)` and `eff_min = -dmin * float(min)`. Reuse the coefficients and reconstruct each weight with `fma(float(q), eff_scale, eff_min)` in registers. [GLSL `fma`](https://docs.vulkan.org/glsl/latest/chapters/builtinfunctions.html#fma)

In the separate `INTEL_DEBUG=cs` diagnostic run, inspect the generated K loops for multiply-add fusion, loop-carried address arithmetic, and scratch traffic. Record what ANV emits on the Arc 140T. [Mesa Intel debugging options](https://docs.mesa3d.org/envvars.html#intel-debug)

### Stage 3 — Grid barrier and fused Q4_K Down projection

Enable `vulkanMemoryModel` and `vulkanMemoryModelDeviceScope`. Use `GL_KHR_memory_scope_semantics` to express device-scope acquire-release updates and acquire loads on the barrier state, with buffer availability and visibility semantics. Synchronize all producer lanes' SwiGLU buffer writes within each workgroup before publishing arrival, and propagate the acquire to all consumer lanes before buffer reads. [Vulkan memory model](https://docs.vulkan.org/spec/latest/appendices/memorymodel.html) · [GLSL memory scopes and barrier semantics](https://github.com/KhronosGroup/GLSL/blob/main/extensions/khr/GL_KHR_memory_scope_semantics.txt)

Keep the arrival count and terminal state in one atomic word per dispatch. The last arrival transitions it to ready. A workgroup that exhausts its finite polling budget attempts to transition it to aborted. Make the two terminal states mutually exclusive and have all lanes in each workgroup branch uniformly on the observed state. After a ready state, claim Down-projection tiles, dequantize `Q4_K` weights, and accumulate the Top-8 weighted outputs into `y[BATCH_M][2048]` in the same dispatch. On abort, exit before Down projection and have the host discard the output and timing sample.

### Test-driven development and regression gates

Require all four fast gates to pass before accepting a benchmark or shader change. Run `engine_tests` to execute the gates serially in one process and reuse the Vulkan context. Use `engine_tests <gate>` to run a named gate in isolation. Return nonzero on failure and print the failing test module and case, plus the relevant fixture, batch size, or metric.

1. **`q4k_decode` — Exact packed decode.** In `q4k_codec_test.cpp`, verify the CPU decoder against known integer fields in fixed patterns. Compile a test-only shader variant from `moe_megakernel.comp` that calls the same `q4k_dequant.glsl` helpers as the Megakernel. Before multiplying any matrix, check a multi-block fixture containing a real 144-byte `block_q4_K` and fixed patterns covering all eight groups, low and high nibbles, and the split scale/min bits for `g >= 4`. Require exact integer matches for the decoded nibbles, scales, and minima. Compare every reconstructed finite FP32 weight with the independent CPU decoder using `max_abs_err < 1e-5`.
2. **`fixtures` — Deterministic full-layer checks.** Use `moe_reference_test.cpp` to verify the CPU reference with known RMSNorm, Top-8 softmax, and single-hot routing results. In `moe_megakernel_test.cpp`, run the three fixed fixture types once per supported batch size among `M = 1`, `4`, and `8`. Compare finite outputs to the independent FP32 CPU reference with `max_abs_err < 1e-2`.
   - **Zero input and canaries.** Prefill the output with quiet NaNs and surround it with fixed guard words. Require every output to be overwritten with zero and both guards to retain their original bits.
   - **Single-hot expert.** Use fixed router weights and inputs that produce a weight of 1.0 for a known nonzero expert index and zero for every other expert. Verify the selected expert's contribution and offset with distinguishable expert weights.
   - **Asymmetric tokens.** Use distinct tokens within each multi-token batch, including four distinct tokens at `M = 4`, with both shared and distinct routed experts. Verify each token's output at its original index.
3. **`barrier_stress` — Consecutive dispatches.** Use two workgroups and alternate fixed fixtures with different expected outputs. The fast `M = 4` gate queues **10 dispatches**. Use **100** for `engine_tests barrier_stress --iterations 100` and for the untimed preflight of each specialization before grid escalation. Run without host waits, cache eviction, or clearing the reused tensor scratch. Give each dispatch fresh work counters, a fresh barrier state, and a distinct output slot. Synchronize reuse of the shared scratch between dispatches. After completion, check every result for successful barrier completion, finite output, and `max_abs_err < 1e-2` against its CPU reference. Fail on any abort or timeout. [Vulkan compute synchronization](https://docs.vulkan.org/guide/latest/synchronization_examples.html#compute-to-compute-dependencies)
4. **`hardware` — Hardware limits.** Use `vk_device_test.cpp` to check Arc 140T selection, compute-queue support, and the compatible unified memory type. In `vk_buffer_test.cpp`, check mapping and alignment, then reuse one mapped output buffer across four dispatches of the existing decoder test shader. Vary a known output word and check that the host reads its new value at the same offset after each dispatch through the shared barrier and fence path. In `vk_pipeline_test.cpp`, verify the actual compute subgroup size is 16 and require zero spills and fills for each supported batch size. Fail if the `M = 4` rounded hardware SLM allocation used for grid sizing exceeds **32,768 bytes**. Use `VK_KHR_pipeline_executable_properties` or equivalent ANV diagnostics, and fail with a diagnostic if a required value cannot be verified. Verify the production shader's emitted `SpecId` mapping against `src/specialization_ids.hpp` at build time or in this gate. [Vulkan pipeline executable statistics](https://docs.vulkan.org/refpages/latest/refpages/source/vkGetPipelineExecutableStatisticsKHR.html) · [Vulkan pipeline executable properties](https://docs.vulkan.org/refpages/latest/refpages/source/VkPipelineExecutablePropertiesKHR.html)

#### Test and benchmark commands

- **`engine_tests`** uses small fixed fixtures. Target **under 250 ms** for total process wall-clock time on a warm ANV shader cache, including startup and pipeline creation. When characterizing startup, report cold-cache process time separately. Report gate execution time excluding pipeline compilation. CTest pass/fail follows the four gates, and runtimes are diagnostic. [Mesa shader cache configuration](https://docs.mesa3d.org/envvars.html#mesa-shader-cache-dir)
- **`zero --bench-active`** measures only the real-weight `M = 4` DSpark acceptance case. After the untimed grid preflight, use **5 warmups and 30 timed runs** with L2 eviction. Print median layer latency and the bandwidth metrics above. Fail on a numerical error, when grid fallback produces no valid timing series, or when the median meets or exceeds **0.65 ms** or a tighter configured budget. Target wall-clock runtime is **under 200 ms**.
- **`zero --bench-suite`** runs only on explicit request. Use the same untimed grid preflight per specialization and measure the full `M = 1`, `4`, and `8` matrix across the configured shapes with **20 warmups and 100 timed runs per case**. Report the full latency and bandwidth table and apply the same `M = 4` acceptance limit. The standalone 100-dispatch `engine_tests` command can be used to reproduce the `M = 4` two-workgroup preflight.

In both benchmark modes, use a cache-eviction buffer larger than 16 MiB before each timed dispatch, outside the timestamp interval. Time only the single layer dispatch with `VK_QUERY_TYPE_TIMESTAMP` and `timestampPeriod`. Include `grid_workgroups` and `U` in every benchmark row. Report total wall-clock runtime and grid preflight time separately from the Vulkan timestamp measurements.

For the first Step 1 acceptance run, `--bench-active` selects a qualified grid using the preflight above. For comparisons with that accepted baseline, invoke both revisions with `--bench-active --grid-workgroups N`, where `N` is the baseline's recorded grid. Run the two-workgroup preflight and qualify the requested grid before timing. Fail the comparison on an abort, grid mismatch, or unavailable pinned grid, and report the requested and actual sizes. Report speedups only for matching grids.

### Step 1 deliverables

Deliver the Megakernel and FP32 CPU reference, the two Linux executables `zero` and `engine_tests`, and the CMake build. Check each supported batch size against the FP32 layer reference before timing it.

#### Modular repository layout with colocated tests

- `CMakeLists.txt` links both executables to one internal CMake library for the production modules. Build `engine_tests` from the six `*_test.cpp` files and register the binary with `enable_testing()` and `add_test()`. Compile both shader variants with `glslc` or `glslangValidator`, passing the source `shaders/` and `src/` directories with `-I`. List both shared includes as build dependencies of both variants. [CMake `add_test`](https://cmake.org/cmake/help/latest/command/add_test.html)
- `shaders/q4k_dequant.glsl` contains the 144-byte `block_q4_K` bit-unpacking and dequantization helpers shared by the Megakernel and the decoder test.
- `shaders/moe_megakernel.comp` contains the persistent single-dispatch Stages 1–3 and the test-only decoder path. Include `q4k_dequant.glsl` and `specialization_ids.hpp` with `GL_GOOGLE_include_directive`. Both executables use the same layer SPIR-V, and Xe-Forge shader trials edit this entry file.
- `src/specialization_ids.hpp` is a preprocessor-only header shared by C++ and GLSL. Define `SPEC_ID_BATCH_M = 0`, `SPEC_ID_HIDDEN_DIM = 1`, `SPEC_ID_MOE_INTERMEDIATE_DIM = 2`, and `SPEC_ID_NUM_EXPERTS = 3` as plain integer macros.
- `src/vk_device.hpp` and `src/vk_device.cpp` handle Vulkan 1.4 setup, `VK_EXT_memory_budget`, and the compute queue. Select the Arc 140T using `vendorID == 0x8086` and `deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU`, excluding llvmpipe. Put the device and memory selection checks in `src/vk_device_test.cpp`.
- `src/vk_buffer.hpp` and `src/vk_buffer.cpp` handle `HOST_VISIBLE | HOST_COHERENT | DEVICE_LOCAL` buffers, mapped access, and the cache-eviction helper using a buffer larger than 16 MiB. `src/vk_buffer_test.cpp` verifies direct mapping and alignment.
- `src/vk_pipeline.hpp` and `src/vk_pipeline.cpp` handle SPIR-V loading, specialization, SIMD16 control, dispatch recording, and `VK_KHR_pipeline_executable_properties` diagnostics. `src/vk_pipeline_test.cpp` verifies subgroup size, spills and fills, and the `M = 4` SLM limit.
- `src/q4k_codec.hpp` and `src/q4k_codec.cpp` define the 144-byte `block_q4_K` layout and independent CPU decoder. `src/q4k_codec_test.cpp` verifies the CPU decoder and GPU unpacking for all eight groups.
- `src/moe_reference.hpp` and `src/moe_reference.cpp` provide deterministic fixtures and the FP32 MoE reference. `src/moe_reference_test.cpp` checks RMSNorm, Top-8 softmax, and single-hot routing.
- `src/moe_megakernel_test.cpp` owns the `engine_tests` entry point, end-to-end GPU accuracy checks, and the barrier stress test.
- `src/bench_main.cpp` owns argument parsing, `--bench-active`, `--bench-suite`, and Vulkan timestamp collection. It calls the shared cache-eviction helper during benchmark runs.

### Parallel Step 1 implementation

1. **Define the interfaces.** The orchestrator writes `src/vk_device.hpp`, `src/vk_buffer.hpp`, `src/vk_pipeline.hpp`, `src/q4k_codec.hpp`, `src/moe_reference.hpp`, `src/specialization_ids.hpp`, and the initial `CMakeLists.txt` before assigning work. Agree on descriptor bindings, buffer layouts, push constants, specialization IDs, per-dispatch state, and test entry signatures.
2. **Assign disjoint file ownership.** Assign each work package to a subagent following the [parallel implementation rules](AGENTS.md#parallel-implementation).

   | Work package | Owned files |
   | --- | --- |
   | Vulkan device and buffers | `src/vk_device.cpp`, `src/vk_device_test.cpp`, `src/vk_buffer.cpp`, `src/vk_buffer_test.cpp` |
   | Pipeline and diagnostics | `src/vk_pipeline.cpp`, `src/vk_pipeline_test.cpp` |
   | Q4_K codec and CPU reference | `src/q4k_codec.cpp`, `src/q4k_codec_test.cpp`, `src/moe_reference.cpp`, `src/moe_reference_test.cpp` |
   | GLSL decoder and Megakernel | `shaders/q4k_dequant.glsl`, `shaders/moe_megakernel.comp` |

3. **Integrate and verify.** The orchestrator owns `src/moe_megakernel_test.cpp` and `src/bench_main.cpp`. After integration, run the [build and test commands](AGENTS.md#build-and-tests), followed by `./build/zero --bench-active`. Resolve build, SPIR-V, and correctness failures. Report the four gate results and the active benchmark row against the 0.65 ms target.

4. **Git checkpoints.** Prepare the repository before Phase 1 and follow the [Git checkpoint rules](AGENTS.md#git-checkpoints).

   - `chore(step1): add shared interfaces and CMake build` after reviewing the shared interfaces and initial build definitions. Include `.gitignore` in this checkpoint.
   - `feat(step1): implement Vulkan, Q4_K, and shader modules` after all four subagents finish and the orchestrator reviews their changes and module checks.
   - `feat(step1): pass all 4 TDD gates and M=4 active benchmark` after CTest and `--bench-active` first succeed. Record the commit hash, accepted fixture, and measured `grid_workgroups` as the Xe-Forge baseline.

### Local profiling and benchmark tools

- **Xe-Forge** (`/home/aras/.local/bin/xe-forge`, `/home/aras/.local/bin/xe-forge-skill`). Use the accepted Step 1 checkpoint and restrict shader trials to `shaders/moe_megakernel.comp`. The `xe-forge-skill benchmark --external-benchmark` adapter runs `engine_tests` on each candidate SPIR-V build, then compares both revisions using the pinned-grid `--bench-active` command above. A failed gate or active benchmark returns a nonzero exit code and its diagnostic. [Installed Xe-Forge benchmark documentation](/home/aras/opt/xe-forge/docs/KERNEL.md:155)
- **Intel VTune Profiler** (`/opt/intel/oneapi/vtune/latest/bin64/vtune`, verified as 2026.6). Use Hotspots to investigate CPU time in command recording, queue submission, and benchmark setup when host overhead matters. [Intel VTune Hotspots documentation](https://www.intel.com/content/www/us/en/docs/vtune-profiler/user-guide/2026-0/basic-hotspots-analysis.html)
- **Intel VTune Profiler** (`/opt/intel/oneapi/vtune/latest/bin64/vtune`, verified as 2026.6). Use Hotspots to investigate CPU time in command recording, queue submission, and benchmark setup when host overhead matters. Do not use its generic `i915` message as evidence that Xe OA counters are permission-blocked. [Intel VTune Hotspots documentation](https://www.intel.com/content/www/us/en/docs/vtune-profiler/user-guide/2026-0/basic-hotspots-analysis.html)
- **Unitrace** (`/home/aras/.local/bin/unitrace`, the Arc 140T wrapper for `/home/aras/.local/opt/unitrace-arc140t/bin/unitrace`). This build's API and per-kernel tracing target Level Zero. It can open the Xe OA stream, but its installed Level Zero tracer cannot attribute Vulkan dispatches. For Vulkan, `--chrome-kmd-logging` can provide a separate Xe kernel-driver trace if a suitable `bpftrace` script and tracing privileges are available; this is not per-dispatch OA attribution. [Unitrace kernel-driver tracing documentation](https://github.com/intel/pti-gpu/blob/master/tools/unitrace/README.md#trace-operating-system-kernel-andor-device-driver-activities-linux)
- **Intel GTPin 5.0.0** (`/home/aras/opt/gtpin-5.0.0/Profilers/Bin/gtpin`). Although Intel lists Vulkan support, these captures lack the ANV driver handshake required by GTPin. Treat instruction and basic-block profiling as unavailable on this stack unless a capture proves that GTPin attached to and instrumented the actual Vulkan compute dispatch. [Intel GTPin supported platforms](https://software.intel.com/sites/landingpage/gtpin/introduction.html#supported-platforms)

## After Step 1 — Zero-copy model integration

Add `src/gguf.hpp`, `src/gguf.cpp`, and `src/gguf_test.cpp` for the GGUF v3 parser and tests. Include the loader in the internal library and its tests in `engine_tests`. The tensor inspector covers the header, `inkling2_loop.*` metadata, and tensor table. Print the shapes, offsets, and quantization types (`Q4_K`, `Q6_K`, `Q8_0`, `F16`) for Layer 0 and Layer 6 (loop start).

Map `Inkling-2-Mini-UD-Q4_K_XL.gguf` with `mmap` (`MAP_PRIVATE | MAP_POPULATE`) and `madvise(MADV_HUGEPAGE)`. Use `VK_EXT_external_memory_host` with `VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT` to import an aligned range covering the tensors with zero `memcpy`. Report `minImportedHostPointerAlignment`, check the import address and size, and intersect the memory type masks from `vkGetMemoryHostPointerPropertiesEXT` and the buffer requirements. Preserve tensor offsets within the imported range and keep the mapping alive until the Vulkan memory is released. [Vulkan host memory import](https://docs.vulkan.org/refpages/latest/refpages/source/VK_EXT_external_memory_host.html)

If needed, retry with an aligned file mapping covering the required tensor range. If the range cannot be imported with valid alignment, size, and a compatible memory type, report zero-copy import as unsupported for the file and device, including the failed requirement. Keep this path copy-free.

## Step 5c — Phase-split NVFP4 benchmark

Use `515bfea` as the single-dispatch comparison baseline. Record Route,
GateUpSwiGLU and Down in one Vulkan command buffer and submit it once. Two
compute-to-compute synchronization2 barriers publish each producer's SSBO
writes. Time each dispatch and the whole command sequence with Vulkan timestamp
queries. Validate real Inkling Layers 0 and 6 against the independent CPU
reference, including route IDs and relative L2. Require SIMD16, zero spills and
fills, at most 48 live registers for Route and 56 for each projection. The
Layer 0 GateUpSwiGLU target is over 50 modeled unique-weight GB/s.

Use the existing 12 descriptor slots. The phase benchmark interleaves the
original NVFP4 Gate/Up and Down bytes during upload so each aligned weight vector
covers neighboring output rows. It preserves the compressed byte count and
excludes upload from the GPU timing interval.
Binding 9 is addressed in uint words and starts with the M×8 expert IDs,
followed by M×8 FP32 probabilities, active count, U-capacity expert IDs,
U-capacity token-slot masks, and M×H/2 packed FP16 normalized activations.
U-capacity is min(experts, M×8). Each mask has four bits per token, holding
its route slot plus one. Binding 6 is FP16 SwiGLU indexed by
`(active_index * M + token) * intermediate + row`. Down atomically adds
weighted contributions to the zeroed FP32 output. Route launches one workgroup.
Projection dispatch X covers 32 output rows per workgroup and Y covers the
active-expert capacity. Workgroups outside the compact list skip all weight
reads. Phase IDs 0, 1 and 2 use specialization ID 5.

## Step 7 — Parallel Route and projection activation reuse

Compare against `e775e39` on the real M=4 Layer 0 and Layer 6 workloads.
Record the logits and Top-8 finalization dispatches in the Route timestamp
interval. Synchronization2 publishes the FP32 logits before finalization.
Binding 9 appends the token-major M×experts logits after the packed FP16
activation region. All dispatches still use a single command buffer and
submission.

Keep the phase projection grids shape-derived. At M=4 they launch 1,152
Gate/Up and 2,304 Down workgroups. The 24-workgroup residency cap applies
to the legacy single-dispatch kernel with its device-scope grid barrier.
Compare projection activation reuse with the existing one-tile shader at the
same logical dispatch size. Use zero projection SLM, verified SIMD16, zero
spills and fills, and at most 56 live registers for Route and 64 for each
projection. The performance targets are below 0.08 ms and 50,000 compiler
cycles for Route, over 60 modeled GB/s for the projections, and about 2 ms
for the layer.

## Step 11 — Full eight-token FP16 XMX tiles

Benchmark Inkling Layers 0 and 6 with `zero --bench-suite --xmx --gguf MODEL`.
For a single batch size use `--bench-active --xmx --gguf MODEL` with
`--batch 4` or `--batch 8`.
Both batches use the same deterministic activation sequence. Report the layer
median, median divided by batch size, and modeled bandwidth from the distinct
expert count. Compare M=4 against `0f234ab`. The checkpoint only supports M=4
in the real-model harness.

## Shared-expert NVFP4 bandwidth benchmark

`zero --bench-suite --xmx --gguf MODEL` includes spread and
shared-expert M=4 rows for Inkling Layers 0 and 6. The shared fixture uses
correlated synthetic activations with the real router and expects 14 distinct
experts on each layer. The original spread fixture and M=8 rows remain in the
suite. Shared-expert batches of six and eight extend the same four-token
fixture and expect 16 and 18 routed experts on each layer. Use `--batch 4`,
`--batch 6`, or `--batch 8` to select a batch size. The 48-layer projection
multiplies the measured layer median by 48 and assumes every token in the batch
is emitted in one pass. It covers MoE only.

Use `--warm-l2` with the phase-split benchmark to time the second of two
consecutive passes in one command buffer. Output is cleared on the GPU
between passes and the usual cache eviction is skipped. The measurement
captures cache reuse of the same layer. Active expert weights exceed L2
capacity and are still streamed.

## Step 15B — Inkling non-MoE compute kernels

Use the tensor inventory from `zero --inspect-model --gguf MODEL`.
The selected Inkling checkpoint stores embeddings and the LM head as Q8_0
`[2304, 201024]`. The Q/K/V/O, attention gate, and relative projections are
Q8_0. The per-head sink and full-attention dynamic K/V convolution taps use
BF16. ShortConv filters, norms, relative biases, and the rank-64 loop controllers
use F32. Layers 0, 1, and 6 use sliding-window attention. Layer 17 uses full
attention and dynamic K/V taps. None of these selected tensors use Q4_K or Q6_K.

- `engine_tests q8_codec` and `engine_tests block_reference` cover the codecs
  and independent FP32 references on CPU.
- `engine_tests non_moe` checks GPU Q8_0 embedding and logits, F32/F16/BF16/Q8_0
  projections, rank gates, recurrent ShortConv, and NoPE GQA with relative bias,
  per-query sinks, and circular KV state. Require finite results with
  `max_abs_err < 1e-2`, SIMD16, at most 64 live registers, and zero spills/fills.
- `zero --bench-non-moe --gguf MODEL` benchmarks Layers 0 and 6,
  the embedding lookup, and all 201,024 LM head rows. Use `--layer 17` to verify
  the full-attention path with dynamic K/V taps. These runs use real weights
  with deterministic activations, KV history and previous-pass state. The
  FFN post-convolution receives a seeded MoE output.
- Record each graph into one command buffer with compute-to-compute barriers.
  Capture per-dispatch Vulkan timestamps and the first-start to last-end
  graph interval. Use 5 warmups and 30 back-to-back timed runs, excluding GGUF
  mapping, upload and CPU verification. Bandwidth is modeled from the tensor
  bytes consumed by each kernel.

## Step 15C — Non-MoE bottleneck audit

Measure Layer 0 and Layer 6 with `zero --bench-non-moe --gguf
MODEL --layer N`. The benchmark measures the normal dependency-ordered graph
with two GPU timestamps, then captures a separate per-dispatch series. The
profiled gap is computed within each submission before taking the median.
Report the combined GQA partial-and-merge interval and the number of compute
barriers in the normal graph.

Fuse Q8_0 Q/K/V while keeping their per-branch activations and output ranges
distinct. Fold the loop gate's two RMS scales into the rank-down projection.
For three queries per KV head, read each K/V slice once per token and chunk,
then merge the chunk-local softmax statistics with the query's sink. Keep the
existing accuracy and executable-statistics gates.

## Step 16 — End-to-end Inkling generation

`ModelRunner` prepares two Vulkan command buffers from the same GPU graph.
The prefill prefix updates recurrent state without projecting the vocabulary.
A decode submission executes all logical layers and evaluates the LM head.
All three core passes share the physical weights and use separate recurrent
slots. Full-attention slots retain the configured context. Sliding-window
slots wrap at the GGUF window. Each slot owns four ShortConv streams.

The production MoE path uses the GGUF checkpoint's UE4M3 scales and split
nibbles for the NVFP4 blocks, and Q8_0 for the final four physical blocks.
It applies biased sigmoid selection, normalizes the selected unbiased
probabilities, and evaluates SiTU with the tensor scales at their graph
positions. The earlier synthetic MoE benchmarks have their own fixture ABI.

Run the colocated tests with `ctest --test-dir build --output-on-failure`.
The 48-step mini-model gate checks every exposed logit against an independent
FP32 graph while advancing enough tokens to wrap the sliding cache. The
separate MoE and chat gates cover routing, expert math, greedy and top-p
sampling, and UTF-8 streaming.

Run the live GPU benchmark with:

```sh
./build/zero --gguf MODEL \
  --prompt "Erkläre in drei kurzen Sätzen, wie ein Mixture-of-Experts Sprachmodell funktioniert." \
  --max-tokens 64
```

The CLI formats the user turn using the embedded template and supplies the
assistant text header so the token limit applies to the answer. The default
is greedy generation. Use `--top-p P --seed N` for reproducible
nucleus sampling. Text streams to stdout, and stderr reports startup and
token throughput. Reuse the same prompt and generation policy for comparisons.

## Step 17A — Batched Inkling prompt prefill

Keep the decode and prompt command buffers pre-recorded and bind both to the
same recurrent state. The host writes one mapped step record per submission.
The prompt graph accepts up to eight active token rows. ShortConv reads the
previous history until all active outputs are ready, and KV append writes
only active rows. Grouped attention uses the causal key count to skip empty
chunks and restricts the merge to populated scratch entries.

Run the model gate and the full CTest suite. Compare prefill logits and greedy
IDs with single-token decode on the mixed-quantization mini-model. Also
compare the exact generated token IDs and visible answer on the real model
against `82aaa42`. Use the Step 16 prompt and `--max-tokens 97`, and report
prefill and decode tokens/s with decode GPU median and p95.

The prompt graph shares Q8_0 projection loads across token pairs and dispatches
the FP32 router dot products across experts before Top-8 selection. On
compatible ANV hardware, it reuses NVFP4 weight tiles across routed tokens
with XMX. Upload repacks the weight nibbles without increasing the GPU weight
footprint. The same tiles feed the single-token FP32 decode path. The prompt
packer splits each activation into three binary16 components and routes
unrepresentable rows through FP32 projections. CTest covers reconstruction,
fallback, partial batches, route ordering, and full-graph logit accuracy.

For a prefill performance comparison, record the full CLI rate and the
timings of subsequent prompt chunks. Retain the first Vulkan submission in
the CLI rate. Report startup and the sustained chunk rate separately.

## Step 17B — Inkling self-speculative decoding

The draft graph shares model weights and executes the physical blocks once,
with two renormalized expert routes. It has its own attention and ShortConv
state. The greedy verifier uses the full target graph and the batched Q8_0
head. It consumes the pending token and up to seven proposals in one
submission, keeps the longest matching prefix and emits the target's
correction or bonus token. The KV and ShortConv rings retain enough history to
rewind a batch by moving the cursor alone, including across a ring wrap.

For top-p, retain the scalar prompt head and verify against M=1 target logits
to preserve the original nucleus at floating-point cutoffs. Apply acceptance probability `min(1, p/q)`
and draw replacements from normalized positive `p-q`. The speculative RNG
sequence differs from plain seeded sampling. A warmup submission runs during
speculative model loading and resets the target cursor before prefill.

Run CTest, including speculative sampling and rollback. Compare output with
`1279594` on the Step 16 German prompt with `--max-tokens 97`. Repeat with
`--speculative --draft-tokens 5` and `--speculative --draft-tokens 7`. Report
accepted proposals divided by attempted proposals, mean draft and verification
milliseconds per round, and generated tokens per second including both phases.

## Step 18 — Batched Q8 projections and suffix drafting

Profile a warm M=8 verification on eight fixed tokens after the Step 16
prompt, using one submission and a separate per-dispatch trace. Record the
warm graph latency and partition the instrumented timings into MoE,
non-MoE, and the LM head including logit softcap. The trace adds timestamp
commands and need not match the uninstrumented graph latency.

The batched Q8 head stages four output-weight rows at a time. The eight
token subgroups reuse each staged tile, and each activation quad is shared
across its four dot products. Use the same staged projection for compatible
Q8 attention matrices in the batched verifier. Keep the sampled path on
scalar target logits. Compute barriers synchronize indirect commands only
when a pending argument write or read requires it.

`--ngram-draft` looks up known continuations of two- to four-token suffixes
in the prompt and emitted history. It defaults to five proposals and accepts
`--draft-tokens 4..6`. Greedy multi-token generation defaults to this mode.
A miss goes directly to M=1. With top-p, sampling
the target once per position implements the exact accept-or-replace rule for
a deterministic proposal and preserves the baseline RNG sequence. Plain M=1
remains the default with top-p.

In Release mode, compare `--no-speculative` and `--ngram-draft` on the
97-token German prompt. Add `--trace-token-ids` and compare the ID stream
and visible answer with `1279594`. Report decode rate, lookup overhead,
hits, accepted proposals, and the warm and instrumented verification times.

## Step 19 — Verification width and full-routing early exit

`--ngram-draft --draft-tokens 3` records a four-row target verifier.
`--ngram-draft --draft-tokens 7` uses the eight-row verifier. Suffix misses use
M=1 in both modes. The greedy default uses three proposals. In the two Release
comparisons, the combined decode time for K=3 and K=5 differed by 0.05%.
K=3 had lower matched-round verification latency on both workloads.
`--early-exit-draft` uses one pass over the 24 physical
blocks with the checkpoint's full Top-8 routing and three proposals by default.
The earlier `--speculative` mode retains Top-2 routing.

Compare both n-gram widths, the five-proposal Step 18 default, early exit,
and `--no-speculative` in a Release build with `--trace-token-ids`. Use the
Step 16 prompt with `--max-tokens 97` and the following QA input with
`--max-tokens 200`. This input renders to 200 prompt tokens with the checkpoint
chat template. Compare every generated ID against its M=1 reference.
Report decode throughput, accepted versus proposed tokens, and matched-round
verification time. Also report fixed-input M=4 and M=8 times and the mean
distinct expert count across the 48 logical slots.

```text
Lies den Bericht über den Park. Die Stadt hat den Park im Mai nach zwei Jahren Bauzeit eröffnet. Der Eintritt ist frei. Der Haupteingang liegt an der Bahnhofstraße. Die Buslinie 4 hält am Nordtor. Der Park ist täglich von sechs bis zweiundzwanzig Uhr geöffnet. Im Süden gibt es einen Spielplatz, im Westen einen Teich. Hunde müssen an der Leine bleiben. Am Teich darf man weder baden noch Enten füttern. Im Sommer verkauft ein Kiosk Getränke. Die Wege sind barrierefrei. Jeden Samstag führt eine Gärtnerin durch den Park. Fasse die wichtigsten Angaben in zwölf Frage-Antwort-Paaren zusammen. Verwende dabei immer genau die Zeilenanfänge „Frage zum Stadtpark:“ und „Antwort aus dem Bericht:“. Schreibe keine Einleitung.
```

## Step 20 — GPU greedy selection and M=1 projections

Keep target rollback to a cursor and route-count reset. The KV and ShortConv
rings retain the live history across speculative batches. Reduce greedy logits
on the GPU and read one token ID per selected row. Compare only the visible
tokenizer vocabulary and resolve ties by lower ID. Flush accepted output after
the next submission and before waiting for its fence. Flush the final output
at the end of generation.

Dispatch the FP32 router across experts for M=1, retaining the SIMD16 reduction
order. Tune the packed NVFP4 subgroup projections on the production decode
graph. Check the executable register counts and spill and fill counts.

Reuse the Step 19 Release prompts and compare `--no-speculative` and
`--ngram-draft --draft-tokens 3` against `fdf1084` for 97 and 200 generated
tokens. Compare both the visible output and `--trace-token-ids`. Collect GPU,
logit selection, and cursor rewind times in a separate trace.

## Step 21 — GPU token chaining and four-row verification

Keep the latest target and draft selections in separate GPU token banks.
Step word 2 holds a one-based row index for the pending token when it matches
the retained selection. The embedding reads that row from the bank and
uses the submitted IDs for proposals and explicit inputs. A verifier rewind
keeps the correction or bonus row corresponding to the accepted prefix.
Check route weights on the GPU and read a single error word after the fence.

Reuse the Step 19 prompts and the Step 20 outputs with
`--ngram-draft --draft-tokens 3 --trace-token-ids`. Compare XMX and packed
SIMD16 variants at verification width four. The vector trial extends the
packed M=1 projection to each active token and route, preserving inactive
rows and the reduction order. Check output bytes, token IDs, and executable
statistics before selecting a default. Measure submit, fence management,
step writes, route validation, suffix lookup, and history updates separately
from the fence wait. Report thread CPU time and GPU timestamps independently.

## Step 24 — Expert-prefill graph

`--expert-prefill` enables a separate 64-row prompt graph. The mode keeps the
decode graphs unchanged, expands the prompt step payload, uses a 64-row
ShortConv/GQA ring, and fixes compact MoE token bucketing with a two-word
64-token mask. Its public name describes the execution mode rather than the
implementation batch size. The existing M=1..8 path remains the default.

## Step 24B — Expert-bucket prefill scheduling

The opt-in `--expert-prefill` graph now uses a dedicated dense-prefill binary
with a four-row Q8 panel tile and a dedicated MoE compact-job ABI. A 64-row
prompt is compacted into bounded eight-token expert jobs; the production XMX
projection binary is instantiated at its verified M=8 register footprint and
keeps original token indices in the packed activation buffer. The M=1..8
decode graph is unchanged. `model_moe_test.cpp` includes a synthetic 64-row
route/output parity gate, including expert jobs split across the compact list.

The larger eight-token accumulator experiment was rejected: although a
metadata-reload variant reached the <=64-register and parity gates, its SLM
traffic measured 4.444 tok/s on the 200-token real-model prompt. The
production graph keeps the faster verified M=8 projection binary.

## Step 22B — Active GQA bound

The verified greedy N-gram path submits a non-empty proposal in one target
batch and uses M=1 only when no proposal exists. The GQA shader bounds each
query to `min(step_past + token + 1, capacity)` before the sliding-window
limit.

The current Q8 staged projection and shared 20-word step ABI remain the
verified M=8 prefill contract. A true M=16/XMX QKV path requires a separate
step ABI and shader specialization and is intentionally not enabled by this
checkpoint.

## Step 22A — End-to-end GPU timestamp profiling

`--profile-e2e` enables the existing per-dispatch Vulkan timestamp stream on
the real model runner. It reports embedding, non-MoE substages, MoE Route,
Gate/Up, Down, final RMSNorm and Q8_0 LM head, GPU greedy verification, and
the residual inter-dispatch gap. The profiler also reports prompt token count,
prefill batch width, N-gram acceptance histogram, and K=3/K=5 theoretical
verification ceilings. Routine inference leaves profiling disabled.

The model-runner test checks that every recorded interval is finite and
monotonic and that the sum of dispatch intervals fits inside the enclosing
GPU pass timestamp. Profile both German workloads with:

```sh
./build/zero --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  --prompt "$(cat build/step19/short-de.txt)" --max-tokens 97 \
  --ngram-draft --draft-tokens 3 --profile-e2e
./build/zero --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  --prompt "$(cat build/step19/qa-de.txt)" --max-tokens 200 \
  --ngram-draft --draft-tokens 3 --profile-e2e
```

## Recorded Vulkan graph diagnostics

`zero --gguf FILE --dump-mermaid build/pipeline_graph.mmd` builds
the ordinary M=1 decode command buffer and exports its actual dispatch order,
grids, ANV register counts, and `vkCmdPipelineBarrier2` masks. It writes the
same Mermaid source to stdout and the requested file, without submitting GPU
work. The capture uses a context capacity of one model sliding window.

The overview lists all 48 logical block scopes, including each loop-core
pass. Expanded views show Block 0 and the second execution of the loop-start
block, where the rank gates execute. Solid SSBO edges are derived from bound
buffer identities and declared read/write uses; dotted edges retain recording
order with unrelated scopes omitted. Read-only weights are omitted. Indirect
dispatches retain their GPU argument-buffer identity and byte offset rather
than inventing a grid. Low-register adjacent producer/barrier/consumer pairs
(both <=45 GRFs) are highlighted as inspection candidates, not a proof that
fusion is legal or profitable. No inference scheduling changes are made.

Colocated `dispatch_graph_test.cpp` covers hazards, recording reordering,
barrier masks, indirect arguments, escaping, and candidate selection.
`model_runner_test.cpp` checks the 48-slot overview and loop-gate detail without
changing runner state.

## Step 26 — Systematic micro-dispatch fusion

Baseline `6b66683` records 1,895 dispatches and 1,256 barriers for M=1.
Fuse depth mixing with optional weighted RMS, K/V ShortConv with Q/K/V and
relative preprocessing, GQA merge with cache append and output gating,
rank-gate blending with weighted RMS, and the MoE reduction/ShortConv/residual
tail. Preserve FP32 operation order, causal rings, speculative rollback,
inactive rows, and M=1/4/8/64 contracts. Keep the standalone kernels as test
references. KernelBatch uses 16 descriptors for these fused interfaces;
bindings 0..11 retain their existing meanings in existing shaders.

Require colocated fused-versus-unfused/CPU tests, <=64 live registers and zero
spills/fills, all CTest gates, exact token-ID parity on both Step 19 German
workloads, and matched end-to-end timings. Re-export
`build/pipeline_graph_fused.mmd` to measure the actual dispatch/barrier reduction;
targets are fewer than 1,050 dispatches and 650 barriers. The user explicitly
requested that this work remain uncommitted and that fused candidates be
preserved even if performance does not improve. Do not create the checkpoint
commit for this step unless the user later requests it.

The user approved extending the five chains with fused router/Top-8 selection
and the post-attention ShortConv/residual/depth-mix boundary to pursue the
remaining barrier target.

Use `scripts/compare_model_fusion.sh` for paired real-model runs with exact
token-ID and output-byte checks, binary/SPIR-V hashes, and retained raw logs.
Its `--profile` mode is a separate instrumented run, not normal throughput.
For example, pass `--baseline BASELINE_DIR --trial . --gguf MODEL
--prompt-file build/step19/qa-de.txt --max-tokens 200 --logs build/step26/pair`.
The corrected profile classifies loop gates as Non-MoE; the fused MoE tail is
charged to Down. Export the final graph to both `build/pipeline_graph_fused.mmd`
and the requested repository-root `mermaid.mmd`.

For per-operation analysis, run `model_fusion_bench --gguf MODEL --prompt-file
build/step19/qa-de.txt --iterations 3`. It uses the production runner and Vulkan
timestamps for M=1 decode, M=4 verification with rewind, and M=8 prefill. It
reports dispatch counts and per-operation mean times; decode register counts
are explicitly not attributed to other batch widths. It checks finite logits,
timestamp consistency, and cursor progression. This instrumented benchmark is
kept out of routine CTest and separate from end-to-end throughput.

## Step 27 — Repair fusion performance regressions

Keep Step 26's fused paths and uncommitted state. Snapshot the pre-tuning fused
shaders and executables in `build/step27/before/`. Use the existing C++/Bash
native Vulkan harness; do not add Python adapters or port inference to Triton.
Run ten controlled shader trials with serialized GPU execution, following the
xpu-kernels occupancy/fusion guidance. Check exact old-chain/CPU parity,
<=64 live registers, zero spills/fills, tails and cache rewind before timing.

Investigate router workgroup concurrency, shared activation reuse and paired
expert dot products. In depth/boundary kernels, investigate parallel source
reductions while retaining the strided-128, SIMD16, sequential-eight-partial
FP32 reduction tree. Keep source-dependent algorithm choices tied to actual
parallelism and validate every source count. Collect profiler data separately
from clean timing runs, compare the real German workloads, and refresh the
recorded Mermaid graph. Do not commit or revert the fused implementation merely
because a trial is slower.

Follow-up: retain the virtual 128-lane RMS tree while increasing the fused
loop-gate projection workgroup to the verified 1024-invocation device limit.
Keep source-ordered depth mixing in a per-channel register, store the mixed
value once, and accumulate its RMS square in the original channel order.
Re-run exact old-chain, independent CPU, ring-state and complete model gates.

Profiler workflow and reporting rules for this Xe/Mesa stack:

- Xe-Forge's native Vulkan comparison remains the performance path.
- Unitrace's successful OA stream open proves stream access only. Its installed
  Level Zero tracer does not attribute Vulkan dispatches, so do not report
  per-dispatch OA values from those captures. Kernel-driver traces, when
  available, are separate activity evidence and not dispatch counter data.
- GTPin profiling is not established for these captures because the required
  ANV driver handshake is absent. Do not claim instruction or basic-block
  results without evidence that the actual Vulkan shader was instrumented.
- Classify VTune's generic `i915` warning as an unsupported/generic driver
  diagnostic, not as proof that Xe hardware counters are permission-blocked.
  Diagnose permissions only from a direct OA open/access failure or an
  authoritative Xe permission check.

Keep profiler captures separate from clean throughput measurements. Report
counter attribution as unavailable when the tool did not capture Vulkan
dispatches; do not substitute stream-open success or generic driver warnings
for per-dispatch evidence.

Profiler schedule contract: per-dispatch profiling uses the same dependency-
depth order and hazard barriers as normal replay. Preserve a query-slot to
registration-ID map so `Times` arrays retain their public indexing and profile
entries name the dispatch that actually ran. The `profile_schedule` CTest gate
must exercise a graph whose registration and replay orders differ.

The decode normalized-source cache trial is saved under `build/step27/` for
continued analysis. Its first old-GPU mismatch was two ULPs, so it is not in
the default shaders and its performance is not an accepted result. Keep the
fully fused, exact-parity implementation as the runnable state.

## Step 28 — Parallelism-preserving horizontal fusions

The user now authorizes the final Step 26/27/28 commit. Freeze the current
879-dispatch / 632-barrier stack in `build/step28/before/`. Retain every useful
output tile and padded/inactive-row contract; do not serialize projections
into one token workgroup. Preserve <=64 live registers, zero spills/fills,
and exact 97-token/200-token German greedy IDs and output bytes.

- LM head: Q8 dot -> exact FP32 softcap -> per-workgroup visible-vocabulary
  winner in one pass, followed by one greedy merge. Keep full softcapped logits
  for sampling/oracle callers. Use `INKLING_Q8_HEAD_EPILOGUE` and supplied
  partial-count merge mode `INKLING_GREEDY_HEAD_MERGE`; no host readback.
- Attention input projections: one multi-range dispatch for QKV, gate, sink,
  and relative. Preserve distinct Q/K/V inputs, Q8/F32/F16/BF16 decoding,
  existing arithmetic orders, and all M=1/4/8/64 modes.
- Rank projections: one 3*rank workgroup X range for Q/K/V loop-down, then
  the existing gate/RMS barrier; 192 workgroups at rank64, <=45 GRFs.

Contracts/ownership: orchestrator owns shared headers, build, LM-head shader/
module/tests, model-runner wiring, profiling labels, integration and commits.
The projection worker owns `model_gpu_projections.cpp`, its colocated tests,
and `fused_attention_proj.comp`; its private metadata uses word offsets and
bindings 0..14, with StepState at10 and six distinct output buffers.
The rank worker owns `model_gpu_loop.cpp`, `fused_loop_test.cpp`,
`loop_down_qkv.comp` and `loop_down_test.cpp`; no static weight repacking needed.
GPU tests and benchmarks remain serialized by the orchestrator.

Target actual normal M1 graph: <=689 dispatches (expected685), barriers
remain below650. Re-export `build/pipeline_graph_step28.mmd` and `mermaid.mmd`.
Run Release CMake/CTest, both normal paired throughput runs and separate
`--profile-e2e` runs. Commit only after verification as:
`perf(step28): horizontal projection fusions and fused LM-head softcap/argmax epilogue`.

Step 28 verified recording: 685 dispatches / 630 barriers on the real M=1
48-slot graph (`mermaid.mmd`), versus 879 / 632 before these three fusions.
The attention input range retains 1,075 workgroups (60 GRFs at real M=1),
Q/K/V loop-down retains 192 (44 GRFs), and the head/merge scope has two
dispatches. New leaf coverage reaches 64/60/44 GRFs respectively, with zero
spills/fills, independent CPU checks and bitwise old-GPU comparisons.

Matched Release German97 and QA200 runs preserve every ID and output byte,
also matching the unfused reference. Normal short prefill/decode changed
26.016/11.429 -> 25.199/11.332 tok/s; QA changed 26.395/12.638 ->
25.281/13.021 tok/s. Short decode is indistinguishable; QA decode improved
3.03% in this pair; prefill regressed 3--4%. Retain the fused stack for analysis.
Raw manifests/results and separate instrumented comparisons are in
`build/step28/`. Profiled mean decode-round GPU time is 103.223 -> 97.886 ms
(short) and 150.900 -> 145.465 ms (QA); do not substitute these for normal
throughput. Existing prefill profiling omits `run_prefix()` submissions and
includes the load-time warmup: propose repairing that coverage separately,
and do not infer full prefill GPU throughput from the incomplete stage table.

## Step 29 — Remove remaining output-owner boundaries

Freeze d06ba41 binaries/SPIR-V and source in `build/step29/before/`. Continue
the native Vulkan C++/Bash workflow, preserving exact greedy IDs on both
German workloads, <=64 live GRFs, zero spills/fills, and <=32768 SLM bytes in
new kernels. Keep tests/benchmarks and rejected variants for analysis; no stash.

- Fuse Q8 embedding lookup and its exact strided-128 weighted RMSNorm, one
  128-thread workgroup per token (M1/4/8/64).
- Decode Down: one workgroup owns eight complete output columns, visits the
  selected experts in routing order, and applies ShortConv/residual/ring writes
  directly. Keep all 288 output-row workgroups at hidden2304. Preserve cached
  packed NVFP4 and raw/sharded NVFP4/Q8 decode helpers and old FP32 edges.
- Decode GQA: one 1024-thread workgroup owns a KV head and its three Q heads,
  with eight virtual128-thread chunk groups. Publish private chunk partials
  within the workgroup, merge in exact old chunk order, then append the owned
  KV slice and apply the gate. No cross-workgroup result dependency.

Parent owns shared headers/build/runner and Down shader/test/integration.
Embedding worker owns `embedding_norm.comp`, `model_gpu_embedding.cpp`, and
`embedding_norm_test.cpp`. GQA worker owns `fused_gqa_decode.comp`,
`model_gpu_gqa.cpp`, and `fused_gqa_decode_test.cpp`. CPU implementation is
parallel; the orchestrator serializes all GPU work.

Expected normal real M1 graph if all three pass: 588 dispatches / 533 barriers
(685/630 baseline). Keep M4/M8/M64 projection and cache contracts covered by
the existing gates. Re-export Mermaid to `mermaid.mmd` and
`build/pipeline_graph_step29.mmd`; run CMake/CTest and matched German97/QA200
throughput through Xe-Forge. Leave this follow-up uncommitted for inspection.

## Step 30 — Fuse rank-input producers and boundary routing

The current user request authorizes a verified Step29/30 checkpoint. Freeze
the tested Step29 source, binaries and SPIR-V in `build/step30/before/` (588
dispatches / 533 barriers). Do not stash or discard the fusion stack merely
because throughput does not improve. Measure that outcome explicitly.

- Non-loop decode: combine the attention boundary with the existing parallel
  1024-invocation router/Top-8 implementation, publishing normalized activations,
  logits, routes, residual and ring state in one dispatch.
- Loop decode: combine the attention boundary with the 64-row FFN rank-down,
  and combine depth mixing with the 192-row horizontal Q/K/V rank-down.
  Keep one SIMD16 workgroup per rank row. Recompute immutable producer inputs
  locally instead of adding an unsafe grid barrier or serializing the rank grid.
  Only row zero publishes mixed vectors and ring updates; inactive producer
  headers retain their previous mixed values while rank-down still executes.
- Preserve every stored FP32 edge, reduction order, exact greedy token ID,
  <=56 live GRFs and zero spills/fills in the new kernels. Separate numerical
  parity, invalid-ABI, inactive-header, ring-wrap/rewind and guard tests belong
  beside the new host modules. Do not weaken existing <=64-GRF gates.

Ownership: orchestrator owns interfaces, build definitions, boundary/router
fusion, runner integration, documentation, integrated verification and commit.
The depth worker owns `depth_loop_down.comp`, `model_gpu_mix_loop.cpp` and
`depth_loop_test.cpp`. The boundary worker owns `boundary_loop_down.comp`,
`model_gpu_boundary_loop.cpp` and `boundary_loop_test.cpp`. GPU leases are
exclusive; CPU work may run concurrently.

The candidate can remove 80 dispatches and 72 barriers: four full-attention
loop steps merge three depth mixes alongside rank-down, saving two additional
dispatches each. Expected real M1 recording is 508 / 461; verify the exported
graph rather than reporting this estimate as a result. Export
`build/pipeline_graph_final.mmd` and `mermaid.mmd`, run Release CMake/CTest,
matched German97 and QA200 throughput plus separate `--profile-e2e` captures,
and the 570-token `--expert-prefill` prompt. Use the same frozen baseline and
timing settings; preserve all IDs/output bytes. Commit the verified milestone
only after these checks finish.

Step30 leaf gates are green: boundary/router42 GRFs, depth/QKV-rank49,
boundary/FFN-rank53, zero spills/fills. Each compares against the old GPU
chain bit-for-bit and an independent CPU reference, with inactive rows,
guards and ring rewind covered. Runtime epsilon preserves the old RMS
divide/add lowering; precise source-normalization edges stay isolated from
the reduction. Split uniform guards avoid invalid glslc specialization IR.
The real exported graph measures508 dispatches /463 barriers (80/70 fewer
than Step29), not the estimated461 barriers. Its rank grids remain192/64.

Barrier accounting: f0 removes24, f2 removes24 and f1 removes22. At the
two loop restarts (logical18/30), the original depth producer could run
before its messages were ready, so fusing it into rank-down removes a
dispatch but not a dependency level. Compute barriers531->461, plus two
endpoint barriers in both captures, explain533->463.

Release final verification:34/34 CTest gates pass (136.37s), including
colocated boundary/router, boundary/rank and depth/rank tests. The updated
mini-model budget is603 dispatches /510 barriers; its arbitrary-width GQA
fallback remains different from the real128-wide grouped-head path. Mermaid
parses as flowchart-v2 (101 displayed nodes,147 edges).

Matched normal Xe-Forge native Vulkan runs versus the frozen Step29 binary:

| Workload | Before prefill tok/s | Fused prefill tok/s | Before decode tok/s | Fused decode tok/s |
| --- | ---: | ---: | ---: | ---: |
| German97 (38 prompt tokens) | 27.727 | 25.892 | 11.236 | 8.684 |
| QA200 (200 prompt tokens) | 27.661 | 27.313 | 13.013 | 11.531 |
| Expert-prefill570 (one output token) | 38.817 | 38.969 | -- | -- |

Every generated ID and output byte matches both Step29 and the Step28
reference. Both decode comparisons are SLOWER; retain the fused stack as
requested, with no claim of a performance win. These are individual matched
pairs, with reversed arm order on QA, not confidence intervals.
The570-token expert-prefill pair is INDISTINGUISHABLE and produces the same
next token74855. Model upload is excluded from all prefill throughput rates;
normal and instrumented runs remain separate. New M1 rank fusions do not
replace the expert-prefill projection path.

Separate per-dispatch timestamp captures (mean ms/adaptive decode round):

| Stage | German before | German fused | QA before | QA fused |
| --- | ---: | ---: | ---: | ---: |
| Total GPU | 102.748 | 129.329 | 146.018 | 162.303 |
| Embedding/norm | 0.038 | 0.036 | 0.035 | 0.038 |
| Non-MoE | 51.472 | 73.932 | 55.827 | 71.022 |
| Separate routing | 3.924 | 2.090 | 4.093 | 3.032 |
| Fused boundary/routing | 0.000 | 4.883 | 0.000 | 2.855 |
| Gate/Up | 23.172 | 23.549 | 48.360 | 47.790 |
| Down/tail | 15.430 | 15.764 | 26.389 | 26.448 |
| Other MoE | 0.017 | 0.015 | 0.216 | 0.207 |
| Final norm/head | 7.354 | 7.315 | 9.283 | 8.258 |
| Token verification | 0.094 | 0.102 | 0.132 | 0.127 |
| Unaccounted GPU gap | 1.247 | 1.642 | 1.683 | 2.526 |

There are92 German rounds and112 QA rounds. Combined Non-MoE+routing is
55.396->80.905ms and59.921->76.910ms; that conserved scope accounts for most
of the regression. The rank substage now includes absorbed producers, so
its7.268->40.689ms (German) must not be treated as equal-scope rank-only
timing. F1 repeats preparation64/192 times per selected query; F0 repeats
convolution/source preparation across64 rank WGs. Retain those costs for
follow-up analysis. Existing prefill profile coverage omits prefix-only
submissions; only wall-clock prefill rates above are used. Existing GQA name
classification also excludes gqa_* names and includes attention boundaries;
do not interpret that raw substage as isolated GQA time. Repair those separate
profiling coverage issues only after proposing them to the user.

Raw manifests, exact ID traces, normal Xe-Forge verdicts and separate profile
captures are in `build/step30/`. `scripts/compare_model_fusion.sh` now also
supports `--expert-prefill --measure-prefill` for a paired prompt-only metric.

## Production boundary restore and explicit C++ error handling

The user authorizes restoring only the regressing f0/f1/f2 production wiring
from the frozen Step29 builder. Preserve output-owner Down/GQA, embedding
normalization, horizontal projections, LM-head epilogue and expert-prefill.
Keep the three independent fusion leaf tests and all34 CTest gates; their
experimental shaders are tested but no longer selected by ModelRunner.
The restored real graph exports588 dispatches /533 barriers; mini-model
fallback records683/580 and retains its original parity/resource assertions.

All engine targets now use C++23 and `-fno-exceptions`. `status.hpp` defines
`Result<T>` (`std::expected<T,Error>`) and `Status`; recoverable input, file,
Vulkan, tokenizer, graph and model errors propagate explicitly. Fallible
owners use checked factories and ordinary RAII destruction on error returns.
No process-abort or nonlocal-jump replacement is allowed in production code.
Test assertions may exit a failed test, while expected invalid-input cases
inspect errors and unchanged state directly. Number parsing uses from_chars;
container indices and lookups are validated instead of exception-based access.
AGENTS.md documents the policy and an ALL build target scans src for violations.
Status tests exercise parsing boundaries, checked indexing and RAII cleanup
on failed propagation without adding benchmark loops or another CTest gate.

Interfaces were agreed before parallel packages. Parent owns status/build/
policy/docs, runner, sampling/speculation and integration. Vulkan worker owns
device/buffer/pipeline and their tests; parser worker owns GGUF/tokenizer and
their tests; model worker owns ModelGpu/Weights/MoE production modules; kernel
worker owns KernelBatch/reference/Q8/graph/InklingKernels, then the released
CLI/driver package; test worker owns remaining colocated tests; NVFP4 worker
owns its reference/GPU/benchmark modules. GPU verification remains serialized.

Freeze49d7476 under build/no-exceptions/before and the restored pre-migration
binary/SPIR-V under build/no-exceptions/fast-before. Final acceptance: clean
policy scan and Release configure/build,34/34 CTest, exact German97/QA200
greedy IDs, restored588/533 Mermaid, German decode>=11.2tok/s, QA>=13.0tok/s,
and570-token expert-prefill about39tok/s in matched uninstrumented runs.
Commit only after verification as:
`perf(core): restore fast 588-dispatch boundary and enforce -fno-exceptions`.

Migration validation: the full project builds with C++23,
`-fno-exceptions` and `-Werror=unused-result`. Fallible public APIs are nodiscard;
that compiler check caught three decoder test dispatches ignoring their Status,
which now inspect it. The default engine_tests gate also executes device/buffer/
pipeline failure checks (missing/malformed SPIR-V, invalid device/memory,
move ownership, callback failure with completed reusable fence). Both full
34-gate runs passed before the final callback-state regression was added.

Read-only review then reproduced a stale-rewind bug: a failed post-submit
callback could leave old target/draft rewind permissions usable after GPU ring
history was overwritten. The new colocated test fails on that old behavior.
Execution/in-step profiling/route errors now fault the runner, clear selection/rewind
permissions and reject subsequent inference/rewind until recreation; ordinary
preflight errors remain non-mutating and do not fault a valid runner. Successful
dispatch recording/math are unchanged. Post-commit timing-query failures
return errors without discarding an already committed, coherent model state.
Keep the red/green logs in
build/no-exceptions/fault-{red,green}.log and rerun final gates/benchmarks.

Final verification: Release configure/build succeeds; all six C++ targets carry
C++23, -fno-exceptions and -Werror=unused-result. Source policy scan is clean.
The final fault-safe code passes34/34 CTest gates (136.40s), including target
and draft callback-failure regressions. Native export confirms588 dispatches /
533 barriers, max62 GRFs in displayed production scopes; Mermaid parses with
109 displayed nodes and163 edges. No shader sources changed in this milestone.

Final matched uninstrumented measurements, frozen fast reference -> candidate:

| Workload | Reference | Candidate | Scope |
| --- | ---: | ---: | --- |
| German97 decode | 11.219 | 11.207 | tok/s; all97 IDs and output bytes identical |
| QA200 decode | 13.012 | 12.878 | tok/s; all200 IDs and output bytes identical |
| Expert-prefill570 | 36.553 | 38.556 | prompt tok/s; next token74855 in both arms |

German meets11.2 and expert-prefill is approximately39. QA is within about1%
of its matched fast reference but does not meet the strict13.0 floor in this
pair. Do not round that miss into a pass. Earlier pre-fault-guard migration
runs measured11.302/12.997 decode tok/s, also exact parity, but the table above
is the final revision. Extra fixed QA repeats were stopped at the user's
explicit request to finish before consuming their weekly limit; incomplete
pair2 is excluded and no three-pair median is claimed. Keep all raw manifests,
completed comparison logs and canceled-repeat note in build/no-exceptions/.

## Eight-token expert-prefill with gathered FP16 components

Continue the user's register-pressure experiment on the Arc 140T with native
Vulkan/ANV and Xe-Forge's external benchmark adapter. The original nominal
M8 projection consumes four token rows per dispatch slice. Full M32 and M24
register tiles failed the 64-GRF gate; keep their diagnostics under
build/prefill32/ and build/prefill24/. The selected follow-up fills all eight
rows of the existing 8x8x16 cooperative matrix for expert buckets of 5--8
tokens, with a separate short projection for buckets of 1--4 tokens.

Fuse expert gathering into the existing exact three-component FP16 packing
passes. Job-major contiguous rows let coopMatLoad replace persistent indirect
row addresses inside the projection. Keep the FP32 correction/addition order,
SiTU handoff, per-route fallback flags, direct FP32 fallback and routing-order
output reduction. Padding is zeroed by a uniform packer path; inactive rows
and reused graph tails must remain correct. Prompt chunks remain64 tokens.
The compact list also supplies the gather dispatch, using the existing
route-low16/token-high16 job ABI. Full and short projections share the job
grid and use disjoint uniform count guards. This adds two projection
dispatches per MoE layer; the leaf fixture measures10 barriers versus7 in
the original layout.

Resource acceptance is SIMD16, max64 live GRFs, no spills/fills and no
projection SLM. Actual Gate/Up and Down resource queries report64 GRFs for
full buckets and56 for short buckets. Select this layout only when both
projection variants pass executable diagnostics and the gathered buffers fit
the device range; otherwise retain the original layout for that shape.

The rejected, unshared layout traded activation scratch capacity for lower
projection register pressure. For H2304/I1152/E128/Top8 and64 tokens,176 compact jobs need
1408 padded rows. The two packed buffers total29,196,288 bytes per logical
block, versus4,423,680 before (24,772,608 extra). Forty-eight such blocks add
1,189,085,184 bytes of reserved scratch; it is not transient-buffer aliased.
Model upload/setup is excluded from prefill throughput and must be reported
separately when assessing this tradeoff.

Before committing, require Release configure/build and all51 CTest gates,
bit-identical complete next-token logits and three greedy IDs on both
QA200 and stress570 against frozen b8d173b, and a repeatable measured
prefill gain on both prompts. The harness labels individual gains within2%
INDISTINGUISHABLE. Use alternating arm order,
the same --expert-prefill --measure-prefill harness, one generated token,
unchanged prompts and no profiler in acceptance runs. Keep a tie visible.
The earlier full-bucket-only candidate wins stress but ties QA in two of
three pairs, so it is not accepted. Preserve its six pairs separately.

Final uninstrumented short/full comparisons use two complete paired rounds,
trial-first then baseline-first. All four pairs match next-token ID74855
and output bytes. Every observed rate is higher than its matched control;
retain the first stress pair's INDISTINGUISHABLE verdict.

| Prompt | Round/order | b8d173b prefill tok/s | Short/full prefill tok/s | Paired gain |
| --- | --- | ---: | ---: | ---: |
| QA200 | 1 / trial-first | 40.247 | 42.498 | +5.59% |
| QA200 | 2 / baseline-first | 38.217 | 42.033 | +9.99% |
| Stress570 | 1 / trial-first | 41.165 | 41.642 | +1.16% (tie) |
| Stress570 | 2 / baseline-first | 40.811 | 42.566 | +4.30% |

Independent throughput medians are39.232->42.266 QA and40.988->42.104 stress
tok/s; medians of paired gains are7.79% and2.73%, respectively. The observed
paired ranges are5.59--9.99% and1.16--4.30%; these are two-pair observations,
not confidence intervals. The modest stress gain has one tie, so do not
describe this revision as a demonstrated7--10% win on both prompts.
Model upload/setup is excluded from these wall-prefill timers. Setup times
vary29.3--78.2 seconds across these arms; system memory was under pressure
during the final pair. Do not attribute setup variation to kernel throughput.

The earlier full-only revision has three stress wins of10.92%,7.10%,7.20%
(42.313--43.809 tok/s), but QA gains6.72%,0.75%,1.29%. Preserve that evidence
as a distinct source revision; the two candidates were not directly paired.
The unshared short/full revision is not accepted: the user rejected its
large scratch cost. Its timing table remains historical evidence only.

Artifacts live in build/prefill8/: candidate/ is the full-only snapshot,
split-candidate/ is the frozen short/full snapshot. paired-summary.json
retains all rates, ratios and upload times. pair*-*/ and split-pair*-*/
retain source/binary/SPIR-V manifests, raw CLI logs and output-byte/ID checks;
logs/xe-* retain Xe-Forge verdicts. Xe-Forge0.4.0 at0c0dfd7 uses --dsl sycl
as adapter bookkeeping; the actual executable and backend are C++/Vulkan/ANV.
Target reports Intel(R) Graphics (ARL), Arc140T; Mesa26.0.8-1ubuntu0.3,
shaderc2026.1-1, glslang16.1.0-1, Release C++23 -fno-exceptions.

Separate cache-disabled native ISA capture logs/split-resources-isa.log
confirms dpas.8x8(8), SIMD16,64/56 GRFs and zero spills/fills/SLM for full/
short Gate/Up and Down. It is outside every performance comparison. Routine
tests include active counts0--9,17,63,64, then4,1,0 after a full replay,
nonzero FP16 residual components, an unrepresentable input triggering only
the correct token's fallback routes, CPU-reference output and inactive guards.

The unshared short/full revision passed51/51 CTest (232.15s), and both
prompts' three complete200,058-element FP32 logit vectors and three greedy
IDs matched b8d173b bit-for-bit. That correctness does not justify its memory
cost. The prior native trial score is historical, not an acceptance verdict.
The pre-existing untracked prefill32 shader is outside this change.

### Shared packed workspace: remove the duplicate allocations

The user explicitly requires fixing the1.19GB scratch increase. Packed FP16
input/handoff components have no persistent contents after their projection
consumers finish. Allocate one pair per64-token graph, shared by all its
ModelMoeScratch objects through checked factory reuse and shared ownership.
Keep routing, FP32 handoff/partials, flags and indirect commands per layer.
The existing KernelBatch buffer-hazard scheduler orders later producers after
earlier readers. This removes physical duplicate allocations; descriptor-only
aliasing would still reserve all the original allocations.

Packed capacity for the48-block real graph becomes29,196,288 bytes total
(27.84MiB), versus1,401,421,824 in the unshared candidate:1,372,225,536 bytes
less, a97.92% reduction. It is also183,140,352 bytes below the original
b8d173b graph's212,336,640 packed bytes. These figures describe the packed
workspace, not all model state or scratch. Shader sources/SPIR-V and the
64/56-GRF register/spill/SLM gates are unchanged.

The factory checks device, batch, H/I/E/Top compatibility before sharing.
Shared ownership survives owner moves/destruction. Graph construction shares
only expert-prefill workspaces; ordinary decode/verification allocation is
unchanged. A read-only prefill_graph() diagnostic lets tests and correctness
captures inspect the actual prompt graph rather than the decode graph.

Tests first fail compilation against the missing reuse API, then pass with
the implementation. Two differently ordered input batches execute consecutive
MoE layers using the same two packed VkBuffers, including different fallback
routes, active/inactive tails and replay. An intermediate owner is destroyed
before use, and incompatible dimensions fail explicitly. The model fixture
also checks exactly two distinct packed output buffers across its whole
expert-prefill graph. Focused model_runner and inkling_moe gates pass2/2.

Current evidence is under build/prefill8/shared-workspace/; the frozen native
candidate lives in candidate/. The real-model correctness capture checks
actual distinct packed buffer IDs, their byte total and max projection registers.
Both QA200 and stress570 report88 pack dispatches, exactly2 distinct packed
buffers totaling29,196,288 bytes, and max64 projection GRFs. Both three-vector
FP32 dumps and greedy traces match frozen b8d173b bit-for-bit. The IDs are
74855,150579,154841; each vector contains200,058 visible vocabulary logits.
Current executable/SPIR-V hashes and parity hashes are retained beside the
logs. Final Release configure/build and51/51 CTest pass (231.34s).

Fresh uninstrumented matched pairs versus b8d173b after the memory fix:

| Prompt / arm order | Baseline prefill tok/s | Shared-workspace prefill tok/s | Gain |
| --- | ---: | ---: | ---: |
| QA200 / trial-first | 40.372 | 43.349 | +7.37% |
| Stress570 / baseline-first | 41.192 | 43.183 | +4.83% |

Both Xe-Forge verdicts are FASTER; all output bytes and IDs match. These are
one fresh pair per prompt for this ownership revision, not repeated-pair
confidence estimates. Keep the earlier shader revisions' samples separate.
The unchanged projection shaders retain their proven register limits; do not
claim the earlier full-only7--10% stress range for this exact host revision.
Setup measures28.0--29.1s in these four arms and is excluded from throughput.
report.json, pair-{qa200,prefill570}/, logs/xe-*.log and the frozen source/
binary snapshot retain final evidence. Xe-Forge trial t2 records the limiting
stress pair in microseconds per prompt token, with full memory/parity results
in this report. The final shared-workspace candidate satisfies the resource,
correctness, memory and measured-throughput gates and is the commit checkpoint.

## InferZero ideas: shared FP32 workspace and SiTU packing epilogue

The user explicitly requests both changes identified in the local InferZero
review. Reference sources are zero/engine_alloc.h:46 (reuse allocations by
lifetime), zero/kernels/gemm_xw8.cl:375 (shorten operand lifetimes/unroll stages),
and its producer/consumer layout and activation epilogue. The local source is
/home/aras/Downloads/inferzero-2026.11.25.01-b231cd3-linux-x64; it is read-only.
Port the memory/scheduling ideas while preserving our exact FP32/FP16 math;
do not adopt its INT8 activation approximation or relax the64-GRF gate.

Freeze a0569a9 in build/inferzero-apply/baseline and use its binary/SPIR-V as
the performance control. Share the FP32 Gate output and routing-order Down
partials inside the existing checked workspace factory. Keep per-layer routes,
flags and indirect arguments, since mapped diagnostics need those after replay.
The FP32 buffers total7,077,888 bytes for H2304/I1152/Top8/batch64;48 separate
pairs used339,738,624 bytes. Sharing saves332,660,736 bytes (317.25MiB) of
buffer capacity without changing shader math.

Fuse three-component FP16 conversion into the SiTU output epilogue in both
XMX Gate/Up and direct Gate fallback. Keep the FP32 output for exact Down
fallback. Its raw prefix and packed component tail share one allocation and
binding6 with disjoint ranges. Input packed storage stays separate. This is
consumer-ready output packing; it is not an inner-loop FP32 conversion or a
scratch-free whole FFN. There is no cross-workgroup spin or projection SLM.
KernelBatch publishes the complete raw/packed output and route flags before
Down consumes them through its existing compute dependency.

The compact kernel resets Down flags and emits route-to-packed-row indices.
One per-layer uint buffer contains input flags, Down flags and that inverse
map, each with batch*Top entries. Input packing writes only the first section;
Gate producers atomically set the second section on inexact conversion. The
direct Gate fallback uses the third section. Padded rows are zeroed by XMX
Gate, including the short tile's upper four rows. Active Top and expert count
use shared specialization_ids.hpp macros; the host and shader share the
checked packed-row capacity formula. First-owner pipeline diagnostics select
the epilogue only when all full/short and direct variants fit64 registers,
zero spills/fills and zero SLM; other shapes retain standalone packing.

The first epilogue compiled at66 registers. Unrolling the three-component
matrix loop produces63 GRFs for full Gate/Up,59 for short Gate/Up,58 for full
Down and54 for short Down; direct Gate fallback uses57. All have zero spills,
fills and SLM on the real target. Keep the failed source/compile diagnostics
in build/inferzero-apply/variants and logs rather than accepting66 GRFs.

Colocated tests first reproduce distinct FP32 allocations, then verify shared
buffer IDs and independent outputs for consecutive layers/replays. Fusion
tests cover partial buckets, zero active rows, normal and inexact inputs,
direct Gate packing, small SiTU outputs requiring Down fallback, relative
accuracy on that small output, inactive guards and mixed Q8/NVFP4 graphs.
An integration test caught fusion being selected for non-XMX Q8 layers, whose
compaction was absent; a device job timed out. Preserve kernel diagnostics in
logs/device-error-kernel.log. Fusion now requires the actual XMX weight path.
Controlled tests pass after this correction; subsequent real-model runs are
healthy. Subgroup exchanges execute before short-circuit boolean expressions.

The real QA200 correctness capture confirms44 input pack dispatches and no
standalone handoff pack, with3 distinct workspace buffers totaling36,274,176
bytes and max63 projection GRFs. All three visible200,058-element logit vectors
and greedy IDs match b8d173b bit-for-bit. Packed plus raw workspace capacity
was368,934,912 bytes before this change. Additional flag metadata is96KiB
across48 layers, separate from that workspace accounting.

First fresh, uninstrumented Xe-Forge pairs versus a0569a9, model upload
excluded, one generated token, unchanged --expert-prefill --measure-prefill:

| Prompt/order | Baseline prefill tok/s | Shared + fused prefill tok/s | Gain |
| --- | ---: | ---: | ---: |
| QA200 / trial-first | 41.850 | 44.190 | +5.59% |
| Stress570 / baseline-first | 43.129 | 44.877 | +4.05% |

Both verdicts are FASTER and generated IDs/output bytes match. These first
pairs are screening observations, not confidence intervals. Keep subsequent
confirmation pairs and final correctness/test results below. Frozen candidate,
manifests, raw logs and exact-logit captures are in build/inferzero-apply/.

Final correctness and memory verification passes on both real prompts: each
capture reports44 input packing dispatches, zero handoff packing dispatches,
3 workspace buffers totaling36,274,176 bytes, and max63 XMX projection GRFs.
All six full logits vectors and six greedy IDs match b8d173b bit-for-bit.
Release CMake build and all51 CTest gates pass (231.49s), including the shared
workspace, mixed quantization and both fallback producers. A separate native
ISA/resource capture is logs/isa-resources.log, outside the timing runs.

Reversed-order confirmation pairs, same frozen candidate and harness:

| Prompt/order | Baseline prefill tok/s | Shared + fused prefill tok/s | Gain / verdict |
| --- | ---: | ---: | --- |
| Stress570 / trial-first | 43.742 | 44.002 | +0.59%, INDISTINGUISHABLE |
| QA200 / baseline-first | 42.336 | 42.803 | +1.10%, INDISTINGUISHABLE |

Both workloads have one FASTER pair and one INDISTINGUISHABLE pair, all four
directions positive. Independent throughput medians are42.093->43.497 QA
and43.436->44.440 stress tok/s. Median paired gains are3.35% and2.32%; the
observed paired ranges are1.10--5.59% and0.59--4.05%. These are two-pair
observations, not confidence intervals or evidence of a universal5--6% gain.
Retain the ties explicitly. The large allocation reduction and removed handoff
pass are established; the measured timing gain is modest. report.json records
every sample, scope, resource gate and workspace accounting. Commit this
verified memory/fusion checkpoint without further tuning or timing sweeps.

## Further InferZero transfers: activation ownership and input packing

The user requests implementation of the follow-up source review. Freeze
f66b5b5 in build/inferzero-next/baseline as the native Vulkan control. Release
transient activation allocations after the existing alias pass rebinds every
descriptor/dependency, preserving surviving owner ranges and host logits.
Expose released capacity in the recorded graph for correctness-only accounting.
Keep exact FP32 normalization for routing/fallback; optionally append exact
three-component FP16 planes and row flags in its producer, then gather by copy.
Compare both FFN producers against the original shader chain and standalone
converter, including replay, inactive rows and fallback components.

Replace the expert-prefill token-by-expert SLM table with one-workgroup
count/scan/scatter routing. Preserve the packed token/route ABI, inverse map,
padding, indirect launches and routing-order Down accumulation. The initial
new regression test fails the old32KiB compaction allocation; the candidate
uses1536 bytes and24 GRFs for128 experts, with zero spills/fills. No larger
DPAS accumulator tile or cross-workgroup spin is introduced.

A256-token integration candidate passes isolated compaction, expert MoE,
QKV ring and mini-model gates, and preserves the real QA200 final prompt logits
bit-for-bit. Its subsequent decode logits fail the b8d173b parity gate. Prefill
and decode use different ShortConv ring moduli; increasing prompt capacity
changes the state seen by decode. Do not promote this candidate or claim a
timing win. Preserve its source/binary/SPIR-V and failed vectors in
build/inferzero-next/failed256. Production retains64-token prompt chunks.
The rejected candidate generalized step offsets; production keeps the original64-token ABI.

An initial64-token producer-packing screen against f66b5b5 is SLOWER:
44.530 ->41.294 tok/s on QA200 (trial first). Retain the failed result in
pair-pack64-qa200. Before selecting packing, replace its64-step serial row-flag
reduction with a first-subgroup reduction and compare packing on/off under
the new routing layout. Final correctness, resources, memory and matched
timing results follow below; do not treat implementation alone as acceptance.

The revised packing+compaction screen gives43.603->45.479 QA200 (FASTER)
and45.142->45.970 stress570 (INDISTINGUISHABLE) versus f66b5b5. Isolating
packing with the allocation release and new compaction held constant rejects
packing on both prompts:

| Prompt / order | Packing off tok/s | Packing on tok/s | Verdict for packing |
| --- | ---: | ---: | --- |
| QA200 / on first | 44.602 | 41.684 | SLOWER (-6.54%) |
| Stress570 / off first | 46.943 | 45.385 | SLOWER (-3.32%) |

Both arms preserve output bytes and greedy IDs. Remove the producer-packing
APIs, variants and tests from production; retain their frozen source/binaries
and raw samples under build/inferzero-next/{pack64,pack64-v2,packoff64}.
The final implementation contains only allocation release, expert-sized
compaction, their colocated tests and graph allocation diagnostics. It keeps
the64-token chunk and M8/M4 projection paths. The final exact binary is frozen
in build/inferzero-next/candidate; final52-test, parity and timing gates use
that retained implementation, rather than the rejected packing experiment.

Final retained checkpoint: Release configure/build and52/52 CTest gates pass
(230.17s). Both QA200 and stress570 preserve all three200,058-float visible
logit vectors and all three greedy IDs bit-for-bit against frozen b8d173b.
The final IDs are74855,150579,154841 for both prompts. Final resource capture
reports63/59 GRFs for full/short XMX Gate and58/54 for Down, zero spills,
fills and projection SLM. Compaction uses24 GRFs,1536 bytes SLM and zero
spills/fills. Projection kernels and their M8/M4 tile geometry are unchanged.

The alias pass actually releases614,586,752 bytes of redundant activation
buffer capacity for QA200 and794,298,752 bytes for stress570, after all
descriptors and dependencies have been rebound. These are buffer capacities,
not measured physical-RAM/RSS deltas or peak setup-memory savings. Logits,
read-first inputs, indirect arguments and surviving owners remain allocated;
replay with changed inputs passes. The three-buffer MoE workspace remains
36,274,176 bytes, with44 input packing passes and no handoff packing pass.

Final fresh native Xe-Forge0.4.0/0c0dfd7 pairs versus frozen f66b5b5, same
scripts/compare_model_fusion.sh harness, --expert-prefill --measure-prefill,
max-tokens1, fixed prompts and model upload excluded:

| Prompt / order | f66b5b5 prefill tok/s | Retained prefill tok/s | Gain / verdict |
| --- | ---: | ---: | --- |
| QA200 / trial first | 43.487 | 44.883 | +3.21%, FASTER |
| Stress570 / baseline first | 45.140 | 46.229 | +2.41%, FASTER |

These are one matched pair per prompt, not confidence intervals or decode
throughput measurements. Keep earlier experiment samples separate. Final
evidence is build/inferzero-next/{report.json,candidate.sha256,final-*.f32,
final-*.ids,pair-final-qa200,pair-final-stress570,logs/final-*.log,logs/xe-final-*.log}.
The frozen candidate executable SHA256 is
cc19594af87f1d3892ce9910f4391995042bdd044659ba097da7e641e2dd3156.

## SIMD16 contract and SIMD8 findings audit

The user requests validation of the supplied source audit and fixes for valid
findings. The SIMD16 production request, two Q4_K SIMD16 decode helpers and
hardcoded reduction/fragment assumptions are confirmed. Source counts are68
subgroupAdd,20 shuffle and25 cooperative-matrix calls; the quoted latter two
counts are off by one. loop_down at width8 would have two subgroup writers to
one output, a data race rather than just duplicated safe work.

The live Arc query reports default32, explicit range8..32 and128 subgroups
per workgroup. A default width is not proof that request16 is supported.
The old check is reproduced by a synthetic default32/min32/max32 regression;
it also incorrectly rejected a supported16 request when the default was8.
The checked subgroup module validates enabled size-control/full-subgroup
features, compute stages and the explicit size range, and enforces the fixed
SIMD16 shader ABI. VkDeviceContext carries these capabilities through moves;
the ANV accumulator-layout flag also requires valid full SIMD16 support.

Pipeline creation validates actual executable widths before returning a
dispatchable owner. Unknown/mixed widths can no longer be aggregated to0 and
silently overwritten with16. Unavailable statistics remain marked unavailable.
All new failures use checked Status/Result returns and preserve RAII cleanup.

Compile-only baseline copies of vk_pipeline.cpp request16 and8. All five
representative shaders compile at both widths with zero spills/fills. Reported
GRFs16->8 are Gate/Up63->50, Down58->47, dense_prefill_xmx58->31,
loop_down37->21 and fused_loop_norm49->26. No SIMD8 shader is dispatched;
these unported mappings do not establish correctness or throughput. DPAS
instruction width8 is distinct from logical subgroup size16. Production
shaders and their arithmetic/launch geometry remain unchanged.

Evidence and primary Vulkan references are in build/subgroup-audit/report.md;
the frozen probe sources/headers/library, native binaries, raw compiler logs,
source_calls.json and shader-parity.log remain under build/subgroup-audit/.
Final build, regression and model-parity gates follow below.

Final audit verification: Release configure/build passes;53/53 CTest gates
pass (230.26s), including the new synthetic subgroup regression and live-device
capability/move checks. All192 existing SPIR-V artifact hashes match the
f3dc3cb checkpoint. A real QA200 expert-prefill capture and two following
decode steps preserve all three200,058-float visible vectors and greedy IDs
bit-for-bit against b8d173b. XMX projection max live registers remain63.
Logs are build/subgroup-audit/logs/{red.log,green.log,ctest.log,probe16.log,
probe8.log,shader-parity.log,parity-qa200.log}. No throughput claim is made
for SIMD8; it remains outside the supported production shader ABI.

## Runtime SIMD8 and paired M16 follow-up

The user requests actual SIMD8 tests, then reuse across more tokens. Freeze
d1a0826 as the SIMD16/M8 control. Unlike the earlier compile-only audit, these
private candidates execute on Arc 140T. Production subgroup guards and shader
sources remain unchanged; other engine kernels still run SIMD16.

A raw SIMD8 dense projection gives 40/40 wrong outputs. Correcting lane strides
and launch geometry yields 30 registers for two tokens and 31 for four, with
zero spills/fills and passing CPU tolerance. Both differ from SIMD16 in 21/40
values (max 4.7683716e-7), so neither satisfies exact production parity.

Measure the ANV SIMD8 matrix mapping before porting XMX: B fragment lane is
the output column and element is the K row; C element is the token row.
Retain eight subgroups with 64 invocations. Correct SIMD8 M8 uses 53 Gate/Up
and 51 Down registers; M4 uses 49/47. Pair two adjacent eight-token jobs for
one expert while decoding a weight tile once: M16 uses 64/61 registers.
All these projection variants have zero spills, fills and SLM. The paired
layout adds 33,792 bytes of job metadata per 48-layer graph and retains the
36,274,176-byte shared MoE workspace.

Both XMX candidates pass the existing independent MoE, replay, tail and
fallback tests in their private builds. Each preserves all three full
200,058-float visible vectors and greedy IDs against b8d173b on both QA200
and stress570. These are 12 exact vectors, not a full global SIMD8 CTest run.
The unchanged production checkpoint previously passed 53/53 CTest gates.

Fresh native Xe-Forge 0.4.0/0c0dfd7 pairs, same existing comparison harness,
--expert-prefill --measure-prefill, max-tokens 1, model upload excluded:

| Candidate / prompt / order | SIMD16 M8 prefill tok/s | Candidate prefill tok/s | Verdict |
| --- | ---: | ---: | --- |
| SIMD8 M8 / QA200 / baseline first | 45.379 | 45.006 | INDISTINGUISHABLE (-0.82%) |
| SIMD8 M8 / stress570 / trial first | 46.490 | 46.493 | INDISTINGUISHABLE (+0.006%) |
| SIMD8 M16 / QA200 / trial first | 44.812 | 43.648 | SLOWER (-2.60%) |
| SIMD8 M16 / stress570 / baseline first | 46.192 | 44.500 | SLOWER (-3.66%) |

Each row is one matched pair, without confidence intervals. All preserve
output bytes and IDs. No candidate earns promotion. Keep production SIMD16
and M8; no failed experiment is integrated. Frozen sources, binaries, SPIR-V,
parity outputs, raw samples and report.{json,md} are in build/simd8-run/.

A separate QA200 diagnostic exposes a pre-existing profiling gap: the CLI
profile includes warmup and the final logits chunk but excludes intermediate
run_prefix chunks. Its wall prefill timer still measures the complete prompt.
Do not mistake the partial GPU sum for a measurement of host overhead.
The diagnostic excludes warmup and requests logits for every 64-token chunk,
using the existing ModelRunner and Vulkan timestamps. The three extra logits
heads make this profiling-only, not a throughput acceptance run. Both arms
retain exact prompt+decode parity. XMX projection timestamps sum to 1381.738 ms
for SIMD16/M8 and 1581.939 ms for SIMD8/M16; the paired candidate also adds 352
dispatches over the four chunks. This localizes the regression to the
projection path but does not establish its hardware cause.

Identical route readbacks over the three full 64-token chunks show 73,728
token-expert routes in 10,631 nonempty buckets. Only 23.24% of buckets exceed
eight tokens, carrying 64.71% of routes; 61.04% of routes enter paired jobs,
including partially occupied pairs. The final eight-token chunk cannot pair.
Larger queues can expose reuse, but larger kernel tiles must still demonstrate
a gain. No DRAM/cache counters were collected, so do not claim proven memory
bandwidth saturation or cache behavior. Saved production ISA contains native
add(16), mul(16), and dpas.8x8(8); DPAS execution width does not imply that the
logical SIMD16 subgroup is software emulation.

## Mixed SIMD8/SIMD16 kernel policy

The user requests reducing SIMD16 use throughout the engine and explicitly
accepts performance parity: a speedup is unnecessary, while a repeatable
slowdown requires investigation. Freeze 55294cd in
build/subgroup-mixed/baseline as the production control. Its engine code is
identical to d1a0826; the intervening commit only records experiment results.

Separate hardware subgroup capability checks from the shader width contract.
ComputePipeline and KernelBatch select and validate the explicit width for
each module and operation. Unknown modules retain SIMD16. Legacy phases,
floating-point reductions and unported fragment mappings retain their fixed
width; no SIMD32 production request or automatic blanket width change is added.

Port 23 shader variants to SIMD8: expert compaction, fallback selection,
activation packing/gathering, routing selection, greedy selection, fused GQA
and MoE output, ordered expert accumulation, DSpark dense/Markov, and the
M8/M4 expert-prefill XMX variants. Seven elementwise block_ops modes and three
non-normalizing mtp_ops modes also use SIMD8. Keep eight XMX subgroups per
workgroup with 64 invocations. Preserve the independently tested SIMD8 matrix
fragment mapping and exact three-component activation reconstruction.

Packing and greedy shared arrays cover sixteen SIMD8 subgroups; their final
merges consume every active subgroup. Routing keeps a two-word selected mask
per lane so the 512-expert limit survives the narrower width. New regressions
cover high expert IDs across both mask words, ties and inactive rows, an
unrepresentable activation seen only by the sixteenth subgroup, and greedy
winners/NaNs in the upper subgroup partials. The initial subgroup test fails
the original global SIMD16 restriction before implementation.

Release configure/build and 53/53 CTest gates pass (231.11s). Both QA200 and
stress570 preserve all three 200,058-float visible vectors and greedy IDs
bit-for-bit against b8d173b. A separate diagnostic verifies all 23 selected
modules actually compile at SIMD8 with at most 54 live registers and zero
spills/fills at representative specializations. The fused M8 Gate/Up uses 53
registers and Down 51, versus 63/58 in the control; M4 uses 49/47. Projection SLM
remains zero. Both real prefill graphs have 449 known SIMD8 registrations,
562 SIMD16 registrations and two operation-specific registrations out of 1013;
these are recorded dispatch counts, including masked/idle dispatches, not GPU
time shares. The MoE workspace and released activation capacities are unchanged.

The frozen candidate is build/subgroup-mixed/candidate. Native Xe-Forge
comparisons use the existing harness and fixed prompts, with reversed run order
for confirmation. Keep ties visible and report every paired observation.
Final timing results and the acceptance decision follow below.

The user subsequently requests conversion before performance optimization,
then narrows the scope to unproblematic conversions with bit-for-bit logits
as a hard requirement and asks for tests to be rewritten accordingly. Keep
the floating-point reductions and unported fragments at SIMD16. Three more
safe diagnostic paths use SIMD8: Q4_K block decode, NVFP4 block decode and the
portable FP16 matrix tile. Each decoder covers every original value with
eight lanes. Rename the Q4_K helper around logical group-pair indexing; its
unchanged mathematical decoder remains usable by the legacy SIMD16 caller.
The final total is 26 compiled variants plus 10 operation modes. Of 51 compute
sources, 14 are fully SIMD8, two are mixed and 35 remain SIMD16-only, including
one diagnostic. Thus 37 shader files still contain SIMD16 paths.

The final full CTest run passes 52/53 gates (222.23s). Its one failure is a
shared test helper that still requires every pipeline to be SIMD16. Update
that helper to accept its caller's expected width; the Q4_K caller explicitly
requires eight. The failed engine_tests gate then passes on rerun (7.62s).
All 53 gates are green; the other 52 gates are unchanged. Preserve both logs
rather than claiming a fresh full 53-test rerun after the helper correction.

Final QA200 and stress570 captures preserve all six complete visible logit
vectors and greedy IDs against b8d173b. A separate differential capture of
the existing BF16 dense reference/tail/tiny-weight tests matches SIMD16 in
all 13,408 output floats. Its initial baseline run used the wrong SPIR-V cwd;
discard that capture and retain the corrected baseline run and comparison.
All 26 selected modules report SIMD8, at most 54 live registers, and zero
spills/fills. Fused M8 Gate/Up and Down remain 53/51 registers. Final source,
SPIR-V and native executables are frozen in build/subgroup-mixed/final/;
report.{json,md}, final.sha256 and logs/final-* record the evidence.

Retain every timing observation from the earlier 23-variant candidate:

| Prompt / order | SIMD16 prefill tok/s | Mixed-width prefill tok/s | Verdict |
| --- | ---: | ---: | --- |
| QA200 / trial first | 45.427 | 44.845 | INDISTINGUISHABLE (-1.28%) |
| Stress570 / baseline first | 45.780 | 46.609 | INDISTINGUISHABLE (+1.81%) |
| QA200 / baseline first | 46.251 | 43.190 | SLOWER (-6.62%) |

These are individual matched pairs using the existing native harness and
Xe-Forge 0.4.0/0c0dfd7, not confidence intervals. The slower QA confirmation
remains unresolved. Do not relabel it as noise or claim established performance
parity. The user defers optimization until after the correctness migration;
the final 26-variant binary is correctness/resource verified without another
timing sweep. Retain this selective SIMD8 checkpoint with that limitation,
preserving the original reduction trees and exact outputs.

## Mermaid performance analytics

Implement [mermaid-analytics.md](mermaid-analytics.md) with separate static and
instrumented exports. Static export still records the ordinary decode graph
without submitting inference. Capture examples (paths are relative to the
caller when using the script):

```sh
scripts/export_mermaid.sh --output build/static.mmd
scripts/export_mermaid.sh --output build/decode.mmd --mermaid-profile decode \
  --prompt-file prompts/qa200.txt --mermaid-samples 5
scripts/export_mermaid.sh --output build/prefill.mmd --mermaid-profile prefill \
  --expert-prefill --prompt-file prompts/qa200.txt --mermaid-samples 5
```

Captures replay the same chat-formatted prompt, reset the sequence between
samples, and discard warmup profiles (default one, `--mermaid-warmup N`). Decode
prepares context outside the measured scope, then consumes the same pending
token for each sample. Prefill includes every chunk, including prefix-only
submissions. Its diagram contains the actual per-chunk recorded commands;
later chunks retain their original registration IDs in `source D` labels.
Buffer IDs are namespaced by chunk, so no cross-submission RAW flow is inferred.
Each submission uses its own timestamp epoch; no inter-submission GPU gap is
fabricated. Capture metadata records build revision/tree state, actual device,
prompt/context lengths, active chunk sizes, sample count and timing scope.

Per-dispatch intervals, shader totals, logical-block totals and overview scopes
report mean, median, nearest-rank p95 and sample count. Aggregates are computed
within each complete sample before statistics. `pct_gpu` divides summed
dispatch intervals by the matching sum of GPU pass intervals. Whole-pass
timestamps span ALL_COMMANDS around the recorded workload, while dispatch
timestamps use COMPUTE_SHADER. Wall time includes instrumented submission and
profile readback; decode context preparation, resets and model upload are
excluded. `wall_tok/s` counts the matching completed tokens. Summed intervals,
positive successive gaps and overlapping intervals remain separate metrics.
Gaps are attributed once to the last barrier of each intervening boundary,
with top-gap entries referencing that same boundary, rather than measuring
barrier cost. Instrumented captures are separate from throughput acceptance.

Time colors use configurable display thresholds (`--mermaid-hot-pct`, default
10; `--mermaid-warm-pct`, default 2). `--mermaid-hot-blocks` adds the hottest
scopes to the existing detail views (default two). Fusion outlines retain a
separate, configurable GRF candidate policy (`--mermaid-fusion-grf-limit`,
default 45); the project register budget remains 64. Neither policy diagnoses
occupancy, launch overhead or a hardware bottleneck.

Geometry is resolved from SPIR-V literals/LocalSizeId and specialization
constants. Compiler subgroup width (including SIMD8), live GRFs, SLM bytes and
spill/fill counts preserve individual availability. Retained indirect arguments
are read back only when no later dispatch overwrites their storage. Unknown
runtime grids remain unavailable. Tensor traffic models currently cover simple
`block_ops` RMSNorm, binary elementwise and row-copy paths, including repeated
RMS input and learned-weight reads. They explicitly exclude tiny scalar control
descriptors. Other shader traffic and hardware counters are omitted. Descriptor
capacity and aliasing never establish transferred bytes or cache behavior.
Modeled effective bandwidth requires positive intervals above the timestamp
tick and a model for every sample. No DRAM or occupancy counters are collected.

Incomplete, invalid or mismatched graph/workload samples fail the capture with
a checked error; disabled profiling retains static geometry/resources without
timing percentages or derived bandwidth. Deterministic CPU tests cover these
cases, aggregate statistics, overlap, gap boundaries, resources, geometry and
stable Mermaid IDs/edge types. GPU regressions cover prefix/full replay maps
and complete model-profile submission coverage.

Validation: final Release configure/build and all 57 CTest gates pass
(227.38 seconds). Separate final-binary QA200 captures retain two samples after
one discarded warmup: decode has one submission / 564 dispatches per sample;
expert-prefill has four submissions / 4,040 dispatches, with active chunks
64/64/64/8. Both captures verify repeated fixed-workload logits equality. The
static export retains geometry/resources and omits timing fields. Output checks
cover metadata, stable detail IDs/edge types, both available compiler widths,
time colors, runtime indirect grids and clean static behavior. Evidence is in
build/mermaid-{static,decode,prefill}.mmd, build/mermaid-analytics-report.json,
build/mermaid-binary.sha256 and build/mermaid-{build,ctest}-final.log. These are
instrumented analytics checks, not an uninstrumented throughput comparison.

## Expert-prefill dispatch partition and Q8 XMX

Investigate the Mermaid M8/M4 overlap and final four direct MoE blocks against
frozen e6ff02b in build/moe-prefill-audit/baseline. Existing M8 and M4 guards
already assign disjoint jobs (5..8 versus 1..4 rows); identical grids did not
mean duplicate matrix products. Remove the inactive workgroups by appending
partitioned canonical job indices after the compact jobs and emitting distinct
M8/M4 indirect counts. Canonical jobs, gathered rows and inverse maps stay
unchanged. The shared launch ABI is Gate8/Down8/Gather/Gate4/Down4 at byte offsets
0/12/24/36/48. Compaction uses 2,048 bytes of SLM for 128 experts.

The real GGUF uses NVFP4 experts in Blocks 0..19 and Q8_0 in Blocks 20..23;
the Q8 dimensions/routing match the other blocks. The previous exclusion was
intentional format eligibility, not missing rank or dispatch wiring. Existing
NVFP4 XMX decoders cannot read Q8, and naive FP16 weight dequantization is not
lossless. Reorder Q8 bytes into eight-column K64 tiles, retaining both original
FP16 scales and all signed INT8 coefficients. The dedicated Q8 M8/M4 variants
use exact FP16 integer operands and apply the original K32 scales in FP32 after
DPAS. Three-component activation reconstruction and the fused packed handoff
are retained. M1 and ordinary prompt graphs keep SIMD16 arithmetic over the
same losslessly reordered bytes; a differential regression requires bit-exact
Gate/Up and Down outputs for original versus tiled Q8 storage.

The user explicitly prefers XMX and authorizes bounded FP32 differences when
independent tests and greedy IDs match, superseding the earlier bit-for-bit
requirement for this Q8 XMX prefill change. Fix the model-logit bound before
validation at abs(error) <= 2e-4 + 2e-5 * abs(reference), require finite values,
and compare every visible logit on both QA200 and stress570 plus matching
greedy IDs. Keep the split-only implementation bit-exact. Cover M4/M8 tails,
empty and full lists, changed-input replay, shared workspaces, tiny/nonexact
fallback rows, coefficient/scale preservation and resource limits. Compare
longer generated token-ID sequences as well as the three complete vectors.

Use the existing scripts/compare_model_fusion.sh native Xe-Forge adapter for
matched uninstrumented prefill comparisons, with identical prompts, model,
max-tokens 1 and --expert-prefill --measure-prefill. Reverse run order for
confirmation and retain all ties/regressions. Keep final captures and ISA/resource
checks separate from throughput runs. Final results and evidence follow below.

Final Release configure/build and all 59 CTest gates pass (230.46 seconds).
Six complete 200,058-float vectors (prefill plus two following decode steps on
both real prompts) satisfy the fixed bound; maximum prefill errors are
8.8692e-5 for QA200 and 7.9155e-5 for stress570. Both 32-token traces and output
bytes match e6ff02b. The split-only QA200 checkpoint remains bit-identical.
The differential Q8 storage test also requires exact SIMD16 Gate/Down bits.

All four Q8 variants compile at SIMD8 with native dpas.8x8(8) instructions,
zero spills/fills and zero projection SLM. M8 Gate/Down use 56/52 GRFs and M4
52/48; compaction uses 21 GRFs and 2,048 bytes SLM. The shared three-buffer
workspace remains 36,274,176 bytes. Q8 weights retain their original capacity;
the added job maps and indirect arguments total 35,136 bytes per 48-layer
expert-prefill graph. These are buffer capacities, not physical RAM/RSS deltas.

Fresh native Xe-Forge 0.4.0/0c0dfd7 comparisons, same existing harness,
--expert-prefill --measure-prefill, max-tokens 1 and upload excluded:

| Prompt / order | e6ff02b prefill tok/s | Candidate prefill tok/s | Gain / verdict |
| --- | ---: | ---: | --- |
| QA200 / trial first | 46.122 | 54.996 | +19.24%, FASTER |
| Stress570 / baseline first | 47.321 | 57.362 | +21.22%, FASTER |
| QA200 / baseline first | 46.383 | 55.979 | +20.69%, FASTER |
| Stress570 / trial first | 47.283 | 57.253 | +21.09%, FASTER |

Median paired gains are 19.96% and 21.15%, from two paired observations per
prompt, not confidence intervals or decode-throughput measurements. Retain the
separate split-only QA200 screen: 46.220 -> 46.049 tok/s (-0.37%),
INDISTINGUISHABLE. Do not claim that M8/M4 duplicated matrix products or that
partitioning alone recovers their original GPU time share.

Separate before/after QA200 timestamp captures cover every chunk, with two
samples after one excluded warmup. The first Gate pair now launches
grid=(36,50,1) at offset 0 and grid=(36,67,1) at offset 36; Down uses offsets 12
and 48 with the same class counts. Each pair totals 4,212 workgroups instead of
8,424. Logical blocks 44..47 sum to 1,059.77 -> 330.57 ms of mean dispatch
intervals across the complete 200-token prompt. Full captures contain 4,040 ->
4,168 dispatches, reflecting the added Q8 XMX stages. These instrumented
intervals are separate from the throughput comparisons; no DRAM counters or
runtime occupancy measurements were collected.

Evidence is build/moe-prefill-audit/{report.json,logit-validation.json,
timing-pairs.json,candidate.sha256,prefill-before.mmd,prefill-after.mmd},
logs/{final-ctest.log,parity-final-*.log,isa-resources.log,xe-*.log},
pair-*, ids32-* and the frozen baseline/split/q8/candidate snapshots. The final
candidate executable SHA256 is
cad0540dec56e430f02f07aa45f2195ada80ab1e35c76856adcf624d98423941.
The repository-root mermaid.mmd retains this final QA200 expert-prefill capture.

## Mermaid traffic models and mode-aware heat policy

Extend the exporter on top of a0b9ab9 without changing GPU kernels or their
dispatch/synchronization schedule. Keep the parked workgroup and decode-gap
experiments in their existing stashes. Use the same Arc 140T Xe-LPG+/ANV
stack and QA200 workload for instrumented decode and expert-prefill checks.

Record explicit logical dimensions for fused-attention auxiliaries, MoE
expert/top-k counts and LM-head visible vocabulary. Include them in graph
identity. Feed each submission's active tokens and starting context into
checked traffic formulas, independently of descriptor capacity. Model direct
MoE Gate/Up and Down/reduce, dense projections, batched Q8 prefill, all six
fused-attention ranges and scalar/paired/staged LM heads. Count quantized
payload/scales, actual reuse scopes, padded tile input reads, masked output
tails, head partials and valid fused Down history/taps/residual accesses.
Unknown formats or indirect expert routing omit the model. Preserve the
algorithmic-estimate/not-DRAM-counter disclaimer in detail and top-consumer
labels. Full equations and exclusions are in mermaid-analytics.md.

Use decode dispatch warm/hot thresholds of 0.35/0.85 percent and block
thresholds of 1.8/2.3 percent, retaining 2/10 percent for shader aggregates
and all prefill levels. Display the resolved policy in the capture node.
Existing heat overrides apply to all levels; new block-specific overrides
control overview and logical-block nodes. Resolve and validate overrides
against the active mode's defaults, including partial overrides. Static
exports retain geometry/resources and omit timing heat and derived rates.

Tests precede implementation: cover explicit quantized byte arithmetic,
mixed weight formats, per-token/tile and SLM operand reuse, MoE top-k,
active/padded rows, output tails, epilogue history at startup/full context,
head partials, buffer validation, overflow, unknown inputs, capture-to-rate
propagation, graph identity, color boundaries and CLI override validation.
Run the Release configure/build and full CTest suite, then serialize fresh
QA200 captures with one excluded warmup and two retained fixed-context samples
for decode and expert-prefill. Retain the capture source/binary identity,
separate logs and diagrams in build/mermaid-refinement. These instrumented
checks validate the exporter; they are not throughput benchmarks.

Final Release configure/build and all 59 CTest gates pass (228.95 seconds).
Fresh final-binary captures retain two samples after one excluded warmup and
enforce equal fixed-workload logits. Decode covers one submission, 564
dispatches and 533 barriers; expert-prefill covers four submissions,
64/64/64/8 active tokens, 4,168 dispatches and 3,852 barriers. Dispatch/barrier
counts and 196 common SPIR-V hashes match the frozen a0b9ab9 baseline.
The final decode diagram has 13 hot and 72 warm rendered nodes across the
overview, aggregates, details and top cards; its LM-head top card includes
modeled reads/writes. Static export has no heat assignments, timing,
percentages or modeled rates, and retains geometry/resources and dataflow IDs.

The root mermaid.mmd is refreshed from the final expert-prefill capture.
Final decode/prefill/static diagrams, report.json, shader-identity.json,
capture-binary.sha256 and logs/{configure-final,build-final,ctest-final,
decode,prefill,static}.log are in build/mermaid-refinement. Capture source and
binary identity are frozen there before publishing generated diagrams and
these validation notes; capture-source.tar, capture.patch and source_identity.hpp
retain the checkpoint identified by dirty:fea9190413ac.

## Rank-64 decode loop tuning

Target Inkling-2 Mini on the same Arc 140T Xe-LPG+/ANV stack, with SIMD16
and exact FP32 results. Investigate the parked WG128/SIMD8 experiment in an
isolated worktree; preserve the original stash. Compare WG64/WG128 SIMD16
FFN and QKV projections and an attention-boundary/FFN-rank fusion, using
independent scalar FP64 checks, exact old-kernel comparisons, changed-input
replay, rank/token/K tails and output guards before timing.

The candidate to accept is limited to the M=1, rank=64 FFN projection:
four independent SIMD16 rank rows per WG64 and four sequential K steps per
loop iteration. Preserve both FP32 accumulation chains and their reduction
tree. The host/shader launch constants live in specialization_ids.hpp.
Keep the existing QKV projection and separate attention boundary: grouping
QKV has not produced a repeatable gain, and the fused alternatives regress
in isolated whole-operator measurements despite removing 24 dispatches and
24 barriers. Failed variants and their data remain in
build/rank64-decode-audit; do not enable them in ordinary inference.

The FFN candidate's SPIR-V matches the repeated native unroll-4/WG64 trials.
Its 43 live GRFs still use the Xe-LPG+ minimum allocation of 64 GRFs;
zero spills/fills and zero SLM are resource gates, not an occupancy claim.
Initial isolated medians improve by approximately 5–7%, while a 64-pair
model comparison is indistinguishable. Do not claim a decode throughput win
from an isolated kernel measurement or from instrumented Mermaid timings.

Before enabling this candidate, require the normal configure/build/full
CTest gates and the predeclared regression check in
build/rank64-decode-audit/nonregression-plan.json. Run 512 alternating A/B
and B/A model pairs after four excluded warmup pairs, QA200, normal M=1
execution, profiling disabled, one device and one shared set of weights.
Replay each input at the same context in both recorded graphs; current
KV/ShortConv slots are overwritten and live lag slots remain disjoint.
Require all 516 complete logits vectors and greedy IDs to match exactly.
For GPU and host-forward wall time, require the one-sided 95% upper bound
on candidate/baseline total latency to be below 1.01, using 10,000 circular
moving-block bootstrap resamples at block lengths 8 and 16, seed 23.
Otherwise leave the optimization disabled. This bounds detectable
regression for the measured workload; it cannot prove zero slowdown in
every execution. Collect the final instrumented Mermaid separately.

The selected FFN kernel passes that regression gate: 512 pairs give mean
GPU latency 106.260 -> 106.094 ms and host-forward wall latency
107.588 -> 107.395 ms. The worst one-sided 95% upper slowdown bounds across
both block lengths are +0.436% GPU and +0.407% wall, below the predeclared
1% limit. These measurements support no material regression in this
workload, not a statistically established whole-model speedup. All 516
complete logits vectors and greedy IDs match exactly; the two 412,919,712-byte
files share SHA256
78d955b8969edeef15d830ae273f202f12fdab66a092ccd8bdf3c1eb131a82a3.

Final configure/build and all 60 CTest gates pass (230.38 seconds). The new
production-launch assertion failed on the old WG16 path before the host
change, then passed with WG64. All 200 common SPIR-V files match the frozen
f7deee0 baseline; the only newly selected module is loop_down_grouped.spv.
The normal inference sources contain no benchmark selection or replay hooks.
Frozen private harness sources, binary/shader identities, raw measurements,
the acceptance plan/results and report.md are in build/rank64-decode-audit.
The original stashes remain intact.

The separate final capture, build/rank64-decode-audit/ffn-decode.mmd,
retains 564 dispatches and 533 barriers, one excluded warmup and two
fixed-context QA200 samples. It confirms 24 FFN calls using grid=(16,1,1),
WG64/SIMD16, 43 live GRFs and zero SLM/spills/fills. QKV remains
grid=(192,1,1), WG16/SIMD16, 44 live GRFs and zero spills/fills. Its
instrumented timings are not the performance acceptance run.
ffn-comparison.mmd summarizes the selected change; candidate-decode.mmd
and comparison.mmd retain the rejected fusion experiment. The repository-root
prefill diagram is unchanged. Source identity dirty:c49946965a8f and its
snapshot precede these appended validation notes.

## Mermaid export entry points

Provide separate Bash entry points for decode, ordinary prefill, packed expert
prefill and static decode export. Delegate to scripts/export_mermaid.sh so
model loading, build setup, validation and capture semantics stay shared.
Give each mode its own default output under build/ and forward explicit
model/prompt/output/sample/heat options. Document commands, output paths,
fixed-context decode versus full-prompt prefill, and sequential GPU use in
mermaid-analytics.md. These exports retain instrumented timing semantics;
normal throughput/regression benchmarks remain separate. Verify Bash syntax,
help and preflight failure propagation without starting GPU captures.

All four scripts pass Bash syntax, help, missing-model failure propagation
and argument-forwarding checks, including prompts and paths containing
spaces. These checks use a temporary CPU-only backend; no GPU benchmarks
or profiling captures were launched for this script-only change.

Track the existing QA200, prefill570/stress570 and german97 input bytes in
prompts/ so export commands work without historical build artifacts. Preserve
UTF-8 contents and trailing-newline state exactly, document the workloads and
update the current capture examples. Verify byte equality against the original
fixtures without launching inference or profiling.

All three tracked prompt files match their original fixtures byte for byte
and decode as UTF-8. Their sizes remain 740, 2,222 and 86 bytes respectively;
no GPU work was needed for validation.

## Sparse expert-prefill optimization

Work in `build/moe-prefill-opt/tree`, branch `perf/moe-prefill-sparse`, from
committed `f7deee0`; keep the original workspace's unstaged changes out of this
worktree. Target Arc 140T / Xe-LPG+ with DDR5-5600 and the existing Vulkan/ANV
stack. Performance runs and instrumented captures require the user's explicit
go-ahead for a free GPU window; correctness checks may proceed.
The installed GGUF reports 128 experts, Top-8, hidden 2304 and intermediate
1152. Keep that actual shape in model comparisons; compaction regressions
also cover the requested 144-expert distribution.

Remove the four standalone Gate/Down fallback dispatches from the fused
expert-prefill graph. These are precision fallbacks, not unhandled remainder
buckets: the original M4 already covers 1..4 rows. Repair nonrepresentable FP32
rows inside their canonical projection jobs, preserving the original direct
K8 panel arithmetic and SIMD16 reduction order. Two logical lane accumulators
per SIMD8 lane reduce their contiguous halves before combining the half sums.
Keep the legacy dispatches for paths without the fused gathered layout.

Partition canonical jobs into M8 (5..8 rows), M4 (3..4) and M2 (1..2), with
disjoint indirect grids. Preserve canonical rows, routes and the inverse map.
The partition adds an M4 count before the canonical job-ID lists; indirect
Gate2/Down2 commands extend the shared launch ABI at byte offsets 60/72.
Pack the <=4 and <=2 prefix counts into two halves of the existing expert-sized
SLM array; expert count is bounded by 512, so the counts cannot carry between
halves. Short projections initialize unused A rows in registers. Tight input
gathering and Gate handoff packing omit the unused global padding rows.
ANV still emits native M8 DPAS: do not claim a smaller native matrix operation
or proportionally less XMX arithmetic from the M2 result specialization.

Retain SIMD8 for production. The remapped SIMD16 experiment has zero
spills/fills but exceeds the repository's 64-live-register budget in its
integrated Gate fallback (up to 71 registers). Keep its source, SPIR-V and
diagnostics in `build/moe-prefill-opt/experiments/simd16` and `logs/inline3.log`.
This is a resource rejection, not a measured SIMD16 throughput verdict.

Validation requires Release configure/build and the full CTest suite, exact
original/inline Gate and Down fallback regression checks on both weight
formats, tight-gather padding/replay tests, and real-weight byte comparisons
for Block 0 plus Q8_0 Blocks 20..23 at active batches 64 and 8. Include forced
nonrepresentable inputs and naturally occurring Down fallbacks. Compare all
visible logits and greedy IDs on QA200 and stress570 using frozen baseline
and candidate binaries. Keep correctness captures free of timing loops.

After the GPU window is authorized, use the existing
`scripts/compare_model_fusion.sh` Xe-Forge adapter with identical prompts,
`--expert-prefill --measure-prefill --max-tokens 1`, reversing arm order for
confirmation. Retain all observations, including ties and regressions.
Separately capture a fresh instrumented QA200 `mode=prefill` diagram, one
discarded warmup and two retained samples, for both arms. Verify removed
fallback shader registrations, M2/M4/M8 grids, zero spills/fills, reduced
combined short-projection time and reduced `gpu_pass_ms`. Performance
acceptance and the final Mermaid export remain pending the authorized runs;
do not infer a speedup from launch counts or compiler resource statistics.

The user subsequently limits performance work to one E2E benchmark because
full-model runs destabilize the machine. Run the frozen candidate once on
QA200 with `--expert-prefill --max-tokens 1 --trace-token-ids`, without warmup,
speculation, profiling or an A/B adapter. That cold run exits successfully:
200 prompt tokens, prefill 8.016 tok/s (approximately 24.95 seconds), load
26,727.243 ms, total process wall 52.372 seconds. Its one generated token,
74855, matches the reference. There are zero decode steps; decode throughput
is not measured. This single observation establishes no speedup and is not
comparable to the earlier warm instrumented captures. Do not start further
benchmarks or Mermaid captures without a new user request. Raw evidence:
`build/moe-prefill-opt/single-e2e-{command,result}.json` and
`logs/single-e2e.{stdout,log}`. The candidate executable SHA256 is
4933fc1b2d87881ae225926cebf84830ab9287da52be4b262dc7253bbe84706c.

Correctness validation: the clean Release build passes all 60 CTest gates
(230.10 seconds). Real-weight Block 0 and Q8_0 Blocks 20..23 match the original
outputs and routing bytes exactly in all 1,658,880 output floats across
active batches 64/8 and ordinary/nonrepresentable inputs. QA200 prefill plus
two following decode steps match all 600,174 visible logits and greedy IDs.
Projection diagnostics report SIMD8, 44..57 live registers, zero SLM and zero
spills/fills. The final focused MoE checks also pass in approximately 0.5 s.
Discard the earlier empty-executable CTest invocation; `logs/ctest-clean.log`
is the full valid run. The user requests local integration with the single
cold E2E observation retained and the broader performance/capture work deferred.

## Fused attention prefill token reuse

Work in the clean `perf/attention-prefill` worktree, based on `f7deee0`, without
copying the original workspace's unstaged changes. Target Arc 140T Xe-LPG+,
at most 64 GRFs, zero spills/fills, and at most 16 KiB SLM per workgroup.
The user subsequently authorizes a SIMD8 port, superseding the original
SIMD16-only requirement for this prefill projection. The user first limited acceptance to short kernel checks, then requested one
end-to-end comparison and finally the full regression suite with conditional
merge. Complete real-model logit vectors and an instrumented Mermaid capture
remain deferred.

M8/M64 attention projections set `INKLING_ATTENTION_SIMD8` in the format
specialization and request eight 8-lane subgroups in a 64-thread workgroup.
M1/M4 retain SIMD16 and 128 invocations. `SPEC_ID_LOCAL_SIZE_X` is shared by the
GLSL layout and both host specialization/geometry maps. No other module's
subgroup policy changes. Fix every K stride and producer stride for the
selected lane/workgroup size; selecting SIMD8 alone loses matrix terms.

Each subgroup owns one output row. The register-tiled Q8 path loads and
decodes each packed word once, reusing its FP32 coefficients across sixteen
prompt tokens (M64) or eight (M8). A separate eight-accumulator body handles
runtime tails of at most eight tokens, avoiding unused accumulator work.
No prefill SLM tile or workgroup barriers are required. Staged Q8 ranges keep
their shared allocation; M8 producer loops use the actual workgroup size.

The M64 grid is 4,480 WGs instead of 17,344: 4,288 Q8 tiles plus 192 unchanged
BF16 sink WGs. The final eight-token chunk keeps this recorded grid and skips
inactive tiles. Shared tile constants and modeled traffic agree. Wide ranges
mask inactive input rows; legacy two-token ranges retain their padded reads.

Focused acceptance passes the explicit subgroup-policy red/green test and
colocated projection tests: independent CPU error at most 2e-5, mixed formats,
odd scale parity, output/tile tails, inactive-output canaries, rewind/replay,
and production grid/resource checks. SIMD8 changes the FP32 reduction tree;
M8/M64 GPU differential checks use the same 2e-5 bound as the independent CPU
check. M1/M4 retain bit-exact differential checks. The short production-shape
benchmark fixture is nevertheless bit-exact against the original baseline
for every output float, including inactive slots, in both arm orders.

Short timing screen: deterministic K2304 fixture, Q3072/KV1024, auxiliary
rows 3072/24/384 with Q8/BF16/Q8 weights; M64 graph, active rows 64 and 8.
Five warmups and fifteen instrumented timestamp samples per shape, with
baseline/candidate then candidate/baseline. No real-model upload or throughput
claim is included in this scope. Median dispatch times in microseconds:

| Order | Active | Baseline | SIMD8 register tile | Speedup |
| --- | ---: | ---: | ---: | ---: |
| Baseline first | 64 | 8216.51 | 7227.97 | 1.1368x |
| Candidate first | 64 | 8187.29 | 7739.32 | 1.0579x |
| Baseline first | 8 | 1185.57 | 1086.51 | 1.0912x |
| Candidate first | 8 | 1142.45 | 1102.24 | 1.0365x |

Both shapes pass the short 2% timing screen in both observed orders. These
are two paired observations, not confidence intervals. The real production
projection specialization reports SIMD8, 60 GRFs, zero spills/fills and 20
bytes SLM. Raw evidence is in the original repository's
`build/attention-prefill/simd8/{report.json,register-tail-eight.log,
final-projections.log,red.log,green.log}`. One matched, uninstrumented QA200
end-to-end prefill comparison measures 53.248 -> 56.580 prompt tok/s (+6.26%),
with the same generated token 74855 and output bytes; model loading is excluded.
That pair isolates this attention change against f7deee0, before integration
with the newer loop and MoE commits on master.

The candidate was rebased onto master 57633b9 before final integration testing.
A clean Release configure/build and all 61 CTest gates pass (239.26 seconds)
on the combined source, tested at 2932293. Final acceptance-note edits change
only this documentation. Logs are `simd8/{recovery-build.log,final-ctest.log}`.
A PC freeze interrupted an earlier attempt, and the reboot left newly linked
executables empty; discard that attempt and the resulting zero-duration test
results. After a clean rebuild, the isolated boundary gate passes 144 cases
and 864 submission pairs, then the complete 61-test suite passes. The freeze
cause remains unknown; its logs are in `simd8/freeze-incident.json`.
Complete visible real-model logit-vector comparison and refreshed instrumented
Mermaid remain deferred. The old exact model vectors belong to the initial
SIMD16 snapshot and are not validation of the SIMD8 reduction tree.

Retain rejected trials: `logs/slm-q8-pair-1.log` records the original SLM
candidate's 54.323 -> 49.743 prompt tok/s regression. The SIMD16 512-thread
draft failed at 80 GRFs before dispatch (`fastscreen/report.json`). SIMD8 SLM
and register layouts, including tail regressions, remain in `simd8/*report.json`
and raw logs. Do not discard regressions or claim unmeasured model-logit or
profiling evidence. Merge acceptance follows the user's full-suite condition.

## GPU startup weight preparation and graph buffer arenas

Production GGUF startup now uses integer-only Vulkan permutations for NVFP4
XMX tiles, Q8 XMX tiles, and dense Q8 payload/scales. The original serial CPU
packers remain the byte-layout reference. Destination weights use device-local
memory without a CPU mapping; the small attention auxiliaries that graph
construction reads retain coherent, CPU-cached mappings. Host-readable buffers
prefer a compatible cached UMA type, with the original memory flags as fallback.

The production read-only GGUF mapping streams through two reusable 128 MiB
staging buffers. A checked pthread launch copies the next chunk while the main
thread submits and waits for the current GPU permutation. Thread-creation
failure uses a synchronous copy. Each source span is retired only after its GPU
fence, then full consumed pages receive MADV_DONTNEED to bound host RSS.
File-cache pages are retained unless Linux MemAvailable falls below 8 GiB;
under pressure POSIX_FADV_DONTNEED releases consumed cache pages as well.
MADV_DONTNEED alone does not evict the file page cache.

Direct host import remains available for explicitly writable, aligned sources.
On this Xe/ANV stack, importing the read-only GGUF succeeds initially but fails
at queue submission with VK_ERROR_DEVICE_LOST. A writable MAP_PRIVATE trial
avoids that failure but triggers copy-on-write page pinning and regresses
startup to 27.34 s. Neither path is used for production GGUF mappings. Its
trace remains in `build/startup-gpu-import.mmd`. A slower SLM permutation trial
is retained under `build/startup-trials/slm-repack/`; the retained shaders use
direct integer loads/stores.

Each graph has a 64 MiB bump arena for coherent buffers up to 16 MiB. Separate
VkBuffer handles preserve descriptor lengths, indirect offsets, and dependency
identities. Bindings respect Vulkan memory requirements, storage alignment,
and noncoherent atom alignment; required dedicated allocations bypass pooling.
Shared ownership keeps backing memory alive across buffer moves, arena
destruction, and alias-owner destruction. Arenas reserve their backing chunks until destruction;
released transient byte counts describe logical aliased capacity, not physical
driver memory reclaimed. Large allocations bypass the arena.

Startup spans now distinguish graph construction, auxiliary packing, pipeline
lookup, reflection/layout creation, executable diagnostics, descriptor
allocation/updates, alias planning/rebinding/release, dependency scheduling,
and command emission. They identified about 2.1 s per graph of CPU reads from
uncached attention auxiliary mappings; cached UMA allocations remove most of
that cost.

Final candidate-first pair on Arc 140T, context 1024, M=1/M=8, with the entire
read-only model MAP_POPULATE'd in an isolated process before each capture:

| Metric | Baseline | Candidate |
| --- | ---: | ---: |
| Startup wall | 20,815.797 ms | 7,991.196 ms |
| NVFP4 expert preparation, including allocation/upload | 7,077.011 ms | 3,570.212 ms |
| Q8 expert preparation, including allocation/upload | 5,354.119 ms | 1,832.090 ms |
| Dense Q8 preparation, all parent scopes | 1,029.896 ms | 1,385.670 ms |
| Record graph M=1 | 4,453.607 ms | 1,903.349 ms |
| Record graph M=8 | 3,249.689 ms | 320.387 ms |
| Driver memory allocations | 4,975 | 637 |
| Process peak host RSS | 13,301,616,640 bytes | 913,354,752 bytes |

These are individual observations, not a statistical timing claim. Priming is
excluded from startup; driver caches are unchanged. Baseline priming took
55.56 s, versus 0.30 s for the candidate, illustrating pressure-sensitive file
residency. A prior baseline-first run expanded to 76.61 s under pressure; its
parent-process priming also contaminated child RSS high-water marks. Keep that
run as diagnostic evidence, not the accepted RSS comparison. The final harness
uses a separate priming process to avoid that inheritance. The final pair and
phase-to-node mappings are `build/startup-comparison-final/comparison.json`;
the candidate diagram is also saved as `mermaid/startup.mmd`.

The retained candidate spends 2,884.072 ms in device-local allocation and
1,806.160 ms across GPU permutation/fence spans, with CPU copies overlapping
some fence spans. Combined expert preparation is still 5.40 s including
allocation and upload: the requested <1.5 s preparation target and 3–5 s total
startup are not achieved. Dense preparation alone did not improve in this pair.
Host RSS excludes unmapped device allocations and the OS file cache.

Verification: Release configure/build and all 64 CTest gates pass in 44.79 s.
`weight_repack_verify` compares every byte and emits paired checksums for all
194 real-model MoE/dense Q8 tensors, covering 17,466,402,816 source bytes; all
pass. Routine GPU tests cover direct writable import, read-only fallback,
forced multichunk staging, Gate/Up and Down layouts, odd dense scale boundaries,
padding/guards, invalid inputs, and pooled-buffer alignment/lifetime.

```sh
./build/weight_repack_verify /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  > build/startup-weight-parity.tsv
bash scripts/compare_startup.sh \
  --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  --baseline build/startup-baseline-bench --candidate build/zero \
  --output build/startup-comparison --order candidate-first
```

Build `gguf_prime` before using the shell comparison harness; it also requires
`jq`. The preserved baseline executable was built from 3937e0e before these
changes. No inference shader arithmetic changed. All work remains on master
without a new commit. Raw model loading was separately measured without
conversion: a 2.15 GB O_DIRECT read reached 2.1 GB/s, while full read-only
MAP_POPULATE took 14.19 s initially and 0.136 s when cached; the latter remaps
resident pages rather than copying all model bytes.

A short instrumented QA200 inference screen uses the same 200-token chat prompt,
one excluded warmup, and two samples per mode. Both revisions have identical
workload and recorded graph identities, including pending decode token 74855.
Baseline/candidate decode wall means are 87.916/89.000 ms; ordinary M=8 prefill
means are 7,216.593/7,373.326 ms. These individual captures show about 1.2% and
2.2% lower throughput for the candidate, respectively; two samples and the
observed prefill variation do not establish a stable regression or improvement.
There is no inference arithmetic or uvec2-load change in this work. The four
Mermaid captures and stderr logs are in `build/startup-inference/`.

Interactive generation, chat, and Mermaid/hotspot CLIs now show a loading bar
on terminal stderr. It advances only after completed weight chunks and reaches
100% only after successful model initialization, reserving 5% for final setup.
The observer is absent for redirected stderr; output stays suitable for scripts.
On an interrupted load the bar reports that loading stopped, never readiness.
Progress state/formatting, nested observer restoration, saturation, failure
cleanup, and nonterminal silence pass the standalone loading-progress gate.
The final suite with loading progress and parallel staging passes all 66 gates
in 45.39 s. A real pseudo-terminal smoke test reaches `100% Ready` and generates
one token; its transcript is `build/loading-bar.typescript`.

## Linux GGUF sequential readahead and parallel staging

This follow-up supersedes the earlier unconditional source-PTE unmapping and
8 GiB file-cache pressure threshold. GGUF mappings receive MADV_SEQUENTIAL
immediately after mmap. The bounded ping-pong uploader requests MADV_WILLNEED
for the next chunk before submitting the current GPU permutation. Prefetch
ranges are page-aligned, bounded by the mapping, and checked for overflow.

A persistent pthread pool copies chunks of at least 16 MiB across four workers
by default; smaller chunks use one worker. Source/destination slices are
disjoint and the main thread retires every pending copy even on GPU errors.
Worker resource exhaustion degrades to fewer workers or synchronous copying.
The pool's independent tests cover 1/4/8 workers, odd tails, guards, reuse,
overlap rejection, and destruction with a copy pending.

Both MADV_DONTNEED and POSIX_FADV_DONTNEED are now conditional on MemAvailable
falling below 6 GiB. Unknown pressure telemetry preserves residency. Configure
`ZERO_GGUF_COPY_THREADS=4..8` and `ZERO_GGUF_RECLAIM_GIB=6`; setting the latter
to zero disables explicit reclamation. Retaining source mappings increases
process RSS; unmapped device allocations remain outside that RSS measurement.

Verification uses a file-scoped cache drop, never global drop_caches. mincore
reports only 4,096 of 17,629,760,736 bytes resident before the cold run. The
immediate repeat starts with 3,824,500,736 bytes resident (about 21.7%); it is
not a fully warm-cache measurement. A third run explicitly primes the whole
file in a separate process. Driver caches are unchanged throughout.

| Observed cache state | Startup ms | NVFP4 staging self ms | Q8 expert staging self ms | Minor faults | Major faults | Peak host RSS bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| File-cache cold | 10,142.506 | 3,649.761 | 1,370.566 | 60,661 | 4,502 | 11,110,727,680 |
| Immediate repeat | 10,695.680 | 3,664.283 | 1,331.031 | 60,012 | 4,395 | 10,084,888,576 |
| Fully primed | 7,542.213 | 256.639 | 661.319 | 160,021 | 2,243 | 11,409,620,992 |

The fully primed run is one observation versus the prior 7,991.196 ms capture,
about 5.6% lower wall time. Aggregate staging self time changes from 1,909.210
to 1,626.583 ms; source-reclaim spans change from 148.479 to 7.449 ms. Major
fault events increase versus the prior primed capture, and the natural repeat
does not improve. Do not claim zero I/O, a stable speedup, or preservation of
the entire file cache on this 32 GB machine. Peak host RSS rises to 11.41 GB
with the requested conditional-unmapping policy, still below the 18 GB limit.
GPU/fence spans overlap worker activity; their faults are process-wide events,
not exclusively GPU-originated faults.

All 66 CTest gates pass, and the updated uploader again passes byte comparison
and paired checksums for all 194 real-model tensors (17,466,402,816 source
bytes). Raw evidence is `build/readahead-ctest.log`,
`build/readahead-weight-parity.tsv`, and `build/startup-readahead-cache/`.
The latest fully primed diagram is `mermaid/startup.mmd`; cold/repeat diagrams
are `mermaid/startup-cold.mmd` and `mermaid/startup-repeat.mmd`.

```sh
bash scripts/compare_startup_cache.sh \
  /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  build/startup-readahead-cache
```

The shell harness requires `jq` and the `gguf_prime` build target. It reports
cache residency and aggregates phase call counts, self/inclusive time, and
fault counts alongside wall time and peak host RSS. No Python is used in
`./scripts/`.

## Bounded pread staging, dense batches, and exact device slabs

This follow-up supersedes mmap copying for production quantized weight uploads.
A persistent reader performs checked sequential `pread` directly into the two
128 MiB staging slots while the GPU consumes the other slot. Partial reads,
EINTR, EOF, and I/O errors propagate through `Status`; pending reads retire
before borrowed staging storage can be destroyed. The read-only GGUF mapping
remains for metadata and CPU-readable auxiliary tensors.

After each completed staged read, `POSIX_FADV_DONTNEED` releases the fully
consumed file pages, retaining partial border pages. This is an advisory kernel
cache operation; it does not discard the staging copy. An immediate repeat now
starts with only 15,732,736 file bytes resident, so it is not a warm-cache run.
The cache-residency test uses a synced file on the build filesystem, rather than
`/tmp` (tmpfs on this host), and checks both read bytes and consumed-page
residency. The older pressure-aware mmap reclamation remains for non-pread
paths.

Before allocation, the device arena queries each planned buffer's real Vulkan
requirements and replays its first-fit placements. Every slab is trimmed to
its final occupied aligned extent; required dedicated allocations bypass the
pool. Alignment includes buffer binding requirements, storage-buffer offsets,
and noncoherent atoms. Device and mapped graph arena scopes are independent.
Nine weight backing allocations now total 17,263,355,904 bytes, down from
19,327,352,832 bytes. Dense Q8 preparation coalesces 158 dispatches into 13
submissions; all deferred outputs complete before graph builders can use them.

Two successive startup captures on Arc 140T, context 1024, M=1/M=8, with a
file-scoped cold-cache drop before the first capture and unchanged driver cache:

| Metric | Prior pread/slab cold | Exact slabs + cache release cold | Immediate repeat |
| --- | ---: | ---: | ---: |
| Startup wall ms | 13,686.269 | 11,522.332 | 11,136.937 |
| Peak host RSS bytes | 366,645,248 | 314,040,320 | 315,691,008 |
| Weight slab allocation ms | 2,984.410 | 2,148.306 | 2,639.421 |
| All GPU preparation/fence spans ms | — | 1,602.763 | 1,645.182 |
| Longest GPU preparation/fence call ms | 1,146.3 | 17.726 | 17.650 |
| Expert staging self ms | 5,243.579 | 6,119.381 | 5,092.359 |
| Driver memory allocations | 499 | 499 | 499 |

These are individual observations. The cold wall improves by 15.8% and the
long GPU fence stall disappears. The 5–7 s startup target remains unmet:
sequential disk staging still dominates, and staging self time includes waiting
for the asynchronous reader. Host RSS excludes unmapped Vulkan allocations and
kernel page cache; it is not a total physical-memory measurement. Cache-release
hints deliberately prevent a fully resident immediate repeat.

The complete 67-case CTest suite passes serially, with durable per-test logs in
`build/startup-cache-slack-tests/`. Full visible-logit captures for ordinary M=8
and expert M=64 prefill, each followed by two M=1 decode steps, match the
preserved pread-change baseline byte-for-byte, including selected token IDs.
Their SHA-256 values are respectively
`ecdb1f85d7bfe0d3b84bc3eeb16fb26ff73e25e67cefbb52f4604cae320620f8`
and `47b90a3d94421000d82e7b0e7c3a5e8dca147c47a6bb913d4bc14839cc22616d`.
The earlier pread implementation also passed direct CPU/GPU byte comparison for
all 194 real tensors; the slab/cache follow-up changes no packing arithmetic.

An earlier full-suite attempt coincided with the reported laptop freeze/reboot;
available prior-boot logs did not establish its cause. Both subsequent serial
67-case suites completed without recurrence. This does not establish that the
freeze's underlying cause was fixed.

Raw startup captures, cache-residency snapshots, and logit comparison outputs
are in `build/startup-cache-slack/`. The current cold diagram is
`mermaid/startup.mmd` and `mermaid/startup-cold.mmd`; the immediate repeat is
`mermaid/startup-repeat.mmd`. No inference shader arithmetic changed and no new
Git commit was created.

## Explicit cached GPU staging and noncoherent publication

The two 128 MiB input slots now use a dedicated `StagingBuffer` allocator.
It prefers HOST_VISIBLE | HOST_CACHED, choosing a coherent cached type first
when available, then a cached noncoherent type, and finally HOST_VISIBLE |
HOST_COHERENT as fallback. It does not require DEVICE_LOCAL or participate in
graph/weight arenas. A noncoherent slot flushes its written range after the
reader retires and word padding is initialized, before GPU submission. Dense
batches flush the entire occupied staging prefix once before submission.
The allocation is mapped in full so atom-rounded ranges can include allocation
padding; flush alignment and the partial final allocation atom are checked.

On this Arc 140T driver both the legacy allocator and the new staging policy
select memory type 2, flags 15: DEVICE_LOCAL | HOST_VISIBLE | HOST_COHERENT |
HOST_CACHED. The previous staging mappings were already cached. Consequently
this change does not establish a WC/copy_to_user fix or a startup speedup.
No cache flush is needed on this coherent type. Noncoherent selection and range
rounding are covered by synthetic tests; this device offers no cached
noncoherent type for a hardware execution of that branch.

The preserved pre-change executable and candidate each receive the same
file-scoped cache drop (4,096 bytes resident), followed by an immediate candidate
repeat. Driver caches remain unchanged. The repeat starts with 280,846,336
file bytes resident, not the whole GGUF. Low process major-fault counts do not
establish warm file-cache residency for `pread`, which can block on disk reads
without faulting the source mapping into this process.

| Metric (ms unless specified) | Earlier cold | Fresh legacy cold | Cached policy cold | Immediate repeat |
| --- | ---: | ---: | ---: | ---: |
| Startup wall | 11,522.332 | 10,586.373 | 11,729.118 | 10,720.730 |
| NVFP4 staging self (old p40, new p41) | 4,294.900 | 3,740.040 | 3,856.775 | 3,565.969 |
| Q8 expert staging self (old p51, new p52) | 1,824.481 | 1,168.039 | 1,773.446 | 1,103.041 |
| First dense pread self (p19) | 574.057 | 562.440 | 567.119 | 541.515 |
| Other dense pread self (old p30, new p31) | 182.741 | 185.073 | 180.288 | 176.095 |
| Weight slab allocation | 2,148.306 | 2,353.149 | 2,601.570 | 2,557.720 |
| Peak host RSS bytes | 314,040,320 | 316,108,800 | 315,674,624 | 314,376,192 |

These are individual observations. Candidate cold wall time is 1.8% higher
than the earlier 11.52 s trace and 10.8% higher than the fresh legacy capture;
the requested performance improvement has not been demonstrated. Weight memory,
499 allocations, 294 preparation dispatches and 149 submissions are unchanged.
Expert staging self time includes asynchronous-reader waits, rather than a
measurement of memcpy alone.

Release configure/build and all 68 CTest cases pass serially. The staging test
covers compatibility masks, cached/coherent fallback, flush bounds, atom tails,
overflow, moves and device-backed allocation. Existing integer repack tests
remain byte-exact. Full visible M=8 prefill logits followed by two M=1 decode
steps and selected token IDs match the previous build byte-for-byte; the output
SHA-256 remains
`ecdb1f85d7bfe0d3b84bc3eeb16fb26ff73e25e67cefbb52f4604cae320620f8`.

Evidence: `build/startup-cached-staging-focused.log`,
`build/startup-cached-staging-tests/`, and `build/startup-cached-staging/`.
The new cold diagram is `mermaid/startup.mmd` and `mermaid/startup-cold.mmd`;
the repeat is `mermaid/startup-repeat.mmd`. No inference shader arithmetic
changed and no new Git commit was created.

## Default packed prefill: M64 chunks, M8 tails, shared history

Optimize the user's QA200 `mode=prefill` baseline at `27bc2ace5645`:
200 tokens, 25 M8 submissions, 7,117.176 ms instrumented GPU time and
28.010 instrumented wall tok/s. The subsequent user instruction selects
SIMD8 instead of SIMD16, retaining the <=64 GRF and zero-spill/fill gates.

Ordinary generation/chat and prefill profiling now select packed prefill by
default. Full 64-token chunks use the M64 graph; remainders use a separately
cached M8 graph, or decode for one token. QA200 executes `64 64 64 8`.
Speculative verification keeps its own M4/M8 graph, independent of prompt
width. The MTP path retains its existing eight-row prefill contract, and
explicit legacy runner callers remain available for differential checks.

Both prompt graphs use the existing exact-layout NVFP4/Q8 XMX weight buffers,
including physical Blocks 20..23 / logical 44..47. Packed prefill specializes
Top and graph capacity through the documented `SPEC_ID_WEIGHT_FORMAT` bitfield.
Its disjoint M8/M4/M2 job lists cover every selected route; nonrepresentable
FP32 rows retain exact direct arithmetic inside those projection jobs.
Standalone `inkling_moe_gate`, `inkling_moe_down` and fallback-list dispatches
are absent from the prefill capture. Empty precision-fallback buffers are no
longer allocated for the fused layout. Other active decode/verification
kernels retain their subgroup requirements.

Packed MoE prefill has a single SIMD8 implementation. All 24 production-shape
specializations (two graph capacities, three job sizes, Gate/Down, two weight
formats) report 44..57 GRFs, zero spills/fills and zero projection SLM. The
rejected SIMD16 trials used 68..71 Gate GRFs; their sources/diagnostics remain
under ignored `build/prefill-default-opt/rejected-simd16/`, outside the build.
There is no optional SIMD16 flag in packed prefill.

The model-level check exposed a pre-existing cross-graph ShortConv bug: M64
used a taps-1+64 ring modulus while M8/decode used taps-1+8 over the same
allocation. Switching graph widths read different history slots. Every producer
and consumer now derives the frame count from the bound history allocation;
fused QKV carries that count in its static header, and the boundary/MoE tails
receive the same capacity. K/V capacities are checked before recording. A new
independent CPU regression covers `64 -> 8 -> 1`, continued writes and ring
wrap; QKV/boundary tests also check the full allocation at narrow widths.
The regression fails before the fix. Its saved counterexample and rejected
full-model logits are in `before-ring-fix/` and `*ring-red.log`.

Correctness precedes timing: Release configure/build and all 70 serial CTest
gates pass. Full visible QA200 prefill logits followed by two M1 decode steps
match the frozen ordinary-M8 baseline within the unchanged bound
`abs(error) <= 2e-4 + 2e-5*abs(reference)`: 600,174 finite values, zero failures,
maximum absolute error 0.000108063 and maximum bound ratio 0.501504. All three
greedy token IDs match. Real-weight Block 0 and Q8 Blocks 20..23 match the
baseline byte-for-byte in 1,658,880 MoE output floats and routing bytes at
active batches 64/8, including forced nonrepresentable activations.

Uninstrumented QA200 comparison uses the unchanged
`scripts/compare_model_fusion.sh` harness, `--measure-prefill --max-tokens 1`,
without `--expert-prefill` so each arm exercises its frontend default. Both
arms have the same prompt, excluded verifier warmup, ngram configuration and
one matching generated token; model loading is excluded. Xe-Forge 0.4.0 at
`0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc` runs the external C++ harness.
Its `--dsl sycl` value labels native source bookkeeping; execution is Vulkan.

| Arm order | Ordinary M8 baseline tok/s | Packed candidate tok/s | Speedup |
| --- | ---: | ---: | ---: |
| Baseline first | 29.501 | 52.985 | 1.796x |
| Candidate first | 28.096 | 53.002 | 1.886x |

Both paired observations report FASTER. These are two observations, not
confidence intervals or decode-throughput measurements.

Separate instrumented captures use one excluded full-prompt warmup and five
retained samples, with identical prompt/workload hashes and unchanged driver
caches. Timings below are means; profiler overhead is included.

| Metric | Fresh ordinary baseline | Packed candidate |
| --- | ---: | ---: |
| Active chunks | 25 x 8 | 64, 64, 64, 8 |
| GPU pass ms | 7,395.152 | 4,151.285 |
| Wall prefill ms | 7,420.961 | 4,156.150 |
| Wall tok/s | 26.951 | 48.121 |
| Dispatches / prompt | 24,129 | 3,784 |
| Barriers / prompt | 20,054 | 3,660 |
| Logical 44..47 summed dispatch ms | 1,020.962 | 365.352 |
| Mean NVFP4 logical-block dispatch ms across the prompt | 143.699 | 85.704 |
| Mean Q8 logical-block dispatch ms across the prompt | 255.241 | 91.338 |

The candidate's Q8 block mean is 6.6% above the NVFP4 block mean, versus 77.6%
before. GPU pass time falls 43.9% in the fresh pair, or 41.7% against the
user's original 7,117.176 ms trace. The entire model is not necessarily read
once per chunk: routed expert use and cache reuse matter. No physical DRAM
traffic, sustainable-bandwidth or occupancy counters were collected.

Evidence is `build/prefill-default-opt/report.json`, frozen `baseline/` and
`candidate/` sources/binaries, `tests-final/`, `logit-parity.txt`,
`{baseline,candidate}-layers.*`, `final-resources.log`, `pair-*`, `xe-*.log`
and `{baseline,candidate}-prefill.mmd`. The new diagram is
`mermaid/prefill.mmd`; its captured candidate identity is `dirty:e3caaa349436`.
The earlier freeze's cause remains unknown; the resumed SIMD8 resource,
correctness, paired timing and profiling runs completed without recurrence.

## SIMD8 XMX attention and configurable larger prefill batches

Replace the Q8 attention projection's SIMD dot products with actual cooperative
matrix DPAS. Each workgroup shares Q8 coefficients across 16 tokens (eight for
M8). Three FP16 residual planes preserve the FP32 inputs; K32 quantization
scales remain FP32. Inputs that cannot be reconstructed use the original SIMD8
dot path inside the same projection dispatch. Mixed F32/F16/BF16 auxiliary
matrices retain their typed path. This replaces one projection launch with an
input-pack launch and the fused QKV/gate/sink/relative projection launch.

Default packed prefill capacity is 256. QA200 uses one active-200 submission;
stress570 uses active batches 256,256,58. Capacities are configurable in
ordinary inference, chat and Mermaid capture with `--prefill-batch N`, a multiple
of 64 from 64 through 1024. Verification widths remain 4/8. Explicit chat
selection cannot be combined with DSpark MTP, whose existing prefill path is
unchanged. For example:

```sh
./build/zero --chat \
  --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  --prefill-batch 256
```

State ring sizes use the selected capacity and every graph derives its modulus
from the shared allocation. The step SSBO's ID/tau offsets share constants with
GLSL. Expert count/scan/scatter accepts larger capacities while retaining eight
token jobs, SIMD8 and the existing inverse routing map. Larger batches improve
bucket occupancy; they do not imply reading every weight only once per chunk.

Graph setup now creates activation handles before allocating backing memory.
Lifetime planning discards aliased owners first; only surviving buffers are
materialized. Descriptor writes occur afterward, preserving original descriptor
ranges. This prevents the graph bump arena retaining backing for every logical
temporary. Host-initialized static packs remain immediately mapped and are not
transient candidates. Standalone module factories keep immediate allocation by
default. Tests cover deferred backing counts, alias replay and static packing.

Attention resource probes at production K2304 report SIMD8, 56 GRFs at M8 and
64 GRFs at M64/128/256/512/768/1024, zero spills/fills and zero projection SLM.
Every graph pipeline retains the <=64 GRF executable gate. Full QA200 and
stress570 visible logits plus two subsequent M1 decode steps match the frozen
ae192b0 baseline under the unchanged `2e-4 + 2e-5*abs(reference)` bound:
600,174 values and three matching greedy IDs per case. Maximum absolute errors
are 0.0000314713 and 0.0000554323 respectively. This includes all NVFP4 and Q8
expert layers. Large-module tests also check non-power-of-two M768, partial
tiles, replay, inactive output guards and nonrepresentable FP32 inputs.

Uninstrumented comparisons use Xe-Forge 0.4.0's external C++/Vulkan adapter and
`scripts/compare_model_fusion.sh --expert-prefill --measure-prefill
--max-tokens 1 --trial-prefill-batch 256`. The baseline is frozen ae192b0 M64;
model upload is excluded, both arms use the same prompts, ngram configuration
and output-byte/token-ID checks. These are two observations, not confidence
intervals; `--dsl sycl` is adapter metadata, not the execution backend.

| Prompt | Order | Baseline tok/s | M256 tok/s | Speedup |
| --- | --- | ---: | ---: | ---: |
| QA200 | baseline first | 49.843 | 87.062 | 1.747x |
| QA200 | candidate first | 50.117 | 87.471 | 1.745x |
| stress570 | baseline first | 46.775 | 85.229 | 1.822x |
| stress570 | candidate first | 45.547 | 83.497 | 1.833x |

M128's separate single pairs reach 73.472/76.560 tok/s on QA200/stress570.
Separate instrumented captures use one discarded warmup and five retained
samples. Their prompt/workload hashes match between arms; no CPU builds overlap
the captures. Times below are means in milliseconds. MoE projection time sums
the packed Gate/Up and Down shaders across both expert formats.

| Metric | QA baseline | QA M256 | stress baseline | stress M256 |
| --- | ---: | ---: | ---: | ---: |
| GPU pass | 4146.150 | 2400.038 | 13347.266 | 6967.893 |
| Attention projection | 1251.734 | 310.585 | 3686.469 | 865.158 |
| Attention input packing | 0 | 24.719 | 0 | 74.983 |
| MoE projections | 1885.213 | 1091.463 | 6344.308 | 3092.488 |
| Dispatches | 3784 | 997 | 15124 | 2983 |
| Barriers | 3660 | 966 | 14628 | 2890 |

The M512 stress run initially hit the Xe driver's 5000 ms job timeout. Its saved
dump shows 928 completed dispatches and 5047.428 ms of query progress, with the
next dispatch starting within 0.738 ms of capture. Minimum MemAvailable was
5.96 GB. This supports a whole-submission watchdog timeout, not a single shader
stalled for five seconds. The earlier laptop freeze's cause remains unknown.
The user raised the compute-engine timeout to 10000 ms and explicitly requested
M512/M768/M1024 experiments. The program does not change driver settings;
larger graphs can exceed the default watchdog. Submission splitting is deferred.

All three wide configurations pass the full stress570 logit/ID check. The first
M1024 benchmark with the unused ngram verifier was stopped by the 4 GiB memory
guard. The repeated comparison disables drafting identically for both arms,
avoiding that unused graph while retaining the same memory guard. Wide timing
results and reversed-order repeats are retained separately from the M256 table.
The no-draft runs below use the same stress570 fixture and 10000 ms watchdog.
M256/M512 have one observation; M768/M1024 include a reversed-order repeat.

| Batch | Candidate-first tok/s | Baseline-first repeat tok/s |
| --- | ---: | ---: |
| M256 | 83.239 | -- |
| M512 | 85.549 | -- |
| M768 | 94.068 | 86.093 |
| M1024 | 91.653 | 90.006 |

The observed ranges overlap: these data do not establish that M1024 beats M768.
Earlier single observations with the unused verifier retained reached
88.621/97.116 tok/s at M512/M768; keep those as a different configuration.
Default capacity stays 256. Larger capacities remain explicit experiments;
no driver timeout setting is changed automatically.

An allocation interposer measures live `vkAllocateMemory` backing after model
creation, with the same 1024-token context, tokenizer and greedy head, drafting
disabled. Accounting returns to zero after each runner is destroyed. Decimal
GB below exclude driver-private allocations and OS/file cache; host RSS partly
overlaps mapped Vulkan allocations and must not simply be added to them.

| Capacity | Live Vulkan GB |
| --- | ---: |
| M64 | 20.148 |
| M128 | 20.306 |
| M256 | 20.566 |
| M512 | 21.108 |
| M768 | 21.697 |

Peak host RSS is 319--328 MB. Increasing M64 to M768 adds 1.549 GB of Vulkan
backing at this context. Longer contexts and extra verifier graphs change the
absolute memory use.

Vulkan submission errors now include symbolic results and elapsed milliseconds;
model Vulkan failures also include graph M, active tokens and context positions.
`VK_TIMEOUT` means a host wait expired without cancelling work.
`VK_ERROR_DEVICE_LOST` identifies loss/reset and lists a watchdog as a possible
cause, directing diagnosis to the kernel journal and requiring a new context.
Cleanup no longer masks the original fence failure. Non-Vulkan callback/input
errors retain their original code and message. A CPU-only gate injects result
codes; no GPU hang is induced to test diagnostics.

Evidence is `build/prefill-attention-xmx/report.json`, `memory-results.json`,
frozen `baseline/`, `candidate/` and `candidate-wide/`, `pair-*`, `xe-*.log`,
`parity*.txt`, resource logs and the saved Xe dump/decoder outputs. The two new
diagrams are `mermaid/prefill.mmd` (QA200) and `mermaid/prefill570.mmd`.
The final Release build and all 71 serial CTest gates pass (40.26 s), including
chat option parsing, callback-message preservation and synthetic Vulkan-error
diagnostics. The current production binary repeats the QA200 logit/ID check
successfully after the host-side diagnostics and chat configuration changes.

## zero-bench synthetic inference benchmark

Implement the user's llama-bench-style inference benchmark in a clean worktree
based on `fb6e78be5006671248aa56b373f20a7aca3a78d7`, excluding the source
workspace's staged and unstaged work. The executable is `zero-bench`.
Target hardware remains the Intel Arc 140T Vulkan backend described above.

Inspect the production runner, packed prefill scheduler, KV/ShortConv reset,
and fence/host-readback paths before implementation. Use those paths for
independent pp/tg and explicit combined pg workloads. Generate reproducible
vocabulary IDs outside timing, retain state within each test, clear it for
every repetition, and exclude depth preparation from the timed interval.
Warm the full prompt and one generation step as applicable. Measure wall
throughput after device completion and report arithmetic mean and sample
standard deviation, with raw samples and runtime metadata in JSON.

Acceptance includes exact counts, logical and physical partial batches,
independent default pp512/tg128, combined timing, seeded BOS behavior,
untimed depth/reset/warmup, asynchronous completion ordering, and production
state reset/readback parity. Colocated CPU tests use a fake clock and deferred
work; simdjson validates the JSON output. The GPU adapter test checks 64/6/5
physical batches, continued decode, cleared KV/ShortConv rings and cursors,
and bit-identical replay. Run all standard CMake/CTest gates, then real-model
benchmark validation separately without profiling or overlapping GPU tests.

Usage, example commands, output-logit policy, timing scope, supported graph
capacities, and differences from llama-bench are documented in
[docs/inference-benchmark.md](docs/inference-benchmark.md).

Default Markdown output follows the requested compact llama-bench table:
model with actual quantization, stored tensor size in GiB, stored parameter
count in billions, backend, `ngl=-1` for the fully GPU-resident engine, test,
and mean throughput ± sample standard deviation. Nondefault batch/microbatch
or depth settings add columns. A short footer preserves reproducibility
settings; JSON retains full metadata and raw repetition data. Metadata and
formatting tests cover real tensor shape arithmetic, overflow, escaping,
compact/default and nondefault columns, and simdjson parsing.

The first final Release configure/build and all 76 serial CTest gates pass
in 42.66 s. Real model validation uses seed 42, five repetitions, batch 2048,
microbatch 512 and a shared context capacity of 640 for the selected tests.
Independent pp512 and tg128 report 100.912 ± 2.056 and 12.127 ± 0.239 tok/s;
pg512,128 reports 39.150 ± 0.578 tok/s. The separate final-code depth test uses
seed 7, depth 32, batch 7, microbatch 64 and two repetitions of pp17, tg8 and
pg17,8, with checked exact positions and successful completion. JSON samples
and statistics were independently checked. These are individual benchmark
runs, without a baseline performance comparison or per-dispatch profiling.
Evidence is `build/zero-bench-real.json`, `build/zero-bench-depth.json`, their
stderr files and the CTest logs. The user authorizes committing the validated
benchmark changes and merging them into master while retaining the source
workspace's unrelated staged work.

After the compact output change, the Release build and all 76 CTest gates
pass again (42.06 s). The Markdown regression verifies the seven default
columns, two-decimal mean ± standard deviation, model size/parameter units,
and additional nondefault batch/microbatch/depth columns. The CPU model-info
probe reads the real GGUF as 16.41 GiB of stored tensors and 26.07 billion
stored parameters, with NVFP4/Q8_0 quantization. No inference arithmetic or
benchmark timing changed for this output follow-up.

## Automatic prefill recovery after device loss

Ordinary packed-prefill inference and chat now retry `VK_ERROR_DEVICE_LOST`
with a smaller graph: halve the selected capacity, round down to a supported
multiple of 64, and stop at 64. For example, 256 retries at 128 and then 64.
Each retry reports the change, destroys the failed Vulkan context before
allocating replacement weights, and replays the committed target and draft
tokens before retrying the complete failed prompt. This includes successful
chunks before a later failure, prior chat turns, and retained verifier rows.
Sampling restores the RNG state from before the failed prompt. Reset and
rewind update the retained token history. Failed recreation leaves a checked
error state; it cannot masquerade as an unchanged input rejection.

Vulkan results are retained as typed native error codes. A host-side
`VK_TIMEOUT` does not cancel its submission and is never retried this way.
Other validation, callback, input, and allocation failures stop normally.
This recovery handles a lost device after the driver reports it; it does
not prevent the driver watchdog from resetting an overlong GPU submission.
DSpark MTP retains its existing path.

Library runners remain strict unless `allow_prefill_fallback()` is enabled.
The normal CLI and chat enable recovery by default; `--no-prefill-fallback`
disables it. Instrumented CLI profiling and the matched benchmark adapter
remain strict so a failed requested graph is never timed as a successful
smaller graph. Inference summaries report the actual selected prefill batch.

The colocated recovery test injects device-loss results after completed
submissions, without provoking a real GPU reset. It checks mid-prompt replay,
prior turns, retry exhaustion, strict mode, seeded sampling, verifier rewind,
draft replay, reset, and failed recreation. Initial and simple-prefix replay
match logits byte-for-byte; the rewound verifier case uses the existing
`2e-4 + 2e-5*abs(reference)` cross-batch bound and the same sampled token.
Its observed maximum error is 0.000022456. Diagnostic tests distinguish host
wait expiration from device loss and check the bounded batch sequence.
Evidence is retained in `build/prefill-recovery/`. M16 experiments remain
separate under `build/prefill16-simd8/` and are excluded from this change.
The Release build and all 77 serial CTest gates pass (53.84 s).

## Actual XMX for remaining Q8 dense prefill projections

Implement in the isolated `perf/dense-prefill-xmx` worktree from `937f917`,
with a separately built baseline at that revision. The source worktree's
uncommitted recovery changes are outside this milestone. Target the existing
Arc 140T Xe-LPG+/ANV stack and default M256 packed prefill.

The former `dense_prefill_xmx` is a four-token SIMD16 dot kernel. Retain it as
`dense_prefill_simd`. Add SIMD8 cooperative BF16 matrix tiles for wide Q8 dense
projections, using exact three-plane BF16 activation reconstruction and FP32
K32 scales. A single-stream input pack feeds the tiled projection and a separate
SIMD16 fallback for nonrepresentable FP32 rows. Preserve decode, verification,
typed matrices, state ownership and the <=64 GRF / zero-spill/fill gates.

Use colocated tests first, recording the failing wide-dispatch regression
before implementation. Test independent FP64 and original SIMD16 outputs,
nonbinary quant scales, odd scale parity, partial rows/tokens, inactive guards,
changed-input replay, subnormal/full-range FP32 fallback, deferred allocation,
all supported graph capacities and production K3072/N2304 compiler resources.
Run the standard configure/build/full serial CTest gates. Require full visible
QA200 and stress570 logits plus two subsequent M1 steps to pass the unchanged
`2e-4 + 2e-5*abs(reference)` bound and greedy-ID parity against the frozen baseline.

Measure uninstrumented matched pairs in both arm orders with
`scripts/compare_model_fusion.sh --measure-prefill --max-tokens 1 --no-draft`,
identical prompt and default M256 in both arms. Use Xe-Forge's native external
adapter and retain raw logs. Profile separately, confirm cooperative matrix
SPIR-V/DPAS lowering and report packing/projection/fallback together. Do not
reuse the old SIMD traffic formula for the new data-dependent fallback path.
Create the milestone commit only after the required correctness and performance
checks, leaving it on the implementation branch for review.

The selected implementation uses 16-token, 64-output-row workgroups and SIMD8
BF16 DPAS. Each Q8 panel serves sixteen tokens. Three unscaled BF16 mantissa
slices preserve FP32 inputs, and the original K32 scales remain FP32. The
packer compares reconstructed bits with the source; flagged rows retain the
original four-token SIMD16 dot and reduction. The original kernel is retained
as `dense_prefill_simd`, byte-identical to the frozen baseline's shader.
The existing transient allocator owns the packed input. Each dense projection
now records pack, XMX and fallback launches; startup weight layouts, M1 decode,
M4/M8 verification and typed-matrix paths retain their existing behavior.

The initial FP16 route failed the unchanged model logit bound. Real-activation
diagnostics compared both projections on the same buffers and observed errors
up to 8.07e-5; repeating the baseline produced bit-identical logits. Exact BF16
components resolved the parity failure. The final captured operator differs
from the original SIMD16 output by at most 1.90735e-6. All diagnostic reference
dispatches and buffer-retention hooks have been removed from production.

Release configure/build and all 77 serial CTest gates pass in 44.07 seconds.
The new colocated gate covers independent FP64 and original-kernel results,
nonbinary scales, scale parity, row/token tails, changed-input replay, exact
FP32 fallback, deferred allocation and all six supported wide capacities.
Production K3072/N2304 specializations report SIMD8, 58 live GRFs, zero
spills/fills and zero projection SLM. Separate ANV assembly contains six
`dpas.8x8(8)` instructions with BF16 operands and FP32 results in the K loop.

Full visible QA200 and stress570 logits plus two subsequent M1 steps pass the
unchanged `2e-4 + 2e-5*abs(reference)` bound against `937f917`: 600,174 finite
values per case, zero failures and three matching greedy IDs each. Maximum
absolute errors are 0.0000375509 and 0.0000424385; maximum bound ratios are
0.176523 and 0.171833. The final cleanup preserves all four dense shader
binaries byte-for-byte relative to the validated and benchmarked candidate.

Uninstrumented Xe-Forge 0.4.0 comparisons use the existing native C++/Vulkan
adapter, default M256, `--measure-prefill --max-tokens 1 --no-draft`, identical
prompts and matching output bytes/IDs. Model upload is excluded. Its
`--dsl sycl` value is adapter bookkeeping; execution remains Vulkan.

| Prompt | Arm order | Baseline tok/s | Candidate tok/s | Speedup |
| --- | --- | ---: | ---: | ---: |
| QA200 | Baseline first | 83.401 | 92.177 | 1.105x |
| QA200 | Candidate first | 88.962 | 94.257 | 1.060x |
| stress570 | Baseline first | 85.793 | 98.697 | 1.150x |
| stress570 | Candidate first | 86.338 | 97.462 | 1.129x |

All four observations report FASTER. These are two observations per prompt,
not confidence intervals or decode-throughput measurements. A separate
captured QA200 operator at M256/active200, K3072, N2304 uses the same production
packing/projection/fallback boundary. Twenty-four alternating AB/BA rounds of
eight repetitions give 7,740.11 -> 2,206.12 us arm medians and a 3.507x median
paired speedup, with observed ratio quartiles 3.426..3.713. Its fallback-row
count is zero. Ten manual trials are retained: the compensated FP16 and
32-token BF16 trials exceed the resource gate at 67 and 74 GRFs, while the
eight-token and WG32/WG128 trials have slower observed native medians than
the selected sixteen-token WG64 configuration.

Separate QA200 profiles use one excluded full-prompt warmup and five retained
samples, with matching workload hashes and no overlapping builds or GPU jobs.
Mean instrumented GPU pass time falls from 2,272.423 to 2,018.194 ms. The
complete dense projection stage falls from 353.311 to 101.201 ms: 85.548 ms
XMX, 11.647 ms packing and 4.006 ms fallback. Dispatches increase from 997 to
1,093 and barriers from 966 to 1,062. Resource statistics are compiler evidence;
physical DRAM traffic and runtime occupancy counters were not collected.
The old four-token traffic estimate is retained for the SIMD kernel; the new
data-dependent XMX/fallback traffic remains unmodeled.

Evidence is under `/home/aras/workspace/zero/build/dense-prefill-xmx/`:
`report.json`, `red-test.log`, `ctest-final.log`, `final-test-details.log`,
`parity-*.txt`, `pair-*`, `xe-*.log`, `final-resource.{stdout,isa}`,
`{baseline,candidate}-prefill.mmd`, the frozen native harness/fixture and all
rejected/alternative trial sources. `baseline/` retains the clean comparison
revision; `checkpoint/` retains the accepted binaries and shaders.

## Reuse MoE reductions through ShortConv

Use the isolated `perf/moe-output-reuse` worktree, excluding every staged and
unstaged source-workspace change. Its committed baseline `17bec33` integrates
the validated BF16 dense projection with the committed prefill-recovery fix.
Target the same Arc 140T stack and default M256 packed prefill. The updated
QA200 capture spends 97.091 ms (4.811% of GPU time) in `fused_moe_output`.

Cache routing-order FP32 reductions in a small per-channel register window,
reuse them for each convolution tap/current output and publish each new history
frame once. Preload every required old-history value before that channel's
first write. Keep its FP32 addition/FMA order, residual rounding, SSBO bindings,
specialization IDs and descriptor ABI. Use bounded token jobs when ring capacity
keeps old/current history disjoint, with a generic fallback for cursor overflow
or smaller direct-kernel rings. Bound register caching to
small tap counts and retain the original arithmetic for larger tap counts.

Write colocated functional tests before changing the implementation. Require
byte-exact GPU output and full-ring parity with the original fused arithmetic,
an independent CPU oracle, changed inputs and coefficients on replay, routing
cancellation, widths 1/4/8/64/65/256/768/1024, zero/partial batches, row guards,
history wrap/rewind and small/large tap counts. A behavior-preserving speed
change keeps functional baseline tests green; establish the red performance
gate against the unchanged shader in a separate native C++ harness.

Run the standard configure/build/full serial CTest gates. Require identical
real-model QA200/stress570 visible logits and all three greedy IDs (prefill
plus two M1 steps) against the integrated baseline. Preserve <=64 live GRFs,
zero spills/fills and zero SLM. Benchmark the same production Shader/KernelBatch
path with fixed fixtures and alternating arm order using Xe-Forge's native
external adapter, outside routine tests. Keep GPU runs serial and collect
profiles separately. Freeze the accepted baseline and candidate, record all
results, and create the milestone commit only after correctness/performance
acceptance; leave the implementation branch isolated for review.

### Accepted implementation and measurements

The shader now retains each channel's routing-order FP32 reduction in a
register window and processes 32-token jobs. Production M256 launches change
from `(18,1,1)` to `(18,8,1)`, with the same 128-thread workgroup and SIMD8.
Each job reloads its initial window from immutable partials or old history;
current history writes are disjoint across jobs and from old-history reads
when `ring_frames >= taps-1+batch_capacity`. A uniform fallback preserves the
original delayed history append for smaller rings, uint32 cursor overflow,
tap counts above eight, or the explicit legacy specialization. Existing
one-Y direct launches still process their full active sequence. Bindings,
specialization IDs and the recorded publication barrier remain unchanged.

The new colocated gate was written and passed against the original shader
before implementation. It compares original fused arithmetic byte-for-byte,
checks an independent scalar CPU oracle, full-ring state and inactive guards,
and changes inputs/coefficients across replay. The unchanged native comparison
was INDISTINGUISHABLE (2,242.86 vs 2,258.09 us), failing the predeclared
performance gate that requires the lower observed ratio quartile >=1.10.
The serial register-window trial passes correctness but reaches only 2.053x;
its sources and results are retained. The selected token-job trial reaches
3.742x and passes that gate: baseline/candidate arm medians 2,275.90/620.119 us,
with paired-ratio quartiles 3.509..3.889. These are 24 alternating AB/BA rounds,
16 repetitions per arm, four excluded warmup pairs, and host submit-to-completion
time through production KernelBatch on a fixed M256/active200/H2304/Top8/Taps4
fixture. Complete output and ring state match before and after timing.

Release configure/build and all 79 serial CTest gates pass in 47.01 seconds
(integrated baseline: 78 gates, 47.94 seconds). Production H2304 specializations
at M4/8/64/128/256/512/768/1024 report SIMD8, 24 live GRFs, zero spills/fills and
zero SLM. Both real-model QA200 and stress570 produce byte-identical visible
logits against `17bec33`: 600,174 floats per prompt, zero absolute error and
three identical greedy IDs, including two subsequent M1 steps. No tolerance
was relaxed. The integrated QA200 baseline is also byte-identical to the
previous accepted dense-projection checkpoint.

Uninstrumented model comparisons use Xe-Forge 0.4.0's native external adapter,
the same model/prompts and default M256, `--measure-prefill --max-tokens 1
--no-draft`, with upload excluded, automatic prefill fallback disabled in
both arms, and identical output bytes/IDs. The adapter's `--dsl sycl` is
metadata; execution is C++/Vulkan. All observations, including ties, follow:

| Prompt | Arm order | Baseline tok/s | Candidate tok/s | Speedup | Verdict |
| --- | --- | ---: | ---: | ---: | --- |
| QA200 | Baseline first | 94.743 | 97.852 | 1.033x | FASTER |
| QA200 | Candidate first | 94.606 | 98.034 | 1.036x | FASTER |
| stress570 | Baseline first | 96.483 | 98.474 | 1.021x | FASTER |
| stress570 | Candidate first | 98.925 | 100.054 | 1.011x | INDISTINGUISHABLE |
| stress570 | Candidate first, repeat | 98.817 | 99.559 | 1.008x | INDISTINGUISHABLE |

The operator improvement is decisive and QA200 improves in both arm orders;
stress570 has no repeatable win above the adapter's 2% threshold. These model
runs are individual observations, not confidence intervals or decode results.

Separate QA200 profiles use one excluded full-prompt warmup and five retained
samples. Workload hashes match; graph hashes reflect the changed dispatch grid.
Mean instrumented GPU pass time falls from 2,025.246 to 1,955.855 ms, while the
48 fused MoE output dispatches fall from 97.593 to 19.692 ms. Dispatch/barrier
counts remain 1,093/1,062. Resource figures are compiler diagnostics; physical
DRAM traffic and runtime occupancy counters were not collected. GPU work and
builds were serialized throughout performance collection.

Evidence is under `/home/aras/workspace/zero/build/moe-output-reuse/`:
`report.json`, `tests-before-change.log`, `before-native.*`, `serial-window/`,
`tiled-native.*`, `ctest-final.log`, `final-test-details.log`, `parity-*.txt`,
`pair-*`, `xe-*.log`, `{baseline,candidate}-prefill.mmd` and the frozen native
C++ harness. `baseline/` retains clean `17bec33`; `checkpoint/` retains hashed
baseline/candidate executables and shaders. The source workspace's uncommitted
changes were neither imported nor modified.

## Lower GRF and SLM use in QKV, loop norm and dense decode

Reduce live registers in `fused_qkv_post`, `fused_loop_norm` and `dense_proj`
on the Arc 140T/Mesa 26.0.8 stack, preserving exact FP32 results, SIMD16,
zero spills/fills and measured performance. Also investigate SLM and sends.
Freeze the current `75b0b55` binaries/shaders before tuning. Leave unrelated
staged Mermaid work untouched. These changes expose more pairs to the graph's
existing <=45-GRF fusion-candidate policy; they do not implement new fusion.

For batches above one, QKV post-processing selects each complete stream with
workgroup-uniform control flow. Uniform channel loops let a <=128-channel head
retain one FP32
value per lane across its reduction barrier in batched paths. Their eight
subgroup partials need 32 bytes of SLM. M1 retains the original control structure,
55 live GRFs and 608 bytes of SLM at DIM128/REL16: its lower-GRF trials had
3–7% slower static-QKV observations. Wider heads retain an FP32 SLM fallback.
The delayed history
append, reduction order and descriptor/specialization ABI remain unchanged.
Loop norm uses a uniform quad-loop base, removing the rank-64 loop state
without scalarizing its vector dot products. Dense Q8 uses bounded scalar
weight-word lifetimes and explicit FMAs matching the original Mesa-contracted
word order. Its QKV path reads the selected activation stream directly,
removing the activation SLM copy and barrier. Its algorithmic traffic model
now counts input reads per output row rather than claiming SLM reuse.

The new colocated compiler gate was recorded failing on the original shader
before implementation. It now covers all nine graph capacities, both loop
operations, Q8/QKV and typed-F32 production widths, with <=55/45 QKV for
M1/batched, <=34 loop and <=41/45 dense live GRFs, zero spills/fills,
608/32-byte QKV SLM caps for
M1/batched, 9248-byte loop SLM and zero dense SLM.
Existing exact GPU/independent CPU gates also cover scalar ranks, masked final
quads and multiple quad-loop iterations. Release configure/build and all 81
serial CTest gates pass in 47.26 seconds. QA200 and stress570 each match all
600,174 visible FP32 logits byte-for-byte, plus all three greedy IDs (prefill
and two subsequent M1 steps), against the frozen baseline.

Trials and raw evidence are retained in `build/grf-reduction/`. A scalar
loop-gate trial saved another 1–2 GRFs but was about 25% slower. Moving loop
blends to the output SSBO reduced SLM from 9248 to 32 bytes but slowed the
QKV branch by about 10%; both are rejected. Static send and cycle counts are
compiler diagnostics rather than dynamic instruction counts or measured
hardware cycles. Mutually exclusive stream paths and rolled inner loops
change how those static counts relate to actual work.

The accepted resource matrix is SIMD16 throughout:

| Specialization | Live GRFs before -> after | SLM bytes before -> after |
| --- | ---: | ---: |
| QKV post, M1 | 55 -> 55 | 608 -> 608 |
| QKV post, M4/8/64/128/256/512/768/1024 | 55 -> 45 | 608 -> 32 |
| Loop norm, rank64 | 47–49 -> 33–34 | 9248 -> 9248 |
| Dense Q8, K13824/N2304 | 55 -> 41 | 16 -> 0 |
| Dense QKV, K2304/N3072/KV1024 | 49 -> 45 | 9216 -> 0 |
| Dense F32 taps, K2304/N32 | 33 -> 33 | 16 -> 0 |

The native C++ fixture uses production KernelBatch, fixed inputs/weights/state,
eight dependent dispatch copies, one second of excluded paired warmup and
24 alternating AB/BA rounds. Each arm has 16 replays for M1/4/8 or two for
M64/256. Production outer GPU timestamps measure time per dispatch; host
submit-to-completion is retained separately. The quartile gate is FASTER at
ratio Q1 >=1.02, SLOWER at Q3 <=1/1.02, otherwise INDISTINGUISHABLE. A full
26-case sweep covers the loop branches, static/dynamic QKV and dense/QKV at
M1/4/8, plus loop/QKV at M64/256. Its rejected lower-GRF M1 case remains in
the logs; `trial11/` and `*-checkpoint.*` contain its accepted replacement.
Accepted checkpoint QKV ratios are 1.107/1.088 at M4 static/dynamic and
1.189/1.196 at M256. M1 remains indistinguishable. Dense is indistinguishable
at M1; its QKV M4/M8 trials report 1.032/1.064. Loop is mostly indistinguishable.
These are observed paired ratios, not confidence intervals or model speedups.

Uninstrumented Xe-Forge 0.4.0 comparisons use `scripts/compare_model_fusion.sh`,
the frozen baseline, identical QA200/stress570 prompts, default M256,
`--max-tokens 33 --no-draft`, strict prefill and matching output bytes/IDs.
Four earlier combined-candidate comparisons in both arm orders were decode
ties. The final M1-preserving checkpoint measures QA200 decode 11.921 ->
12.254 tok/s (baseline first) and stress570 11.329 -> 11.389 (candidate first).
These single observations do not establish a repeatable model speedup.
One stress570 prefill observation was 103.008 -> 100.775 tok/s; dedicated
`--measure-prefill --max-tokens 1` repeats in both arm orders are ties
(9924.77 -> 9931.77 and 9942.24 -> 9932.46 us/token). Keep the slower
observation visible. Profiling/assembly capture is separate from all timing.

The user authorizes committing this accepted batch before investigating the
other kernels in the old decode-resource table. Use this checkpoint as the
next baseline; the staged `mermaid/decode.mmd` is unrelated. Native assembly
edits are authorized if needed, subject to the controls in `vulkan-asm.md`.

## Systematic resource sweep of the remaining decode kernels

The user requests the same GRF/SLM/send/cycle investigation for the remaining
kernels in their old decode table, and permits hand-written assembly if needed.
Use the accepted `353d9e1` checkpoint as the frozen baseline. Work in the
isolated `perf/kernel-resources` worktree, excluding the source workspace's
staged `mermaid/decode.mmd`. Refresh exact production specializations and costs
before drawing conclusions from the old table. Evidence belongs under
`/home/aras/workspace/zero/build/kernel-sweep/`.

Prioritize `inkling_moe_gate`, `inkling_moe_down_output`,
`fused_attention_proj`, `fused_gqa_decode` and `lm_head_q8`: the old table
attributes approximately 74% of GPU time to these five. Also inspect M1
`fused_qkv_post`, `loop_down_qkv`, `loop_down_grouped`, `fused_depth_pair`,
`fused_attention_boundary`, `fused_moe_route_parallel`, `fused_depth`,
`inkling_greedy`, `embedding_norm` and `block_ops`. The already accepted dense,
loop-norm and batched-QKV paths are controls. Do not force a change to every
shader when a lower-resource variant is slower or fails exact parity.

Write meaningful colocated regression/resource tests before implementation.
Keep the production Result/Status, specialization-ID and host/shader contracts.
Preserve SIMD mapping, FP32 operation order, rings, inactive guards and replay.
Require zero spills/fills and retain the <=64-live-GRF hard gate; <=45 is a
fusion-inspection target, not a reason to accept slower code. Resource/counter
diagnostics and profiles stay separate from uninstrumented timing. Benchmark
fixed fixtures through production recording/submission/readback with balanced
arm order. Keep regressions and ties visible. Check full QA200/stress570 visible
logits and greedy IDs against the frozen baseline, then matched uninstrumented
model runs. Run configure/build/full serial CTest gates before each accepted
implementation checkpoint. Keep GPU runs serial, retain the 4-GiB memory guard
and 180-second host limit, and stop after real device loss.

For native assembly follow `vulkan-asm.md`: freeze exact instantiations and
metadata, execute unedited round-trip controls, prove the intended overrides
loaded, and compare complete outputs/state before timing. Do not weaken the
production diagnostics gate to admit unavailable override statistics. Prefer
expressing an accepted scheduling/lifetime change in maintained GLSL, or keep
an ISA trial explicitly diagnostic when its production contract is incomplete.

### Working evidence and selected candidates

The refreshed QA200 fixed-context M1 capture uses one excluded warmup and five
retained instrumented samples, with byte-identical replay. It reports 87.140 ms
GPU pass time. Gate/Up is 22.53%, attention projections 19.78%, Down 16.92%,
head 8.40% and GQA 4.15%. Greedy is 12 live GRFs, not the old table's <=57 bound.
The real dense output projection is K3072/N2304; the first milestone's native
K13824 fixture was wider. Real-model parity/timing already exercised K3072;
its explicit compiler gate is now included too. Frozen helper/binary hashes
bind the first milestone's saved parity reference to this baseline.

Selected GLSL/host changes (final performance acceptance is recorded below):

- M1 Q8 attention projections: bounded weight words and direct input reads,
  GRF60->45, SLM9220->4, static sends62->47, byte-exact native outputs and a tie.
- LM head: the same contracted word order, GRF57->43, byte-exact outputs and a tie.
- Block RMS: mutually exclusive shared arrays overlap, SLM288->32, same ISA
  instruction/send/cycle counts and a native timing tie.
- GQA: direct query reads, SLM7680->6144 and static sends60->56, byte-exact
  outputs/full state and native ties at contexts200/570/2048.
- Packed Q8 M1 MoE Gate/Up and Down: physical SIMD8, original sixteen logical
  K chains and exact eight-plus-eight reduction. Native ISA shows the old
  SIMD16 prefix tree sums consecutive halves; two SIMD8 reductions followed
  by one add reproduce it. Gate is GRF62->38 with a native tie; Down is
  GRF64->35, SLM16->0 and 1.117x paired native speedup (Q1=1.105).
  Descriptor/specialization ABI and grids stay fixed; workgroups use64 threads.
  The ordinary SIMD16 kernels remain the NVFP4/capability fallback. Dedicated
  policy, Q8 packed/sharded/ring parity and resource tests cover the new modules.

The first integrated configure/build and all82 CTest gates passed in51.91 seconds.
Combined QA200/stress570 parity passes: each prompt's600174 visible FP32 logits
and three greedy IDs are byte-identical to the frozen checkpoint. Native comparison
uses the immutable baseline, fixed synthetic production-width fixtures,
one second excluded warmup and24 AB/BA rounds; production outer timestamps
and host completion are reported separately. Keep every rejection visible:
removing the FP4 Down cache was about40% slower; a different FP4 decoder saved
three GRFs but was about3% slower; compact scalar-dot FP4 variants were slower;
separate-half SIMD8 Gate loops were slower, while the combined-loop Q8 version
passed. NVFP4 arithmetic therefore remains unchanged. Hand ISA inspection
informed maintained source; no native override or relaxed resource gate is used.

### Remaining-family investigation and final native checks

Whole-bank/role literal dispatch shortens descriptor/address lifetimes without
changing the original dot, FMA, subgroup reduction or output order. The selected
`fused_depth_pair` implementation reduces production GRF42–43->36, keeps
SLM88–176 and covers both banks in the existing exact old-chain test. The
`loop_down_qkv` implementation reduces44->41 with zero SLM. Routing retains its
probability array and reuses already-selected, masked-out score words as a
linked list owned by lane zero. This removes the separate selected array,
reducing SLM1540->1028 with GRF40 and unchanged stable Top-K arithmetic.
Existing router tests cover NaNs, ties, bias, checked errors, tails and replays.

Final production configure/build and all82 serial CTest gates pass in49.62 s,
including the new virtual Down empty-row guard and traffic-model correction:
M1 attention QKV now reads input per output row instead of once per eight-row
SLM tile. Resource gates also retain unchanged boundary, depth, grouped loop,
embedding and greedy contracts and cover all three paired-depth source counts.
Final QA200/stress570 full-logit/ID checks also pass byte-for-byte after these
last changes (`parity-final-*.txt`).

The final native harness links the candidate production library and loads the
actual production shader names, including physical SIMD8 policies. Both arms
use the repository's ordinary glslc settings, the same seeded fixtures,
recording, submission and readback, one second excluded warmup and24 balanced
AB/BA rounds. `final-native/*.raw.{txt,log}` retains every sample and complete
output/state/guard parity; `forge-*.txt` records separate Xe-Forge0.4.0 checks.

| M1 native mode | Baseline us | Candidate us | Paired ratio median [Q1,Q3] | Verdict |
|---|---:|---:|---|---|
| Q8 Down |474.691|425.612|1.11350 [1.08777,1.14208]|FASTER|
| paired depth, sources4/2 |111.452|96.1491|1.15919 [1.15819,1.16071]|FASTER|
| loop QKV, rank64 |82.4756|57.5505|1.43351 [1.42859,1.43768]|FASTER|
| Q8 Gate/Up |772.806|765.254|1.00936 [0.96331,1.05341]|INDISTINGUISHABLE|
| attention projection |379.995|374.655|1.01165 [1.00445,1.02159]|INDISTINGUISHABLE|
| Q8 head |7914.04|7899.74|0.99786 [0.96692,1.01832]|INDISTINGUISHABLE|
| parallel route |53.0762|52.1631|1.01638 [1.01322,1.02094]|INDISTINGUISHABLE|
| block RMS |15.5941|15.8024|0.98878 [0.98606,0.99199]|INDISTINGUISHABLE|
| GQA context200 |46.0514|46.1816|1.00184 [0.99868,1.00563]|INDISTINGUISHABLE|
| GQA context570 |81.0205|79.5605|1.01853 [1.01530,1.02201]|INDISTINGUISHABLE|
| GQA context2048 |363.493|350.902|1.02231 [1.01053,1.09752]|INDISTINGUISHABLE|

Earlier accepted-path repeats also pass, with observed speedups about11–15%
for Q8 Down,12–16% for paired depth and30–44% for loop QKV. These are native
fixture results, not promised model speedups. One early timing launch could
overlap the end of parity; its `discard-overlap-loopqkv.*` result is excluded.

Rejected SLM trials remain visible. Streaming all external boundary sources
cuts46348->18684 bytes but is slower (ratio0.68057 at five sources). Removing
only its staged query is slower at sources2/3/4 (ratios0.877/0.887/0.916).
Packed-word embedding caching cuts9248->2624 bytes but raises19->21 GRFs and
is slower (ratio0.95655). Recomputing selected routing probabilities was less
effective than reusing selected score words. Uniform grouped-loop unrolling
did not lower resources. Early tail prototypes used glslc `-O`; these are
diagnostic only. `*-default.*` repeats use the production flags, and final
native checks load the CMake-produced SPIR-V. No rejected variant is selected.

The remaining unchanged M1 QKV, fused depth and greedy paths retain their
existing exact reduction/state contracts. Prior M1 QKV lower-GRF variants
regressed; depth's FP32 mixed vector is reused by its normalization/projection
phases; greedy is already12 GRFs. Lower GRF numbers alone do not trigger Vulkan
fusion: future fusion still needs compatible grids and synchronization and its
own correctness/performance acceptance. No new kernel fusion is claimed here.

### Refreshed production table and model acceptance

Separate QA200 profiling retains five byte-identical M1 replays after one
excluded warmup. The candidate reports85.320 ms per instrumented pass; the
baseline reports87.140 ms. These separate profile totals are diagnostic,
not the uninstrumented performance verdict. The53 exact specialization records
in `candidate-resources.txt` all report zero spills/fills. SLM below is reported
compiler workgroup memory; GRF is maximum live registers, not allocated footprint.

| Shader family | Current max live GRF | SLM bytes | Threads/WG | Calls/sample | GPU time share |
|---|---|---|---|---:|---:|
| inkling_moe_down_output |60 FP4 /35 Q8|5184 FP4 /0 Q8|128 FP4 /64 Q8|48|17.15%|
| fused_gqa_decode |62|6144|1024|48|4.15%|
| inkling_moe_gate |56 FP4 /38 Q8|0|128 FP4 /64 Q8|48|22.67%|
| fused_attention_proj |45|4|128|48|19.67%|
| lm_head_q8 |43|64|128|1|8.57%|
| fused_qkv_post |55|608|128|48|0.94%|
| dense_proj |41 (33 for taps)|0|128|64|7.08%|
| fused_loop_norm |34|9248|1024|48|4.35%|
| loop_down_qkv |41|0|16|24|1.88%|
| loop_down_grouped |43|0|64|24|1.20%|
| fused_depth_pair |36|88–176|1024|24|1.85%|
| fused_attention_boundary |41|27768–46348|1024|48|2.38%|
| fused_moe_route_parallel |40|1028|128|48|3.62%|
| fused_depth |38|9336–9468|1024|40|3.23%|
| inkling_greedy |12|128|128|1|0.12%|
| embedding_norm |19|9248|128|1|0.04%|
| block_ops |14|32|128|1|0.03%|

Only four of48 Gate/Down launches use Q8 in this model;44 use NVFP4. This
limits the effect of the native Q8 improvements on complete-model throughput.
The new Q8 module names end in `_virtual16`; the table groups them with their
ordinary NVFP4/fallback family. It describes the captured M1 graph, not every
supported specialization: batched QKV is45 GRFs/32 SLM bytes, dense QKV is45/0,
and loop norm is33–34 GRFs after the already committed first batch.

Uninstrumented Xe-Forge runs use the frozen `353d9e1` binary/shaders and final
candidate, identical chat-formatted prompts, M256, strict prefill,
`--max-tokens 33 --no-draft`. Both run orders pass output bytes and all33 greedy
IDs. Every comparison is INDISTINGUISHABLE under the2% gate:

| Prompt/order | Baseline decode tok/s | Candidate decode tok/s | Baseline prefill tok/s | Candidate prefill tok/s |
|---|---:|---:|---:|---:|
| QA200 baseline first |12.266|12.359|97.480|97.700|
| QA200 candidate first |12.180|12.325|98.234|98.893|
| stress570 baseline first |11.322|11.346|100.430|101.119|
| stress570 candidate first |11.337|11.423|100.250|100.645|

Raw evidence is `model-*/{baseline,trial}.{log,ids,manifest}`, `model-*.raw.*`
and `model-*.forge.*`. `report.json` combines both profile tables, the11 changed
pipeline records, native quartiles and all four model pairs; `environment.txt`
and `accepted.manifest` record tools, helper/binary/source and SPIR-V hashes.
The commands are retained in `compare-native.sh`, `compare-final-model.sh`
and the native/capture C++ sources under `build/kernel-sweep/`.

Static sends improve attention62->47, GQA60->56 and head17->16; route stays32.
Physical SIMD8 Q8 Gate/Down increase static sends13->19 and16->20 while reducing
live GRFs. Paired-depth and loop-QKV literal paths also increase static program
counts by including multiple specialized alternatives. Compiler cycle estimates
are mixed: attention122276->160518, head8582->34486, Q8 Down63950->62286 and
route61840->60530. These are compiler estimates, not measured hardware cycles;
no hardware cycle, occupancy or DRAM counters were collected. Acceptance uses
the measured native durations and ordinary model runs above. All selected
code is GLSL with the normal strict production diagnostics gate.

## Prefill GRF, SLM and instruction-resource sweep

Apply the accepted decode resource workflow to prefill from frozen `5c0abf3`.
Work in branch `perf/prefill-resources`, under `build/prefill-resources/tree`;
leave the main workspace's staged `mermaid/decode.mmd` untouched. Target the
same Intel Arc 140T / ANV stack, default packed M256, QA200 and stress570.
Profile the actual prefill submissions and exact specializations first. Include
the M8 and M64 boundaries in resource/correctness checks when shared code moves;
keep larger capacities supported without changing the configured default.

Prioritize the measured prefill hotspots and high GRF/SLM instantiations,
including attention/dense XMX, packed expert Gate/Down, packing, compaction,
batched normalization and attention. Keep zero spills/fills and the <=64 live
GRF production gate. Seek <=45 where practical, without sacrificing precision
or throughput. Inspect static sends/instructions/cycle estimates separately
from measured GPU durations; do not infer fusion or occupancy from liveness.
Native assembly is permitted under `vulkan-asm.md` when needed; maintain normal
production diagnostics and prefer equivalent GLSL scheduling/lifetime changes.

Write colocated resource/regression tests before changing implementation.
Retain descriptor/specification ABI, subgroup mapping, reduction order, exact
FP32 reconstruction/fallback, inactive guards, routing and shared history rings.
Native comparisons use identical frozen fixtures and complete state/output
checks, balanced AB/BA timing, excluded warmup and the existing 2% quartile gate.
Keep rejected variants and ties visible. Require full QA200/stress570 visible
logits and greedy IDs against the frozen baseline plus two M1 continuation steps.
Use the unchanged model logit bound if an intentional XMX operation-order change
is considered; preserve byte parity for scheduling/storage-only changes.

Use matched ordinary model prefill pairs in both arm orders with
`scripts/compare_model_fusion.sh --measure-prefill --max-tokens 1 --no-draft`,
strict fallback-disabled M256 and identical prompts. Check decode as a control
when a shared shader or host selection changes. Collect profiles separately.
Keep GPU jobs and builds/timing serial, check at least 4 GiB MemAvailable before
GPU processes, use the 180-second host limit, and stop on real device loss.
Run configure/build/full serial CTest gates before committing accepted changes.
Retain all source, fixtures, hashes and raw evidence in `build/prefill-resources/`.

### Accepted prefill results

The selected checkpoint is the qualified version saved in `pre-remat/`, before
the later external Gate/Up metadata experiment. Every selected implementation
and test source was compared byte for byte with that snapshot before commit.
Release configure/build and all83 serial CTests pass (`ctest-final.log`,45.74s);
the corrected canonical-job resource test also passes in
`ctest-resource-final.log`. Resource and workgroup tests were first observed
failing in `resources-red.log` and `geometry-red.log`.

QA200 and stress570 each preserve all600174 visible FP32 logits and three greedy
IDs byte for byte against `5c0abf3`, including two M1 continuation steps.
`parity-final-*.txt`, `final-*.f32` and `final-*.ids` retain the comparisons.
The19 audited decode modules, Q8 expert prefill modules and dense XMX module
remain byte-identical to the baseline. The new aliases only serve prefill
capacities >=64; ordinary M1 selection is unchanged.

| Prefill shader family | Baseline -> selected max live GRF | Selected SLM bytes | Threads/WG |
|---|---|---:|---:|
| attention projection XMX |64 ->64 (M8:56)|0|64|
| dense projection XMX |58 ->58|0|64|
| NVFP4 Gate/Up, full8/short4/tiny2 |54/48/46 ->53/47/45|0|64|
| NVFP4 Down, full8/short4/tiny2 |52/46/44 ->51/45/43|0|64|
| Q8 Gate/Up, full8/short4/tiny2 |57/50/48 unchanged|0|64|
| Q8 Down, full8/short4/tiny2 |54/48/46 unchanged|0|64|
| fused depth |38 ->38|9336–9468|1024 ->128|
| paired depth |36 ->36|88–176|1024 ->128|
| attention boundary, sources3/4/5 |38–41 unchanged|18596/18640/18684|1024 ->256|
| attention boundary, sources2 |41 unchanged|27768|1024|
| loop norm |34 unchanged|9248|1024|
| grouped ShortConv/GQA prefill |62 unchanged|2656|128|

All69 captured exact specializations retain zero spills/fills and <=64 live
GRFs. The maximum remains64; this batch does not reach45 across all kernels.
Boundary sources3/4/5 previously used37028/46288/46348 SLM bytes. Retaining the
cached two-source path makes the whole-prefill maximum27768 bytes, down from
46348. Streaming two sources regressed5.2% in the M256/active200 native case,
so the host explicitly selects the original module there. Decode also retains
the original modules.

Attention and NVFP4 expert epilogues reuse temporaries between token stores;
their matrix operations, FP32 reduction order and packed handoff are unchanged.
Q8 and dense epilogue experiments did not justify selection. Depth's first128
logical RMS lanes retain their tree inside smaller workgroups. The boundary
variant reads immutable external sources and queries from their SSBOs while
keeping only the current convolution and mixed vector in shared memory.

Native fixtures use24 balanced AB/BA rounds, one excluded second of warmup,
identical inputs/state and outer GPU timestamps. Attention includes its packer;
MoE includes routing, compaction, gather, all three expert job sizes, Gate/Up,
Down and reduction. Output, packed planes, routes, rings and guards are byte
identical. The2% quartile gate yields:

| M256/active200 native case | Baseline us | Selected us | Ratio median [Q1,Q3] | Verdict |
|---|---:|---:|---|---|
| attention projection |6967.54|5721.21|1.16985 [1.02618,1.26235]|FASTER|
| depth |1045.53|512.37|2.06165 [1.97848,2.16527]|FASTER|
| paired depth |1853.14|740.729|2.52953 [2.46302,2.79505]|FASTER|
| boundary sources3 |778.112|625.977|1.23670 [1.23058,1.25042]|FASTER|
| boundary sources4 |883.060|705.208|1.25129 [1.24311,1.25683]|FASTER|
| boundary sources5 |1006.99|768.281|1.31027 [1.29891,1.33300]|FASTER|
| complete real-weight NVFP4 MoE |24158.4|24065.1|1.00343 [0.99057,1.01627]|INDISTINGUISHABLE|
| complete MoE, forced FP32 fallback |24314.1|24248.7|1.00305 [0.99600,1.01243]|INDISTINGUISHABLE|

M64/active64 and M256/active58 repeats also pass and favor the selected
attention/depth/pair/three-to-five-source boundary paths. Attention M8/active8
passes with1.06236 ratio. Their full quartiles are in `final-native/*.txt` and
`report.json`; `final-native/boundary2-*` are rejected trials, not selected code.

Uninstrumented model pairs use the frozen5c0abf3 binaries and shaders, identical
chat-formatted prompts, strict M256, `--measure-prefill --max-tokens 1 --no-draft`.
Every output/ID comparison passes. These are the selected checkpoint's results,
retained under `pre-remat/measurements/`:

| Prompt/order | Baseline prefill tok/s | Selected prefill tok/s | Ratio | Verdict |
|---|---:|---:|---:|---|
| QA200 baseline first |101.428|104.398|1.029282|FASTER|
| QA200 candidate first |104.276|105.101|1.007912|INDISTINGUISHABLE|
| stress570 candidate first |103.350|107.158|1.036846|FASTER|
| stress570 baseline first |99.668|104.600|1.049484|FASTER|

Separate five-retained-pass profiles report1935.574 ->1912.066ms for QA200 and
5688.324 ->5607.659ms for stress570. Those unpaired instrumented totals are
diagnostic; model acceptance uses the ordinary paired measurements above.
The refreshed full shader tables and exact compiler records are in
`candidate-{qa200,prefill570}-resources.txt` and `report.json`.

Static attention sends fall482 ->332, instructions3957 ->2656 and estimated
cycles3949740 ->2971364. Full8 NVFP4 Gate sends140 ->63, instructions2463 ->1070
and estimated cycles20653160 ->16033620; Down sends87 ->52 and instructions925
->747. Boundary streaming increases static sends and cycle estimates despite
lower measured durations. No hardware cycle, occupancy or DRAM counters were
collected. Smaller live GRF/SLM budgets do not themselves fuse Vulkan dispatches;
this batch adds no new fusion.

### Assembly and external-worktree qualification

Exact-key IGA roundtrips pass for attention, dense, NVFP4 Gate and Down.
Conservative redundant-wait removal was executed for attention and dense only:
all output/packed/guard bytes match the original. Eight paired separate-process
comparisons each contain24 balanced rounds. Median speedups are1.02810 and
1.03029, but both are INDISTINGUISHABLE under the quartile gate, so no assembly
override is selected. `isa/results.json` retains all pairs. Override diagnostics
use explicitly inherited original bounds for reviewed wait-only changes in an
isolated diagnostic library; normal production diagnostics remain unchanged.

The user-supplied `build/moe-gate-prefetch/tree` atae651d9 plus its uncommitted
t8 changes was inspected without modification. Its relevant change
rematerializes full8 NVFP4 Gate job metadata after K, rather than adding an
accepted prefetch. Its original51-GRF result had incomplete model qualification,
including a slower QA pair. The source and independent direct CPU/packed/guard
fixtures were adapted in isolation. Combined with this batch it reaches51 GRFs,
zero SLM/spills/fills, passes84 CTests and full-model byte parity, and ties both
the native Gate benchmark and complete MoE operator.

Combined model ratios were1.063292/0.973189 for QA200,1.017370/1.036718 for
stress570, and1.038014 for an incremental comparison against the saved selected
checkpoint. The0.973189 QA pair is SLOWER under the2% gate. Other desktop or
build activity could contribute; historical contention was not recorded, so
the cause is unresolved. The user reclaimed the GPU before repeat qualification.
The metadata change and its adapted fixtures remain deferred together in
`deferred-remat/`, with original provenance in `imported-prefetch/`; they are
excluded from this commit. GPU work stopped until the user made it available
again for final integration checks. The accepted sources were restored exactly to the already qualified
83-test checkpoint, rather than treating the mixed51-GRF results as acceptance.

Other rejected trials include scalar weight lifetimes and rolled matrix-part
loops (attention exceeds64 GRFs), unchanged cooperative accumulator lowering,
smaller loop-norm groups (slower), and streaming boundary sources with1024
threads (no qualifying gain). All trial data remain under `trials/`.
`environment.txt`, `accepted.manifest`, capture/native C++ helpers and
`compare-model.sh` retain tool versions, hashes, scopes and reproduction inputs.

## Decode experiment — expert-parallel NVFP4 Down

From `12ecf44`, compare the existing M1 output-owner Down kernel with
`inkling_moe_down` followed by `fused_moe_output`. Retain the split only for
packed, unsharded NVFP4 H2304/K1152/Top8. Other shapes and Q8 retain their
existing path. The producer writes preallocated slot-major FP32 partials;
the consumer preserves routing-order additions, ShortConv, history and
residual arithmetic. No shader, weight layout or allocation changes are needed.

The production regression failed before implementation, then passed with
byte-exact output/history, changed-input replay, ring wrap/rewind, inactive
rows and guards at ring capacities 11 and 259. Configure/full build and serial
CTest passed: 90 entries, zero failures, one validation-runtime skip.

Matched native AB/BA operator comparisons passed the independent FP64 oracle
and exact state checks. Paired throughput improved 1.150x initially and 1.199x
in a fresh Xe-Forge run, including the reduction dispatch and dependency.
The producer uses 52 GRFs/5184 bytes SLM; the consumer uses 24 GRFs/no SLM,
with zero spills/fills.

Uninstrumented production ModelRunner comparisons use complete chat prompts,
packed prefill capacity 256, and 32 consecutive M1 forwards. All 33 complete
visible-vocabulary logit vectors and greedy IDs match in both run orders.
QA200 throughput improves 2.32% and 3.50%; stress570 improves 0.25% and 1.63%,
both indistinguishable under the 2% gate. These results establish a QA200 gain,
not a universal model speedup. The recorded graph confirms 44 parallel Down
producers, 44 ordered tails and four unchanged Q8 owners.

Evidence, frozen hashes, native oracle/benchmark and raw rounds are in
`/home/aras/workspace/zero/build/moe-down-parallel/`. Full-model logs and drivers
are in `build/gqa-split/model-moe-*` in the original workspace. The separate
GQA split experiment is excluded: its model result changes with arm order.

## Decode follow-up — carried MoE addresses and exact FP4 expansion

From `0491dc8`, the user's native Vulkan/GLSL Xe-Forge follow-up tested 28
Gate/Up and 17 Down variants, including unchanged controls, on the Arc 140T.
The selected Gate loop carries activation and packed-payload addresses instead
of reconstructing them for each SIMD16 K step. Down uses row-owned `uvec2`
SLM loads, the existing exact binary16 FP4 expansion, and one carried K64
base plus the activation address. Weight bytes, SSBO ABI, dispatch policy,
per-lane FMA order, subgroup reduction and ordered output tail are preserved.

Matched native fixtures retain the frozen baseline, identical inputs and timing
boundaries, one excluded second of warmup and 24 balanced AB/BA rounds.
Gate measures the projection; Down includes its unchanged ordered tail.
The 2% gate requires the first quartile of paired baseline/candidate ratios
to reach 1.02. Quartiles describe observed spread, not confidence intervals.

| Selected trial | Paired ratio median [Q1,Q3] | Fresh repeats |
| --- | --- | --- |
| Gate `t15` | 1.03837 [1.03403,1.04208] | 1.03857 [1.03488,1.04067] |
| Down `d16` | 1.091797 [1.087924,1.094232] | 1.090724 [1.080851,1.095424]; 1.049238 [1.041206,1.087519] |

An initial 11.5% Down result (`d14`) flipped to a tie/loss in one repeat and
is excluded. Swizzles, additional SLM staging, SIMD8, early Up loads, scale
decoders and loop unrolling were also evaluated. The unrolled Gate gains were
marginal over the selected loop and required 63 GRFs. One SIMD8 Down variant
failed exact output comparison; no timing from that variant is accepted.

Selected Gate uses 59 GRFs versus 56; Down uses 53 versus 52. Both retain
SIMD16, zero spills/fills, and unchanged SLM (0/5184 bytes). Their shader-specific
soft budgets reflect this measured tradeoff; the 64-GRF hard gate is unchanged.
Separate compiler diagnostics show Gate 366 instructions with estimated cycles
17760 -> 17138, and Down 210 -> 204 instructions, estimated cycles 12244 -> 11890.
Static sends remain 13/15. These are compiler estimates; hardware occupancy,
cycle and DRAM counters were not collected.

The same uninstrumented ModelRunner binary compares chat-formatted prompts,
strict packed prefill capacity 256 and 32 consecutive M1 forwards. Every one
of the 33 complete 200058-element visible-logit vectors and greedy IDs matches
byte for byte in all four pairs. Throughput ratios are:

| Prompt | Baseline first | Candidate first |
| --- | --- | --- |
| QA200 | 1.013296 | 1.002806 |
| stress570 | 1.005908 | 1.004375 |

All four model timings are INDISTINGUISHABLE under the 2% gate. The accepted
claim is faster native MoE operators with model parity; a whole-model speedup
has not been established.

Colocated Gate tests add independent raw-format FP64 references, eight permuted
experts, changed/zero replays, output guards, production 1152 rows and a 1156-row
half-full final workgroup. Existing Down tests cover exact partials, outputs,
ring wrap/rewind, inactive rows, raw/packed/sharded formats and SLM cutoff shapes.
Configure, full build and all 90 serial CTest entries pass: zero failures,
one validation-runtime skip, 45.02 seconds.

Evidence, frozen binaries, source/SPIR-V hashes, trial tree, raw samples and
reproduction wrappers are in `build/moe-further/` and `build/moe-further-down/`.
`build/moe-further/report.json` records every variant and repeat. Reproduce
native selection with `bash build/moe-further/run.sh deep t15 t2` and
`bash build/moe-further-down/run.sh trial d16`; model pairs use
`bash build/moe-further/run.sh model qa200 ab selected` (also `ba`, and
`prefill570` in both orders). The measured selected SPIR-V files match the
normal CMake build byte for byte.

## Decode follow-up — fused attention projection combinations

From shader baseline `a900127`, investigate the user's refreshed decode capture
(subsequently committed as `16b99c8`). Its 48 `fused_attention_proj` calls account
for 16.348 ms, 19.689% of the instrumented stress570 GPU pass. The capture uses
queue family 0 for cache counters; ordinary production/native comparisons use
the normal compute queue family 1. The user's diagram is preserved unchanged.

The native Vulkan/GLSL Xe-Forge sweep includes 33 variants, unchanged controls,
and fresh repeats. Initial fixtures use four dispatch copies per submission;
the later matched runs use 32 to reduce short-run variation. Both phases retain
the same six matrices/inputs, four submissions per arm, 24 balanced AB/BA rounds,
one excluded second of warmup, complete output/guard byte checks, outer GPU
timestamps and separate host completion timing. No per-dispatch profiler or
L2 eviction participates in acceptance. Compare paired ratios within each
timing configuration; raw durations across different runs are not rankings.

| Trial family | Paired throughput ratios | Assessment |
| --- | --- | --- |
| `t7`: vector QKV + exact unrolling | 1.03850 / 1.03147; longer 1.02791 / 1.02483 | Small gain, mixed quartile gates |
| `t15`: also unroll auxiliary chain | 1.02687; longer 1.03472 / 1.02932 | Timing ties under the strict gate |
| `t26`: also specialize M1 range selection | 1.04758 / 1.03278 | Both fresh runs FASTER; selected |
| `t29`: also load QKV scales earlier | 1.03956 / 1.03676 | Similar gain, no incremental advantage established |

Selected `t26` has quartiles [1.03334,1.05014] and [1.02755,1.04691], clearing
the existing first-quartile >=1.02 gate twice. Its direct comparison against
parent `t15` is 1.01076 [0.997354,1.02474], INDISTINGUISHABLE. The combination
is qualified against the original; separate additive gains for every component
are not established. Address carries, uniform K loops, earlier scales and
further range offsets do not establish an additional advantage over this
smallest qualified combination.

The common pattern is less dynamic bookkeeping around identical FP32 math.
Each QKV K panel changes four scalar payload loads into one aligned `uvec4`
load; activation and scale loads remain. NIR therefore has six rather than
nine dynamic loads per panel, without changing requested weight bytes. Explicit
reverse-component FMAs preserve the original rolled ISA's contraction order,
allowing exact unrolling. Auxiliary unrolling removes another small loop.
Specialization-derived Q/K/V endpoints replace serial metadata lookup at M1
entry; staged and prefill selection retain their existing path.

Static SIMD16 loop sites fall 12 -> 6. Static sends/instructions increase
47/565 -> 59/689 because unrolled code is copied; these are not dynamic counts.
Compiler estimated cycles fall 160518 -> 44156, which is not a measured runtime
cycle reduction. The measured register budget tightens 45 -> 43, with SIMD16,
4 bytes SLM and zero spills/fills unchanged. No runtime occupancy or stall
counter claim is made. Exact SIMD8 virtual16 trials use only 24–25 GRFs but
do not improve timing, demonstrating that lower GRFs alone do not predict speed.
Padded FP32 input staging adds 9280 bytes SLM and is slower. Naive QKV unrolling
changes low bits; `t1`, `t2` and `t4` are rejected without accepted timings.

Colocated tests add changed and zero M1 input replays to the existing independent
decoded-weight FP64, legacy API bit comparisons, mixed types, partial rows,
inactive tails and rewind checks. The new 43-GRF resource bound fails the frozen
45-GRF shader, then passes the selected shader. Configure/full build and all
90 serial CTest entries pass: zero failures, one runtime-validation skip,
48.81 seconds. The production SPIR-V matches measured `t26` byte for byte.

Uninstrumented ModelRunner pairs use identical binaries, strict packed prefill
capacity 256, and 32 consecutive M1 forwards. All 33 complete 200058-element
visible-logit vectors and greedy IDs match byte for byte in both arm orders.

| Prompt | Baseline-first throughput ratio | Candidate-first ratio |
| --- | --- | --- |
| QA200 | 1.005279 | 1.010718 |
| stress570 | 1.000869 | 0.996419 |

All four model timings are INDISTINGUISHABLE under the 2% gate. A 4% operator
gain at the captured 19.689% share predicts only about 0.76% whole-model gain
if other costs are fixed; that is an estimate, not a measured model speedup.
The user explicitly accepts the qualified operator gain with these model ties.

Frozen binaries, baseline/candidate assembly, all trial sources, hashes, raw
rounds and model outputs are in `build/attention-proj-decode/`. Its `report.json`
records every variant and the pattern analysis. Reproduce the selected native
comparison with `bash build/attention-proj-decode/run.sh combo t26 t3`, the parent
comparison with `bash build/attention-proj-decode/run.sh parent t26`, and model
pairs with `bash build/attention-proj-decode/run.sh model qa200 ab t26` (also `ba`
and `prefill570` in both orders).

## Decode follow-up — LM-head resources and subthreshold-combination audit

Freeze `bfaa6a5` and test the M1 Q8 head at K2304/N201024/visible200058 on
the Arc 140T. The refreshed capture reports 7.248 ms, 8.751% GPU time. Use
native Vulkan/GLSL through Xe-Forge's external benchmark adapter, the existing
deterministic full-vocabulary fixture and identical baseline/candidate model
binaries. The user explicitly permits adoption of lower-resource candidates
with timing parity; a 2% operator speedup is not required for that selection.

The selected `t1` unrolls the three explicit FMA extension words after the
unchanged word-1 seed. Original per-word contraction and SIMD16 reduction order
remain intact. Actual maximum live GRFs fall 43 -> 41; the previous soft bound
was 45 and is tightened to 41. SLM remains 64 bytes, with zero spills/fills.
No occupancy or physical register-allocation improvement is inferred from this
liveness count. The normal CMake SPIR-V matches measured `t1` byte for byte.

Native timing uses one complete head dispatch per submission, four submissions
per arm, 24 balanced AB/BA rounds and one excluded second of paired warmup.
Outer GPU timestamps include logits, softcap and greedy partials; the unchanged
final greedy merge is outside this shader boundary. Host completion is separate.
No per-dispatch profiler or L2 eviction is used. Full padded logits, visible
greedy partial pairs and guards are compared byte for byte before/after timing.

Selected `t1` ratios are 1.00350 [1.00256,1.00483] and
1.00422 [0.989591,1.00968], both INDISTINGUISHABLE under the existing 2%
first-quartile gate. This is a resource reduction with native timing parity,
not an established head speedup. Separate compiler diagnostics report
16/220 -> 17/230 static sends/instructions and estimated cycles 34486 -> 8628;
those static counts/estimates are not dynamic traffic or measured GPU cycles.

All 25 configurations are timing ties. They cover a complete 2^4 factorial of
unrolling, address carry, uniform K loops and early scales; vector-load variants;
manual 2x K unrolling; and correctly converged even-lane scale sharing via shuffle.
The best first-pass combinations `t11`/`t12` estimate about 0.55% over the
original, but direct comparisons against `t1` give 0.999632 and 0.995373,
also ties. Some combinations raise GRFs to 49. Vector + 2x K + scale shuffle
gives 0.997492, 45 GRFs, without a verified speedup. Keep the simpler `t1`.

The cross-kernel audit covers all 103 retained configurations: 28 MoE Gate,
17 Down, 33 attention and 25 head, including controls. There are 42 non-control
positive point estimates classified as timing ties. Some compatible mechanisms
already combine successfully: MoE Gate activation/payload carries individually
estimate 0.7%/1.6%, while their accepted combination repeatedly gains about 3.9%.
Attention combinations reach 3.3–4.8%. Alternative SLM layouts are mutually
exclusive, and overlapping transformations can cancel benefits. An identical
head control itself repeats at +0.259%, so positive medians alone are insufficient.
The 2% rule is a practical effect/quartile gate, not a statistical p-value.

The supplied external review is retained in `report.json` with these corrections:
the matrix is 463.159 MB payload + 28.947 MB scales = 492.107 MB (decimal),
and the source additionally requests 1.853 GB of logical activation reads across
all rows. LSC bytes therefore cannot be attributed to scalar weight loads alone,
nor do L3/DRAM totals establish a 75% cache-residency rate. Scale sharing does
not guarantee half the physical transactions. `dont_unroll` requests retained
control flow rather than prohibiting all scheduling. `HEAD_EPILOGUE` does not
mean logits are unconsumed: samplers and callers use the full tensor. Eliding
its 0.804 MB logical store needs a new explicit consumer-checked mode. The
current barrier is necessary for the epilogue's cross-subgroup `head_raw` reads;
brief epilogue lane inactivity is not an 87.5% runtime penalty.

Colocated tests add changed/zero M1 replays and a finite uncapped K2304 tail case
to the existing independent raw Q8 decode/FP64, legacy API bit checks, softcap
ties, NaN/infinity, padded vocabulary, inactive-tail and greedy-guard coverage.
Baseline passes the stronger correctness tests, fails the 41-GRF resource bound,
then the selected shader passes. Configure/full build and all 90 serial CTest
entries pass: zero failures, one runtime-validation skip, 44.75 seconds.
The initial compiler-only probe used an incorrect operation flag and was
discarded; all accepted probes/benchmarks use shared HEAD_EPILOGUE=256.

Head-only production ModelRunner comparisons preserve all 33 complete
200058-element visible-logit vectors and greedy IDs for both prompts/both orders.
QA wall ratios are 1.018239/1.025110; stress570 0.999753/0.998202. QA GPU-time
direction flips with arm order, and the baseline-first QA arm has a large
host/GPU gap. Retain all data and make no head-only model-speedup claim.

To test cumulative benefit, compare frozen `0491dc8` shaders (after expert-parallel
Down but before later MoE/attention tuning) against all accepted changes plus
head `t1`. Both arms use the same current binary and recorded launch structure,
chat prompts, strict packed prefill capacity 256 and 32 consecutive M1 forwards.
All 33 full visible-logit vectors and IDs match in every pair.

| Cumulative throughput | Baseline first | Candidate first |
| --- | --- | --- |
| QA200 | 1.024625 | 1.052031 |
| stress570 | 1.007377 | 1.038790 |

QA exceeds 2% in both observed orders; stress570 has one tie and one qualifying
pair. This establishes cumulative benefit in the measured QA comparisons,
not a universal 5.2% gain or a speedup from rejected head combinations.

Evidence, frozen hashes, source/ISA, raw rounds, factorial configurations,
consumer/counter review and model outputs are in `build/lm-head-decode/`.
`report.json` records the head experiment; `subthreshold-audit.json` covers all
103 configurations. Reproduce with `bash build/lm-head-decode/run.sh trial t1`,
`parent t11` / `parent t12`, `model qa200 ab t1`, and `stack qa200 ab stack`;
also use `ba` and `prefill570` for both model comparison scopes.

## Grouped M1 decode GQA follow-up

Investigate the next untreated decode hotspot from frozen `f479a76` on the same
Arc 140T / ANV stack. The user's stress570 capture attributes 8.751 ms / 10.57%
of GPU time to 48 `fused_gqa_decode` dispatches. Keep the existing single-dispatch
policy, exact FP32 arithmetic, partials layout, rings, inactive guards and replay.
Use native Vulkan through the Xe-Forge external adapter; preserve the <=64-live-GRF
and zero-spill/fill gates. Create one checkpoint after correctness, model parity
and matched performance acceptance. Leave the user's diagram unchanged.

Twenty-one source configurations were investigated. Nineteen passed native
output/state checks; two were rejected before dispatch by the production resource
gate: six hoisted query vectors require 106 live GRFs, and the proposed shorter
staging arrangement requires 65. These are resource rejections, not measured
numerical mismatches. Keep all failed attempts in the trial tree.

Selected `t20` combines three compatible changes:

- Store coefficients as `[virtual chunk][distance][query head]`, so each three-head
  tuple is adjacent. Native score stores combine three V1 messages into one V3.
- Prefetch eight value rows with explicit unrolled inner loops, then apply each
  head's FMAs in the original distance order. The original loop needs 24 shared
  coefficient-load messages for eight distances; the combined native body needs
  two (V16 + V8). The scalar tail retains partial-chunk behavior.
- Select cached values directly for positive inner offsets; only distance zero
  can read the current value tensor. Native code exposes independent cache loads
  before consuming them. Adjacent SIMD16 channels were already coalesced; this
  does not depend on replacing those accesses with per-lane vec4 loads.

The shader remains SIMD16, grid 8 / workgroup 1024, SLM6144, zero spills/fills.
Live GRFs increase 62->63, below the unchanged hard limit. The earlier four-row
combination uses 58 GRFs, but the selected eight-row version is measurably faster:
longer direct comparisons against four-row `t13` give ratios 1.13837
[1.08720,1.20651] at context200 and 1.12887 [1.08658,1.17714] at context570.
At context2048 their difference is a tie: 1.01409 [1.00909,1.02166].
Static instruction/send totals increase with unrolling (566/56 -> 706/63);
the reduced dynamic loop/message counts explain why static totals alone are
unsuitable performance scores. No occupancy improvement is claimed from GRFs.

Smaller workgroups were not a general solution. Five virtual chunks lower SLM
to 3840 and can help short contexts, but regress context2048 by about 20%.
Three/four virtual chunks also regress stress570. Sharing merge weights adds a
barrier and is slower; carrying ring addresses adds no qualifying gain over the
four-row combination. A single-pass SLM-partials proposal covers at most 512 keys;
stress570 has 571 keys / nine chunks, so that proposal does not cover this hotspot.
It would also require more shared storage and was not implemented in this pass.

Native fixtures use Q24/KV8/width128, capacity 2048, relative 16 / extent 128 and full
output/partials/ring/guard checks. Context200/570 mean past 200/570 (201/571 keys);
the long case has 2048 keys. Initial runs use 16 dispatches per submission, four
submissions per arm, one-second excluded warmup and 24 balanced AB/BA rounds.
Longer confirmation uses 64 dispatches, eight submissions and three-second warmup,
with the same inputs and 24 balanced rounds. Timing is outer GPU timestamps per
dispatch; host completion is retained separately. The existing quartile gate
requires q1>=1.02; brackets below are observed quartiles, not confidence intervals.

| Longer native confirmation | Baseline us | Selected us | Paired ratio [q1,q3] |
| --- | ---: | ---: | --- |
| context200 |30.8398|22.0115|1.39555 [1.29975,1.45336]|
| context570, first |56.4648|38.8387|1.48577 [1.41750,1.52827]|
| context570, repeat |55.7749|37.9278|1.49563 [1.44260,1.50567]|
| context2048 |335.042|317.728|1.05247 [1.05001,1.05782]|

All four longer baseline comparisons qualify as faster. The shorter context2048
run remains a tie, ratio1.05254 [1.00975,1.09927]. An unchanged-shader longer
control is a tie, 0.998297 [0.985404,1.02069]. All 65 completed native comparisons
have 24 unique positive timing pairs and balanced arm order, verified from raw logs.

Both model arms use the same frozen binary, strict packed M256 prefill and 32
consecutive M1 forwards; only the GQA SPIR-V differs. All 33 full 200058-element
visible-logit vectors and greedy IDs match byte for byte in every comparison.
There are still 48 fused GQA dispatches, no split GQA launches, 44 parallel NVFP4
Down producers/tails and four Q8 Down owners.

| Full-model decode throughput ratio | Baseline first | Candidate first |
| --- | ---: | ---: |
| QA200 |1.009648|1.021383|
| stress570 |1.029959|1.030830|

Stress570 clears 2% in both observed orders; QA200 has one tie and one qualifying
pair. Do not equate the native 1.49x factor with whole-model throughput.

Expanded colocated tests cover four/eight-row tails, context570 edges, production
KV8 at capacity 640/641, long rings, wrap/rewind, inactive replay, the independent
FP64 oracle and exact old chunk/merge/gate output and scratch. The frozen shader
passes these stronger functional checks. The final candidate passes configure,
full build and all 90 serial CTests: zero failures, one runtime-validation skip,
47.04 seconds. The selected resource budget is 63 live GRFs and 6144 SLM bytes.

Frozen sources, binaries, native ISA, all trial outcomes and raw timing pairs are
in `build/gqa-decode-next/`; see `report.json`, `measurements.json`, `models.json`
and `forge-tree/gqa_decode_native/`. Reproduce with `bash build/gqa-decode-next/run.sh
trial t20 gqa570`, `confirm baseline t20 gqa570`, `confirm t13 t20 gqa570`, and
`model prefill570 ab t20`; also use `gqa200`/`gqa2048`, `qa200` and `ba`.

## Dense M1 Q8 projection — rejected specialization

From frozen `9180c1f`, investigate the next decode hotspot, `dense_proj`, on the
same Arc 140T / ANV stack. The supplied capture attributes 5.880 ms / 7.10% of GPU
time to 64 dense dispatches, including 48 K3072/N2304 attention output projections.
The acceptance requirement is no regression; a speedup is optional. A result
below the 2% significance gate does not establish nonregression. Do not accept
negative streaming or full-model results merely because that gate labels them
a tie. Preserve exact FP32 behavior, zero spills/fills and <=64 live GRFs.
Keep the user's diagram unchanged and create one correctness-checked checkpoint.

Trial `t11` specialized the existing `dense_proj` shader at M1/Q8/K3072/N2304 to
two rows per SIMD16 subgroup. Four subgroups each own two valid rows; the other
four return. Reuse each activation quad across both rows, unroll the three word
extensions, and carry the flat panel address. Preserve each row's original word
1,0,2,3 contraction order, scaled FMA chain, flat packed FP16 scales and subgroup
reduction. Other shapes, formats and batches retain the original code.
Workgroup128 and grid288 were unchanged, with no host selection, descriptor ABI,
submission or barrier change. Live GRFs increased 41->47 for this one
specialization, with SLM0 and zero spills/fills. This trial was withdrawn after
the user clarified that no regression was required. The original shader and
41-GRF budget are restored; the stronger test coverage is retained.

Twenty-two configurations cover scalar/vector payloads, unrolling, address
carry, activation prefetch, two/four-row reuse, interleaved FMAs, workgroup size
and coherent payload qualifiers. Two are rejected before execution by the
64-GRF gate: generic vectorized row pairs require 67 GRFs and four-row reuse 73.
These are resource rejections, not measured numerical mismatches.

The important distinction is the weight working set. Cache-reused native runs
read one 7,520,256-byte Q8 matrix repeatedly. Rotating runs use 16 distinct
matrices, about 120.3 MB, retain every guarded output, and record RAW dependencies
between dispatches. Both arms use identical inputs, weights and serialization.
There is no explicit eviction operation. Timing uses production outer GPU
timestamps per dispatch; host completion is retained separately.

| Tested t11 scope | Baseline us | Candidate us | Paired ratio [q1,q3] |
| --- | ---: | ---: | --- |
| One cached matrix, longer run |60.9708|31.8570|1.90959 [1.87665,1.93971]|
| 16 rotating matrices, longer run |136.579|139.212|0.982758 [0.976866,0.997064]|

The cached case is faster; rotating weights are a tie under the existing gate.
Retain the negative rotating-weight median (~1.7% lower throughput), rather than
claiming proven zero cost. The unchanged rotating control is also a tie,
1.00533 [1.00277,1.01088]. Longer cached runs use 64 dispatches/submission,
eight submissions/arm and three-second excluded warmup. Longer rotating runs
use 16 matrices/dispatches, 16 submissions/arm and three-second warmup. Initial
runs use 16 dispatches, four submissions and one-second warmup. All have 24
balanced AB/BA rounds. Quartiles describe observed variation, not confidence
intervals; FASTER requires q1>=1.02 and SLOWER q3<=1/1.02.

Reject the 64-thread alternative `t17`: although cached speedup is 1.90x, its
rotating ratio is 0.925010 [0.914549,0.968056], clearly slower. A separate packed
M256 full-model profile also shows Block 0 dense time 112.370->119.427 us. Its
LSC reads fall 18,653,184->10,584,064 bytes while L3 reads stay about 7.8 MB and
reported memory reads about 1.88 MB. Thus fewer L1 requests do not establish
less outer-cache traffic or faster execution. Counters do not identify SSBOs
or establish residency, occupancy or bandwidth saturation.

The t11 full-model comparison used the same frozen binary in both arms;
only the dense SPIR-V differs. Strict packed M256 prefill is followed by 32 M1
forwards. All 33 complete 200058-element visible-logit vectors and greedy IDs
are byte-identical in each pair. The graph still has 48 attention output dense
dispatches, 48 fused GQA, 44 parallel MoE Down producers/tails and four Q8 Down
owners. Compiler diagnostics confirm 41 live GRFs in baseline and 47 in candidate.

| Full-model throughput ratio | Baseline first | Candidate first |
| --- | ---: | ---: |
| QA200 |1.000992|1.001329|
| stress570 |0.995635|0.986114|

All four were labeled ties under the 2% gate. Those labels do not establish
nonregression. The negative rotating-weight and stress570 medians fail the
clarified acceptance requirement. Commit `d23ae26` is superseded by restoration
of the original dense shader, traffic accounting and resource limits. There
is no measured full-model speedup; the earlier ~3% estimate failed validation.

After the no-regression clarification, production code is restored to `9180c1f`.
The rebuilt dense SPIR-V is byte-identical to the frozen baseline. The original
41-GRF limit and one-row traffic accounting are restored. Configure, full build
and all 90 serial CTest entries pass after restoration: zero failures, one
runtime-validation skip, 45.81 seconds. Retain the independent correctness,
resource and traffic test coverage without the proposed specialization.

Strengthened colocated tests cover production dimensions, N2305 tails,
K3104 odd block parity, M4 fallback, changed/zero activations, M1 active-count
semantics, exact legacy outputs and an independent FP64 oracle. The traffic
test retains coverage for the original specialization, row tails and typed
fallback. Its restored logical traffic is 35,831,808 read bytes and 9,216 output
bytes. These are algorithmic counts. The trial passed configure, full build
and all 90 serial CTest entries: zero failures, one runtime-validation skip,
46.38 seconds. Hardware work and builds/timing
were serialized with the 4-GiB memory guard and 180-second host limit.

Evidence is `build/dense-decode-next/report.json`, `measurements.json`,
`models.json`, source snapshots and raw logs. All 55 completed native comparisons
have 24 unique positive timing pairs and balanced order. The rejected 64-thread
host/shader implementation is preserved in `rejected-fastpath/`, separate from
the withdrawn shader-only implementation. One ordinary-prefill counter capture
hit the host timeout; the CLI rejects packed decode profiling, so the existing
C++ capture API collected the successful packed profile without a CLI change.
Reproduce with `bash build/dense-decode-next/run.sh confirm baseline t11 dense`,
`bash build/dense-decode-next/stream-confirm.sh t11` under the GPU lease, and
`bash build/dense-decode-next/run.sh model prefill570 ab t11` (also `ba`/`qa200`).
