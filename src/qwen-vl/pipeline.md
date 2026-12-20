# Native image pipeline

`Pipeline::create` borrows the serialized Level Zero context and the validated,
resident projector weights; both must outlive the pipeline. `encode` decodes
compressed bytes, computes and checks the expected grid, runs native resize and
patch embedding, all 27 tower blocks, and the fused merger. It writes FP32
`[grid.height*grid.width,2048]` directly into caller-owned device storage and
returns only after the finite flag is checked. It rejects foreign, shared, short,
misaligned, invalid or projector-weight-overlapping output. The caller must not
read or publish the output after an error. The [production projector](projector.cpp)
supplies cache-owned storage and publishes a complete batch only on success.

The pipeline retains one preprocessor and one bounded tower replay cache. It
records a patch graph per image and a merger graph per group. Patch embedding
writes directly into the tower's stable replay input. The patch packer borrows
the idle FP16 scratch. After the tower finishes, the merger reuses its input
and post-attention buffers as two FP32 workspaces.
When resize does not directly produce packed patches, the patch-input kernel is
an additional stage. The only pipeline host readback is the shared four-byte
finite flag; no FP32 image rows are read back by `encode`. Weights are borrowed
and never duplicated. `retained_bytes()` includes retained preprocessing,
tower and pipeline scratch; `peak_retained_bytes()` is the maximum sampled at
stage boundaries. Neither is a true process or device peak: transient buffers,
command lists, driver allocations, projector weights and caller output are not
included.

The colocated GPU test matches every final FP32 bit against real Wuffs-decoded
JPEG and PNG mtmd captures, including repeated JPEG and JPEG→PNG→JPEG grid
changes. It checks caller-output guards, wrong/empty inputs, foreign/shared/
short output, all-projector-weight overlap, and finite-flag failure and reset.
The JPEG's fresh reference is `build/qwen-vl/pipeline/newspaper.output.f32`;
the older `row9/newspaper` capture uses different decoded input and is not an
oracle for the actual JPEG. Small-grid attention itself is checked against
independent ggml probes; no independent full 27-block P<32 capture is available.

## Fresh-image batching

The native projector groups consecutive unique misses within a prompt. It
never waits for another request. A group can contain up to eight images,
each with at least 32 patches, and at most 768 patches in total. Images
outside those bounds run individually. Hits and duplicate occurrences reuse
their leases. Count-only calls skip GPU encoding.

The [tower](tower.md) shares projection and MLP dispatches across images in
all 27 blocks. Attention remains local to each image. The merger shares
normalization, packing and the first projection. Its final projection writes
each image directly into its own cache allocation. One GPU flag accumulates
failures across the group. Publication waits for every group in the prompt
to succeed.

On Arc 140T, `vision_batch_bench` alternated serial and grouped runs with
resident projector weights, separate recording caches and no row cache.
The table gives mean milliseconds from compressed bytes through the GPU
finite check, excluding the first run. Every projected float matched
bit for bit. The last two pairs deliberately exceed the production limit.

| Total patches | Images | Runs per arm | Serial | Grouped | Time saved |
|---:|---:|---:|---:|---:|---:|
| 64 | 2 | 10 | 46.36 | 26.74 | 42% |
| 128 | 2 | 10 | 51.07 | 33.32 | 35% |
| 192 | 4 | 8 | 95.77 | 42.31 | 56% |
| 336 | 8 | 6 | 196.64 | 76.25 | 61% |
| 648 | 2 | 6 | 133.40 | 123.77 | 7% |
| 768 | 6 | 6 | 214.31 | 143.07 | 33% |
| 1,264 | 2 | 5 | 308.15 | 297.45 | 3% |
| 2,224 | 2 | 5 | 523.01 | 510.27 | 2% |

The 768-patch boundary test supplied repeated image data directly to the
pipeline to exercise six segments. The production projector would deduplicate
those bytes. The eight-image case used distinct fixtures.

At 128 patches the grouped pipeline retained 4.39 MiB versus 2.56 MiB
serially. At 2,224 patches this increased to 78.4 versus 44.4 MiB for
little time saved. The production limit trades some weight reuse for a
smaller workspace. It does not reduce the maximum single-image resolution.

The production red-blue-red preparation check averaged 55.2 → 38.3 ms
across two processes per version. A fresh newspaper JPEG took 292.6 →
291.3 ms. Warm red-blue-red hits stayed below 2 µs on average.

