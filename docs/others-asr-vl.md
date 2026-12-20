# ASR and vision ideas from other inference engines

Source survey: 2026-12-20, local checkouts of inferzero, vLLM, SGLang,
llama.cpp, Strata, llm.asm and Granit/Basalt. This note compares their relevant
approaches with zero's Qwen3-ASR and Qwen-VL paths. It is a source review,
not a benchmark or evidence that another engine's speed transfers to Arc 140T.
Earlier observations about vision implementations are in [mmproj.md](mmproj.md),
and the broader engine surveys are in this directory.

The candidates preserve zero's current model formats, output and arithmetic.
Changes to quantization, stored precision or approximate computation require
explicit user agreement. Per-token model work stays on the GPU. Arc 140T
executes SIMD8 physically; select logical subgroup size per kernel and verify
lane mapping, register use and zero spills/fills. Keep hand-maintained Xe
assembly as the source of truth.

| Priority | Candidate | Potential benefit | Existing zero coverage |
| --- | --- | --- | --- |
| 1 | Batch ASR decoder steps across independent sequences | Reuse decoder weights across simultaneous tokens | ASR transcriber currently walks chunks and decoder steps individually |
| 2 | Batch independent ASR encoder windows | Reuse each encoder layer's weights over more rows | Encoder already processes bounded independent windows |
| 3 | Batch compatible uncached images in the vision tower | Reuse vision projection and MLP weights across images | Projection cache, deduplication and image range planning already exist |
| 4 | Incrementally compute the streaming ASR frontend | Avoid processing accumulated audio on every update | Stable encoder windows and decoder KV are already reused |
| 5 | Budget encoder work in mixed traffic | Limit image/audio interference and memory pressure | Zero already has image cache and request scheduling machinery |
| 6 | Audit remaining vision-tower passes for exact fusion | Reduce memory traffic and dispatches | Zero already has packed QKV, tiled attention and existing fusions |
| 7 | Strengthen multimodal cache and batch identity checks | Prevent state or output reuse across incompatible media | Zero already tracks vision identity and projection-buffer leases |

## 1. Batch independent ASR decoder steps

Inferzero's [Qwen3-ASR notes](../../inferzero/docs/qwen3-asr.md) describe
encoding and prefilling independently split audio parts in separate slots, then
batching one greedy decode step from each active part. The matrix operations
read weights for multiple rows while attention uses each slot's own KV cache.
Inferzero reports token-for-token agreement with its own sequential path and
an improvement for a long recording at the cost of substantial extra KV
memory. Its example uses a different ASR model, precision and machine and is
not a performance comparison with zero's model on Arc 140T.

