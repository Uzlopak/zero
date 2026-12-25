# Replace mtmd with a native Qwen-VL projector

Implement Qwen4-35B-A3B still-image projection in `src/qwen-vl/` and run the
vision tower on Zero's Level Zero backend. A clean build must support
`--mmproj mmproj-F16.gguf` without a llama.cpp checkout, headers, libraries,
fixtures, SYCL runtime or environment setup. Keep the existing CLI, server,
web UI and [PNG and JPEG behavior](../../docs/mmproj.md). Use standalone
Wuffs as the only image codec library. Cover all 13 still-image formats
recognized by its default decoder selection, one format at a time.

**Match or beat the current mtmd performance one feature at a time.**
Choose how each feature will run while building it. Compare the alternatives
in its row even if the first implementation already matches mtmd. Verify
correctness, benchmark and tune before advancing. Record which design won
and why. When a later feature makes a wider comparison possible, repeat
the measurement across that boundary before accepting the later feature.
Keep the original mtmd build available throughout the migration.

**Minimize memory traffic and peak live memory from the first implementation.**
Design each operation around the layout its consumer needs. Write the final
layout once, use views for reshapes and reuse storage after its last read.
Require a correctness reason or a measured speed benefit for every retained
copy, conversion, temporary buffer and cached allocation.

## Performance determines when to move on