With resident Qwen4-35B-A3B and NVFP4 KV, the JPEG/WebP pair below ran
in ABBA order with 12 warm requests per arm. The control forced one miss
per tower run. Fresh preparation averaged 49.9 → 32.3 ms. The full 40-token
request averaged 2,103 → 2,144 ms, with opposite results in the two pairs
of processes. There was no consistent end-to-end gain. Both arms generated
the same reply. The resident quality test also checked complete logits
after eviction and reuse, color order and OCR.

The first text-only comparison against the saved pre-change executable
showed lower PP512 and TG32 rates (588.5 → 543.7 and 21.14 → 20.20
tokens/s). The binaries had different build revisions. A second comparison
used the same build with only the projector forced to serial execution in
the control. Across eight repetitions per arm, PP512 averaged 583.9 →
570.6 and TG32 averaged 20.67 → 20.99 tokens/s. The two process pairs
disagreed on the direction of the PP512 change. Text-only prompts skip the
projector. All runs used resident experts with profiling disabled.

```sh
cmake --build build --parallel 4 --target vision_batch_bench vision_inference_bench vision_quality_test
build/vision_batch_bench build/ze "$MMPROJ" "$MODEL" 10 tests/vision/red.png tests/vision/blue.png
build/vision_batch_bench build/ze "$MMPROJ" "$MODEL" 6 tests/vision/{red.png,blue.png,baseline-gray.jpeg,still-lossy.webp,alpha-pattern.png,rgb-pattern.png,still-lossless.webp,still-alpha.webp}
build/vision_inference_bench "$MODEL" "$PLE" "$MMPROJ" build/ze tests/vision/baseline-gray.jpeg \
  --nvfp4 --pair tests/vision/still-lossy.webp
build/vision_quality_test "$MODEL" "$PLE" "$MMPROJ" build/ze tests/vision/red.png tests/vision/blue.png \
  "$JPEG" --resident-nvfp4
```

## Fused attention and LayerNorm on Arc 140T

For at least 32 patches, `vl_rope_interleave` rotates Q in place, writes
rotated K directly in the layout consumed by DPAS and packs V in the same
launch. `vl_attention_packed_out` packs probability pairs after summing
their original FP32 values. It writes the already rounded FP16 result
straight to the projection. These changes save two launches per block,
54 per image. Smaller grids keep the original small attention and pack
path. Growth reserves enough space for a 28-row FP32 replay.

`vl_norm_pack256` maps both halves of each logical 16-lane reduction to
one SIMD8 subgroup. It uses 256 work-items and 512 bytes of local memory
per row, down from 1,024 and 8,704 bytes. The Xe assembly rounds both
squares separately before adding them and keeps the scaled value in a
register until bias addition. The [GPU test](packed_attention_test.cpp)
checks bitwise agreement, changed inputs on replay, guards, poisoned scratch
and zero spills and private memory on all three new kernels.

The previous native build at `aa601b6` and the new build ran in ABBA
and BAAB order. Each arm contributed 16 warm, unprofiled samples per
fixture. The matching host binary and kernels ran together in each arm.
All final projected values matched the same mtmd captures bit for bit.

| Compressed input to finite device rows | Previous median | New median | Retained memory saved |
|---|---:|---:|---:|
| JPEG, 1,200 patches | 293.64 ms | 270.30 ms | 2,764,800 bytes |
| PNG, 1,024 patches | 248.96 ms | 226.50 ms | 2,359,296 bytes |

A separate Xe-Forge run of the same JPEG harness measured 290.21 and
270.92 ms. A trial packing static QKV and MLP weights by eight output
channels improved one warm comparison by about 2%, with overlapping ranges
and additional CPU work at load time. The production loader retains GGUF
order so it can upload directly from bounded staging.

The resident Qwen4-35B-A3B check used all experts in memory, FP32 KV,
a fresh JPEG comment per request and a 40-token reply. Each version had
18 warm requests across three processes. Median latency went from 2,661.1
to 2,657.9 ms. One candidate process overlapped a CPU build. The last
pair ran without a concurrent build and measured 2,661.1 and 2,649.2 ms
over six warm requests each. Text-only PP512 medians were 653.98 and
653.41 tokens/s, and TG32 medians were both 23.99 tokens/s. The decoded
reply matched across all six image benchmark processes. The clear
improvement is in image encoding. These samples do not establish an
end-to-end throughput gain.

## Earlier Arc 140T projection timings

