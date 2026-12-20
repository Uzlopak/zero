# Row 4 — native GPU patch embedding

The output of [record_patch_embedding](patch.cpp) is a contiguous device
tensor of FP32 values in `[tile_y, tile_x, dy, dx, 1152]` order. It feeds the
first vision block in the [native pipeline](pipeline.cpp).

## Selected path on Arc 140T

1. Give [ImagePreprocessor](preprocess.hpp) both `vl_resize` and
   `vl_resize_patch`. On GPU resize the last axis rounds and clamps to a
   byte before normalizing and writing merge-ordered F16. Two-axis resize
   still uses a packed RGB8 horizontal intermediate. On the CPU and direct
   copy paths, `PreparedImage::packed` is false. Use `record_patch_input`
   to pack the returned device RGB8 once.
2. Share one contiguous F16 input between both temporal projections. Each
   16×16 patch consumes 768 values, with one stored value per source channel.
   There is no full FP32 image, duplicated temporal input or overlapping
   patch expansion. A 32-patch XMX tile reuses both weight panels across four
   groups of eight patches. Separate FP32 accumulators match the two mtmd
   projections. Sum them before adding bias, then add the learned position.
3. Interpolate the 48×48 learned grid directly into the output allocation.
   The projection reads each position once and overwrites that same element.
   Reject partial aliases and overlaps with inputs or weights. Each replay
   regenerates positions. Replay requires stable input layout, dimensions,
   addresses, kernels and context. Rebuild when any change.

A separate Unitrace run on the newspaper showed three SIMD8 dispatches
per prepared image, all 128 GRFs with zero reported private or spill bytes.
The two-axis PNG requires a fourth dispatch for horizontal resize. The
assembly sources are verified compiler bootstraps maintained under
`shaders/qwen-vl`. No hand-edited assembly gain is claimed.

## Stage measurements

The [pinned setup](resize.md) uses Arc 140T. Compare the same compressed
bytes or the same original-resolution RGB8. Both paths finish after reading
back every FP32 patch row. The mtmd timer starts before bitmap creation
and preprocessing and stops inside the `inp_pos_emb` callback immediately
after readback. This excludes the later embedding copy. For compressed
inputs the benchmark uses the pinned checkout's Wuffs helper, since the
installed mtmd binary uses an older JPEG codec. Native uses Zero's Wuffs.
Both paths keep the required weights resident, warm up twice, and compare
every timed output bit outside the timer. File access, module initialization
and model loading are excluded. The mtmd API builds its graph and invokes
the callback. Native records a fresh patch batch with a reusable resize
workspace. These measurements include those API costs and cannot predict
full inference throughput.

Each order uses six alternating process pairs pinned to CPU 3, seven timed
samples per process, with the starting arm reversed for the second order.
Times below are medians of process medians in milliseconds. Speedups are
medians of paired ratios. The stage harness saves each sample, process log
and `pairs.csv` in the requested results directory.

| Input | mtmd (ms) | Native (ms) | Paired speedup | Paired range |
|---|---:|---:|---:|---:|
| JPEG bytes | 10.73 / 10.68 | 4.31 / 4.34 | 2.49× / 2.45× | 2.25–2.68× |
| JPEG decoded RGB | 9.16 / 9.65 | 4.27 / 4.21 | 2.18× / 2.27× | 2.03–2.58× |
| PNG bytes | 10.31 / 10.70 | 4.39 / 4.57 | 2.23× / 2.23× | 1.83–2.80× |
| PNG decoded RGB | 9.17 / 9.39 | 3.27 / 4.37 | 2.82× / 2.18× | 2.04–3.47× |

Each range covers all twelve paired ratios for that input. Native won all
48 process pairs. Both pathways check 1,382,400 values for the JPEG
and 1,179,648 for the PNG after each sample. Recheck full inference and
text throughput once the encoder and caller integration are available.

### Memory and fusion

For the JPEG, fusion of resize with packing cut compressed-to-device time
from 2.67/2.82 ms to 2.38/2.53 ms and decoded-to-device time from
2.07/2.05 ms to 1.65/1.68 ms. For PNG one order favored fusion for each
input boundary and the reverse comparison was inconclusive. In-place
positions were indistinguishable from separate storage in both orders
on both fixtures. Replay tied fresh patch recording in one order and
improved by 1.05× in reverse on each fixture. Choose in-place positions
for the memory saving and allow replay under the lifetime rules above.

| Compressed input | RGB8 storage avoided | Separate positions avoided | Final workspace bytes |
|---|---:|---:|---:|
| 640×488 JPEG | 921,600 | 5,529,600 | 9,115,520 |
| 500×500 PNG | 786,432 | 4,718,592 | 8,588,628 |

Workspace counts cover the preprocessor's retained allocations, packed
input and output after warmup. These buffers stay live together for the
fixed-shape batches. Weight storage, fixture data, validation readback,
driver allocations and internal codec allocations are excluded. At 4,096
patches, in-place positions save 18 MiB and packed input uses 6 MiB.

## Reproduce