**Row 10 production integration.** The CLI and HTTP server now use the
[native projector](projector.cpp) for all 13 formats. It shares the
decoder context, caches immutable device rows and transfers each unique image
once into stable decoder storage. Count and template requests skip the tower.
The optional mtmd tools remain available for reference captures. The
[updated pipeline comparison](pipeline.md) reached parity with mtmd on the
newspaper JPEG and pattern PNG after tuning the QKV and MLP assembly.
With resident experts, median fresh JPEG preparation fell from 368.6 to
304.6 ms and the full 40-token request fell from 2,720.8 to 2,654.7 ms.
Keep the [queued cache measurements](projection_cache.md) separate from
[real concurrent HTTP latency](../../docs/mmproj.md#http-mixed-traffic-and-image-cache-measurements),
which still needs a paired measurement with all experts resident.

On Arc 140T a two-slot FP32 server exhausted GPU memory during a mixed-format
sweep when it allocated one queue per layer and width. Grouping the layers
per width preserved all 248,320 captured logits and let both slots complete
the sweep with all experts resident. Reproduce with `--parallel 2 -c 2048`
and [the HTTP checks](../../docs/mmproj.md#verification).

| Row | Functionality to implement | Compare against the same work in mtmd |
|---|---|---|
| 1 | Projector validation, context ownership and weight upload | Compare shared and separate Level Zero contexts. Measure startup, peak memory and delivery of captured rows to the existing decoder. |
| 2a | PNG and JPEG decode | Time from compressed bytes through dimension checks to ready RGB, separately per codec and fixture size |
| 2b | Single-frame GIF decode | Compare with standalone Wuffs on indexed, transparent and interlaced fixtures. Include animation detection. |
| 3 | Grid calculation and bicubic resize | Compare CPU and GPU resize, including direct GPU reads of decoded pixels versus one device copy. Time count-only requests separately. |
| 4 | GPU input and patch embedding | Compare separate and fused resize, normalization and patch preparation. Time through position addition from both compressed input and decoded pixels. Compare fresh recording with replay. |
| 5 | First LayerNorm, QKV and vision RoPE | Compare strided Q/K/V views and writing rotated Q/K directly in attention order. Include all layout costs. |
| 6 | Full vision attention and output projection | Compare scratch per query tile and combining bias and residual with the projection. Check small and large grids separately. |
| 7 | Second LayerNorm and MLP | Compare tiled and full-width intermediates and applying GELU as the up projection writes. Measure the complete block. |
| 8 | All 27 blocks | Compare recording per request with bounded reuse by grid. Measure first use, repeated and changing grids, scratch and retained memory. |
| 9 | Post-norm, merger and embedding handoff | Compare host readback and upload, device copy and direct device consumption. Time last residual through the decoder's first embedding overlay. |
| 10 | Projector, cache and caller integration | Compare host and device row caches on fresh, cached, repeated, queued and evicted images. Check end-to-end image latency, count-only requests and text throughput. |
| 2c | Still WebP decode | Compare with standalone Wuffs on lossy, lossless and transparent fixtures. Measure large images separately. |
| 2d | BMP, TGA, Netpbm, QOI and WBMP | Repeat the decode benchmark and correctness checks for each format before starting the next. |
| 2e | ETC2, Handsum, NIE and ThumbHash | Test each Wuffs-supported representation separately. Verify actual decoded dimensions and pixels, including thumbnail inputs. |

### Repeat for every row

1. **Measure before coding.** Save the reference input, expected output and
   unprofiled timing for the row. Use the same fixtures, hardware, process
   state and timing boundaries for both builds. Keep the last accepted
   native version for comparisons as well. The original mtmd target stays
   fixed so small regressions cannot accumulate unnoticed.
2. **Implement and verify.** Write the failing tests, implement just this
   feature and compare its output bit for bit. For example, each attention
   score combines 72 products. Changing their summation order can change
   the last bits. Investigate the first differing value before tuning.
   Any change to numerics requires explicit agreement.
3. **Benchmark and tune.** Alternate baseline and candidate runs on an idle
   GPU. Include transfers, recording, waits and layout changes required by
   each design. Report sample counts, median and spread for each workload. If the
   candidate is slower, profile separately to locate the cost, change one
   thing, rerun correctness checks and repeat the unprofiled comparison.
   Revert unsuccessful experiments. Retest the largest working portion of
   the pipeline to catch costs moved into adjacent stages.
4. **Decide whether to advance.** Target equal or lower latency and equal
   or higher throughput. Repeat close results in reversed order to separate
   normal variation from a consistent slowdown. Record the baseline,
   variants, percentage changes, peak bytes, correctness and the decision in
   the benchmark log. At equivalent speed choose lower peak memory, then
   fewer bytes moved. Keep a larger workspace only when a repeatable
   end-to-end gain justifies its cost and all experts still fit. If a
   repeatable gap remains after tuning, document
   the best result, remaining cost and experiments tried. Get agreement
   on the trade-off before starting the next feature.

Stage timings guide development. As soon as full inference is available,
confirm retained changes with repeated unprofiled image runs and both
prompt processing (pp) and token generation (tg) in `zero bench`. Repeat
after removing the dependency. Keep the [release checks](#6-release-checks)
and expert residency requirements in force for every inference comparison.

### Account for memory at each step

Before coding a row, list each buffer's shape, layout, owner, first write
and last consumer. For every extra pass, first try writing the required
layout in the producer, reading it directly in the consumer or combining
the operations. Preserve rounding points and reduction order. Check that
fusion avoids spills, redundant work and slower access patterns.

Collect allocation and transfer counts separately from throughput timing.
For each fixture record peak live bytes, peak reserved bytes, bytes retained
after reset, and bytes copied, converted or repacked per request. Count
host, staging and device allocations against the same unified RAM budget.
Count shared backing storage once. Distinguish logical bytes moved from
hardware traffic measured by a profiler. Include temporary overlap during
growth, queued requests and evicted entries still in use.

Use [arena allocations](../ze/arena.hpp) and checked [buffer views](../ze/buffer.hpp)
to reuse ranges with disjoint lifetimes. A range becomes reusable only after
the last GPU reader finishes. Skip clearing storage only where every byte
read is overwritten first, including tile tails. Test with poisoned scratch,
alternating sizes and several requests in flight. Bound pools and caches by
bytes and verify that repeated workloads reach a stable footprint.

## What changes

The local reference is `/home/aras/workspace/llama.cpp/tools/mtmd` at
`191ce2bbe06fb680b0a962145f38b15ccb3e9212`. Its `CMakeLists.txt` builds
many models and links `llama` and `ggml`. Zero uses only image decoding,
Qwen preprocessing, grid discovery and the vision forward pass. Use the
reference to capture behavior during development. Keep all four operations
independent of that checkout in the finished build.

| Boundary | Implementation decision |
|---|---|
| [Projector](../model/projector.hpp) | Keep `prepare(tokens, images, encode)` and the logical prompt layout. Use the [native factory](projector.cpp). Pass the kernel directory and execution context selected in row 1 in place of the redundant language model path. |
| Language model | Read special IDs from Zero's `Tokenizer` and validate against the existing `GgufFile` and `Qwen4Config`. Remove the vocabulary-only llama model, backend initialization and global log callbacks. |
| [Batch planner](projection_batch.hpp) | Plan grids before encoding. Prepare each unique miss once. Let the winning resize and merger paths determine where pixels and FP32 rows live. Preserve prompt order and count every occurrence. |
| [Cache](projection_cache.hpp) | Preserve exact compressed-byte keys, 16 entries, 64 MiB total, LRU eviction and publication only after the whole batch succeeds. Protect live rows until their last consumer finishes. |
| [Prompt](../model/vision.cpp) and [runner](../runner/vision.cpp) | Preserve PLE pad IDs, grid spans, decoder positions, KV addressing and session reuse. Let `VisionPrompt` carry owned host rows or a lifetime-safe device handle during the comparison. |

Keep the current exclusions for DeepStack, other projector families, audio,
video and drafting. Image prompts use the decoder's selected FP32 or NVFP4
KV format throughout prefill and decode. Text-only requests bypass projection.
Loading without `--mmproj` must allocate no encoder resources.

The [Qwen4 model](https://huggingface.co/Qwen/Qwen4-35B-A3B) accepts video
frames. A future video path would need container decoding, frame sampling,
paired temporal patches, timestamps and video prompt handling. The current
projector contains no audio encoder. Keep video and sound outside this
still-image migration.

## 1. Capture correctness and performance baselines

Before removing the adapter, build the existing GPU-enabled targets in a
separate build directory. Use a temporary C++ capture tool linked only in
that build. Record the Zero revision and local changes, model and fixture
hashes, driver, backend, attention path and toolchain. Repeat each capture
to check that the baseline itself is deterministic.

Add a development-only stage benchmark under `src/bench/` before replacing
the first feature. Use one harness with separate mtmd and native builds.
Replay captured inputs so a stage can run before the rest of the native
encoder exists. For isolated GPU stages, start with inputs resident and
time through completion, including submission. For comparisons spanning
CPU and GPU, use the common start and end points in the table. Include all
production copies. Keep diagnostic readbacks outside the timer. If mtmd
fuses operations, compare the smallest equivalent group and tune that group
before advancing. Avoid adding synchronization inside the timed graph.
Keep all timing loops out of CTest.

Capture the complete mtmd baseline now as well. Run
[`vision_prepare_bench`](../bench/vision_prepare.cpp),
[`vision_inference_bench`](../bench/vision_inference.cpp) and
[`zero bench`](../../docs/inference-benchmark.md) with the settings in
[release checks](#6-release-checks). Save raw samples and commands under
`build/`. Compare first use separately from subsequent requests. Use
fresh measurements on this machine as the targets.

The original mtmd adapter accepted only PNG and JPEG. For rows 2b through 2e,
measure the pinned Wuffs decoder directly with equivalent checks
and RGB output. Record the overhead of Zero's wrapper. For downstream
parity, pass the same decoded RGB to the reference tower. Recheck PNG and
JPEG after enabling each format. No additional codec dependencies are
needed for these checks.

- Use the red and blue PNGs in [tests/vision](../../tests/vision), a
  nonuniform rectangular pattern, a transparent PNG and the reference
  `test-1.jpeg`. Include tiny, portrait, half-grid and downscaled inputs.
  Record failures for corrupt headers, truncated bodies and context overflow.
- Save decoded and resized RGB, normalized input, patch order, positions,
  patch features, first-block intermediates, selected later block outputs,
  final rows, prompt IDs and positions, full logits and greedy selections.
  Use the graph callbacks in `models/qwen3vl.cpp` for intermediate values.
  Check that instrumentation leaves the uninstrumented final output intact.
- Keep large captures under `build/`. Store small, versioned test vectors
  and hashes with provenance. The 640 × 488 newspaper JPEG should become
  640 × 480, then 40 × 30 patches and 20 × 15 merged rows. The existing
  [inference benchmark](../bench/vision_inference.cpp) prompt has 338 tokens.
  Pin the JPEG by SHA-256
  `2dff664c0c8aaea18aff8cbe7e868845b775e90cdd7a0bac98df709b131deaa3`.
  Accept it through `ZERO_VISION_JPEG` for opt-in checks so no test needs
  the upstream source tree. Use repository-owned fixtures for routine tests.

For each step below, write the colocated failing `*_test.cpp` cases first,
then implement and refactor. Use C++23, `-fno-exceptions`, checked factories,
`[[nodiscard]] Result<T>` or `Status`, and RAII throughout.

## 2. Load and validate the projector

Add `config.{hpp,cpp}` and `weights.{hpp,cpp}` in this directory. Use
[GgufFile](../format/gguf.hpp) to validate names, types, ranks, dimensions,
offsets and byte counts before allocating GPU storage. Own any metadata
needed after closing the mapping. Upload once using bounded, reusable
staging with `read_into` and `ZeContext::copy`. Consume the GGUF layout
directly where practical. If a weight needs packing, pack once into its
final layout during upload and release the source staging immediately
after the copy completes. Avoid retaining two device layouts.

**Row 1 — decide who owns the context before fixing the factory API.**
Use captured 300-row and 1,024-row FP32 outputs to exercise
[`set_vision`](../runner/vision.cpp) and the existing embedding kernel
before the native tower exists. Compare an isolated projector and host
handoff with one shared `ZeContext` and separate command lists. Measure
startup, synchronization, transfer bytes and time to the first overlay.
Give standalone benchmarks an owning context. For shared operation, prove
that concurrent requests cannot race on the context's immediate copy list
and that all users outlive their submissions. Never pass a raw allocation
between unrelated contexts. Carry the measured choice into the loader and
verify it with real merger outputs in row 9.

The inspected `Qwen4-35B-A3B-GGUF/mmproj-F16.gguf` contains 334 tensors
with 899,263,424 payload bytes. Its SHA-256 is
`3805de49141d2695d7d399ec67766b9f9d9b5f7b00050c1f3e78b3793be77ac6`.
Use these as fixture checks. Validate compatibility by schema at runtime.

| Tensor family | GGUF dimensions in file order |
|---|---|
| `v.patch_embd.weight` and `.weight.1` | Each F16 [16, 16, 3, 1152], one shared F32 bias [1152] |
| `v.position_embd.weight` | F32 [1152, 2304], a 48 × 48 learned grid |
| `v.blk.0` through `v.blk.26` | F32 affine `ln1` and `ln2` [1152]. F16 `attn_qkv` [1152, 3456], `attn_out` [1152, 1152], `ffn_up` [1152, 4304], `ffn_down` [4304, 1152]. Each projection has an F32 output bias. |
| `v.post_ln`, `mm.0`, `mm.2` | F32 affine norm [1152], then F16 [4608, 4608] and [4608, 2048] with F32 biases |

Require `clip`, `mmproj`, a vision encoder, `qwen3vl_merger`, merge size 2,
27 false DeepStack flags, 16 heads, GELU, valid normalization metadata and
output width equal to the decoder's hidden size. Preserve the checks for
`<|vision_start|>`, `<|image_pad|>`, `<|vision_end|>` and the PLE image ID.
The [Qwen4 decoder checks](config.cpp) for 64 rotary dimensions
and sections `[11,11,10,0]` apply only to the language model. Test missing
or duplicate tensors, invalid spans, wrong types, malformed arrays,
incompatible model pairs and partial upload failure. Report the offending
field or tensor.

## 3. Reproduce image preprocessing

Implement `decode.cpp` and `resize.cpp`. Decode files on the host. Choose
resize placement in rows 3 and 4. Use standalone **Wuffs v0.4.0-alpha.13**,
the latest tagged release verified on 2026-12-18. Pin the single C file
[`release/c/wuffs-v0.4.c`](https://raw.githubusercontent.com/google/wuffs/v0.4.0-alpha.13/release/c/wuffs-v0.4.c)
and verify SHA-256
`5b2475dcc2488cace29dc9e62d94b509c2176b8a5e0529387c8c4d369784ad6b`
for both downloads and the offline source override. Include the license.
Build a private codec target and write the memory-only wrapper here.
Enable the image modules in rows 2a–2e and their dependencies, including
LZW and VP8. Use VP8 internally for WebP. Raw video streams stay outside
the image API.

**Baseline and upgrades.** Keep Wuffs `0.4.0-alpha.12+4048.20261020` in
the mtmd reference build only. A local comparison through the stb-compatible
API produced identical RGB bytes with alpha.12 and alpha.13 for the red and
blue PNGs, the pinned newspaper JPEG and the transparency fixture below.
Repeat these checks through Zero's native wrapper. For future releases,
update the tag and checksum together, rerun the enabled codecs' regression
tests and compare unprofiled decode times and peak memory against the
previous pin. Keep the original mtmd parity checks in place.

**Row 2 — decode straight into the first consumer's buffer.** On a cache
miss, give Wuffs a caller-owned pixel buffer in RAM. Pass a view with width,
height, row stride and pixel format to resize. No intermediate BMP file,
BMP header or file round trip is needed. Prefer RGB8 for opaque inputs
when byte-exact. For alpha-bearing inputs request `RGBA_NONPREMUL` and
read RGB in place. Test a PNG with RGB `(200,100,50)` at alpha 0, 128 and
255. Both versions keep all three RGB triples unchanged with non-premultiplied
RGBA. A direct RGB request to either version returned `(0,0,0)` and `(100,50,25)`
for the first two pixels. Verify grayscale, progressive JPEG and EXIF
orientation against the bytes received by the decoder.

Keep pixels packed through resize. Convert to normalized values as the GPU
loads a patch, preserving the reference rounding. A tightly packed 1920 ×
1080 image takes 5.93 MiB in RGB8 or 7.91 MiB in RGBA8. A separate
full-resolution FP32 RGB buffer would add 23.73 MiB.

Use one format table for Wuffs identifiers, file detection, MIME types,
accepted variants and fixtures. Follow the [Wuffs decoder selection](https://github.com/google/wuffs/blob/v0.4.0-alpha.13/release/c/wuffs-v0.4.c)
and verify each format against the pinned source. A filename or MIME type
can guide selection when signatures are ambiguous. Require successful
header and pixel validation. The [cache](projection_cache.hpp) and
[prompt identity](../model/vision.hpp) use compressed bytes alone. Ensure
identical bytes always select the same interpretation. Reject unresolved
ambiguity and check label restrictions before a cache hit can bypass them.
Test conflicting labels in both orders on cold, warm and count-only requests,
plus malformed headers and truncated input for every format.

Use the [Wuffs frame API](https://github.com/google/wuffs/blob/v0.4.0-alpha.13/doc/std/image-decoders.md)
to check frame counts. Validate the canvas size and scratch requirements before
allocation. Handle GIF frame offsets on an initialized canvas. Reject
animated WebP and GIFs with a second frame explicitly, including on count
requests. Test truncated files, transparency and animated inputs. Feed the
same logical RGB channels into resize for every format. For
thumbnail formats, document that the model sees the reconstructed preview.

1. Keep the one-to-eight image limit and 16 MiB per file. Check signatures,
   positive dimensions, at most 32 million pixels and aspect ratio at most
   200 to 1 with overflow-safe arithmetic before full decode. Recheck decoded
   dimensions. Reject invalid data even on count-only misses. Keep HTTP body
   limits and data URL parsing in the server.
2. Follow `mtmd-image.cpp`'s **still-image** path through
   `mtmd_image_preprocessor_dyn_size` and `calc_size_preserved_ratio`.
   Round each axis to the nearest 32 pixels with ties to even and a one-cell
   minimum. Compare the rounded area against the pixel limits. For this file
   the minimum is 8 merged rows and the maximum target is
   `min(context, 1024)`, each worth 32 × 32 pixels. Recompute from the
   original aspect ratio using the reference float operations, flooring
   on shrink and ceiling on growth. Check the actual grid against context.
   Test 80 × 128 and 112 × 128 inputs (widths round to 64 and 128),
   both orientations at 200:1 and just beyond it, and areas on either
   side of both limits.
3. Match the no-padding bicubic filter with coefficient −0.5, widened
   downsampling support, normalized 22-bit fixed-point weights and rounded,
   clamped byte output after each horizontal and vertical pass. Normalize
   each channel as `(byte / 255.0f - mean) / std` on GPU before patch
   projection. This file uses 0.5 for all means and standard deviations.

**Row 3 — choose resize placement and input memory together.** On Arc
140T, CPU and GPU share physical RAM, but allocation type affects access
speed. Compare CPU resize followed by a compact upload with GPU resize
reading Wuffs output directly from GPU-accessible `ZeMemory::host` or
after one `ZeContext::copy` to `ZeMemory::device`. Never let Wuffs write
to a device-only pointer. Keep the input alive through the copy or final
direct read. Keep later activations in device memory.

Start with identical compressed bytes and time through device-ready
resized pixels, then through patch embedding in row 4. Include decoding,
coefficient preparation, transfers and synchronization. Compare a bounded
band of horizontal results with a full intermediate, preserving all filter
taps. Include tiny images, the newspaper,
large downscales and asymmetric grids. Check exact bytes at both passes
and rounding boundaries. For `encode=false`, validate
the file and calculate the grid without uploading pixels, running the
tower or populating the row cache. Test malformed count-only misses.

## 4. Tune the encoder one operation group at a time

Follow rows 4–9 in order. Benchmark QKV and RoPE before implementing
attention, then benchmark attention before implementing the MLP. Verify and
time the complete first block before extending execution to all 27 blocks.

Use the measured GPU path from decoded pixels through row 4 as the baseline
for the optional [Intel NPU experiment](../../docs/npu.md). Include the cost
of making patch rows available to GPU attention. This experiment can run
independently of the mtmd removal.

Add `encoder`, `patch`, `block` and `merger` host modules here. Put new
`vl_*` kernels in `shaders/qwen-vl/`. Define the host and shader layouts
together before writing kernels. Let `W,H` be the merged grid, `R=W*H` and
`P=4*R`. Use contiguous feature channels, patch rows `[P,1152]`, combined
QKV `[P,3,16,72]` and output `[R,2048]`. Specify strides in elements and
check each conversion to byte offsets.

1. **Patch input.** Apply both stride-16 convolutions to the same still
   image. Add their outputs, group patches in `tile_y, tile_x, dy, dx`
   order, then add the shared bias and learned positions. Interpolate the
   48 × 48 table bilinearly with aligned corners on the unmerged grid and
   reorder it identically. Test corners and all four neighbors of a tile.
   **In row 4**, compare the row 3 paths with a GPU variant that combines
   the final resize pass, normalization and patch packing. Preserve both
   byte-rounding points, including clamping before normalization. Compare
   decoded RGB through completed patch rows so fusion gets credit for any
   intermediate buffer it eliminates. Try loading patches directly without
   a full normalized image or expanded patch matrix. Write patches in
   merge order and add interpolated positions as the output is written.
   Keep both convolution sums distinct until their prescribed addition.
2. **First block.** Apply affine LayerNorm with epsilon `1e-6`, biased QKV,
   and vision RoPE to Q and K using `(y,x,y,x)`, four sections of 18 and
   base 10000. The reference passes `n_dims=36` in vision mode. All 72
   channels rotate in pairs `(i,i+36)` for `0 <= i < 36`. Pairs 0–17 use
   y and 18–35 use x, restarting the frequency index at zero for x. Test
   pairs 0, 17, 18 and 35 at unequal, nonzero coordinates against captured
   Q and K. Verify V is unchanged. Use full, noncausal attention over
   patches of one image, scaled by `1/sqrt(72)`. Apply the output projection,
   bias and residual,
   then the second LayerNorm, up projection, tanh GELU, down projection and
   residual. Include both MLP biases. Compare every stage against the
   baseline before repeating the block. Check operand conversions, reduction
   order and rounding at the first differing element. In rows 5–7, let
   attention read QKV by offset and stride, apply rotary updates in place
   where safe and write attention output in projection order. Reuse QKV
   storage for the MLP after its last read. Fuse bias, activation and
   residual writes where exact. Keep the residual live until consumed.
3. **Full encoder.** Run all 27 blocks sequentially with reusable scratch.
   Apply `v.post_ln` per patch. View four adjacent patch rows as 4608
   channels without copying, then run `mm.0`, GELU and `mm.2` including
   biases. Validate row count, width and finiteness before publishing rows.

**Command reuse starts with the first GPU stage.** Compare recording each
request with replay as soon as GPU resize or patch embedding runs. Extend
that comparison through each block and the full tower in rows 5–8. Key
recordings by the dimensions and configuration they capture, including
source dimensions for resize and both grid axes for position-dependent
work. Invalidate commands before replacing bound allocations. Test fresh
image bytes on the same grid, alternating grids, transposed grids with
equal area, buffer growth and eviction. Separate recording time from
replay, track retained bytes and bound the cache. Share stable scratch
across serialized recordings so a new grid does not retain another full
workspace. A projected-row cache hit skips the tower and cannot demonstrate
command reuse.

**Row 9 — decide how the decoder consumes rows.** Use the actual merger
and [embedding kernel](../../studio/vision_embed/vision_embed.cl). Compare
the current host round trip with copying into a stable device buffer and
reading the producer's device rows directly. Use a shared context for both
device paths. Have `mm.2` write directly into the destination owned by
the request or cache. Check finiteness on GPU and return a status flag. Include
queue dependencies, row reordering and any graph re-recording in latency.
Verify FP32 rows by diagnostic readback and compare overlaid residuals,
logits and selected IDs. Recheck the choice on the full image request.

Use independent CPU references for model operations in tests only. Test real dispatches
through production recording, submission and readback. Include non-square
images, tile tails, head width 72, FFN width 4304, extreme softmax inputs,
and large-to-small buffer reuse. Keep the decoder's three-axis rotary
kernels separate from the vision tower's rotary calculation.

**Memory and execution.** Keep weights and scratch in `ZeMemory::device`.
Process one unique miss at a time and release its pixels before decoding
the next where the planner permits. At 4096 patches a full FP32 score
array for 16 heads costs 1 GiB. Never allocate this array in production.
Tile queries while retaining the complete key range and matching the
baseline reduction order. Reuse scratch across layers, check peak bytes
before allocation and invalidate recorded commands before moving buffers.
Measure weight, scratch, upload and cache peaks separately. Preserve the
documented `--fit` limitation until those costs are included in its estimate.

Register kernels with `zero_ze_kernel`. Bootstrap each new `.cl` once,
then maintain the Xe assembly as source. Follow [AGENTS.md](../../AGENTS.md)
for assembly checks, SIMD8 execution, per-kernel logical subgroup selection,
register use and zero spills/fills.

## 5. Switch callers and remove the dependency

Complete row 10 with both builds available. Run the release checks against
the original baseline before deleting the adapter. Repeat them on the
standalone build to catch changes in startup, linking or kernel loading.

**Row 10 — choose cache placement during integration.** Compare the host
LRU and device-resident FP32 rows under the same byte and entry limits.
Include fresh misses, hits, mixed batches, repeated images, eviction and
concurrent slots. Measure the combined cost of preparation, handoff and
prefill. Record transfers and peak memory including in-flight references.
[HTTP preparation](../serve/api.cpp) precedes slot assignment, so a queued
prompt must survive another encode and cache eviction. On cancellation or
failure, release queued ownership and retain submitted buffers through GPU
completion. Test slot reset, follow-up reuse and shutdown with work
outstanding. Keep command invalidation and cache ownership consistent
with the winning handoff.

For repeated images, compare an ordered list of row ranges referencing
one immutable allocation per unique image with the current contiguous
prompt copy. Preserve the one-based logical row sequence, token IDs and
positions. At 1,024 rows, each extra FP32 copy costs 8 MiB. Share immutable
compressed bytes across request identity and cache keys where possible.
Bound live allocations independently of the LRU limit so queued readers
cannot keep an unlimited number of evicted buffers alive. Charge compressed
keys and row storage together against the 64 MiB cache budget. Extend the
[batch tests](projection_batch_test.cpp) with a cached hit and two
misses. Inject NaN or infinity into the last miss. Verify no overlay or
publication occurs, the hit survives and a retry recomputes both misses.

- Retain [inline image parsing](../serve/image.cpp) and the shared format
  table. Recheck all [documented MIME types](../../docs/mmproj.md#supported-still-images)
  and test the CLI and HTTP paths per format. Let the browser send
  the original bytes even when it cannot preview a format. Test animated
  GIF and WebP through upload, saved chat reload and send with image size
  capping enabled. Check [WebP conversion](../../web-ui/apps/chat/src/lib/utils/convert-files-to-extra.ts)
  and [canvas resizing](../../web-ui/apps/chat/src/lib/utils/cap-img-size.ts)
  so a preview cannot replace the original animation with a still frame.
  Check existing JPEG orientation handling separately to catch double rotation.
- Connect the native factory to the CLI, server, `vision_check`,
  `vision_quality_test`, `vision_prepare_bench` and `vision_inference_bench`.
  Pass the same kernel path as the decoder, using `ze_kernel_directory()`
  where there is no explicit path. Protect mutable scratch and cache
  publication. A failed batch must publish no partial results.
- Update the preparation benchmark and quality tests to check row count,
  order and contents for the chosen storage. Keep host materialization for
  test comparisons outside production timings.
- Replace the two mtmd linker wrappers in [vision_calls.cpp](../runner/vision_calls.cpp)
  with test counters at native decode and encode entry points. Retain the
  independent `zeModuleCreate` reuse check. Verify count-only ABA decodes
  twice and encodes zero times, cold ABA does each twice, warm BAB does
  neither, and eviction recomputes only the missing image.
- In [CMakeLists.txt](../../CMakeLists.txt), link the new sources to
  `qwen4_ze` through a private target using `zero_ze` and the codec. Remove
  `ZERO_LLAMA_CPP_DIR`, `ZERO_MTMD`, the unsupported stub, include paths,
  library searches and links for `mtmd`, `llama`, `ggml` and `ggml-base`.
  Keep the opt-in targets available, including kernel dependencies for
  `vision_prepare_bench`. Update [check.sh](../../tests/vision/check.sh)
  to use the independent JPEG fixture.
- Update `scripts/build.sh`, `scripts/build_test.sh`, CLI help, README,
  server instructions, the feature comparison and [mmproj.md](../../docs/mmproj.md).
  Retain historical measurements with their backend labels. Remove the
  temporary capture tool and adapter from the final build and source tree.

## 6. Release checks

Run the fast gates from the repository root after implementation changes.

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

In a fresh build directory with no llama.cpp checkout or oneAPI setup,
build `zero` alone, then the test and benchmark targets. Inspect verbose
link commands, runtime dependencies and search paths for leftover references.
Exercise both a text-only invocation and a real image request.

| Gate | Required evidence |
|---|---|
| Exactness | Compare saved RGB, grids, positions, FP32 row bits, full logits and token IDs across backends. Report the first differing stage and index. Matching answer text alone is insufficient. |
| Memory | Show buffer lifetimes and peak, reserved, retained and transferred bytes for single, duplicate, maximum-size and concurrent requests. Explain each remaining full-tensor copy or transformation. Verify bounded growth after cache churn, cancellation and reset. |
| Integration | Run `vision_check` and `check_vision_quality` with the model, PLE, projector and pinned JPEG. Cover OCR, color order, duplicate images, eviction, reset, prompt tails, graph reuse and slot isolation. Exercise CLI, HTTP generation, count and template routes, malformed requests and text on the same server. |
| Performance | Compare repeated, interleaved, unprofiled baseline and candidate runs with identical settings. Use [zero bench](../../docs/inference-benchmark.md) for both pp and tg, `vision_inference_bench` for fresh image requests and `vision_prepare_bench` for cache behavior. Separate first use, preparation, upload, prefill, generation and total time. Collect traces separately. |

For inference timing, keep all experts resident before sampling. Set
`--expert-cache-max-slots 0` and verify benchmark JSON reports
`runtime.max_expert_cache_slots_per_layer == 0`,
`runtime.expert_cache_file == null` and `runtime.profiling == false`.
Keep the image harness's loaded-expert and zero-read checks. Reset the
sequence and vary JPEG comment bytes for fresh misses. Keep streamed
correctness cases out of timing. If memory is insufficient, report the
shortfall. Investigate regressions before switching and retain the prior
revision and captures for rollback.
