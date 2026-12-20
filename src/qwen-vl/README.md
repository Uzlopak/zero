# Standalone Qwen-VL checks

The CLI and HTTP server use the [native projector](projector.cpp).
See [image input](../../docs/mmproj.md) for usage and the [implementation
plan](PLAN.md) for performance criteria. The GPU tests require an Intel GPU.

From the repository root, use the normal build environment and run

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_VL_TESTS=ON
cmake --build build --parallel 4 --target qwen_vl_config_test qwen_vl_image_format_test \
  qwen_vl_decode_test qwen_vl_grid_test qwen_vl_weights_test vision_decode_bench \
  qwen_vl_extra_formats_test qwen_vl_extra_format_thumbhash_wuffs_test serve_image_test \
  qwen_vl_count_test qwen_vl_placement_test qwen_vl_resize_test qwen_vl_resize_gpu_test \
  qwen_vl_preprocess_test qwen_vl_patch_input_test qwen_vl_capture_patch_test \
  qwen_vl_packed_projection_test qwen_vl_mlp_fused_test qwen_vl_tower_gpu_test \
  qwen_vl_resize_patch_test qwen_vl_patch_conv_test qwen_vl_patch_conv_post_test \
  qwen_vl_patch_bias_test qwen_vl_patch_position_test qwen_vl_patch_pipeline_test \
  vision_stage_resize vision_capture_resize vision_stage_patch_input vision_stage_patch_chain
ctest --test-dir build -R '^(qwen_vl_|serve_image$)' --output-on-failure
# Optional real-weight checks using the row 7 and 8 capture directories
build/qwen_vl_mlp_fused_test build/ze "$MMPROJ" build/qwen-vl/row7/newspaper-1 20 15 build/qwen-vl/row7/newspaper-2
build/qwen_vl_tower_gpu_test build/ze "$MMPROJ" "$MODEL" build/qwen-vl/row8
# Optional check against a real projector and its language model
build/qwen_vl_config_test "$MMPROJ" "$MODEL"
# Optional validate the projector against the actual decoder and tokenizer
build/qwen_vl_weights_test "$MMPROJ" --cpu "$MODEL"
# Optional complete projector upload, injected read failure, and exact device readback
build/qwen_vl_weights_test "$MMPROJ" --gpu
# Optional pinned 640×488 newspaper JPEG comparison
build/qwen_vl_decode_test tests/vision "$NEWSPAPER_JPEG"
```

[CMake](../../cmake/Wuffs.cmake) downloads the Wuffs v0.4.0-alpha.13
single-file C release into the build tree and verifies its SHA-256.
For an offline build, add `-DZERO_WUFFS_DIR=/path/to/directory` pointing
to the directory containing the same `wuffs-v0.4.c`. Both paths use
the same checksum. See the [Wuffs license](../../licenses/Wuffs-MIT.txt).

[Projector validation](config.cpp) checks the GGUF metadata, all 334
tensor names, shapes, types and spans, and compatibility with the decoder
and tokenizer. The returned configuration owns its values.

[Weight loading](weights.cpp) validates the projector before allocating GPU
storage and uploads file-order tensor data into device arena views through one
bounded reusable host staging buffer. It borrows the decoder's `ZeContext`.
The projector and device leases keep the context alive. Synchronous copies
and fills share a lock on the immediate command list.

[Image inspection](image_format.cpp) reads the compressed bytes in place.
It checks the Wuffs header, supplied MIME type and recognized filename
extension. Inputs are limited to 16 MiB, 32 million pixels and a 200:1
aspect ratio. The tests cover BMP, ETC2, GIF, Handsum, JPEG, NIE, Netpbm,
PNG, QOI, TGA, ThumbHash, WBMP and WebP.

[Standalone pixel decoding](decode.cpp) covers all 13 formats above.
It writes packed RGB or straight RGBA to caller-owned RAM. A returned
view is valid until the workspace changes. A header alone cannot validate
the payload or frame count. Use the same full decode on count-only misses
and reject additional frames before using the [grid](grid.cpp). Each
merged grid cell consumes one image pad. The existing prompt builder
checks the total length including surrounding text and control tokens.

The [single-frame GIF](../../tests/vision/single-frame.gif) and
[two-frame GIF](../../tests/vision/two-frame.gif) are original GIF89a
fixtures. Both start with a 2×1 canvas containing red and blue pixels.
They are byte-identical up to the single-frame trailer. After 500 ms,
the second file updates just the right pixel to red. Neither has a loop
extension. Use this pair to check that both token counting and decoding
accept the still and reject the animation even when it plays only once.

## Standalone codec checks

Rows 2c–2e are available in [image-enabled builds](../../docs/mmproj.md#supported-still-images)
without the validation option. The CLI and HTTP parser verify labels before
cache lookup. On a miss, the native path decodes all pixels and checks for
extra frames. Count-only calls use the native grid without running resize.
For generation, Wuffs writes directly into reusable host-accessible memory.
The [preprocessor](preprocess.cpp) chooses the resize path and can write
packed patch inputs directly. The same pipeline handles PNG and JPEG.

The [fixture inventory](../../tests/vision/extra-formats/SOURCES.md)
describes the inputs. Netpbm P5/P6 goes directly to packed RGB. For QOI,
a three-channel header can still precede RGBA operations. The decoder
adjusts the 14-byte header in local storage and reads the remaining bytes
from the original input to preserve alpha.

Build the paired benchmark programs separately from CTest. The reference
programs call the pinned Wuffs frame API directly. The script compares
the output bytes after each pair with both fresh and reused workspaces.
Pass optional large lossy and lossless-alpha WebP paths after the output directory.

```bash
cmake --build build --parallel 4 --target vision_stage_webp vision_stage_webp_reference \
  vision_stage_extra_formats vision_stage_extra_formats_reference