Follow the [real projector build](README.md#verify-the-input-against-the-real-projector).
Set `MODEL` and `MMPROJ` to the GGUFs. Use an idle GPU and a separate run
for profiling. The generated PNG fixture has RGB channels `x, y, x XOR y`
modulo 256. Its SHA-256 is `e49b04ed26c3a516c7e0e648be92d28d338fad1c7d4e8ef4696c06f82aedda27`.

```sh
export ZERO_VL_PROJECTOR="$MMPROJ" ZERO_VL_TEXT_MODEL="$MODEL"
scripts/bench_qwen_vl_mtmd_stage.sh --build
for fixture in news png; do
  image="$ZERO_LLAMA_CPP_DIR/tools/mtmd/test-1.jpeg"
  if [ "$fixture" = png ]; then image=tests/vision/patch-pattern-500.png; fi
  dir="build/qwen-vl/row4-$fixture"
  scripts/capture_qwen_vl_patch.sh "$MODEL" "$MMPROJ" "$image" "$dir"
  for source in compressed rgb; do
    scripts/bench_qwen_vl_patch.sh "$dir" "$image" "$source" mtmd record "$dir/mtmd-$source"
    scripts/bench_qwen_vl_patch.sh "$dir" "$image" "$source" pack replay "$dir/pack-$source"
  done
  for comparison in positions recording; do
    scripts/bench_qwen_vl_patch.sh "$dir" "$image" compressed "$comparison" replay "$dir/$comparison"
  done
done
```

The optional capture test uses the real decoder metadata and all 334
projector tensors through the native weight loader. The stage benchmark
loads only the four tensors it consumes. The native executable has no
mtmd or SYCL linkage. The external reference needs the pinned checkout
and its SYCL libraries.

## Earlier operator trials

The pinned newspaper capture has 1200 patches; the PNG capture has 1024. With
the newspaper, each of the two temporal projections and their combined result
matches all 1,382,400 reference FP32 values. The combined PNG output matches all
1,179,648 values. Synthetic tests include changed-input replay and a short tail.
The shared bias stage separately matches every value of both captured bias outputs.

The initial scalar per-element FP32 FMA implementation did not match the real
projector capture and is rejected. The XMX 8-patch variant matched all bits but
was slower than a same-input two-matmul oneDNN reference (0.72–0.73x). Reusing
weights across 16 patches improved that variant by 1.09–1.12x, but remained
0.82x of the reference. A 16-patch, 2 KiB SLM trial was indistinguishable in one
order and 0.91x in the other, so is rejected. The 32-patch, 256-GRF variant
was 1.18–1.24x the 16-patch version; against the reference it was
indistinguishable in one newspaper order and 1.16x in the other, and 1.13–1.23x
on PNG. A 128-GRF version of the same 32-patch work was 1.14x in one order but
indistinguishable in reverse. These operator results guided the later full-stage comparison.

These six-pair ABBA/BAAB runs use seven-sample per-process medians, CPU affinity
3, no profiler, and a correctness check after each timed sample. Ratios and
logs are in `build/qwen-vl/patch-conv-*`. A separate Unitrace run reports the
32-patch implementations as SIMD8, no SLM, private memory, or spills, with
respectively 256 and 128 GRFs. The operator reference uses oneDNN F16×F16→FP32 matmuls and a GPU sum/reorder,
with resident input and weights and every result checked against the capture.
Its source and executable are currently in the ignored `build/qwen-vl` tree;
therefore these comparisons are not yet reproducible from a clean checkout.
The runner `scripts/bench_qwen_vl_patch_conv.sh` invokes both implementations
through Xe-Forge's external benchmark adapter and records each paired result.

A later device-ready RGB8-through-final-rows chain test records input packing,
convolution, bias, positions and addition in one batch and matches all captured
packed F16 and final FP32 bits for newspaper and PNG. Moving the two final adds
into `vl_patch_conv_post` removes two dispatches and intermediate reads while
preserving their individual FP32 rounding. Against the unfused 128-GRF chain,
paired unprofiled replay speedups were 1.28x and 1.22x for newspaper and 1.28x
and 1.15x for PNG; fresh-recording newspaper speedups were 1.22x and 1.23x.
The diagnostic profile reports SIMD8, 128 GRFs, zero private and spill memory
for all three remaining kernels. Including compressed image decode, resize and
transfer, fused versus unfused replay was 1.15x/1.13x for JPEG and 1.12x/1.13x
for PNG; fresh recording was 1.15x/1.11x and 1.07x/1.14x respectively. These figures compare native variants.
The same fused work at 256 GRFs was 0.85x/0.87x of the 128-GRF version for
compressed JPEG, despite bit parity and zero reported spills, and is rejected.

The first OpenCL bilinear implementation differed from the real newspaper
capture in 469,490 of 1,382,400 positions (first mismatch index 1166, one ULP).
The actual optimized SYCL SPIR-V embedded in the pinned mtmd library reassociates
the expression. A distinct `vl_patch_position_ir` kernel preserves its operation
order and matches every position bit for both captures; the shared `add` kernel
also matches every resulting position-output bit. The first implementation is
rejected.