Zero's [transcriber](../src/qwen-asr/transcriber.cpp) now pairs ready decoder
steps across two independent calls. See the [implementation and benchmarks](../src/qwen-asr/README.md#independent-decoder-batching).
Chunks within one call still run in order.
Each sequence needs its own prompt position, KV, selected token, stopping
condition, language and context. Retire completed sequences without changing
the order of the remaining results. Reserve resources before publishing any
partial progress, and handle cancellation or an error in one participant
without corrupting another.

First prove batch identity using **the same segments and prompts** as the
existing sequential path. Changing where a recording is split can change the
transcript and is a separate behavior decision; independent segment decoding
is not equivalent to exact streaming or word timestamps. Test unequal prompt
lengths, mixed audio lengths, early stop, output-budget exhaustion, empty or
silent clips, different contexts and language settings, slot permutations,
cancellation and subsequent reuse. Compare intermediate logits, selected IDs,
complete transcripts and persistent KV; output text alone can hide a mismatch.

Measure aggregate audio throughput, first and last response latency, queue
wait and peak and retained memory at different concurrency levels. Include a
single-request control: waiting to form a batch may increase latency even if
aggregate throughput improves.

## 2. Batch independent ASR encoder windows

Zero's [encoder](../src/qwen-asr/encoder.cpp) runs the audio tower over
independent bounded windows, iterating through all layers for one window before
moving to the next. Inferzero also exploits bounded audio-attention windows;
see its [ASR description](../../inferzero/docs/qwen3-asr.md). A candidate is
to process a group of independent windows layer by layer, sharing projection
and MLP weight reads across more rows while keeping attention segmented.

This changes scheduling and scratch lifetimes, not the intended model
calculation. The windows need separate attention boundaries, correct positional
values and their own valid row counts. Partial final windows, padding and
window order must retain their current semantics. Maintain every BF16
conversion, accumulation and reduction order; larger matrix shapes may select
a different arithmetic path and must be checked rather than assumed exact.

Compare every layer's outputs with the existing window-by-window path for
short clips, exact window boundaries, partial tails, silence and multiple
clips. Measure weight traffic, launch count, register usage, extra live
activations and total encoder time over several durations. A larger batch may
lose to increased memory use or additional layout work. Keep encoder and
end-to-end ASR results separate.

## 3. Batch compatible uncached images through the vision tower

vLLM's [Qwen3-VL implementation](../../vllm/vllm/model_executor/models/qwen3_vl.py)
uses packed vision sequence boundaries, and its
[encoder runner](../../vllm/vllm/v1/worker/gpu/mm/encoder_runner.py) batches
compatible multimodal inputs and restores their order. Its approach allows
projection and MLP work to share weight reads without allowing attention across
images. The exact backend and hardware are different from zero's.

Zero already deduplicates identical image bytes and retains projected rows.
In [projection_batch.cpp](../src/qwen-vl/projection_batch.cpp), unique cache
misses are currently passed to the projection callback one at a time. A
candidate is to collect compatible misses, pack their patch rows, run
row-independent tower operations together, and segment attention by image.
This may help multi-image prompts and concurrent requests with fresh images.
Zero's [tower](../src/qwen-vl/tower.cpp) already caches recordings by grid, so
account for the effect of introducing new batched shapes and scratch buffers.

Preserve each image's preprocessing, grid, positional interpolation, rotary
coordinates, merger order and projected-row placement. Different grid sizes,
partial tiles, repeated images and image order are essential cases. Compare
individual tower intermediates and projected rows with the existing one-image
path, then compare decoder state and logits. A packed attention boundary must
prevent any cross-image attention. If changed tiling alters floating-point
results, it is not an exact drop-in replacement.

Measure fresh images and prompts with the model weights already resident,
including preprocessing, tower time, decoder handoff, queue delay and peak
memory. Include repeated-image cache hits as a separate workload, plus
single-image controls. Avoid forming batches so aggressively that a lone image
request or text decode is delayed unnecessarily.

## 4. Incremental streaming ASR frontend

Zero's [streaming documentation](../src/qwen-asr/README.md) already describes
reuse of stable encoder windows and decoder KV, with the mutable suffix
recomputed. It also says every update still uploads accumulated audio and
recomputes the frontend. A possible next step is to retain stable frontend
intermediates and compute only newly available samples and frames. This is an
inference from zero's current implementation; the surveyed engines do not
establish an equivalent exact incremental implementation.

The main complication is global mel clipping. In
[audio_encoder.cpp](../src/qwen-asr/audio_encoder.cpp), a changed peak can
change the clipping floor for earlier frames, and the last STFT window has
right-context requirements. Retaining pre-clipping results could allow a new
floor to be applied to old frames, or the implementation could fall back to
full replay when the peak changes. Either way, use the same framing, padding,
normalization and rounding as the current path; do not assume that old
normalized features remain valid after new audio arrives.

Test exact-hop and partial final updates, all supported input channel layouts,
silence, peaks that increase late, impulses around frame and eight-second
boundaries, very short inputs, cancellation and reset. Compare frontend
intermediates, reused rows, decoder state and every partial and final result
against full replay. Measure upload bytes, frontend latency, total update
latency, memory retained per stream and the frequency and cost of fallback.
The current reference comparison has known feature-related output differences
recorded in the streaming documentation; do not claim those are fixed by a
scheduling change without testing.

## 5. Per-clip audio preprocessing before batching

vLLM's [Qwen3-ASR processor](../../vllm/vllm/model_executor/models/qwen3_asr.py)
explicitly processes clips independently because batch padding can change
extracted features; it then packs the valid features and retains their lengths.
This is a correctness constraint for either ASR batching candidate, not an
instruction to adopt its Python or GPU backend.

Keep each clip's framing, padding, valid length and global peak independent.
Only combine rows after their values are established and only where the
consumer observes the same per-clip boundaries. Test a clip alone and next to
shorter, longer, louder and silent clips, including a partial cache hit. The
features and the resulting output for one clip must not depend on its batch
neighbors.

## 6. Budget multimodal encoder work and cache capacity

vLLM's [encoder cache manager](../../vllm/vllm/v1/core/encoder_cache_manager.py)
and [scheduler](../../vllm/vllm/v1/core/sched/scheduler.py) account for
encoder output capacity and schedule multimodal work alongside decoding.
Zero already has a bounded [projection cache](../src/qwen-vl/projection_cache.cpp),
request scheduling and separate ASR resources. Inspect those paths and existing
mixed-traffic results before adding a new scheduler.

If measurements show contention, evaluate a budget based on live patch rows,
audio frames, scratch capacity and referenced cached outputs. Admission or
batch formation could then defer work that would exceed memory or unduly delay
active decodes. Account for all allocations in unified RAM, including live
leases, growth overlap, queued requests, ASR KV and recorded command lists.
Ensure cancellation releases reservations only after pending GPU work is safe.

Measure first-token and inter-token latency for text and image requests,
ASR completion and partial-result latency, queue time, throughput, fairness
and peak memory. A policy that improves aggregate throughput while starving
text decode or long audio is not automatically better.

## 7. Exact vision fusion and load scheduling

Granit's [vision kernels](../../granit/src/vision/vision_kernels.cu) combine
some bias, rotary, layout and residual operations. Strata's vision attention
streams query/key tiles and reuses bounded scratch; these sources and their
limitations are summarized in [mmproj.md](mmproj.md). They suggest checking
for remaining full-buffer passes and unnecessary synchronization, but CUDA
warp sizes, SYCL tile choices and online reductions are not automatically
appropriate for Xe or bit-identical to zero.

Zero already has packed QKV projections, attention variants, layer
normalization packing, MLP fusion and grid-keyed command recordings; see
[tower.cpp](../src/qwen-vl/tower.cpp) and the modules in
[`src/qwen-vl`](../src/qwen-vl). Use traces to identify actual remaining
bottlenecks before choosing a candidate. For each fusion, preserve existing
rounding boundaries and the arithmetic order of each output; stage inputs
without exposing a cross-workgroup synchronization assumption. Test odd and
partial tiles, different image grids and repeated command-list replay. Record
SLM bank mapping, GRFs and spills, then compare end-to-end fresh-image
latency, not only individual dispatch timings.

## 8. Multimodal cache identity and lifetime

vLLM's [KV cache utilities](../../vllm/vllm/v1/core/kv_cache_utils.py)
include multimodal identity and placement in prefix-cache decisions. Zero
already tracks image identity and projection leases; its current behavior and
restrictions are described in [mmproj.md](mmproj.md). The lesson for future
batching and caching changes is to preserve that identity throughout both the
encoder-output cache and the decoder's state or prefix cache. Identical text
placeholders do not imply identical images, and matching image bytes at a
different prompt position do not by themselves imply identical decoder state.

Audit model/projector identity, preprocessing options, image bytes, grid,
position, relevant state layout and lifetime. Keep projected buffers alive
until all GPU consumers complete, even if a cache entry is evicted. Test
identical and distinct images, repeated images in different positions,
multi-image reordering, concurrent readers, cache eviction, errors and
cancellation. Also test audio sequences with equal placeholder lengths but
different content when introducing any ASR feature cache.

## What is already covered

- Zero's [vision pipeline](../src/qwen-vl/README.md) already has extensive
  patch, QKV, attention, MLP, merger, projector-cache and tower tests. Existing
  approaches in [mmproj.md](mmproj.md) include source observations from vLLM,
  llama.cpp, Strata and Granit; inspect those before repeating work.
- Zero already reuses stable ASR encoder windows and decoder KV in streaming
  mode. A fresh incremental frontend would complement that behavior rather
  than introduce streaming reuse from scratch.
- Inferzero's ASR example uses a different model and precision. Its CPU first
  convolution and lower-precision techniques are not recommendations for
  zero. SGLang's [Qwen3-ASR model](../../sglang/python/sglang/srt/models/qwen3_asr.py)
  and vLLM's audio model are useful batching and compatibility references,
  but their presence does not establish an Arc performance gain.
- llama.cpp's surveyed Qwen3-VL graph fixes batch size at one according to
  [mmproj.md](mmproj.md); its generic batch API alone does not demonstrate a
  batched vision tower. llm.asm did not yield a more direct Qwen-ASR or
  Qwen-VL technique in this survey.

## Validation and performance acceptance

For an implementation, add focused colocated tests first, use independent
references, and run the prescribed CMake build and CTest gates. Compare
unprofiled baseline and candidate using the same model, inputs and timing
settings in repeated runs; use profiling separately to locate costs. Record
memory, first-use and steady-state behavior, and both latency and throughput
where concurrency is involved. Keep routine tests free of benchmark loops.

For text and image inference benchmarks, load all experts into unified RAM
before timing, use `--expert-cache-max-slots 0`, and verify benchmark JSON
reports `runtime.max_expert_cache_slots_per_layer` as `0` and
`runtime.expert_cache_file` as `null`. Use a fresh image and prompt for an
uncached image measurement. If the resident model does not fit, report the
shortfall instead of switching to streaming.

## Expanded source audit: local checkout coverage

The deeper audit on 2026-12-20 covers Strata `1503ce9f3b2b`, inferzero
`822d6d6d8b2c`, SGLang `862486f4604d`, vLLM `82ff36623d62`, llm.asm
`59a1a8252e44`, llama.cpp `18e1bd7e5139`, and Granit `781d5cf59d5f`.
The findings above are followed by additional candidates and specific
comparison cases below. This inventory covers the relevant paths discovered
in those checkouts; it cannot establish that every optimization in every
backend or future revision has been found.

### ASR: compare the full convolution-to-projection layout

llama.cpp's [Qwen3 audio graph](../../llama.cpp/tools/mtmd/models/qwen3a.cpp)
pads the last 100-frame chunk, views chunks as convolution batches, runs
three stride-two convolutions and then makes a contiguous permutation before
its input projection. The graph comments identify the channel/frequency order
and the repeated per-chunk positions. This gives a concrete cross-check for
layout and boundary handling, rather than evidence that its generic graph is
faster.

Zero's [ASR stem](../src/qwen-asr/stem.cpp) and
[measurements](../src/qwen-asr/README.md#convolution-and-input-projection)
already use tiled convolution and write the final convolution in projection
order. Review whether remaining normalization, padding, staging and projection
loads can be combined or reused while preserving each intermediate BF16 round
and GELU. Do not add a generic `im2col` materialization without including its
buffer write/read and peak memory in the comparison. Test chunk sizes just
below, at and above 100 mel frames; the 13-row output boundary; multiple
chunks; partial last chunks; and positional reset. Compare every convolution
and projection output against zero's current oracle.

### ASR: bounded prefill and long-audio attention

Zero's [long-audio measurements](../src/qwen-asr/README.md#upload-versus-decoder-context)
identify quadratic decoder prefill as the dominant cost on very long prompts;
the PCM transfer is much smaller in the cited diagnostic. Its existing
[chunk planner](../src/qwen-asr/chunks.cpp) searches near a long-recording
boundary and the transcriber handles chunks separately. Inferzero similarly
chooses quiet boundaries but uses a different maximum part size; see
[its ASR notes](../../inferzero/docs/qwen3-asr.md).

Investigate exact tiling, weight reuse and bounded attention scratch for the
**same** current long prompt before assuming that upload optimization will
solve the problem. Independently evaluate shorter segments as an optional
product behavior only with transcript-quality tests: changing split points,
context or language handling changes the model input and can change words.
Record loss/duplication across cuts, ordering, context use, language labels,
first-token latency, complete transcription time and peak KV. Zero already
skips certain exact digital-silence edge windows for multi-chunk recordings;
its README explicitly says this can change positions and transcripts.

### ASR: frontend parity and fixture design

llama.cpp's [Qwen3 audio preprocessing](../../llama.cpp/tools/mtmd/mtmd-audio.cpp)
explicitly describes reflected samples, dropping the last STFT frame, a
recording-wide log-mel maximum and 800-frame encoder windows. SGLang's
[Qwen3-ASR processor test](../../sglang/rust/sglang-processor/tests/qwen3_asr.rs)
checks the prompt's expanded audio tokens, masks, M-RoPE positions and the
full feature tensor, including padding. These are useful independent test cases,
not interchangeable numerical oracles: SGLang's fixture allows numerical
tolerance and its padding contract must be compared to zero's pinned reference.

Zero already has extensive frontend, resampling, mask and token tests under
[`src/qwen-asr`](../src/qwen-asr). Fill only demonstrated gaps: exact reflection
boundaries and minimum lengths, one sample on either side of a hop, 100/800
mel-frame transitions, late peaks, stereo downmix and alternating clip lengths.
Compare full feature buffers, true lengths, masks, positions, generated IDs and
end-to-end transcripts. Do not move per-token model work to the CPU.

### Vision: reuse grid-dependent position data

vLLM caches vision rotary grid indices by height, width and merge size and
reuses trigonometric tables in [qwen3_vl.py](../../vllm/vllm/model_executor/models/qwen3_vl.py).
SGLang has both individual and vectorized interpolation paths in its
[Qwen3-VL tower](../../sglang/python/sglang/srt/models/qwen3_vl.py). Zero
already caches tower recordings by grid in [tower_cache.hpp](../src/qwen-vl/tower_cache.hpp),
but [patch_position.cpp](../src/qwen-vl/patch_position.cpp) records a position
interpolation kernel and [vision_rope.cpp](../src/qwen-vl/vision_rope.cpp)
records rotary work. Determine from the live graph which per-grid data is
recomputed on repeated grids and whether it is material.

Consider bounded reuse of exact interpolation results, indices or rotary
coefficients when grid, projector weights, dtype, device context and layout
match. Avoid caching data whose setup cost is already hidden or smaller than
its storage and copy cost. In particular, reusing a table must reproduce the
current arithmetic at the same rounding points; SGLang's interpolation
expressions need not have zero's bit pattern. Test small, asymmetric and
maximum grids, eviction, weight reload, workspace growth and alternating
shapes. Measure fresh images with repeated and varied grids separately from
whole-image projection-cache hits.

### Vision: strided QKV views and padding

SGLang's [strided QKV tests](../../sglang/test/registered/unit/layers/attention/test_vision_strided_qkv.py)
show a backend consuming views into a single QKV projection without copying
three dense tensors, and test bit-identical outputs in that backend. Its
[padded-batch tests](../../sglang/test/registered/unit/layers/attention/test_vision_padded_batch.py)
check padding and inactive output rows. Zero already has packed QKV and
interleaved attention in [block.cpp](../src/qwen-vl/block.cpp) and
[tower.cpp](../src/qwen-vl/tower.cpp); a strided view is an alternative to
measure only where it can remove an actual conversion or copy.

Check the full producer-to-consumer interval: strided reads may increase
memory transactions, and a layout that improves attention in isolation can
slow the full tower. Zero's [ASR attention measurements](../src/qwen-asr/README.md#first-encoder-attention)
already provide a concrete caution: one head-major trial improved an isolated
operation but slowed its complete graph. Test unequal sequence lengths,
alignment, partial tiles, poisoned padding and output guards.

### Vision: exact CPU resize and GPU handoff

Granit has a [22-bit fixed-point AVX2 separable bicubic resampler](../../granit/src/vision/preprocess_avx2.cpp)
with cache-sized transposed strips. Zero's [resize.cpp](../src/qwen-vl/resize.cpp)
already computes 22-bit coefficients and has CPU and GPU resize paths. The
potential lead is cache-aware vectorization of the CPU fallback, not a change
to the resize algorithm or an assumption that AVX2 is always faster than the
GPU. Granit's [preprocessing](../../granit/src/vision/preprocess.cpp) notes
that libraries can use different pass ordering, which matters for exact pixels.

Compare coefficients, pass order, integer rounding, clipping, channel handling
and edge taps with zero's pinned reference. Test upscales, large downscales,
asymmetric dimensions, alpha, row strides, overflow guards and tiny images.
Measure full decode-to-resized-patches, temporary bytes and mixed GPU load;
zero's [vision README](../src/qwen-vl/README.md) already documents both
successful and unsuccessful resize experiments.

### Vision: replay, workspace, loading and cache lifetime

vLLM supports selected multimodal graph shapes, and SGLang exposes shape
bucketing and vision warmup in its [Qwen3-VL implementation](../../sglang/python/sglang/srt/models/qwen3_vl.py)
and [warmup code](../../sglang/python/sglang/srt/multimodal/vision_warmup.py).
Zero already caches a bounded number of grid-specific recordings and has
checked projector weights and reusable scratch. Investigate only whether real
request grids cause repeated recording, first-use module work or costly
workspace growth. A bucket that pads rows must keep attention boundaries,
positions and inactive rows exact. Include warmup memory, cache evictions and
startup time when measuring; do not capture every shape unconditionally.

Check that buffer growth, eviction, cancellation and a failed projection cannot
release a buffer still referenced by an in-flight command list or cache lease.
Use a fresh image when measuring an uncached request; a reused grid is not a
whole-image cache hit. The previous
[device-handoff experiments](../src/qwen-vl/README.md#row-1-status) also show
that reducing copy time alone did not consistently improve the full interval.

### Serving and reference coverage

The vLLM [multimodal processing design](../../vllm/docs/design/mm_processing.md)
distinguishes processor results, prompt placeholder updates and later encoder
work. Its realtime [ASR buffer](../../vllm/vllm/model_executor/models/qwen3_asr_realtime.py)
uses fixed segments and says its realtime processor does not yet use a cache;
it should not be treated as proof of exact accumulated-audio reuse. Zero's
streaming output is a replacement hypothesis with rollback and its own
reference semantics. Preserve those semantics if adding an HTTP or realtime
transport; compare every partial, final flush, UTF-8 boundary, cancellation and
memory release.

The local llama.cpp checkout does include a Qwen3 audio graph, under
`qwen3a.cpp`; the initial path-name search missed it. The review above now
includes it. llm.asm did not reveal a directly applicable Qwen-ASR or Qwen-VL
implementation in the surveyed source paths. Absence of a discovered technique
is not proof that no related implementation exists elsewhere in a checkout.