scripts/bench_qwen_vl_codecs.sh build build/codec-checks
```

All 33 extra-format inputs and six WebP inputs matched the direct Wuffs
path with both fresh and reused workspaces. The nine
ThumbHash previews use the dimensions reconstructed by Wuffs. The optional
`qwen_vl_thumbhash_js_reference` target compares against the original
JavaScript previews. It exits with status 1 because 1–9 components per
preview differ. CTest checks exact agreement with the pinned Wuffs decoder.

The [GPU check](../runner/vision_codecs_test.cpp) projects each fixture and
an independently packed P6 control with a separate cache key. It checks all
FP32 row bits, positions, tokens and count-only plans. The CLI and HTTP
checks below require separate runs so the model only occupies RAM once.
The HTTP checks use a local server with all experts resident. Use two slots
for concurrent image requests and follow-up cache checks.

```bash
cmake --build build --parallel 4 --target vision_codecs_test vision_inference_bench
build/vision_codecs_test "$MODEL" "$MMPROJ"
ZERO_MODEL="$MODEL" ZERO_PLE="$PLE" ZERO_MMPROJ="$MMPROJ" tests/vision/check_codec_cli.sh
# With the server running
ZERO_URL=http://127.0.0.1:8080 JPEG="$NEWSPAPER_JPEG" tests/vision/check_codecs.sh
ZERO_URL=http://127.0.0.1:8080 tests/vision/check_native_http.sh
# Browser tests, including the JPEG orientation controls
(cd web-ui/apps/chat && VITE_PUBLIC_ZERO=true npm run test:client -- --run --browser.headless \
  tests/client/zero-still-images.svelte.test.ts tests/client/cap-img-size.svelte.test.ts)
