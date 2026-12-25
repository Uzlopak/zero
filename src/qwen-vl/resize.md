# Row 3 — grid and resize

[ImagePreprocessor](preprocess.cpp) accepts a compressed still image and
returns a borrowed device RGB8 view and its merged grid. Use one instance per
serialized owner. Finish consuming the view before the next request.
[Count-only](count.cpp) validates the whole input, including extra-frame
rejection, and computes the grid without creating a GPU context.

## Selected path on Arc 140T

* Wuffs writes directly to reusable host USM sized for the actual RGB or
  straight RGBA frame. Unchanged packed RGB goes straight to the device.
* For other images, use the CPU below 384² output pixels on first use.
  At or above that area, record the required GPU passes together. A repeated
  shape switches to the GPU from 192² output pixels. These thresholds
  describe area and apply to rectangular grids too.
* Reuse one live recording keyed by input and output dimensions, stride
  and channel count. Invalidate it before replacing any bound allocation,
  including when decoding a larger input subsequently fails. Single-axis
  resizes skip the intermediate. Both paths use the same signed 22-bit
  coefficients and clamp to rounded RGB bytes after each pass. The GPU reads
  the decoded pixels directly and the planner writes into host-visible
  coefficient storage without a staging copy.

The choice changed when allocation and recording were included. A 400² PNG
took 3.35–4.09 ms on CPU and 2.58–3.35 ms with GPU recording across the
initial and reverse trials. Replaying a 296² PNG took 0.75–0.91 ms versus
1.71–1.90 ms on CPU. For 180² the first GPU recording cost more than CPU,
but replay took 0.36–0.57 ms versus 0.80–0.92 ms. Promotion pays the setup
cost on the second occurrence. The best thresholds may change when row 4
uses the output. Immediate dispatch showed no consistent advantage over
replay. Eliminating the unnecessary CPU intermediate on 80×128 and
128×80 inputs tied in both orders and saved one allocation.

## Final comparison

Both implementations consumed the same compressed bytes and produced
byte-identical device RGB. Each cell below shows the two run-order medians
in milliseconds. Each median covers six alternating process pairs, five
samples per process after two warmups, pinned to CPU 3. The native timer
includes decode, grid selection, placement, any recording and transfers
through synchronization. Fresh runs recreate the workspace for each sample.
Reused runs still decode every image. GPU context and module setup, output
readback, equality checks and final workspace destruction are outside the timer.

| Image | mtmd (fresh comparison) | Native fresh | mtmd (reuse comparison) | Native reused | Retained bytes after reuse |
|---|---:|---:|---:|---:|---:|
| 2×1 PNG | 0.850 / 0.594 | 0.635 / 0.618 | 0.773 / 0.707 | 0.069 / 0.068 | 53,133 |
| 296² PNG | 5.368 / 5.384 | 2.287 / 2.163 | 5.658 / 2.415 | 0.796 / 0.834 | 1,566,248 |
| 400² PNG | 5.618 / 5.505 | 2.702 / 3.211 | 5.564 / 5.674 | 1.161 / 1.185 | 1,891,216 |
| 400×800 PNG | 5.985 / 6.033 | 3.594 / 3.059 | 5.740 / 5.533 | 1.916 / 1.975 | 2,856,224 |
| 800×400 PNG | 5.607 / 5.542 | 2.765 / 2.612 | 5.625 / 5.489 | 1.299 / 1.342 | 2,855,824 |
| Newspaper JPEG | 5.356 / 5.186 | 2.765 / 2.688 | 5.601 / 5.620 | 1.452 / 1.441 | 2,664,320 |
| 4K progressive JPEG | 142.133 / 142.158 | 116.168 / 114.483 | 142.022 / 141.956 | 78.235 / 78.440 | 119,759,616 |

The two fresh tiny-image comparisons were indistinguishable. The remaining
26 comparisons favored the native pipeline. Count-only medians over eleven
samples were 0.553 ms for 296², 0.748 ms for the newspaper and 71.374 ms
for the 4K JPEG. These count timings lack a matching mtmd-only baseline.
Retained bytes include decoded pixels, codec scratch, resized pixels, CPU
upload and filter storage and GPU intermediate and coefficient allocations.
Driver and codec-internal allocations, input files and benchmark oracles are
excluded. These sizes describe the live workspace, not process peak RSS.

The isolated bridge calls mtmd’s own Wuffs helper, copies RGB into
`mtmd_image_u8`, runs `img_tool::resize`, then stages its result in pageable
host memory for upload to a preallocated device buffer. Its grid is supplied
outside the timer. Staging and upload costs can dominate small inputs.
Use full image inference and text throughput to evaluate the integrated path.

