# Qwen4 image input with mmproj

Zero accepts [13 still-image formats](#supported-still-images) in terminal chat,
OpenAI chat completions and the [embedded web UI](server.md#optional-embedded-browser-assets).
Wuffs decodes the image into packed pixels in host memory. Zero runs the
vision tower, merger and language decoder in the same Level Zero context.
Projected rows remain on the device through prompt processing.

**Scope.** This implementation targets Qwen4-35B-A3B and its Qwen3-VL merger
without DeepStack. It requires the usual first model shard and PLE table, plus
a separate projector. Other projectors and video are unsupported.
The projector handles still images. Audio uses the separate
[ASR model](../src/qwen-asr/README.md).
Without `--mmproj`, Zero skips projector weights, kernels and scratch allocations.

**MTP.** Combine `--mmproj FILE` with `--draft` in the CLI or server. The
built-in MTP block proposes up to three text tokens after the visual prompt.
Use `--spec-draft-n-max 1` or `2` to lower the limit. The target checks
each proposal with the image position map and the same attention arithmetic
as ordinary visual decoding. Visual requests verify individually. The draft
block does not accelerate the vision tower. Short replies can take longer
because the first use of each verification width records a GPU graph.
DFlash2 and n-gram lookup remain unavailable with a projector.

**KV cache.** FP32 is the default. Pass `-ctk nvfp4 -ctv nvfp4` together
with `--mmproj` in the CLI or server to reduce decoder memory. Each 256-value
key or value row then occupies 144 bytes instead of 1,024. The sparse
attention index stores pooled keys in E4M3. The projected image embeddings,
raw index history and recurrent state stay FP32. Both cache formats use
the same image coordinates for rotary attention. Generated answers can
differ between formats.

Dense and sparse vision attention use the FP32 vision summation order
after decoding each packed key. Each SIMD8 lane takes every eighth group of
four channels. The text-only NVFP4 schedule takes 32 consecutive channels
per lane. Using the text schedule for images changed the blue–red–blue
answer to “blue blue red” even though every inspected KV byte matched
the CPU encoder.

On Arc 140T with UD-IQ4_XS, BF16 PLE and 64 cached experts per layer,
both image orders and the middle-color follow-ups passed with NVFP4,
including the [two-slot HTTP check](../tests/vision/check_native_http.sh).
A separate one-slot diagnostic rounded keys and values with the CPU
NVFP4 reference after each FP32 vision cache write, then ran ordinary
FP32 attention. All ten logit vectors across the two orders and one
follow-up matched the packed vision path bit for bit. These short prompts
exercise dense attention. The [kernel test](../src/layers/kv_attn_test.cpp)
compares both dense and sparse partials with FP32 attention over the
same decoded values.

## Vision traces

Trace an image separately or alongside text processing. To export all three
phases in one run, use

```sh
scripts/trace_graph.sh -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  --image "$IMAGE" -p 'Describe the image.' -n 8 --expert-cache-max-slots 0 \
  --trace vision,prefill,decode --trace-graph build/trace
```

For just `build/trace/vision.mmd`, use `scripts/trace_graph_vision.sh` with
the same model, image and prompt arguments. Open the file in
[`mermaid_viewer.html`](../scripts/mermaid_viewer.html). The graph groups
each projected image by its one-based input number and merged grid. It shows
GPU resize when selected, patch embedding, 27 blocks and the merger.
The wall timer includes cache lookup, CPU image work and decoder handoff.
GPU timings cover recorded kernels. The decoder embedding overlay remains
in `prefill.mmd`.

The summary counts visual tokens across all image occurrences. Only cache
misses dispatch the tower. A follow-up without attachments leaves the last
vision graph in place. A new first turn after `/reset` can replace it with a
cache-only summary. Set `ZERO_COUNTERS=0` to collect timestamps without hardware
counters. Keep tracing separate from performance runs.

## Build and run

Use the [normal build prerequisites and model paths](../README.md#run-qwen4).
Set `IMAGE` to a local JPEG for the examples.

```sh
IMAGE=/path/to/image.jpg
CMAKE_BUILD_PARALLEL_LEVEL=4 ./scripts/build.sh

MMPROJ="$MODEL_DIR/mmproj-F16.gguf"
./build/zero download --repo unsloth/Qwen4-35B-A3B-GGUF \
  --file mmproj-F16.gguf --output "$MMPROJ"
./build/zero -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  --image "$IMAGE" --expert-cache-max-slots 0 \
  -p 'Describe the image in one sentence.' -n 64

./build/zero serve -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  -ctk nvfp4 -ctv nvfp4 --draft --expert-cache-max-slots 0 -c 4096 --port 8080
```

Pass `-DZERO_BUILD_WEB_UI=OFF` for CLI and HTTP only. The optional
`-DZERO_LLAMA_CPP_DIR=/path/to/llama.cpp` enables separate reference capture
tools. The production executable needs neither llama.cpp nor oneAPI.
The examples keep all experts in unified RAM. Allow extra space for image input
because the current `--fit` estimate excludes the projector and its scratch space.

Repeat `--image FILE` to attach files in order to the first user turn. In
interactive chat, `/reset` starts again with those files. CLI image requests
reject persistent prompt caches. Text-only HTTP requests still work on the
vision server.

### Supported still images

| Input | Extensions | Data URL MIME types |
|---|---|---|
| PNG | `.png` | `image/png` |
| JPEG | `.jpeg`, `.jpg`, `.jpe` | `image/jpeg` |
| Single-frame GIF | `.gif` | `image/gif` |
| Still WebP | `.webp` | `image/webp` |
| BMP | `.bmp` | `image/bmp`, `image/x-ms-bmp` |
| TGA | `.tga` | `image/x-tga`, `image/x-targa` |
| Binary Netpbm P5 or P6 | `.pgm`, `.ppm`, `.pnm` | `image/x-portable-graymap`, `image/x-portable-pixmap`, `image/x-portable-anymap` |
| QOI | `.qoi` | `image/qoi`, `image/x-qoi` |
| Monochrome WBMP | `.wbmp` | `image/vnd.wap.wbmp` |
| ETC2 in PKM | `.pkm` | `image/x-pkm` |
| Handsum | `.handsum` | `image/x-handsum` |
| Still NIE | `.nie` | `image/x-nie` |
| Signature-prefixed ThumbHash | `.thumbhash` | `image/x-thumbhash` |

Handsum and ThumbHash provide reconstructed previews. Their decoded dimensions
determine the token count. Animated GIF, WebP and NIA inputs are rejected.
Recognized CLI filename extensions and HTTP MIME types must agree with the
bytes, including when a previous request has already cached the image.

The browser sends the original files for the 11 additional formats, even
when it cannot display them. This preserves animation for server-side rejection.
The browser size cap applies to PNG and JPEG. JPEG orientation handling is unchanged.

### Browser and API

Open [Chat](http://127.0.0.1:8080/), choose **Add files**, attach a picture,
check the preview, enter a question and press **Send**. The client reads
`/props` → `modalities.vision` to enable images and the mobile camera.
`/v1/models` also lists `image` under `architecture.input_modalities`.
History is stored in the browser. Follow-ups resend prior images, so the
whole conversation must fit the body and context limits.

This sends the same kind of request from a shell without putting the image
on the command line.

```sh
{
  printf '%s' '{"messages":[{"role":"user","content":[{"type":"image_url","image_url":{"url":"data:image/jpeg;base64,'
  base64 -w0 "$IMAGE"
  printf '%s' '"}},{"type":"text","text":"Read the headline."}]}],"temperature":0,"max_tokens":32}'
} | curl -sS http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' --data-binary @-
```

- Only user messages accept `image_url` parts. Supply inline base64 data URLs
  with a [supported MIME type](#supported-still-images). The server never fetches a URL or reads
  a client-specified file path. The decoder checks the bytes and dimensions.
- At most eight images across the request, 16 MiB per file, 32 million pixels
  and a maximum aspect ratio of 200 to 1. The HTTP transport also limits the
  **entire JSON body to 8 MiB**, including base64 overhead and history.
- The resize target is at most 1,024 merged rows per image, bounded by the
  configured context. The expanded prompt must leave room for generation.
  `/v1/chat/completions/count_tokens` and `/apply-template` use cached grids
  or preprocess unique misses. They expand the same placeholders without
  running the vision tower.
  Plain `/tokenize` operates on text.

## Implementation and invariants

1. [Projector startup](../src/qwen-vl/projector.cpp) validates the GGUF
   architecture, merger, output width, DeepStack flags, special tokens, PLE
   image ID, normalization constants and all 334 tensor layouts. The
   [loader](../src/qwen-vl/weights.cpp) uploads weights through a reusable
   3 MiB staging buffer in the decoder's context.
2. [Request parsing](../src/serve/request.cpp) separates compressed bytes
   from the ordered placeholders seen by the template. The projector serializes
   its mutable tower workspace and recordings across HTTP workers. The
   [batch planner](../src/qwen-vl/projection_batch.cpp) validates the expanded
   prompt before encoding each unique miss. It publishes only after all
   projections pass the GPU finiteness check. Exact compressed-byte matches
   reuse the validated grid and immutable FP32 rows. The
   [LRU cache](../src/qwen-vl/projection_cache.cpp) retains at most 16 entries
   and 64 MiB of keys and device rows. A 128 MiB live limit includes pending
   writes and evicted entries still pinned by requests. Text bypasses the tower.
3. [Prompt planning](../src/model/vision.cpp) expands each framed image pad
   to one ID per merged row. The IDs remain visible to PLE. Each physical
   slot carries a four-word record `(time, height, width, row)`. Row zero
   preserves text. Positive rows index the projected vectors starting at one.
   A grid at logical position B uses `(B, B+y, B+x)` in row-major order.
   The next text position is `B + max(width, height)`. A 20 by 15 image
   occupies 300 physical slots and advances the logical position by 20.
   The map covers generated tokens too.
4. [Vision execution](../src/runner/vision.cpp) copies each unique device row
   allocation once into stable decoder storage and uploads the position map.
   Repeated images reuse offsets in that private map while the prompt retains
   its original logical row numbers and rotary coordinates. The slot reuses
   up to three recorded widths. With resident experts, a reset can retain
   those commands and their device allocations for the next image if the
   embeddings fit in one prefill chunk. Reset clears sequence state. Each
   upload replaces the full position map and every referenced image row.
   Growing a buffer invalidates the commands before its address changes.
   The [embedding kernel](../studio/vision_embed/vision_embed.cl) overlays each
   image row across all four residual streams after text embedding. The
   [attention](../studio/vision_attn_prep/vision_attn_prep.cl) and
   [QSA](../studio/vision_qsa_keys/vision_qsa_keys.cl) variants use the three
   interleaved axes for 32 rotary pairs with sections `[11,11,10,0]`.
   KV writes still use physical slots. A pooled QSA key uses the coordinates
   of the first token of its four-token block. The ordinary text graphs
   retain their original kernels. Multi-slot vision servers group prefill
   layers into one command list per width to reduce GPU queue memory.
   Expert activity reads the counts already produced by these command lists.
5. [Session isolation](../src/serve/generate.cpp) keeps the live KV and
   recurrent state for a strict extension of the consumed tokens. The same
   slot must have exactly the same ordered compressed image bytes and grid
   spans from the same loaded projector. The [HTTP lease](../src/model/vision_cache_identity.cpp)
   owns the original compressed inputs, expanded tokens, positions and
   shared device row references while the request waits. An eviction from
   the projector LRU cannot invalidate these buffers. The session tracks
   host storage separately from the projection cache's live limit. The queue is
   bounded by HTTP worker count and request and grid limits. Count and
   template requests acquire no lease.

   [Upload](../src/runner/vision.cpp) uses the [synchronous Level Zero
   command list](../src/ze/context.cpp). Once the copies finish, or
   a valid continuation skips upload, the session releases the host
   prompt and keeps the grid spans and a shared reference to the original
   compressed bytes. The last reference releases their charge. Cancelling
   before admission releases the entire request. The CLI keeps its
   input files in memory for `/reset` and uploads directly without queueing.

   Before decoding the first reply token, the slot can
   keep one host copy of recurrent state at the prompt boundary. It uses
   the existing checkpoint count, byte and free-memory limits. If rendering
   the reply changes its tokenization, the slot can restore this snapshot,
   keep the matching KV rows and replay the new suffix. Without space for
   the snapshot, only strict extensions can hit. Earlier edits, reordered
   or new images, text-only turns, cancellation and errors discard visual state.
   Slot selection uses the same match rule. Visual state stays out of
   token-only checkpoints, saved slots and joint decode.
6. Visual prompts send the complete final chunk to the selection pass.
   A 48-token prompt runs once at width 48. Previously the last token was
   split off for text checkpointing, leaving 40 batched and eight scalar
   rows. The [vision scheduler](../src/runner/prefill.hpp) now appends a
   partial final tile to the preceding batch when both use the same
   attention mode. For example, 332 tokens run in one graph with 336
   projection rows. Embeddings, expert routing, recurrent updates and KV
   writes see only the 332 live rows. If adding a tail would switch the
   full tiles from dense to sparse attention, the scheduler keeps the
   original full tiles together and splits the tail at the transition.
   Text-only chunk selection is unchanged. For single-token visual decode,
   see [expert residency](#expert-residency-after-image-prefill).

## How other engines keep image input fast

These are source observations from the checkouts under `~/workspace`. Paths
below are relative to each repository at the indicated revision. They describe
mechanisms and constraints. They do not establish comparative throughput.

### vLLM · `de5288c690f70872de0bf3be58e6498661351c51`

- `vllm/models/qwen4_exp/xpu/model.py` keeps raw IDs for the Qwen4 language
  model and merges projected rows before residual stream expansion.
  `vllm/model_executor/models/qwen3_vl.py` caches rotary grid indices by
  height, width and merge size, reuses trigonometric tables, interpolates
  learned positions, and supplies packed sequence boundaries to the selected
  vision attention backend. Packed boundaries avoid padding every image to
  the largest one and prevent attention across images.
- `vllm/multimodal/cache/{lru,shm}.py` caches processor results and can save
  interprocess copies. Separately, `vllm/v1/core/encoder_cache_manager.py`
  tracks encoder outputs by identifier, capacity in rows and live references.
  Unreferenced entries are eligible for eviction. A processor hit alone
  cannot eliminate a vision forward pass.
- `vllm/v1/core/sched/scheduler.py` budgets encoder compute and cache capacity,
  deduplicates inputs and can defer work. `vllm/v1/worker/gpu/mm/encoder_runner.py`
  batches compatible inputs, restores order, and gathers only the embedding
  slices touched by the current prompt chunk. Decode-only steps skip this work.
  `vllm/v1/core/kv_cache_utils.py` includes media identity and position in
  prefix keys. That extra identity matters even with an encoder cache.
- `vllm/v1/worker/encoder_cudagraph.py` optionally captures selected token
  budgets and falls back to eager execution. The transferable idea for Arc
  is reusing recorded command lists for common shapes.

### llama.cpp · `191ce2bbe06fb680b0a962145f38b15ccb3e9212`

- `conversion/qwen4exp.py` uses the Qwen3-VL vision path. The decoder in
  `src/models/qwen4exp.cpp` retains PLE image IDs and uses the first position
  for pooled keys. `tools/mtmd/mtmd-image.cpp` resizes on the patch/merge
  grid and bounds the pixel budget. `tools/mtmd/models/qwen3vl.cpp` groups
  spatial neighbors, interpolates positions and computes QKV together,
  then takes views of that projection.
- `tools/mtmd/mtmd-subcontext.cpp` checks the backend when reserving the
  graph and selecting Flash Attention. The SYCL tree has an attention tile
  specialization for head width 72 under `ggml/src/ggml-sycl/template-instances/`.
  The tested tower has 1,152 channels and 16 heads. The local run reported
  SYCL0, Flash Attention enabled, 823 nodes and one graph split. This log
  does not identify which low-level kernel actually ran.
- `tools/server/server-context.cpp` estimates projector memory before model
  placement and looks ahead for compatible image chunks within a budget.
  **The Qwen3-VL graph in this checkout fixes batch size at one.** The
  generic batch API cannot by itself combine these images. Check the
  graph's batch support and shape checks before planning an encoder batcher.
- `tools/mtmd/mtmd-helper.cpp` computes a SHA-256 media identity.
  `tools/server/server-common.cpp` compares image IDs and lengths and
  advances across a whole matching chunk. This lets a safe prefix hit
  bypass work on follow-ups with an unchanged image.

### Strata · `51c71e19b53e8628e2c54809a497d2d75525a7c5`

In `engine/src/q4lite/sycl/port/sycl/q4_sy_glue.cpp`, `vision_gpu_upload`
keeps weights in a device arena. `vision_gpu_encode` reuses QKV scratch for
patch input and limits the MLP work buffer to 4,096 patch rows.
`vit_attention` streams tiles of eight queries and 64 keys, pads the 72-wide
key rows to stride 73 and updates the maximum and normalization online.
This avoids a full patch-by-patch score allocation. The final FP32 result
still crosses a synchronized host boundary. The separate Q4 loader in
`engine/src/q4lite/q4_vision.hpp` also illustrates lazy loading and the
memory versus cold-start trade-off.

### granit · `007731b70f02ef0e036abf8fd9b6dc5301442f4c`

`src/vision/encoder_cuda.cu` reuses working storage and a rotary table.
`src/vision/vision_kernels.cu` combines bias, rotary and head layout in
the QKV epilogue, combines bias with GELU or residual addition, and uses
tiled online attention with padded shared storage. Diagnostic readbacks
can synchronize the stream. The useful ideas for Zero are fewer full-buffer
passes and fewer synchronizations. CUDA warp geometry does not transfer
directly to Arc 140T, whose hardware execution width is SIMD8. The logical
subgroup is selected per kernel.

## Latency on the local Arc 140T

The following measurements used the original mtmd projector. They are
historical baselines for the native integration.

Use [the resident benchmark](#uncached-images-with-resident-experts) for
performance comparisons. Earlier experiments below include streamed expert
configurations. Their timings include expert misses and transfers. In particular,
the historical 16-slot PP512 results cannot serve as normal text baselines.

### Original baseline

These are unprofiled, single-client observations before the improvements.
The server used the README's UD-IQ4_XS model and Q8_0 PLE, the F16 projector,
one slot, `-c 1024 --expert-cache-max-slots 16`, and the default optimized
CMake build. Each request sent one image followed by “Describe the image in
one sentence.” with temperature zero and one output token. All eight requests
had zero cached tokens and zero slot queue time. For each size, send four
identical requests and call the count endpoint after each. Run the solid red
PNG first, then `tools/mtmd/test-1.jpeg` on the same server. The warm figures
are independent medians of the last three requests per size.

| Input | Visual rows | Total prompt tokens | Before slot (ms) | Prompt stage (ms) | First token (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| 128 × 128 PNG, first request after startup | 16 | 48 | 5,889 | 2,951 | 8,841 |
| 128 × 128 PNG, warm | 16 | 48 | 35 | 2,378 | 2,414 |
| 640 × 480 JPEG, first use of this shape | 300 | 332 | 378 | 3,595 | 3,973 |
| 640 × 480 JPEG, warm | 300 | 332 | 301 | 3,533 | 3,838 |

Read `wait_ms`, `queue_ms` and `ttft_ms` from the matching entry in
`GET /requests`, and `timings.prompt_ms` from the completion. Here
`wait_ms - queue_ms` includes rendering, image preprocessing, GPU projection
and host staging. It is an upper bound on the part an encoder cache could
save in these runs. The prompt stage includes sequence reset, upload, graph
construction, expert loading, prefill and first selection. No individual
kernel cost can be inferred from that total. The first request also pays
lazy initialization. The first JPEG already had a warm server. These
observations are a baseline on one configuration, with no speedup claim.

### A prompt length worth investigating

On a fresh server with the same settings, the same red PNG and the same
question, adding a single token (a space followed by `A`) changed the prompt
stage substantially. The order was 48, 49, 49, 48, 48, 49, 49, 48 total tokens.
Excluding the first cold request, the three 48-token runs took 2,347–2,350 ms
(median 2,350 ms). The four 49-token runs took 1,512–1,680 ms (median 1,585 ms).
Every request had zero queue time and zero cached tokens.

The 765 ms median gap is consistent with the scalar tail described below.
Changing the prompt can also change expert routing. A controlled comparison
must hold the exact inputs fixed and change only the chunk schedule. There
is no reason to pad user messages as a workaround.

### Isolated experiments

Run [benchmark_mmproj.sh](../scripts/benchmark_mmproj.sh) against a fresh,
idle server for each binary. Use the same settings as above, three output
tokens, seed 42, one discarded round and three measured rounds. Supply
128 × 128 solid red and blue PNG files and the llama.cpp newspaper JPEG.
The script outputs one JSON row per request and checks the request ID and
zero slot wait. The follow-up includes the preceding assistant reply.

```sh
ZERO_URL=http://127.0.0.1:8080 scripts/benchmark_mmproj.sh red.png blue.png "$IMAGE"
ZERO_URL=http://127.0.0.1:8080 scripts/benchmark_mmproj.sh --replay red.png
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 16 -p 48 -n 8 -r 3 --seed 42 -o json
```

Stop the server before running the standalone text throughput guard.
The measurements below show cumulative builds. Compare adjacent rows for
the effect of each change. HTTP columns are warm median time to first
token in milliseconds. The last two columns are mean text tokens per second.

| Build | Red 48 | Red 49 | JPEG 332 | Follow-up 351 | Blue 48 | PP48 | TG8 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Initial | 2,429 | 1,623 | 4,052 | 4,568 | 2,549 | 42.23 | 7.58 |
| Final chunk batching | 1,472 | 1,637 | 3,986 | 4,500 | 1,597 | 42.26 | 7.60 |
| Live visual prefix reuse | 1,497 | 1,667 | 3,979 | 1,226 | 1,625 | 43.00 | 7.60 |
| Prompt boundary snapshot | 1,495 | 1,657 | 3,991 | 1,222 | 1,618 | 42.88 | 7.58 |
| Projected row cache | 1,473 | 1,683 | 3,686 | 908 | 1,589 | 42.90 | 7.59 |

From the live prefix build onward, each newspaper follow-up reused 334 of
351 tokens. The other requests reported zero cached tokens. All builds
returned the same generated text for each request.

The snapshot matters when a generated answer is encoded differently
in the next request. A separate test used the red PNG and “Which color
is this? Reply with one English word.”, then the returned “red” and
“Repeat that color.” with a 16-token limit. Across three warm pairs,
median follow-up latency fell from 2,345 to 906 ms. The server reused
52 of 69 tokens instead of zero. Both builds answered “red” on every turn.

The row cache reduced median pre-slot time for a repeated newspaper JPEG
from 325 to 5 ms. The 332-token prompt still had to run in full. On the
follow-up, both caches hit, reducing latency by a further 314 ms. A new
image still pays for projection.

A separate real-model check compared the complete first-selection logits
for the split and combined input schedules. All 248,320 float bit patterns
matched on both the 48- and 332-token fixtures. Small differences in the
unaffected rows should be treated as measurement variation.

### Experiment dropped after the throughput check

I tested keeping the largest device buffers and four recorded vision
graphs per slot across resets. The candidate invalidated its graphs on
allocation growth and replaced the complete position map on each upload.
In two runs with reversed order, every warm image median improved. The
48-token request fell from 1,473 to 1,423 ms and from 1,469 to 1,424 ms.
The newspaper prompt fell from 3,686 to 3,612 ms and from 3,720 to 3,592 ms.

The unprofiled text guard showed a repeated loss in prompt throughput.
Each cell below is the mean of three repetitions in tokens per second.

| Comparison | PP48 without reuse | PP48 with reuse | TG8 without reuse | TG8 with reuse |
| --- | ---: | ---: | ---: | ---: |
| First | 42.90 | 41.90 | 7.59 | 7.56 |
| Reversed | 42.67 | 38.23 | 7.59 | 7.59 |
| Back to back | 42.82 | 39.35 | 7.85 | 7.63 |

The text path never invokes the visual graphs. These measurements do
not identify the cause. This four-graph experiment was dropped. The later
[resident implementation](#uncached-images-with-resident-experts) limits
retained storage and leaves streamed sequences on the original reset path.

The final rebuild without graph reuse also showed variability. Its first
run after the real-model check measured 39.23 PP48 and 7.56 TG8. A fresh
back-to-back comparison of the initial and retained binaries measured
42.69 versus 42.66 PP48 and 7.61 versus 7.59 TG8. The evidence supports
the image latency gains. It does not show a text throughput gain.

### Short visual batches

A new comparison used the projected row cache build as its baseline.
Both servers used the same fixtures, seed, output limit and slot settings
as the isolated experiments above. The only scheduling change was grouping
the last two to seven visual prompt rows. All 20 responses matched in
content, prompt length and cached token count.

| Median time to first token, ms | Red 48 | Red 49 | JPEG 332 | Follow-up 351 | Blue 48 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Scalar tail | 1,457 | 1,621 | 3,710 | 914 | 1,586 |
| Batched tail | 1,482 | 1,622 | 3,456 | 940 | 1,583 |

Only the newspaper prompt in this set had a multi-row remainder. Its
median improved by 254 ms (6.8%). The follow-up processed 17 new rows
after a 334-token cache hit, leaving one scalar row.

To exercise every remainder, the following sweep appends zero through
seven copies of ` A` to the same question. Run it against each fresh
server. Check the actual prompt lengths in the JSON output because a
different tokenizer or template can change them.

```sh
ZERO_URL=http://127.0.0.1:8080 scripts/benchmark_mmproj.sh --tails red.png
```

In this sweep the candidate ran first. All 32 request pairs had identical
generated text, prompt lengths and zero cached tokens. Times are warm
medians over three requests after one discarded round.

| Prompt tokens | Tail rows | Scalar, ms | Batched, ms | Time saved |
| ---: | ---: | ---: | ---: | ---: |
| 48 | 0 | 1,463 | 1,465 | −0.1% |
| 49 | 1 | 1,622 | 1,625 | −0.2% |
| 50 | 2 | 1,902 | 1,703 | 10.4% |
| 51 | 3 | 1,871 | 1,747 | 6.6% |
| 52 | 4 | 1,970 | 1,804 | 8.4% |
| 53 | 5 | 2,159 | 1,856 | 14.0% |
| 54 | 6 | 2,294 | 1,891 | 17.6% |
| 55 | 7 | 2,451 | 1,943 | 20.7% |

#### Normal text throughput

The short text guard ran in baseline, candidate, candidate, baseline
order. Each figure is the mean in tokens per second over six unprofiled
samples per build. The standalone build omitted both mtmd and the UI.
The linked build ran without a projector argument.

| Build | PP48 before | PP48 after | TG8 before | TG8 after |
| --- | ---: | ---: | ---: | ---: |
| Standalone | 42.90 | 42.82 | 7.73 | 7.59 |
| Linked | 42.65 | 42.56 | 7.72 | 7.58 |

The eight-token decode means were about 1.8% lower in both builds.
Individual three-sample runs had standard deviations of 0.24 to 0.33
tokens/s. The linked pair immediately after the newspaper tests measured
42.43 to 42.72 PP48 and 7.82 to 7.56 TG8. To check for a sustained
change, repeat with a longer prompt and generation.

```sh
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 16 -p 128 -n 32 -r 3 --seed 42 -o json
```

| Linked build, three repetitions per run | PP128 before | PP128 after | TG32 before | TG32 after |
| --- | ---: | ---: | ---: | ---: |
| After the length sweep, candidate first | 76.79 | 68.11 | 8.47 | 8.47 |
| Back to back, baseline first | 69.39 | 76.92 | 8.47 | 8.47 |
| Back to back, candidate first | 76.77 | 74.55 | 8.49 | 8.70 |
| Mean across all nine samples | 74.32 | 73.19 | 8.48 | 8.54 |

PP128 varied substantially in both binaries and the difference reversed
with run order. The short decode drop did not persist at 32 tokens.
No GPU kernel changed. The standalone and linked builds each had matching
host instruction sequences before and after the change in `prefill_impl`,
`chunk`, `step`, `submit`, `select` and `select_logits` after normalizing
addresses. The measurements cannot rule out a small text regression.

### Which kernels merit investigation?

A separate timestamped Level Zero run on the 332-token newspaper prompt
recorded 1,037 ms of GPU dispatches. `moe_iq4xs_joint` used 273 ms and
`moe_q4k_f16` 127 ms. Next were `q8_xmx_a16` and `dense_q5k_prefill` at
about 89 and 88 ms. The first decode step recorded 64 ms, led by
`moe_iq4xs_joint` at 16.2 ms, `q8_xmx_row` at 9.9 ms and `dense_q5k_row`
at 8.4 ms. Profile expert traffic and stalls alongside these kernels.
`vision_embed`, visual attention preparation and visual QSA key preparation
together took about 3.2 ms of prompt dispatches. Optimizing those three
first would have little impact. These totals exclude host and encoder
work and are diagnostic only.

### MoE dispatch for short batches

This experiment measured the [packed graph](../src/runner/prefill_record.cpp).
The [later single-row change](#expert-residency-after-image-prefill)
bypasses most of this graph during visual decode. With streamed experts, the
planner pins active hits and assigns misses to free or inactive slots.
Even under memory pressure the [cache](../src/runner/expert_reclaim.cpp)
retains at least as many slots per layer as one token can select.
Consequently, after `expert_lists` moves the routes for a single live row
to slot order, both projections over the overflow lists would have no work.
Omit that pass. Two live rows can exceed the guaranteed capacity, so keep
both passes even when the configured cache is large.

The Q4_K down kernel processes 32 entries per X group. Each expert occurs
at most once per token, so the second group can be omitted for up to 32
live rows, including partial tiles. For longer prompts the two groups
still alternate chunks. Ordinary text generation uses separate kernels.

This diagram covers the streamed projections after layer zero. Layer zero
uses the A16 gate/up kernel and follows the same overflow rule.

```mermaid
flowchart TD
  split["expert_lists"] --> rows{"One live row?"}
  rows -->|Yes| cached["moe_iq4xs_joint · cached slots"]
  rows -->|No| overflow["moe_iq4xs_joint · overflow"]
  overflow --> down["moe_q4k_f16 · overflow"]
  down --> cached
  cached --> result["moe_q4k_f16 · cached slots"]
```

To export the actual dispatch order, barriers, timing and grid sizes,
run the following separately from the throughput measurements. Open
`prefill.mmd` or `decode.mmd` in the [Mermaid viewer](../scripts/mermaid_viewer.html).

```sh
./build/zero -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  --image "$IMAGE" --expert-cache-max-slots 16 \
  -p 'Describe the image in one sentence.' -n 3 --seed 42 --temp 0 \
  --trace prefill,decode --trace-graph build/moe-trace
```

On Arc 140T with Qwen4 35B A3B IQ4_XS, the 332-token image trace went
from 78 to 39 joint launches and 80 to 40 down launches per decode step.
The table gives mean GPU milliseconds per step summed over layers in a
separate three-step profile. Each isolated run changes just the named
projection. The combined run also omits layer zero's empty A16 pass.

| Dispatch change | Joint gate/up (ms) | Q4_K down (ms) |
|---|---:|---:|
| Baseline | 16.46 | 6.64 |
| Skip empty joint launches | 15.52 | 6.53 |
| One Q4_K group for short lists | 16.41 | 5.72 |
| Also skip empty Q4_K launches, leave joint unchanged | 16.65 | 5.04 |
| Combined | 15.80 | 5.06 |

The baseline and combined runs produced byte-identical FP32 logits
after prefill and each of three decode steps for the image and for
128- and 512-token text inputs.

For the unprofiled CLI comparison, use the same image and cache options
with `-p 'Describe the details of the image in 200 words.' -n 40 --seed 42
--temp 0` and omit both trace flags. Each process handled a 338-token
prompt. Run baseline, joint only, down only and combined, then reverse
the order. All eight replies matched byte for byte.

| Dispatch change | Mean prompt time (s) | Mean generation (tokens/s) |
|---|---:|---:|
| Baseline | 3.992 | 6.904 |
| Joint only | 4.096 | 7.009 |
| Down only | 4.053 | 7.000 |
| Combined | 4.144 | 7.111 |

Generation improved by 3.0% in this small sample. The combined run
spent 0.15 s longer in prefill on average. Most of the prompt uses
the unchanged long-list path. These measurements do not establish an
improvement in time to first token.

The text guard ran without a projector or image, with the same cache and
seed as above. Each row gives mean tokens/s over three samples per
invocation, in both run orders. PP128 includes two invocations per build
with the candidate object linked separately and two more per build with
the final CMake executable. The other rows use two per build.

| Text-only `zero bench` | PP before | PP after | TG before | TG after |
|---|---:|---:|---:|---:|
| `-p 128 -n 16` | 74.47 | 74.56 | 8.155 | 8.042 |
| `-p 32 -n 8` | 33.11 | 32.97 | 7.737 | 7.599 |
| `-p 32 -n 64` | 31.60 | 33.09 | 8.791 | 8.801 |

Short generation means fell 1.4–1.8%. The difference did not persist at
64 generated tokens. PP128 ranged from 68.46 to 76.94 tokens/s across
invocations, with the low runs occurring in both builds. A small
regression cannot be excluded. All 137 GPU binaries matched the baseline.
After address normalization the final build also matched the original
host instructions in `prefill_impl`, `chunk`, `step`, `submit`, `select`
and `select_logits`. The grid selection happens during graph recording.

Two other candidates passed the same logit check but lost throughput
in normal mode. Overlapping IQ4_XS scale extraction with the first SLM
gathers took PP512 from 180.96 to 178.29 tokens/s. Four Q4_K groups for
long lists improved the isolated 512-token route replay by about 4% but
delivered 177.07 tokens/s end to end. Both were discarded. These were
unprofiled `zero bench` runs with `-p 512 -n 16 -r 3 --seed 42`, two
invocations per variant, with the same model, PLE and 16-slot cache.

### Merging the last visual tile

The 0.15 s image prefill increase in the MoE experiment did not repeat.
Reversing the order on the same 338-token request gave 4.166 s before
the MoE change and 4.164 s after, averaging two runs each. The
[CLI timer](../src/cli/chat_session.hpp) starts after the projector
has encoded the image and uploaded the visual inputs. It includes
graph creation, expert loading and execution of the language model.
The first experiment alone cannot establish what caused the difference.

The split schedule did have a measurable cost. It processed 336 rows,
then visited all 40 layers again for two more rows. Separate diagnostic
runs timed graph creation, chunk execution and expert cache service.
Cache service is part of chunk execution. The figures below exclude
the output head and selection.

| Schedule | Graph setup (ms) | Chunk (ms) | Of which expert service (ms) | Expert requests | Experts read |
|---|---:|---:|---:|---:|---:|
| First 336 rows | 16 | 3,735 | 2,793 | 40 | 6,730 |
| Last 2 rows | 20 | 414 | 195 | 40 | 398 |
| All 338 rows together | 15 | 3,663 | 2,744 | 40 | 6,739 |

With the MoE improvements enabled in both builds, the new schedule
used one 338-row graph and 344 rows of projection scratch. Unprofiled
CLI runs used the same newspaper JPEG, question, 16-slot cache and
40-token limit as above. The order was merged, split, split, merged.
All four replies matched byte for byte.

| Schedule | Prompt times (s) | Mean prompt (s) | Mean generation (tokens/s) |
|---|---|---:|---:|
| Split | 4.068, 4.018 | 4.043 | 7.078 |
| Merged | 3.688, 3.700 | 3.694 | 6.949 |

Prefill took 8.6% less time. Generation averaged 1.8% lower in this
small sample. Grouping routes over the whole prompt can leave different
experts in the cache. In the diagnostic runs, the first subsequent
decode needed 270 expert reads after merging versus 163 after splitting.

For the text guard, run the following without an image or projector.
Both builds used the same kernel binaries. Each figure is the mean of
six unprofiled samples, with the run order reversed for the second pair.

```sh
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 16 \
  -p 128 -n 32 -r 3 --seed 42 -o json
```

| Text only | Split build (tokens/s) | Merged build (tokens/s) |
|---|---:|---:|
| PP128 | 76.37 | 76.82 |
| TG32 | 8.48 | 8.50 |

These small differences are within run-to-run variation. Text uses its
original graph widths. The assembly of the six text functions listed
above also matched after normalizing addresses.

An additional split-versus-merged check used the 338-token request and
extended it with deterministic text token IDs to 513 and 1,023 tokens
in a 1,024-token context. All 248,320 logits and the selected token
matched bit for bit both at the prompt boundary and after one decode.

### Expert residency after image prefill

The merged prompt still ran in one pass. Its 338 rows selected 6,739 distinct
layer/expert pairs. With 16 slots per layer the frequency ranking favored
experts used by many patches. The question at the end of the prompt selected
different experts. The first decode missed on 270 of its 320 routes.

Two independent changes address that transition.

* **Cache placement.** For streamed visual batches with power-of-two top-k,
  [vision_expert_rank](../studio/vision_expert_rank/vision_expert_rank.cl) reads
  the last route in each nonempty, token-ordered list. The most recent
  token wins, with frequency breaking ties. The low 11 bits fit a count
  of 1,024. The score reuses router logits after selection. Only the
  planner reads it. Active hits remain pinned, overflow still runs, and
  packing and activity reporting see the original counts. Other top-k
  values keep the frequency policy. Ranking applies to each visual chunk,
  so the benefit depends on which slots are available at its start.
* **Single-row execution.** A token's distinct choices fit even at the
  minimum cache size. For 512-wide experts the [visual graph](../src/runner/prefill_record.cpp)
  passes physical slot IDs directly to `moe_iq4xs_row` and `moe_q4k_row`
  in layers 1–39. The weighted sum still uses logical route order. Layer
  zero retains its A16 input. Activity tracking now reads the same logical routes on both paths.
  Separate GPU profiles averaged 15.67 → 13.25 ms for gate/up in those
  39 layers and 4.80 → 3.23 ms for down across all layers over four steps.

The unprofiled CLI used the same Arc 140T, model, projector, 16-slot cache,
newspaper JPEG, seed and 40-token limit as the merged run. The timer
excludes image encoding. Each comparison reversed the run order. Baselines
are the merged build measured in the corresponding block.

| Change | Runs per build | Prompt seconds before → after | Generation tokens/s before → after | Change |
|---|---:|---:|---:|---:|
| Single row alone | 2 | 3.612 → 3.780 | 6.894 → 7.137 | +3.5% |
| Cache placement alone | 2 | 3.711 → 3.734 | 6.946 → 7.044 | +1.4% |
| Both | 4 | 3.753 → 3.743 | 6.971 → 7.284 | +4.5% |
| Both, rebuilt after host cleanup | 2 | 3.765 → 3.763 | 6.948 → 7.314 | +5.3% |

Prompt times varied even in the single-row comparison where both builds
ran identical prefill dispatches. Across the six combined comparisons,
generation averaged 6.964 → 7.294 tokens/s (+4.7%) and prefill held
steady at 3.757 → 3.750 s. All replies matched byte for byte.
A separate comparison matched all 248,320 logits at the prompt
boundary and after each of 39 decode steps in all four builds.

| Streamed expert traffic | Frequency | Last row, then frequency |
|---|---:|---:|
| Prompt reads | 6,739 | 6,739 |
| First decode reads | 270 | 132 |
| Reads over all 39 decode steps | 5,704 | 5,517 |
| Host requests over those steps | 1,515 | 1,508 |

The first token is selected at the prompt boundary. Most of the saved
reads occur in the next two steps. The number of layers needing a host
request barely changed, which limits the gain from ranking alone.

The text-only `zero bench` command above averaged 75.05 → 75.43 tokens/s
for PP128 and 8.58 → 8.53 for TG32 over twelve samples each. The two
blocks of six samples disagreed on generation. The first went from 8.45
to 8.59 and the rebuild went from 8.72 to 8.47. Corresponding samples
read identical numbers of experts. All 137 existing GPU binaries and the
six normalized text functions matched. A small regression cannot be
excluded from these short runs. Increasing `-n` to 64 and repeating in
both orders gave 8.786 → 8.789 tokens/s over six samples per build.
Across all 18 text samples per build, PP128 averaged 75.41 → 75.93.

#### What transfers from the other engines

The following comparisons use the local source revisions. The replay used
the recorded choices of all 40 layers. It initialized slots from the final
16 prompt rows, falling back to prompt frequency for earlier ties, then
held total capacity fixed and changed eviction only. It reproduced the
16-slot LRU read count on the device. The numbers below are simulated
expert reads, independent of GPU timing.

| Policy | 16 slots/layer | 32 slots/layer | 64 slots/layer |
|---|---:|---:|---:|
| Per-layer LRU | 5,517 | 3,652 | 2,138 |
| Per-layer frequency classes | 5,240 | 3,542 | 2,114 |
| One shared LRU pool with the same total slots | 5,943 | 3,752 | 2,041 |

* **vLLM** (`de5288c690`, `vllm/models/flint/ops/moe_gemv.py`) assigns
  work directly to token/expert pairs for small batches. Zero already had
  matching single-row projections. Reusing them with slot indirection
  accounts for most of the measured generation gain.
* **llama.cpp** (`191ce2bbe`, `src/llama-moe-cache.cpp`) combines recency
  and frequency. The replay retained counts across evictions, halved
  them every 128 tokens and weighted victim age by the inverse of the
  frequency class multiplier. At 16 slots this saved 277 reads but
  still needed 1,509 host requests. This models the eviction rule within
  each layer, without copying llama.cpp's allocation across layers.
* **Strata** (`51c71e19b`, `engine/src/program/generate.cpp`) supports
  per-layer allocation and decaying promotion counts. Keeping the current
  per-layer allocation worked better than pooling at the two smaller sizes.
  Its readiness ordering in `engine/src/prefill/mmq_resident_sort.hpp`
  would need independent work on resident experts while misses load.
* **inferzero** (`e029e511`, `zero/xcache.h`) gives bulk prompt misses
  low eviction priority and overlaps staging of the next layer with
  computation. Zero already has transient overflow space. Blindly fetching
  all 256 experts per layer for this prompt would read 10,240 records
  instead of 6,739. Repeating the previous token's choices for decode
  contributes no new records because all eight are still resident.

#### Experimental hit bonus

I also tested a cheaper approximation to frequency-aware eviction. A hit
in a direct-row layer received four extra ticks on its last-use timestamp.
The next access replaces the timestamp, so rewards do not accumulate.
The simulation and the device both gave 5,343 reads and 1,512 requests.
All 40 logit vectors matched. In two reversed comparisons against the
combined build, generation rose from 7.316 to 7.494 tokens/s (+2.4%) and
prefill averaged 3.779 → 3.731 s.

This remains a prototype. Its shared planner changes text eviction too,
and timestamp arithmetic needs a guard near the reserved value at clock
rollover. The staged version keeps the original decode eviction policy.

### Reusing image grids and projected rows

The original projected-row cache ran after bitmap decoding and resizing.
For a red, blue, red request, inserting a missing red image could evict
the cached blue image before the request reached it. The answer was
correct, but mtmd encoded both images. Looking up exact bytes first,
deduplicating within the request and deferring insertions keeps blue
available. The [quality check](#verification) counts one encode in that
case, two on an empty cache and zero on a fully warm cache.

The [preparation benchmark](../src/bench/vision_prepare.cpp) times
`Projector::prepare` on its own. It includes prompt expansion and copying
the projected rows. Model startup, file reads, input tokenization, GPU
upload to the language model and language-model inference are outside the
timer. The benchmark uses a 1,024-token context and prepares one JPEG
before timing to initialize the projector.

```sh
cmake --build build --parallel 4 --target vision_prepare_bench
./build/vision_prepare_bench "$MODEL" "$MMPROJ" tests/vision/red.png \
  tests/vision/blue.png "$IMAGE" >prepare.csv
```

On Arc 140T with the F16 projector, four fresh processes per build ran
in alternating order. The same benchmark object was linked against each
engine library. The table gives median milliseconds. Each process took
one sample of each insertion case and 50 samples of the other cases.
ABA denotes red, blue, red. Count-only calls do not populate the cache.

| Request | Samples per build | Before (ms) | After (ms) |
|---|---:|---:|---:|
| New JPEG after initialization | 4 | 305.514 | 302.184 |
| Cached JPEG | 200 | 3.204 | 0.101 |
| Count ABA before encoding | 200 | 0.136 | 0.090 |
| First encoded ABA | 4 | 106.316 | 102.912 |
| Cached ABA | 200 | 0.138 | 0.0083 |
| Count cached ABA | 200 | 0.133 | 0.00081 |
| ABA with A absent and B next for eviction | 4 | 64.716 | 32.430 |

These are preparation savings. The 338-token image CLI fixture starts
its timer after preparation. In two reversed comparisons per build it
averaged 3.751 → 3.767 s for prefill and 7.343 → 7.378 tokens/s for
generation. All four 40-token replies matched byte for byte.
In a separate correctness run, all 41 full logit vectors across nine
requests matched the previous build bit for bit (40,724,480 bytes).

Text-only controls used Qwen4-35B-A3B UD-IQ4_XS, Q8_0 PLE and 16 streamed
expert slots without a projector. Each value is the mean of six unprofiled
samples per build, with the run order reversed for the second set of three.

```sh
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 16 -p 128 -n 64 -r 3 --seed 42 -o json
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 16 -p 512 -n 16 -r 3 --seed 42 -o json
```

| Text workload | Before (tokens/s) | After (tokens/s) | Change |
|---|---:|---:|---:|
| PP128 | 76.43 | 76.04 | −0.51% |
| TG64 | 8.79 | 8.90 | +1.36% |
| PP512 | 177.23 | 176.27 | −0.54% |
| TG16 | 8.02 | 8.16 | +1.73% |

Both prefill comparisons changed direction when the run order reversed.
The measurements show no consistent text slowdown, though they cannot
rule out a small regression. Expert requests and reads matched in every
paired sample. Only `projector.cpp.o` changed in the engine archive, and
both builds used the same 138 GPU binaries.

### Uncached images with resident experts

Load all 10,240 experts before timing Qwen4-35B-A3B. The Arc 140T runs
here used UD-IQ4_XS, Q8_0 PLE, FP32 KV and the F16 projector. Run each
command on an idle device. Check that the text JSON reports
`runtime.max_expert_cache_slots_per_layer == 0`,
`runtime.expert_cache_file == null` and `runtime.profiling == false`.

```sh
cmake --build build --parallel 4 --target vision_inference_bench zero
./build/vision_inference_bench "$MODEL" "$PLE" "$MMPROJ" build/ze \
  "$IMAGE"
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
  -p 512 -n 128 -r 2 --seed 42 -o json
```

The [image benchmark](../src/bench/vision_inference.cpp) checks residency
before timing and rejects any expert reads or change in the 40 output IDs.
Append `--nvfp4` after the image path to measure packed vision KV. For the
matching text control, add `-ctk nvfp4 -ctv nvfp4` to `zero bench`. The
image tool writes runtime metadata to the first line of stderr and sample
timings as CSV to stdout.
It resets the sequence and changes a JPEG comment for every request. This
forces a fresh decode and projection while keeping the pixels, 300 visual
rows and default 338-token prompt identical. Use `--nvfp4 --sparse` to
extend the same prompt with fixed text to 3,058 tokens on the newspaper
fixture. The tool checks that the prompt crosses the model's sparse attention
threshold and runs one cold and three warm samples in a 4,096-token context.
Preparation includes the vision encoder.
Upload and language model prefill are separate. Prefill selects the first
token and the next 39 forward steps determine the generation rate. Total
time runs from preparation through the last selection.

Keep sample zero separate. With graph reuse, the first preparation
took 6.75 s and the first complete request took 9.36 s after model load.
Command reuse helps subsequent requests on the same slot. A one-shot CLI
invocation still pays for encoder initialization and graph recording.

To isolate the decoder's NVFP4 vision attention, save the baseline kernel
directory before rebuilding. The following comparison uses the kernel names
from commit `8cc2004`. Omit the final two arguments if both builds use the
current names.

```sh
cmake --build build --parallel 4 --target vision_kv_bench
./build/vision_kv_bench "$BASE_KERNELS" build/ze vision_attn_g8_nvfp4 vision_attn_qsa_nvfp4
```

The diagnostic checks all output bytes on identical inputs before alternating
the two kernels. It reports median GPU microseconds across 24 dispatches per
kernel for dense and sparse prefill and decode. Use the unprofiled image
benchmark above to judge the effect on requests.

An unprofiled comparison interleaved six fresh requests per configuration
in one process after the first request. The table shows independent medians.

| Change | Prefill (ms) | Generation (tokens/s) | Total (ms) |
|---|---:|---:|---:|
| Baseline | 615.8 | 22.82 | 2,629 |
| Graph reuse, retained | 595.6 | 23.04 | 2,595 |
| Reuse identical PLE rows only | 602.6 | 22.89 | 2,611 |
| Both | 589.7 | 23.01 | 2,587 |

Graph reuse saved 20 ms of prefill. The generation difference was under
1% and may be noise. The standalone text check averaged four samples per
build in reversed order. PP512 went from 660.78 to 667.38 tokens/s and
TG128 from 24.27 to 24.26. With both changes, the corresponding separate
comparison measured 665.24 to 651.65 PP512 and 24.49 to 24.49 TG128.
The PLE change was dropped because PP512 fell in both orders.

### Resident MoE dispatch experiments

The 338-token image above routes eight assignments per token to 256 experts.
Layer zero uses the A16 path. Across the 39 remaining layers, a separate
activity capture recorded 105,456 assignments. Of 9,984 expert lists, 3,440
were empty, 6,205 fit in one 64-entry tile and 339 needed more than one.
The [joint gate/up kernel](../shaders/qwen4/moe/moe_iq4xs_joint/.text.moe_iq4xs_joint.asm)
checks each list length before building its lookup table or loading weights.

| IQ4_XS grid for this image | Scheduled workgroups | Productive | Early exits |
|---|---:|---:|---:|
| Current, six tiles per expert | 958,464 | 112,944 | 88.2% |
| Compact, bounded at 298 tiles per layer | 185,952 | 112,944 | 39.3% |
| Exact tile count, isolated replay only | 112,944 | 112,944 | 0% |

The compact trial extended the existing GPU grouping scan to emit one
descriptor per active tile into the expired router logits. Every tile
after an expert's first requires 64 prior assignments. This bounds the
tile count at `256 + floor(338 × 8 / 64) = 298` without CPU readback.
Each tile covers 16 output strips. The number of kernel launches stayed
the same. A second version folded the padded activation offset into each
descriptor so the projection could skip a separate lookup.

The first prototype missed later tiles when neighboring SIMD8 subgroups
ran different numbers of loop iterations. Replaying a captured layer's
routes reproduced the failure. Disabling EU fusion for the grouping
kernel allowed those subgroups to branch independently. Both corrected
variants retained the fused grouping and descriptor generation.

The independent Q4_K trial changed the number of X workgroups from two
to four above 96 live rows with resident experts. Each group still owns
32 entries at a time and advances by the group count times 32. No trial
changed the weights or accumulation order. All three measured builds
matched the baseline's 40 complete FP32 logit vectors and selected IDs.

The following comparisons used the resident commands above with three
repetitions per text invocation. Each build ran twice per workload. The
image columns report medians across 12 fresh requests after excluding
the first request of each process. The text columns report means across
six samples. The baseline, Q4_K and compact trials ran in both orders.
The offset variant ran separately afterward.

| Trial | Image prefill (ms) | Image generation (tokens/s) | Text PP512 (tokens/s) | Text TG128 (tokens/s) |
|---|---:|---:|---:|---:|
| Current | 594.0 | 23.08 | 670.06 | 24.41 |
| Compact IQ4_XS | 596.6 | 23.02 | 650.60 | 24.41 |
| Compact IQ4_XS with inline offset | 596.4 | 23.11 | 660.62 | 24.42 |
| Q4_K with four groups | 593.8 | 23.13 | 662.01 | 24.26 |

Keep the current schedule. Both compact grids reduced text PP512 in
both runs. The Q4_K change had mixed results by run order. Its median
PP512 was 671.15 versus 670.95 for the control. A slow sample lowered
its mean, and the 0.2 ms difference in image prefill is too small to
justify a change.

#### What did the empty groups cost?

An isolated replay used the 39 captured route histograms with synthetic
resident weights and activations. It checked output bytes before timing,
rotated the order of the variants at each layer and summed GPU event
times across layers per round. The percentages below are medians of
paired differences over 12 rounds for joint gate/up and eight for down.

| Replay | Median GPU time (ms) | Paired time change |
|---|---:|---:|
| Current IQ4_XS | 141.40 | — |
| Same kernel with twice the X groups | 143.48 | +1.10% |
| Compact IQ4_XS, 298 tiles per layer | 143.10 | +1.02% |
| Compact IQ4_XS, exactly the active tiles | 143.11 | +1.09% |
| Compact with inline offset, exactly the active tiles | 143.36 | +1.12% |
| Current two-group Q4_K | 74.88 | — |
| Q4_K with one group | 75.29 | +1.15% |
| Q4_K with two groups and dynamic stride | 74.58 | +0.03% |
| Q4_K with four groups | 75.99 | +1.67% |

Doubling X added 958,464 early exits without changing any productive
tile. The small extra cost explains why the empty-group percentage is
a poor predictor of speedup. Even with the exact grid supplied offline
and descriptor construction excluded from timing, the compact kernel
did not recover its extra scheduling cost. The replay does not isolate
the contributions of descriptor reads, branching and workgroup ordering.

### Fusing the expert sum and residual update

[moe_hc_pack](../studio/moe_hc_pack/moe_hc_pack.cl) uses one workgroup per
live token. Each native SIMD8 subgroup accumulates the shared expert
and eight routed outputs for 128 channels in slot order. It keeps the
sum in registers for all four residual streams, writes the products for
the following attention layer and computes the four RMS factors with
one workgroup barrier. The original FP32 reduction order stays intact.

For the 338-token image this replaces 38 pairs of dispatches. Each pair
previously wrote 2,048 floats per token and read them once per stream.
The fusion removes about 100 MiB of intermediate stores and four times
that amount of logical reads across those layers. The physical memory
saving depends on cache hits. The layer before PLE and the final layer
still need separate combinations. The [runner](../src/runner/prefill.cpp)
loads the kernel for resident graphs with eight selected experts and
at least 128 live rows. Shorter prompts, streaming, verification and
single-token generation retain their existing paths.

```mermaid
flowchart LR
  shared["Shared expert"] --> fuse{"Eligible FFN with next attention?"}
  routed["Eight routed outputs"] --> fuse
  fuse -->|Yes| combined["moe_hc_pack"]
  combined --> next["hc_down_prefill"]
  fuse -->|No| sum["moe_sum"]
  sum --> block["FP32 block"]
  block --> pack["hc_pack"]
  pack --> next
  block --> other["hc_combine before PLE or output"]
```

The [GPU test](../src/layers/hc_tiled_test.cpp) compares residuals,
packed products, norms and inactive rows bit for bit with the original
two kernels. The first prototype matched the newspaper logits but
failed when the shared value equaled its gate denominator. Reciprocal
multiplication can round away from one in that case. The final kernel
preserves the original exact quotient. It uses 128 registers, 256 bytes
of shared local memory and no scratch.

#### One workgroup per expert and output strip

A separate IQ4_XS trial reused the codebook across all 64-entry tiles
of each expert. The group looped over its own list without a compact
descriptor or an extra launch. This reduced the image grid from 958,464
to 159,744 groups, of which 55,040 still exited on empty lists. Hot
experts lost the option to process several tiles in parallel.

#### Resident throughput

The two trials ran independently against the same staged baseline on
the Arc 140T. All 10,240 experts were in unified RAM before timing.
Both trials reproduced all 40 newspaper logit vectors and selected IDs
exactly, with zero expert reads. The table uses the resident commands
above with three text repetitions per process. The baseline ran in three
fresh processes and each trial in two per workload. Image columns are
medians over six uncached requests per process after sample zero.
Text columns are means over the per-process rates.

| Trial | Image prefill (ms) | Image generation (tokens/s) | Text PP512 (tokens/s) | Text TG128 (tokens/s) |
|---|---:|---:|---:|---:|
| Baseline | 592.45 | 23.10 | 668.67 | 24.45 |
| Fused sum and residual packing | 589.59 | 23.08 | 665.40 | 24.51 |
| IQ4_XS group loop | 596.25 | 23.17 | 606.99 | 24.44 |

The IQ4_XS loop lost throughput in both orders. Its first PP512 run
varied widely, but even its steadier second run averaged only 652.51
tokens/s. Keep the existing six-group schedule for this image.

The fusion reduced median image prefill by 2.86 ms (0.48%). Two samples
above 637 ms in its first run pushed up the mean. Median total request
time moved by less than 1 ms. The generation paths did not change.
In a separate profile, the sum of `moe_sum`, `hc_pack` and
`moe_hc_pack` fell from 60.33 to 55.30 ms. The median PP512 sample
rose from 670.20 to 674.76 tokens/s, but a 630.93 tokens/s sample
pulled the first fused run down.

To check the sensitivity to slow samples, the follow-up used
`zero bench` with `-n 0 -r 10` and either `-p 128` or `-p 512`.
Each build ran twice at each length, reversing the order. The table
shows tokens/s for the 20 measurements per build and length.

| Text prefill | Baseline mean | Fused mean | Mean change | Baseline median | Fused median |
|---|---:|---:|---:|---:|---:|
| PP128 | 469.20 | 471.51 | +0.49% | 472.38 | 473.73 |
| PP512 | 666.28 | 673.10 | +1.02% | 670.97 | 677.73 |

At PP512 the first pair averaged 663.11 and 679.32 tokens/s for baseline
and fusion. The second averaged 669.46 and 666.87 respectively. At PP128
the corresponding pairs were 465.86 and 470.86, then 472.54 and 472.15.
Keep the fusion for long resident batches. The gains are small and
neither text length improved in both orders.

### Further experiments

1. **Expert execution.** Separate device upload, expert I/O and GPU prefill
   with stage timers. Check whether reducing weight traffic on the long
   lists helps both image and text prompts.
2. **First use.** Compare an optional startup warmup against deferred graph
   reservation. Report startup, first request, resident memory and warm
   latency separately. Moving work to startup can help an interactive
   service while hurting one-shot CLI use.
3. **Large images.** Measure device transfers and scratch high-water marks
   before considering direct SYCL to Level Zero sharing. Prove device,
   context, lifetime and event compatibility first. Include projector weights
   and temporary storage in memory fitting.

The tested tower uses 16 × 16 patches and a 2 × 2 merger. At 640 × 480 that
is 1,200 patches, 300 merged rows and 2.34 MiB per copy of the FP32 output
(2,048 channels × 4 bytes per row). At 1,024 × 1,024 it is 4,096 patches,
1,024 rows and 8 MiB per copy. The four-stream residual consumes 32 KiB per
row. Materializing all 16 attention heads' FP32 scores at 4,096 patches
would cost 1 GiB for one layer. Streaming attention avoids that storage
while the attention arithmetic still grows quadratically with patch count.
The current pixel budget is a resource bound. Validate OCR and spatial
grounding separately, especially for small images where mtmd warns about
too few visual tokens.

Compare fixed images, resolutions, history lengths, expert capacity and
concurrency across repeated runs. Include cold and warm starts, identical
and different images of equal size, and mixed text/image traffic. Record
client time to first content, server stage times, decode rate, memory and
cache hit rate. Use [zero bench](inference-benchmark.md) for repeated
unprofiled PP and TG comparisons on the same text fixtures. Collect traces
separately. Require output parity and the repository's throughput gates
before accepting an optimization.

### HTTP mixed traffic and image cache measurements

Run these checks with Qwen4-35B-A3B and all experts resident in unified RAM.
Use the same model, engram, projector, prompts and timing settings throughout.
Choose a nonempty 16 kHz PCM16 speech WAV for `WAV` and a supported image for
`IMAGE`. The cache comparison below uses the red and blue PNG fixtures.

The opt-in tools require the libcurl, OpenSSL and zlib development headers and
libraries. On Ubuntu, the corresponding packages are `libcurl4-openssl-dev`,
`libssl-dev` and `zlib1g-dev`. Enable both media test groups and build the
native benchmark targets:

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON -DZERO_BUILD_QWEN_VL_TESTS=ON
cmake --build build --parallel 4 --target asr_residency asr_http_concurrency vision_http_cache
```

First capture unprofiled text PP and TG evidence, before starting the server.

```sh
build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
  -p 128 -n 32 -r 3 --seed 42 -o json > resident-bench.json
```

For simultaneous transcription, text and image requests, start one server
with both models and two Qwen4 slots. Once it is ready, run the preflight and
the [mixed benchmark](../src/bench/asr_http_concurrency.cpp) from another shell.

```sh
build/zero serve -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  --asr-model "$ASR_DIR" --parallel 2 --expert-cache-max-slots 0 \
  --port 8080 --api-key local-test

build/asr_residency --bench-json resident-bench.json \
  --url http://127.0.0.1:8080 --api-key local-test > mixed-residency-before.json
build/asr_http_concurrency --url http://127.0.0.1:8080 \
  --api-key local-test --wav "$WAV" --image "$IMAGE" \
  --runs 5 --warmups 1 > mixed-http.json
build/asr_residency --bench-json resident-bench.json \
  --url http://127.0.0.1:8080 --api-key local-test > mixed-residency-after.json
```

The mixed benchmark compares isolated requests with waves containing one of
each type, checks responses against the isolated results, and reports latency,
throughput and available chat queue times. Audio queue time is not exposed.
The [residency preflight](../src/bench/asr_residency.cpp) requires bench `runtime.profiling=false`,
`runtime.max_expert_cache_slots_per_layer=0` and `runtime.expert_cache_file=null`,
plus live metrics `zero_experts_loaded=10240` and
`zero_expert_cache_loads_total=0`. The bench JSON and server metrics are
separate evidence. Record the server command and model identity as well.

Stop that server before starting an ASR-free vision-only server with the same
Qwen4 settings. This avoids loading two model copies on the GPU. Use a request
concurrency greater than the two server slots to exercise queueing.

```sh
build/zero serve -m "$MODEL" --ple "$PLE" --mmproj "$MMPROJ" \
  --parallel 2 --expert-cache-max-slots 0 --port 8080 --api-key local-test

build/asr_residency --bench-json resident-bench.json \
  --url http://127.0.0.1:8080 --api-key local-test > vision-residency-before.json
ZERO_API_KEY=local-test build/vision_http_cache \
  --url http://127.0.0.1:8080 --image-a tests/vision/red.png \
  --image-b tests/vision/blue.png --concurrency 3 --rounds 3 > vision-http.jsonl
build/asr_residency --bench-json resident-bench.json \
  --url http://127.0.0.1:8080 --api-key local-test > vision-residency-after.json
```

The [vision benchmark](../src/bench/vision_http_cache.cpp) alternates fresh image
identities and primed identities, with identical pixels and matching request
text across cases. It checks the color answer and records prefix-cache and
queue evidence. Each wave reports elapsed time, throughput and peak
concurrency from the client request intervals. Pair records match round
and worker, and distinguish missing prefix counts from measured zeroes.
Projection-cache hits are not exposed by HTTP, so its fresh
and primed labels describe the expected state.

The host-only CTest cases exercise the native tools through local stub servers.
Enable both optional test groups to run them on the CPU.

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON -DZERO_BUILD_QWEN_VL_TESTS=ON
cmake --build build --parallel 4 --target asr_http_concurrency_test asr_residency_test vision_http_cache_test
ctest --test-dir build --output-on-failure -R '^(asr_http_concurrency|asr_residency|vision_http_cache)$'
```

## Verification

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
cd web-ui/apps/chat
npm run check
npm run test:unit -- --run tests/unit/zero
npx --no-install playwright test -c playwright.zero.config.ts
ZERO_MODEL="$MODEL" ZERO_PLE="$PLE" ZERO_MMPROJ="$MMPROJ" \
  npx --no-install playwright test -c playwright.zero-live.config.ts
```

Use absolute model paths and run GPU checks serially. The default CTest
suite needs no projector file. It covers prompt expansion, rectangular and
multiple grids, overflow, the vision kernels, malformed requests, count
and template parity, cache isolation, cancellation and recovery. The GPU
checks compare against independent rotary calculations, verify untouched
text rows, and check logical subgroups, registers and spills.
The NVFP4 test checks key and value bytes against the CPU encoder after
BF16 rounding, plus the E4M3 queries and pooled keys across a chunk boundary.
The [batch test](../src/model/projection_batch_test.cpp) uses a two-entry
cache and an encoder that overwrites its output on every call. It checks
failure recovery, duplicate and reordered images, cached context limits
and an insertion that displaces both later hits.

For the opt-in quality suite, use absolute paths and set `IMAGE` to the
640×488 newspaper JPEG. Run the HTTP checks separately on a running vision
server. Use `--parallel 2` to exercise two slots with concurrent inputs.

```sh
ZERO_MODEL="$MODEL" ZERO_PLE="$PLE" ZERO_MMPROJ="$MMPROJ" ZERO_VISION_JPEG="$IMAGE" \
  cmake --build build --parallel 4 --target check_vision_quality

# With the server running
ZERO_URL=http://127.0.0.1:8080 JPEG="$IMAGE" tests/vision/check_codecs.sh
ZERO_URL=http://127.0.0.1:8080 tests/vision/check_native_http.sh
```

The [real-model test](../src/runner/vision_quality_test.cpp) uses the
two PNGs in `tests/vision` and the local newspaper fixture (`test-1.jpeg`).
It checks ordered colors, the newspaper headline,
and bitwise equality of logits and selections between resident experts and
8, 16 and 32 slots per layer. These slot limits exercise correctness only.
Each run collects expert activity, including the 8-slot minimum cache.
Projector counters track pixel decodes and encoder calls. A test-only linker
wrapper counts Level Zero module loads. The resident test checks graph reuse with reordered images and
repeats the small input after a larger grid forces buffer growth.
Distinct JPEG comments fill the real cache without another fixture
dependency. A [separate trace](../scripts/check_vision_graph.sh) checks the
338-token Qwen4-35B-A3B graph and its per-layer dispatch budget. These
limits apply to this fixture with 16 streamed slots and activity capture off.

The live browser tests use the embedded client and real model. Equal-size
red and blue images have the same prompt IDs but should produce different
answers and zero cached tokens. The browser checks the request bytes,
streaming usage, count endpoint, rendered reply and saved preview. A
follow-up checks the cached prompt length and answer for each color. The
desktop case also checks rejection of a corrupt PNG and the order of two
JPEGs in one request.

For a resident MTP check, compare draft limits one through three with
ordinary visual decoding and compare the next logit vector bit for bit
after restoring the visual prompt. Each mode loads the model separately.

```sh
cmake --build build --parallel 4 --target vision_check
./build/vision_check "$MODEL" "$PLE" "$MMPROJ" build/ze --mtp-nvfp4 tests/vision/blue.png "$IMAGE"
./build/vision_check "$MODEL" "$PLE" "$MMPROJ" build/ze --mtp tests/vision/blue.png "$IMAGE"
```

For a real-model logit comparison that exercises streamed expert ranking,
run this separately. Its diagnostic kernel
times are specific to streaming. Use the resident benchmark for performance.

```sh
cmake --build build --parallel 4 --target vision_check
./build/vision_check "$MODEL" "$PLE" "$MMPROJ" build/ze \
  red.png "$IMAGE" blue.png
```

The check uses the CLI prompt with a 1,024-token context and 16 expert
slots. It compares the split, batched and profiled paths bit for bit,
then verifies the next logits after restoring a prompt and replacing a
different continuation. It also starts within the image, compares widths
two through seven against scalar execution and repeats with a preceding
eight-row tile for widths nine through fifteen when the prompt has room.
Each comparison includes the next decode. The small, large, small order
exercises sequence resets with changing image shapes. Each `pp` or `tg`
line gives milliseconds and the corresponding kernel or event name.

In an independent CLI smoke test, the newspaper fixture above produced
332 prompt tokens and a description containing “MEN WALK ON MOON”.
General visual accuracy needs a broader evaluation set.