```

### Codec measurements on the Core Ultra 7 265H

Numbers are microseconds, using the median of five alternating wave
medians on CPU 3. Each wave used 201 samples for the small inputs,
15 for 640×480 images and three for large WebP files. The ranges in
the last column are the lowest and highest native wave medians with
workspace reuse. The benchmark excludes file I/O and GPU work.

| Input | Fresh Wuffs / native | Reused Wuffs / native | Reused native range |
|---|---:|---:|---:|
| WebP 2×1 lossless | 40.42 / 0.27 | 40.14 / 0.26 | 0.25–0.27 |
| WebP 2×1 lossy | 43.61 / 2.57 | 44.71 / 2.55 | 2.52–2.84 |
| WebP 3840×2160 lossy | 151003 / 150503 | 145887 / 145411 | 145257–147147 |
| WebP 1280×800 lossless alpha | 3637 / 3706 | 1863 / 1721 | 1688–1759 |
| BMP 640×480 | 49.66 / 52.11 | 51.02 / 51.39 | 51.04–52.79 |
| TGA 640×480 | 54.62 / 54.94 | 52.79 / 53.20 | 52.52–55.67 |
| PPM 640×480 | 17.05 / 17.21 | 16.01 / 17.59 | 17.07–18.60 |
| QOI 640×480 | 939.53 / 622.82 | 943.15 / 940.05 | 522.90–947.75 |
| WBMP 640×480 | 701.27 / 699.76 | 700.60 / 703.54 | 699.19–716.79 |
| PKM 640×480 | 416.69 / 415.60 | 415.98 / 415.62 | 407.74–696.88 |
| Handsum bricks color c3q4 | 1.86 / 1.92 | 1.86 / 1.89 | 1.85–2.22 |
| NIE 640×480 n4 | 27.78 / 28.09 | 28.35 / 28.08 | 27.21–28.55 |
| ThumbHash 32×23 | 13.95 / 13.99 | 13.93 / 13.96 | 13.94–14.10 |

Wuffs' initialization flag lets the decoder skip clearing internal buffers
that it overwrites. This matters for small WebP inputs because the decoder
object alone occupies 3,239,264 bytes. The fast and standard initializers
returned identical acceptance and pixels on 3,280 single-bit mutations.
Large WebP performance was similar. Small BMP, TGA and QOI samples have
roughly 15–36 ns of extra wrapper work. PPM avoids the fourth channel,
saving 307,200 bytes at 640×480. QOI and PKM timing varied substantially.
A reversed-order check with 101 samples per wave gave 16.31 / 16.37 µs
for reused PPM, 51.27 / 51.69 for BMP and 52.51 / 52.55 for TGA.

The CLI generated with two mixed-format batches and the formerly failing
4K WebP. The server passed cold and warm generation and token counting
for 17 inputs, including PNG and JPEG controls. It rejected conflicting
labels before and after each valid request, truncated inputs and animations.
All 16 GPU row comparisons against the P6 controls matched bit for bit.

With the same 2×1 lossless WebP and a 40-token reply, the median of six
fresh requests after first use was 2,181 ms (2,082–2,282) with standard
initialization and 2,129 ms (2,068–2,184) with the buffer clear skipped.
Both produced identical token IDs across repetitions. The timings overlap,
so the isolated decode gain does not establish a model-level speedup.

For the text control, `zero bench -p 128 -n 16 --seed 42 --expert-cache-max-slots 0 -o json`
ran four repetitions per build, then eight in reversed order. All runs
reported zero expert slots, no cache file and profiling disabled.
Mean prefill speed went from 391 to 362 tokens/s in the first pair and
391 to 398 in the reversed pair. Mean generation went from 22.79 to 22.58
and from 23.20 to 23.23 tokens/s respectively. The initial prefill drop
did not repeat. These are checks on the existing tower and text runtime.

## Decode and grid benchmark

```bash
build/vision_decode_bench --repetitions 30 --context 1024 \
  tests/vision/red.png "$NEWSPAPER_JPEG" tests/vision/single-frame.gif tests/vision/still-lossless.webp