The local prebuilt mtmd library used stb for JPEG. Its decoded newspaper
differed from the pinned Wuffs source in 47,203 channel values before
resize. Native resize matched the library exactly when fed its stb pixels.
The benchmark above uses the pinned source decoder. The [projector
capture](README.md#verify-the-input-against-the-real-projector) also
selects that decoder explicitly so a stale library cannot silently change
the codec under test. Recheck JPEG output quality at production cutover.

## Correctness

The CPU and GPU tests compare exact horizontal and final bytes against
mtmd-captured values for eight deterministic shapes, including upscaling,
downscaling, unchanged axes and asymmetric grids. Other checks cover RGBA,
rounding and clipping, invalid and overlapping buffers, foreign allocations,
and a prepared GPU batch replayed after its input changes. The single-axis
CPU and RGBA identity paths avoid the horizontal intermediate. Count tests
cover truncated/corrupt images and animated GIFs.

The `vl_resize` bootstrap and its post-rename version have identical
assembled `.text` SHA-256
`6beb6d7bba543a95563b7993f89e3e15eb470172febfa36bfa17c8d320b4db04`.
The comment-stripping assembly check passed. Unitrace reported SIMD8,
128 GRFs, zero private bytes and zero spill bytes for this kernel.

## Experimental measurements

The measurements used Arc 140T, ocloc 26.40.40196.8, Xe-Forge revision
`0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc` and llama.cpp revision
`191ce2bbe06fb680b0a962145f38b15ccb3e9212`. The pinned newspaper fixture is
`/home/aras/workspace/llama.cpp/tools/mtmd/test-1.jpeg`, SHA-256
`2dff664c0c8aaea18aff8cbe7e868845b775e90cdd7a0bac98df709b131deaa3`.
The projector SHA-256 is
`3805de49141d2695d7d399ec67766b9f9d9b5f7b00050c1f3e78b3793be77ac6`.
Other fixtures and raw CSVs are in `build/qwen-vl/`. The final comparison
used `end-<fixture>-<fresh|reuse>-<0|1>/pairs.csv`.

The original separate-record GPU path was much slower than pinned CPU resize
on small images. A prepared replay was faster in steady state, but had
0.58–0.69 ms setup in representative processes and retained coefficients and
a device intermediate. Representative retained sizes were 5,376+384 bytes
for 2×1 and 35,200+936,960 bytes for the newspaper. The final implementation
skips the newspaper's 936,960-byte intermediate because only its height
changes. First use, replay and
changing shapes must be measured independently. Replay requires live matching
buffers and serialized context ownership.

A 32-row band used 89,856 vs 2,084,160 horizontal-intermediate bytes on the
835² PNG and 395,136 vs 8,709,120 bytes on the 4K JPEG. Its paired full-path
latencies were 9.44 vs 5.61 ms and 85.51 vs 82.40 ms respectively. The banded
arm allocated scratch per call, whereas the full arm reused its allocation.
Direct host reads versus one device copy were indistinguishable on those two
fixtures in the preliminary pairs. Warm count-only medians were 2.12 ms and
68.94 ms respectively (11 samples), with no mtmd count-only comparison.

## Reproduction

Run from the repository root with an already configured and built native
build, a GPU available exclusively, and the same pinned fixture. The script
builds the mtmd reference bridge in `build/qwen-vl/resize-reference/` without
modifying llama.cpp. `ZERO_VL_NATIVE_BUILD` must contain the static libraries
from the configured build. The external mtmd bridge is compiled separately.
Engine sources still use `-fno-exceptions`.

```sh
export ZERO_LLAMA_CPP_DIR=/home/aras/workspace/llama.cpp
export ZERO_VL_NATIVE_BUILD="$PWD/build"
scripts/bench_qwen_vl_resize.sh --build-reference
export ZERO_KERNELS="$PWD/build/ze"
export ZERO_VL_RESIZE_BENCH="$PWD/build/qwen-vl/resize-reference/vision_stage_resize_mtmd"
export ZERO_VL_RESIZE_IMAGE="$ZERO_LLAMA_CPP_DIR/tools/mtmd/test-1.jpeg"
export ZERO_VL_RESIZE_BASE_MODE=mtmd
export ZERO_VL_RESIZE_SAMPLES=5
export ZERO_VL_RESIZE_DIR="$PWD/build/qwen-vl/resize-reuse-news-forward"
env -u LD_LIBRARY_PATH xe-forge-skill benchmark \
  studio/vl_resize/vl_resize.cl studio/vl_resize/vl_resize.cl \
  --dsl opencl --device xpu --variant reuse \
  --external-benchmark 'scripts/bench_qwen_vl_resize.sh {baseline} {trial} {variant}'
export ZERO_VL_RESIZE_REVERSE=1
export ZERO_VL_RESIZE_DIR="$PWD/build/qwen-vl/resize-reuse-news-reverse"
env -u LD_LIBRARY_PATH xe-forge-skill benchmark \
  studio/vl_resize/vl_resize.cl studio/vl_resize/vl_resize.cl \
  --dsl opencl --device xpu --variant reuse \
  --external-benchmark 'scripts/bench_qwen_vl_resize.sh {baseline} {trial} {variant}'
```

Switch `--variant reuse` to `--variant fresh` and use separate result
directories to include allocation and first-use placement in every sample.
The adapter runs six alternating pairs, pins each arm to CPU 3 by default,
and writes individual CSV/log files plus `pairs.csv` to the chosen directory.
It restores `/opt/intel/oneapi/2026.2/lib` only inside the benchmark process.
Passing it to the outer Xe-Forge process caused a SYCL loader conflict.
Collect profiles separately and rerun the gates after pipeline changes.