The original compressed-input comparison put native about 20% behind mtmd.
Unitrace attributed 50.5% of the native device time to the QKV, fused MLP up
and MLP down projections. These kernels stage the same 64 rows of activations
in 2 KiB of shared local memory (SLM) for each group of 128 output channels.

The handwritten SIMD8 loops now compute clamped row addresses once, issue
the four activation loads and the weight load together, then advance each
pointer by 32 bytes. Sixteen 128-byte SLM block reads replace 64 lane-wise
reads. Three groups of eight registers hold successive activation tiles for
DPAS. The workgroup size, 128-GRF mode, scratch, K order and FP16 rounding
points are unchanged. The driver reports zero spills. Wider reads alone gave
overlapping timings. An earlier loop rewrite timed out on the GPU and was
discarded. The retained version uses the original loop exit and two workgroup
barriers. A wait before the row-index shifts protects the 16-row stripes
against stale inputs.

The [fixture-free GPU test](packed_projection_test.cpp) reproduced a failure
at row 16 with the wait removed and stale instruction distances. It uses
one-hot weights, all four stripes, a partial tile, the 4,304-channel tail and
changed inputs on replay. The real-weight MLP checks cover 4, 1,024, 1,200 and
4,096 patches. The tower and compressed-input checks compare exact FP32 bits.

Two independent unprofiled comparisons used the same compressed fixtures.
Each arm contributed eight warm samples, excluding first use in each process.
Each process checked final FP32 output against the same capture. Entries are
median milliseconds with the observed range.

| Comparison | Fixture | Baseline | Updated native |
|---|---|---:|---:|
| Previous native kernels | JPEG, 1,200 patches | 358.7 (355.4–373.8) | 297.9 (288.9–323.0) |
| Previous native kernels | PNG, 1,024 patches | 310.0 (308.3–335.7) | 252.3 (246.8–268.6) |
| mtmd | JPEG, 1,200 patches | 306.2 (294.2–323.4) | 292.0 (290.5–353.9) |
| mtmd | PNG, 1,024 patches | 262.1 (258.6–268.9) | 252.5 (246.9–262.1) |

The two native versions used one frozen executable and alternate kernel
directories in ABBA or BAAB order. A separate Xe-Forge external benchmark
using the rebuilt native harness confirmed the JPEG result, 361.1 to
291.2 ms (1.24×). The mtmd comparison used both orders,
two warm samples per process. Both paths use Wuffs and a resident projector.
mtmd tokenizes, resizes, encodes and returns host rows. Native checks finiteness
and returns device rows. The difference in output location favors native.
The ranges overlap for mtmd, so these measurements support parity on these
fixtures. They do not establish an end-to-end win over mtmd.

## Earlier resident inference

On Qwen4-35B-A3B IQ4_XS with BF16 PLE, FP32 KV and F16 projector, two runs per
native version used the same executable with different kernel directories.
Each image sample forced a cache miss by changing a JPEG comment. All 40 reply
IDs stayed identical across samples within each process, and the decoded text
matched across processes. The separate decoder check matched all 248,320 logits
and token selection for red, newspaper and blue. No expert reads occurred.

| Unprofiled measurement | Previous native | Updated native |
|---|---:|---:|
| Image preparation, ms | 368.6 (356.0–399.2) | 304.6 (295.5–355.3) |
| Preparation through first-token prefill, ms | 980.7 (959.2–1,039.5) | 912.0 (899.5–990.6) |
| Total for 40 reply tokens, ms | 2,720.8 (2,699.0–2,933.1) | 2,654.7 (2,633.9–2,719.2) |
| Token generation after image prefill, tokens/s | 22.42 (20.60–22.58) | 22.44 (22.16–22.58) |
| Text PP512, tokens/s | 648.9 (615.0–659.6) | 644.3 (610.7–649.9) |
| Text TG32, tokens/s | 23.94 (23.59–24.02) | 23.92 (23.88–24.02) |

Image rows summarize 12 warm samples per version. Text rows summarize six
samples per version. Text-only runs never dispatch the changed kernels and
their ranges overlap. The inference gain comes from fresh-image preparation.
Sampled pipeline buffer high water stayed at 65,107,844 bytes for JPEG and
56,036,696 bytes for PNG. These values exclude the allocations listed above.