```

The [benchmark](../bench/vision_decode.cpp) reads the compressed file
once and measures fresh and reused workspaces separately. It also times
grid calculation in batches of 256 calls. Buffer growth and retained
capacity cover caller-owned pixel and scratch vectors. They exclude
the compressed input, codec-internal storage and transient allocations.
These CPU timings do not measure end-to-end inference.

### First CPU results

On the Core Ultra 7 265H, a local comparison pinned both builds to CPU 3
with GCC 15.2, `-O3 -march=native -ffp-contract=off`. The reference was
the Wuffs alpha.12 RGB helper from llama.cpp revision
`191ce2bbe06fb680b0a962145f38b15ccb3e9212`. It allocates its result for
each call. The native alpha.13 path reused its workspace. Both started
from the same resident bytes and ended when RGB was readable. Check all
RGB bytes outside the timer, alternating order for 31 pairs per wave.
The table gives the median of five wave medians after discarding wave zero.

| Input | Reference µs | Native µs |
| --- | ---: | ---: |
| 128×128 red PNG | 17.78 | 13.79 |
| 128×128 blue PNG | 17.89 | 14.06 |
| 3×1 alpha PNG | 2.000 | 2.052 |
| 640×488 newspaper JPEG | 834.40 | 728.44 |
| 2×1 still GIF | 0.711 | 0.744 |

The color JPEG took 1,478.47 µs with direct RGB8. Four-byte output
enabled Wuffs' vectorized color conversion and kept the RGB bytes exact.
It cost 312,320 extra bytes for this image, with 1,725,440 bytes total
for pixels and scratch. Keep the four-byte stride through the next resize
comparison. Grayscale JPEGs still use RGB8. None of the seven tested
inputs grew either caller buffer over 101 repeated decodes after setup.

The tiny alpha PNG and GIF are still slightly slower. The two 2×1 WebP
fixtures took 38.14 µs lossless and 40.40 µs lossy in the native-only
benchmark. The original mtmd Wuffs build excludes WebP. See the later
[extended WebP checks](#extended-lossless-webp) for the updated decoder.

## Row 1 status

On the local Arc 140T, the optional upload test read back all 899,263,424
bytes of the pinned projector bit for bit across its 334 tensors. It also
injected a read failure after an uploaded chunk and successfully retried.
Staging was capped at 3 MiB. The validated plan also passed with the real
decoder GGUF and tokenizer. These measurements predate integration.

The captured newspaper and generated 1024×1024 pattern produced 300 and
1,024 rows respectively. Reopening mtmd produced identical row bits, token
IDs and positions; three resets of the existing decoder produced identical
full logits and selected IDs for each capture with all experts resident.
The captured rows and raw timings are under `build/qwen-vl/`.

The standalone embedding-dispatch experiment compared host upload, an isolated
context with host readback and upload, and a device copy in one shared context.
The shared copy had the lowest median for both row counts. This experiment
omits the production `set_vision` validation and position upload, does not
establish concurrency safety, and is not an end-to-end comparison. One
reversed-order run overlapped a CPU build. A context ownership decision and
performance acceptance remain open.

Completing that decision requires a lifetime-safe way for `Qwen4Ze` to accept
captured device rows in the same context, verify context compatibility, and
serialize accesses to the context's immediate copy list. The current
`set_vision` accepts host rows and its context is private. Compare the new path
through the first production overlay and full decoder, including synchronization,
recording, positions, peak and retained bytes. Do not pass an allocation between
unrelated contexts. Repeat startup and handoff timings on an idle system before
choosing the context model.

A local startup experiment used six fresh-process pairs in alternating order,
with the projector file warmed in the OS cache before each process. The mtmd
projector took a median 423.861 ms (range 412.417–684.491 ms); native context
creation, validation and upload took 214.951 ms (213.887–224.519 ms). The
native median was 49.3% lower for these boundaries. It reserved 939,524,096
bytes of device arena storage for 899,263,424 bytes of tensor payload, and used
3,145,728 bytes of temporary staging; these two allocations peaked together.
The raw samples and process logs are in `build/qwen-vl/startup-comparison/`.
The mtmd boundary includes vocabulary and encoder setup that the native loader
has not implemented, and mtmd allocation peaks were not measured. Neither
result covers image encoding or decoder handoff, so this is not a row 1
performance acceptance or a context ownership decision.

The first full-decoder ownership test found that this machine's Level Zero
driver reports a foreign context's device allocation as queryable from the
decoder context. Allocation-property and address-range queries alone therefore
do not establish ownership. The experimental handoff must also check allocation
context identity recorded by `ZeBuffer`, including its non-owning views. The
first test rejected the current implementation on this case; no shared-context
result has been accepted yet.

A subsequent full-decoder test uses explicit `ZeBuffer` allocation-context
identity as well as Level Zero allocation and range checks. It rejected a
foreign context, foreign allocations and views, host memory, short buffers and
invalid image positions. A nonzero-offset device view was destroyed after the
synchronous handoff; prefill then matched the host handoff and saved full logits
bit for bit for both captured sizes. These tests use one serialized model turn;
they do not establish safety for concurrent use of the immediate copy list.

Two full-decoder timing runs per size alternated host upload and the shared
context's device copy. Excluding the first pair of each run, each result has
10 samples. Median host/device handoff times were 3.196/1.637 ms for 300 rows
and 4.160/1.834 ms for 1,024 rows. Median handoff-plus-prefill times were
621.777/632.529 ms and 1,849.8/1,876.49 ms respectively; observed ranges
were 603–644/622–669 ms and 1,766–2,082/1,765–2,184 ms. The ranges overlap
and the device path was slower by median over the complete measured interval,
so the performance gate remains open. See `build/qwen-vl/handoff-*.csv`.
The first run overlapped some CPU activity; the repeat reversed image-size
order after coordinating an idle timing window.

Both modes copied the full FP32 row payload and a 32,768-byte position map to
runner-owned device storage. The captured device source stayed resident for
both modes in the benchmark, adding 2,457,600 or 8,388,608 bytes beyond the
runner destination. Its initial host-to-device upload happened before timing,
representing rows already produced on the GPU; the benchmark does not include
the native vision tower or establish actual merger-output costs. Full decoder
peak/reserved memory and production concurrency remain unmeasured. Profile
and investigate the full-interval difference before choosing a context model.

Two further unprofiled runs per size, with image-size order reversed, brought
the total to 20 warm samples per variant. Host/device medians were 2.989/1.659
ms for the 300-row handoff and 3.966/1.709 ms for the 1,024-row handoff. The
corresponding handoff-plus-prefill medians were 626.933/632.837 ms and
1,791.81/1,822.62 ms. Per-pair device-minus-host differences ranged from
−14.94 to +79.13 ms (median +10.85 ms) and −92.64 to +196.87 ms (median
+8.63 ms). A separate profile showed changes across many decoder kernels and
even favored the device path for the 1,024-row profile; it did not identify a
handoff-specific cause. These profiled times are diagnostic only. The unprofiled
full-interval gap remains unresolved, so no performance decision has been made.

A further idle repeat balanced host-first and device-first execution and reversed
image-size order. Across 12 warm pairs per size, host/device handoff medians
were 2.663/1.678 ms for 300 rows and 4.307/1.515 ms for 1,024 rows. The
handoff-plus-prefill medians were 698.780/658.663 ms and 1,832.23/1,793.38 ms.
Paired device-minus-host differences ranged from −100.66 to +29.62 ms (median
−7.45 ms) and −260.02 to +159.59 ms (median −10.71 ms), respectively. These
full-interval differences reverse the earlier medians and remain much noisier
than the handoff itself. All full logits and selected IDs still matched the
saved baseline. See `build/qwen-vl/handoff-*-balanced-*.csv`.

The measurements favor a device copy when rows already exist in the decoder's
context, and show no repeatable complete-prefill slowdown across the measured
runs. This supports evaluating a shared context for a serialized turn, but is
not evidence that concurrent projector and decoder operations are safe. The
final choice still needs actual merger outputs in row 9, an ownership-safe
production interface, and concurrency and full-inference checks.

A separate PNG/JPEG decode comparison used the same compressed bytes and
header dimension limits for the mtmd Wuffs alpha.12 helper and the native
alpha.13 wrapper. Five alternating waves of 31 samples per fixture ran pinned
to CPU 3; the values below are medians of the five wave medians, in µs. Every
fixture's logical RGB bytes matched exactly outside the timers.

| Fixture | Reference | Native |
| --- | ---: | ---: |
| 128×128 red PNG | 18.945 | 14.819 |
| 128×128 blue PNG | 18.601 | 14.357 |
| 3×1 alpha PNG | 2.517 | 2.149 |
| 2×1 RGB pattern PNG | 2.488 | 2.245 |
| grayscale JPEG | 0.613 | 0.492 |
| progressive JPEG with EXIF | 1.268 | 1.086 |
| 640×488 newspaper JPEG | 846.227 | 737.362 |
| 1024×1024 pattern PNG | 2,259.24 | 1,887.91 |

The native path reused its workspace and retains RGB in place within either
three- or four-byte pixels; the reference helper allocates and compacts to
packed RGB. The diagnostic therefore compares readiness for a strided RGB
consumer, and must be repeated through resize when that consumer exists. The
reference helper's internal peak and reserved memory, fresh-workspace variants,
large and asymmetric JPEGs, and full corrupt-input parity remain open. The
reference helper and decoder source SHA-256 values were
`d0fb7f95628577b18d1e820b94d44f1f08f4fcc7f5d1c20aa876589ab5d923cd` and
`14220617797bbc68ff9870d074f18ac6e1c7d6a0008bbfdacd68d18f06793067`.
Raw timings, fixture hashes and output hashes are under
`build/qwen-vl/decode-comparison/`. These measurements do not establish row 2a
acceptance.

The provisional PNG/JPEG decode policy uses checked, uninitialized workspace
storage; successful decodes overwrite every published pixel, and partial
canvases clear their borders. Tests poison both scratch and pixels before reuse.
PNG uses full-frame scratch up to 256 KiB. Larger non-interlaced PNGs start with
two source rows; a second consecutive decode with the same required scratch size promotes to full scratch
when that scratch is at most 2 MiB. Larger PNGs stay at two rows. Interlaced
PNGs use full scratch immediately when it is at most 2 MiB and retain straight
RGBA output, including opaque alpha 255. This layout is faster on the measured
interlaced cases but adds one byte per opaque pixel; row 3 must compare the
complete resize boundary. Workspace capacity is retained between calls.

The 2 MiB cap is provisional: at 836–935², always-full scratch was about 3%
faster in steady repeated decodes, but promotion costs an allocation and page
touches on the first repeated request. For example, on 512² the first repeat
was about 1,191 µs versus 975 µs with two-row scratch, while 31 repeats took
about 28.17 ms versus 29.88 ms. On 1023² full scratch did not pay for itself
across 31 repeats. The lower-memory bound was chosen with the user's agreement;
retest it through resize and the actual cache/workload distribution.

A red-first interlaced test prompted the RGBA layout. On 296², full scratch
with RGBA took 742.9 µs fresh versus 771.0 µs for the reference; on 1024²,
two-row RGBA took 4,188.8 µs versus 4,429.6 µs. A reversed-order run gave
747.8/783.5 and 4,311.2/4,537.4 µs. Logical RGB matched byte for byte and
opaque alpha was 255. Disabling checksums was tested only to diagnose cost and
was not retained; corrupt IDAT and truncation checks still fail as required.
The ordinary tests include a repository-owned 16×16 Adam7 pattern. The larger
296² and 1024² interlaced patterns and raw timings are under `build/qwen-vl/`.

Two local 3840×2160 JPEGs also matched all reference RGB bytes. Five alternating
31-sample waves per fixture gave fresh reference/native medians of 20.82/16.20
ms for baseline JPEG and 111.27/101.26 ms for progressive JPEG; reused medians
were 21.53/16.90 ms and 112.96/76.15 ms. The native observed pixel-plus-scratch
sizes were 58,060,800 and 107,827,200 bytes. Reference decoder-internal scratch,
transient growth, total process peaks, queued requests and cache retention have
not been measured. The local fixture hashes and raw files are saved in
`build/qwen-vl/decode-large-jpeg-{fresh,reuse}/`. These CPU comparisons do not
replace the required compressed-input-through-resize or full-inference checks.

## GIF decode comparison

The GIF wrapper was compared with a standalone Wuffs alpha.13 frame-API
baseline using the same dimension limits, strict GIF quirks, canvas handling,
full decode and second-frame rejection. The decoder's default allocation
zeroed a 64,984-byte object for every decode. A separate CPU sampling profile
placed most samples in that initialization. The GIF-only path now uses Wuffs'
documented `LEAVE_INTERNAL_BUFFERS_UNINITIALIZED` initializer, while retaining
checked allocation, bounds checks, explicit uncovered-canvas clearing and frame
validation. Kernel symbols were restricted in the CPU profile; the user-space
initialization samples were available.

Ten alternating 31-sample waves per fixture, split evenly between both run
orders, gave these median-of-wave medians in µs (direct Wuffs/native):

| Fixture | Fresh | Reused |
| --- | ---: | ---: |
| 2×1 indexed | 0.731 / 0.242 | 0.718 / 0.232 |
| 16×16 interlaced | 1.103 / 0.562 | 1.050 / 0.518 |
| 3×3 transparent offset | 0.724 / 0.258 | 0.713 / 0.235 |
| 354×520 indexed | 92.05 / 93.00 | 92.79 / 91.82 |
| animated rejection | 0.761 / 0.280 | 0.724 / 0.268 |
| truncated rejection | 0.708 / 0.247 | 0.703 / 0.249 |

The 354×520 ranges overlap substantially, so that comparison is a tie. Every
still fixture matched all RGB and alpha bytes; both implementations rejected the
animated and truncated fixtures. Across 1,840 single-bit mutations of the four
small repository GIFs, acceptance and all returned pixels matched exactly.
The 354×520 fixture used 552,240 bytes of pixel workspace in both paths; the
fresh workspace retained zero bytes after its request, while the reused
workspace retained 552,240. The separate decoder object is 64,984 bytes.
These figures exclude transient allocation growth, compressed input and the
benchmark's comparison copy. PNG/JPEG controls also matched the earlier native
output. Raw waves, fixture hashes and mutation output are under
`build/qwen-vl/gif-accounted-*` and `build/qwen-vl/gif-mutate-*`.
The single-threaded decode stage is provisionally matched for these fixtures;
queued memory and the downstream resize/inference boundary remain open.

## Extended lossless WebP

Direct Wuffs alpha.13 decoding fails with `webp: bad color cache` on a
valid 3840×2160 lossless WebP with a VP8X envelope and ICC profile
(SHA-256 `774ee699fb4305667983b06830ec8103afdfe8f377eebb1336fdbb2361439295`).
The [58-byte regression fixture](extended_webp_fixture.hpp) reproduces
the failure with VP8X alone.

The native wrapper checks the original RIFF length, chunk boundaries,
padding, image count, animation markers and canvas. For extended lossless
images it supplies a 12-byte simple RIFF header and a borrowed view of the
original VP8L chunk to Wuffs. It verifies the inner dimensions against the
canvas. This avoids copying the compressed payload. All 33,177,600 decoded
RGBA bytes of the original 4K image matched the system libwebp diagnostic.
Production builds have no libwebp dependency.

Tests cover straight alpha, a color profile before and after the image,
unknown chunks, bad padding, mismatched canvas, duplicate images, truncation,
animation markers after the image and count-only validation.
To time the workaround, compare the same VP8L payload in bare and extended
containers. This isolates the wrapper overhead on an image that direct Wuffs
cannot decode in its original container.

```bash
ZERO_VL_DECODE_REPS=4 scripts/bench_qwen_vl_webp_extended.sh build/vision_stage_webp_reference \
  build/vision_stage_webp "$BARE_VP8L" "$EXTENDED_WEBP" build/webp-extended
```

On the 4K fixture, six alternating waves of four samples per path on CPU 3
gave the following median decode times. Each wave also compared every
output byte. The differences were below 0.5%, which we treat as a tie.

| Workspace | Direct Wuffs, bare VP8L | Native, extended WebP |
|---|---:|---:|
| Fresh | 294.1 ms | 293.9 ms |
| Reused | 289.2 ms | 288.0 ms |

Run `build/vision_inference_bench "$MODEL" "$PLE" "$MMPROJ" build/ze tests/vision/still-lossless.webp`
to check fresh WebP inference. The harness appends a different padded RIFF
ancillary chunk for each request and verifies identical generated IDs and
zero expert reads. JPEG inputs retain the original comment-based variation.

## Rows 3 and 4

The [resize results and benchmark commands](resize.md) cover compressed
bytes through device-ready RGB. The native preprocessor is available to the
standalone vision targets. The production pipeline now uses the native kernels.

`vl_patch_input` reads that RGB buffer and combines normalization with
16×16 patch packing. The two temporal convolutions share one input in the
F16 format used by ggml’s im2col for F16 weights. A separate reference
walks the image in raster order and compares every packed bit. The test
includes transposed grids, changed inputs on replay and a 4,096-patch image.
The [row 4 results](patch-convolution.md) cover both temporal convolutions,
bias, aligned-corner position interpolation and the fused resize path.
The final GPU pass of a resize writes packed input directly. For a CPU
resize or RGB identity copy, record `vl_patch_input` before projection.

Measure through the first row 4 kernel with a fixed input and compare
fresh recording with replay. The final two CSV columns report the full
preprocessing time and the patch packing portion, both in microseconds.
Output readback and the independent bit comparison happen outside the timer.

```sh
build/vision_stage_patch_input build/ze "$NEWSPAPER_JPEG" record 11
build/vision_stage_patch_input build/ze "$NEWSPAPER_JPEG" replay 11
```

On Arc 140T with the newspaper fixture, two 11-sample runs per mode in
record/replay/replay/record order gave 249–271 µs for recording and running
the pack stage and 182–192 µs for replay. The full compressed-input to
packed-patch medians were 1.57–1.72 ms and 1.55 ms respectively. The
1024² pattern gave 428–467 µs versus 382–398 µs for packing alone, with
overlapping full-path timings. Revisit these results when comparing direct
and fused convolution input. The separate packed buffer costs 1,843,200
bytes for the newspaper and 6,291,456 bytes at 4,096 patches.

### Verify the input against the real projector

Use the [pinned checkout](resize.md) and its built mtmd libraries for this
optional diagnostic. Set `MODEL` and `MMPROJ` to the decoder and F16
projector GGUF paths. Run in the SYCL build environment.

```sh
export ZERO_LLAMA_CPP_DIR=/home/aras/workspace/llama.cpp
export ZERO_VL_NATIVE_BUILD="$PWD/build"
cmake -S . -B build -DZERO_BUILD_QWEN_VL_TESTS=ON -DZERO_LLAMA_CPP_DIR="$ZERO_LLAMA_CPP_DIR"
cmake --build build --parallel 4 --target vision_capture_patch vision_stage_patch_input vision_stage_resize \
  qwen_vl_patch_conv_test qwen_vl_patch_pipeline_test vision_stage_patch_chain
scripts/bench_qwen_vl_resize.sh --build-reference
scripts/capture_qwen_vl_patch.sh "$MODEL" "$MMPROJ" \
  "$ZERO_LLAMA_CPP_DIR/tools/mtmd/test-1.jpeg" build/qwen-vl/patch-proof
```

The script decodes the original image with the checkout's Wuffs helper in
a separate process. It passes those pixels through mtmd and repeats the
capture from the resized RGB8 boundary. It compares all ten outputs
through position addition, then runs the native path from compressed bytes
and checks resized RGB and packed FP16 against the capture. The script
accounts for raster versus merge order. Callback timings include readbacks
and are unsuitable for performance comparisons.

On the newspaper, all 921,600 FP16 inputs matched. Multiplying by the
rounded reciprocal of 255 and dividing by 255 differ in FP32 for 111 of
256 byte values. Both produce the same FP16 bits for every value after
normalization. The same script checks the outputs of the two temporal projections independently,
then validates the final FP32 rows twice with all 334 GGUF tensors resident.