The separate `vision_prepare_bench` check used two processes per arm in
ABBA order. Warm JPEG preparation stayed at 4.1 µs and warm red-blue-red
preparation at 1.15 µs (100 samples each). A fresh red-blue-red prompt
fell from 66.7 to 53.2 ms. After eviction it fell from 31.9 to 25.3 ms.
Each miss case had only two observations per arm. These checks time the
projector alone and exclude HTTP queueing, decoder upload and generation.

## Reproduction

Set `MODEL`, `PLE`, `MMPROJ` and `JPEG` to the resident model, engram, projector
and newspaper fixture. Preserve the previous build as `OLD_BUILD` with
its executables and `ze` directory together. Host dispatches changed alongside
the kernels. Use a separate comparison build or enable
`ZERO_LLAMA_CPP_DIR` only when building the optional mtmd executable.

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_VL_TESTS=ON
cmake --build build --parallel 4 --target zero qwen_vl_packed_projection_test qwen_vl_packed_attention_test \
  qwen_vl_pipeline_test qwen_vl_mlp_fused_test qwen_vl_tower_gpu_test \
  vision_pipeline_bench vision_inference_bench vision_prepare_bench
ref=build/qwen-vl/pipeline/newspaper.output.f32
png=tests/vision/patch-pattern-500.png
pngref=build/qwen-vl/row9/png.output.f32
flock build/qwen-vl/gpu.lock build/qwen_vl_packed_projection_test build/ze
flock build/qwen-vl/gpu.lock build/qwen_vl_packed_attention_test build/ze
flock build/qwen-vl/gpu.lock build/qwen_vl_pipeline_test build/ze "$MMPROJ" "$MODEL" "$JPEG" "$png" "$ref" "$pngref"
export PIPELINE_BASELINE_BIN="$OLD_BUILD/vision_pipeline_bench" PIPELINE_SAMPLES=4
export PIPELINE_ORDER='baseline native native baseline native baseline baseline native'
scripts/bench_qwen_vl_pipeline.sh --native-pair build/vision_pipeline_bench \
  "$OLD_BUILD/ze" build/ze "$MMPROJ" "$MODEL" "$JPEG" "$ref" 20 15
scripts/bench_qwen_vl_pipeline.sh --native-pair build/vision_pipeline_bench \
  "$OLD_BUILD/ze" build/ze "$MMPROJ" "$MODEL" "$png" "$pngref" 16 16
unset PIPELINE_BASELINE_BIN PIPELINE_SAMPLES PIPELINE_ORDER
for dir in "$OLD_BUILD" build build "$OLD_BUILD"; do
  ZERO_KERNELS="$dir/ze" flock build/qwen-vl/gpu.lock "$dir/vision_prepare_bench" \
    "$MODEL" "$MMPROJ" tests/vision/red.png tests/vision/blue.png "$JPEG"
  flock build/qwen-vl/gpu.lock "$dir/vision_inference_bench" "$MODEL" "$PLE" "$MMPROJ" "$dir/ze" "$JPEG"
  ZERO_KERNELS="$dir/ze" flock build/qwen-vl/gpu.lock "$dir/zero" bench -m "$MODEL" --ple "$PLE" \
    --expert-cache-max-slots 0 -p 512 -n 32 -r 3 --seed 42 -o json
done
```

For the reference comparison, enable the SYCL runtime environment required
by the local llama.cpp build and set `LLAMA_CPP` to its checkout.

```sh
cmake -S . -B build -DZERO_LLAMA_CPP_DIR="$LLAMA_CPP"
cmake --build build --parallel 4 --target vision_pipeline_mtmd
for order in 'mtmd native native mtmd' 'native mtmd mtmd native'; do
  export PIPELINE_ORDER="$order"
  scripts/bench_qwen_vl_pipeline.sh build/vision_pipeline_bench build/vision_pipeline_mtmd \
    build/ze "$MMPROJ" "$MODEL" "$JPEG" "$ref" 20 15
  scripts/bench_qwen_vl_pipeline.sh build/vision_pipeline_bench build/vision_pipeline_mtmd \
    build/ze "$MMPROJ" "$MODEL" "$png" "$pngref" 16 16
done
unset PIPELINE_ORDER
cmake -S . -B build -DZERO_LLAMA_CPP_DIR=
```

Local timing files are in `build/vl-perf/`. The benchmarks retain the
resident-expert and zero-read gates. Verify that every text JSON result has
`runtime.max_expert_cache_slots_per_layer == 0`, `runtime.expert_cache_file == null`
and `runtime.profiling == false`.
