# Native Qwen3-ASR speech recognition on Intel Arc

Build a standalone speech-to-text engine for **Qwen3-ASR-0.6B** in
`src/qwen-asr/`. Run the audio features, encoder, text decoder and greedy
selection on Level Zero. Start with one local WAV file and return the
language and transcript. Then add longer recordings, server integration and
live transcription. Qwen4 can use the completed transcript as ordinary
user text. Transcription must work without Qwen4, PLE or a vision projector.

**Match or beat the reference one feature at a time.** Use the same
development cycle as the [Qwen-VL plan](../qwen-vl/PLAN.md). The default build now runs
[offline transcription](README.md#offline-transcription) on 16 kHz PCM16 WAV input.
[Row 6 measurements](README.md#first-encoder-attention) cover attention and
[row 7 measurements](README.md#first-complete-encoder-block) include the
feed-forward network. [Row 8 measurements](README.md#complete-audio-encoder)
cover all 18 layers and the output projection. [Row 9 measurements](README.md#first-causal-decoder-block)
cover direct audio insertion, prefill and the first cached step. [Row 10](README.md#full-decoder-and-greedy-selection)
extends this to 28 layers and greedy selection. See also the
[native stem](README.md#convolution-and-input-projection) and [resampling
experiments](resample-features.md). External performance parity remains open.

**Design for minimal memory traffic while building each feature.** Choose
the output layout with the next operation in mind. Prefer one write into
the final destination, views for reshapes and reuse after the last read.
Compare fusion, buffer reuse and command replay in the stage that introduces
the work, even if its first implementation already meets the timing target.

## 1. Establish the baseline and the rule for advancing

Zero has no existing ASR implementation. Use the pinned
[Qwen inference code](https://github.com/QwenLM/Qwen3-ASR/tree/7c6daf77a2421100f5fb066495372c00129d39ff/qwen_asr)
for correctness. Use [OpenVINO GenAI on the Intel GPU](https://docs.openvino.ai/2026/about-openvino/release-notes-openvino.html)
as the proposed performance baseline. Verify its Qwen3-ASR support on this
device with the same model, input, decoding policy and precision. Record
the actual execution device, conversion settings and attention backend.
Keep both reference runtimes outside the production build.

If OpenVINO cannot run an equivalent workload, benchmark the official
model on the same GPU through a verified XPU backend. If neither works,
record the blocker. Continue with correctness and native comparisons,
label the first correct native run as the provisional baseline and leave
external performance parity open. Never report a CPU or different GPU
measurement as an Arc result.

For **every row** of the table below, finish this cycle before moving on.

1. **Measure the existing operation.** Save its inputs, expected output and
   timing. Use the smallest equivalent group when the reference fuses
   operations. If a stage cannot be isolated, measure the enclosing graph
   and use the first correct native implementation for local tuning.
2. **Implement and test.** Write failing colocated tests first. Implement
   one row, compare against saved values, then run the fast gates. Resolve
   the first discrepancy before optimizing.
3. **Benchmark and tune.** Alternate baseline and candidate runs on an idle
   device, reversing the starting order. Profile separately, change one
   thing, recheck correctness and rerun unprofiled measurements. Revert
   changes that fail to improve the relevant workload. Retest the largest
   working part of the pipeline to catch costs moved into adjacent steps.
4. **Decide.** Target equal or lower latency and equal or higher throughput.
   Repeat close results to distinguish noise from a consistent regression.
   Record the sample count, median, spread, percentage change, memory
   costs and correctness for each variant. At equal speed prefer lower
   peak memory, then fewer bytes moved. Require a correctness reason or
   measured speed benefit for each retained conversion, copy or workspace.
   Recheck provisional choices when the next consumer runs. Keep a larger
   workspace only if the gain survives end-to-end testing and the required
   models still fit. If a gap persists, document the experiments and agree on the
   trade-off before starting the next feature. Keep the original baseline
   fixed alongside the most recent accepted version.

| Order | Implement | Measure before advancing |
|---|---|---|
| 1 | Checkpoint validation and device upload | Direct use of checkpoint layouts versus packing once. Measure startup, uploaded bytes and peak memory. |
| 2 | Tokenizer, prompt and transcript parsing | Emit control and pad IDs directly. Check exact IDs, text, preparation time and allocations across prompt lengths. |
| 3 | WAV input and mono 16 kHz PCM | Compare direct GPU reads of PCM, a single device copy and host preparation. Include downmix, resampling, synchronization and staging bytes. |
| 4 | GPU spectrogram and log-mel filters | Compare separate and tiled passes, first recording and replay. Measure upload through completed features, frames/s and scratch peak. |
| 5 | Three convolutions and input projection | Compare direct tiled convolution and bounded packing, including activation, tail masking and layout costs through projection. |
| 6 | First encoder attention | Compare Q/K/V views with writing directly in attention order. Time LayerNorm through the first residual on full and partial windows. |
| 7 | Encoder feed-forward network | Compare tiled intermediates and combined activation and residual writes. Time the entire first block. |
| 8 | All 18 encoder blocks and output projection | Compare recording per call with bounded replay and shared scratch. Measure audio seconds/s and peak memory over increasing lengths. |
| 9 | Audio insertion and first causal decoder block | Compare GPU copy and direct use of projected rows. Include prefill, a cached step and KV bytes per token. |
| 10 | All 28 decoder blocks, output head and GPU argmax | Compare materialized final logits with tiled selection. Check first-token latency, subsequent tokens/s, exact logits and selections. |
| 11 | Offline transcription CLI | First request, warm requests with fresh audio, real-time factor and transcript accuracy |
| 12 | [Long recordings, complete](README.md#long-recordings) | [Sustained speech and joins](README.md#sustained-speech) and [bounded uploads](README.md#recording-uploads) measured on Arc 140T. |
| 13 | HTTP transcription and optional Qwen4 handoff | Compare isolated and shared contexts. Measure queue time, latency, concurrent memory and text/image controls. |
| 14 | Streaming | Compare full replay and proven reuse. Measure first partial result, update and finalization latency, revisions, bytes retained per stream and sustained real-time factor. |

### Memory checks for every row

Before coding, list each buffer's shape, layout, owner, first write and
last consumer. Count copies, casts, transposes, padding and repacking,
including any work shifted to the next stage. Collect these counts in a
separate diagnostic run. Report peak live and reserved bytes, memory held
after reset, and bytes moved per audio second and generated token. On Arc,
count host, staging and device allocations against one unified RAM budget.
Count each allocation once even when several views reference it.

Use [arena storage](../ze/arena.hpp) and checked [views](../ze/buffer.hpp)
for disjoint lifetimes. Reuse a range only after its last GPU reader has
finished. Skip clearing fully overwritten storage and explicitly initialize
any padding that is read. Test with poisoned scratch and alternating clip
lengths. Include allocation overlap during growth, queued work and retained
command buffers. Bound cached capacity by bytes. Verify stable memory use
after repeated transcription, cancellation and reset.

## 2. Load the published model directly

Use the [official model directory](https://huggingface.co/Qwen/Qwen3-ASR-0.6B/tree/5eb144179a02acc5e5ba31e748d22b0cf3e303b0).
The inspected SafeTensors header lists **612 BF16 tensors**. The file is
1,876,091,704 bytes including its header. Verify the complete download
against the published SHA-256
`79d6cbd4c98c7bbffe9db2edac07f56cd6637d0d5944b27f6c2b8353840323ea`
when preparing the reference. Record hashes for the tokenizer and JSON
files as well. Validate the runtime model by schema.

- In `config` and `weights`, parse `config.json`, `generation_config.json`
  and `preprocessor_config.json` with the existing JSON library. Load
  `model.safetensors` through [SafeTensorsFile](../format/safetensors.hpp).
  Check all names, layer indices, shapes, dtypes, sizes and ranges before
  upload. Upload directly from mapped spans when possible. If a projection
  benefits from packing, use bounded staging once and keep only its final
  layout on device. Release mappings after the last transfer and verify
  no borrowed views survive. Test corrupt files and failed allocations.
- The file contains both `thinker.model.embed_tokens.weight` and
  `thinker.lm_head.weight`, each [151936, 1024]. Resolve the actual
  [reference model](https://github.com/QwenLM/Qwen3-ASR/blob/7c6daf77a2421100f5fb066495372c00129d39ff/qwen_asr/core/transformers_backend/modeling_qwen3_asr.py)
  weight tying at load and compare the two payloads before sharing storage.
  Preserve the checkpoint precision and reference arithmetic.
- In `tokenizer`, load `vocab.json`, `merges.txt` and `tokenizer_config.json`.
  [Zero's tokenizer](../text/tokenizer.hpp) currently takes a GGUF and
  borrows its strings. Add an owning vocabulary source for Qwen2 byte BPE,
  sharing tested merge and byte-decoding code. Verify pretokenization,
  Unicode, added tokens and literal control spellings. Distinguish the
  padded logits width from valid token IDs. Keep existing GGUF tests green.

### Prompt and output contract

Match the pinned [chat template](https://huggingface.co/Qwen/Qwen3-ASR-0.6B/blob/5eb144179a02acc5e5ba31e748d22b0cf3e303b0/chat_template.json).
Render the optional context in the system turn, one framed audio block in
the user turn and the assistant prefix. Insert control IDs explicitly.
Validate audio start 151669, pad 151676 and end 151670 against the tokenizer.
Append one pad ID per live encoder row directly into the reserved token
array. Avoid constructing and tokenizing a repeated placeholder string.
Keep context text from creating extra audio slots.

Auto mode parses `language German<asr_text>…`. Forced mode appends
`language German<asr_text>` to the prompt and receives plain text. Preserve
the non-special delimiter ID 151704 for parsing. Follow the
[output parser](https://github.com/QwenLM/Qwen3-ASR/blob/7c6daf77a2421100f5fb066495372c00129d39ff/qwen_asr/inference/utils.py)
for silence, missing tags and repetition handling. Stop on 151643 or
151645. Report exhausted token budgets explicitly. Test both modes,
invalid language names, mixed languages and empty transcripts.

## 3. Turn audio into encoder rows

**Input.** Put container handling in `src/audio/` so a future video
demuxer can supply PCM directly. Start with checked RIFF/WAVE PCM16 mono
at 16 kHz. Then support stereo and common rates including 44.1 and 48 kHz.
Match the reference channel mean, resampling, peak handling and FP32 range
of [−1, 1]. Bound decoded samples and scratch before allocation. Reject
invalid chunk lengths, truncated frames, unsupported encodings, non-finite
samples and empty data. Distinguish valid silence from an empty file.

**Row 3 — pass samples directly to the first consumer.** For PCM WAV,
validate the container and borrow the sample bytes in its data chunk.
For a decoder or capture source, accept samples in a reusable RAM buffer.
Pass format, rate, channels, stride and frame count with the view. Avoid
writing a temporary WAV or copying the payload into another host array.
Keep PCM16 input packed until conversion is needed. Accept existing FP32
input at its original precision.

On Arc 140T, compare direct GPU reads from GPU-accessible
`ZeMemory::host` with a single `ZeContext::copy` to `ZeMemory::device`.
Include any staging required for ordinary borrowed memory. Compare both
with host downmix and resampling followed by a compact upload. Never write
to device-only memory from the CPU. Preserve resampler state across blocks
and check sample counts and edge values against the reference.

For 16 kHz mono PCM16, compare conversion while loading the STFT window
with a reusable FP32 sample buffer. One minute occupies 1.83 MiB as PCM16.
A second full-length FP32 array adds 3.66 MiB. Overlapping windows can
repeat conversion work, so time identical input bytes through completed
log-mel features in row 4. Include synchronization and verify exact feature
values. Keep later activations in device memory.

**Features.** Implement `features` using the pinned
[Whisper feature extractor](https://github.com/huggingface/transformers/blob/v4.57.6/src/transformers/models/whisper/feature_extraction_whisper.py).
Read the resident waveform. Use a centered 400-point STFT, reflected edges,
periodic Hann window, hop 160, no dither and 201 power bins. Drop the
final STFT frame. Apply 128 Slaney mel filters over 0–8 kHz, take
`log10(max(power, 1e-10))`, floor at the clip maximum minus 8 and scale
by `(x + 4) / 4`. Match valid-frame masks and the reference cast into
the encoder. Test impulses, tones, silence, short inputs and lengths one
sample either side of a hop. The processor disables truncation. Never
silently crop audio at the feature extractor's 30-second default.

**Row 4.** Read overlapping windows directly from PCM with reflected
indices. Compare tiled FFT, power and mel accumulation with separate
passes. Avoid a clip-sized matrix of overlapping samples or complex bins.
Write log-mel values in the convolution input layout. Reduce the clip-wide
maximum before applying the floor, then compare in-place scaling with
scaling on the first convolution's input load. Preserve the reference
cast point. Never normalize each tile independently.

**Row 4 numerical acceptance.** Against the pinned Torch frontend, allow
bounded rounding differences only in the final normalized FP32 log-mel
matrix for identical 16 kHz PCM. FFT order, mel summation and logarithm
implementations can change the last bits. Require matching dimensions,
finite values, exact silence, identical masks and the same encoder cast
point. Check both maximum and mean absolute error per clip using
[`feature_compare.hpp`](feature_compare.hpp). Track outliers separately
and investigate them before changing either bound. Keep native optimization
comparisons bit-exact and preserve all other precision requirements.

Feed each pair of feature matrices to the same pinned greedy Qwen model
with identical prompts and masks. Require exact generated token IDs,
language and transcript on a corpus covering multiple languages, clean
and noisy recordings and mixed-language speech. A passing feature error
alone cannot waive a transcript difference. Repeat with the native encoder
and decoder when available. This comparison checks agreement with the
reference independently of accuracy against human transcripts.

**Convolution.** In `stem`, split valid mel frames into groups of 100.
Match the reference padding to the longest group, including a lone short
group. Run three biased 3 × 3 convolutions with stride 2, padding 1,
480 output channels and GELU after each. A full group becomes 13 time
steps by 16 frequency bins. Flatten features as `channel * 16 + frequency`,
project 7680 → 896 without bias, add sinusoidal positions restarting at
zero per group and discard padded rows.

**Row 5.** Benchmark direct input tiles against a small reusable packing
buffer. Avoid expanding a complete recording into convolution patches.
Apply bias and GELU when storing outputs where exact. Let the third
convolution write the projection's feature order. Use live lengths to skip
padded output rows while preserving the reference boundary values.

The current implementation uses direct reads, a fixed two-buffer workspace
and weights packed on upload. It matches the pinned model at the entrance
to block 0 on the tested lengths. Keep the one-row reduction separate.
An eight-frame clip exposed a rounding difference when it used the regular
matrix multiplication order. A separate BF16 packing pass reused 25,600 bytes
of scratch but added one dispatch per chunk. Direct/packed medians on the
11-second clip were 30.69/30.55 ms and 30.25/31.14 ms with reversed order,
16 samples per arm in each run. Keep direct reads.

Once row 5 has a measured GPU baseline, the optional
[Intel NPU experiment](../../docs/npu.md) can test this whole stage during
Qwen4 generation. Include both device handoffs.

For `F` valid mel frames, use integer arithmetic throughout.

```text
rows = 13 * (F / 100) + ((F % 100) + 7) / 8
F        1    8    9    99   100   101   799   800   801
rows     1    1    2    13    13    14   104   104   105
```

**Encoder.** In `encoder`, use 18 pre-norm residual blocks, width 896,
14 heads of 64, biased Q/K/V and output projections, noncausal attention
and a 3584-wide GELU MLP. Finish with LayerNorm and biased projections
896 → 896 → 1024 with GELU between them. Keep output rows on device.

**Resolve attention boundaries before tuning.** The
[windowed implementation](https://github.com/QwenLM/Qwen3-ASR/blob/7c6daf77a2421100f5fb066495372c00129d39ff/qwen_asr/core/vllm_backend/qwen3_asr.py)
groups eight full convolution chunks into 104 rows. The eager implementation
can ignore cumulative lengths without an explicit mask. Capture a window-aware
reference on both sides of eight seconds. Perturb only encoder inputs beyond
row 104 and check that earlier outputs stay unchanged. Pin that behavior
for all tests and comparisons. Never let attention cross recordings.

**Row 6 implemented.** The [encoder](encoder.cpp) records four GPU
dispatches per window. It consumes row-major Q/K/V planes directly and
overwrites normalized rows with attention output. Its 728 KiB workspace
is independent of recording length. The pinned CPU comparison checks each
kernel separately and the stem-to-residual batch at twelve lengths.
It also perturbs a second window on replay. Direct head-major writes had
no consistent benefit through the full graph.

**Row 7 implemented.** The second LayerNorm and two biased projections
bring the first block to seven dispatches per window. The up projection
writes GELU results into the former QKV workspace. The down projection
adds its rounded result to the residual in place. The complete block
uses 910 KiB of scratch. The [comparison](README.md#first-complete-encoder-block)
checks exact BF16 results and times isolated blocks and PCM through block 0.

**Row 8 implemented.** All 18 layers share a single 910 KiB workspace.
Each window uses its portion of the destination for intermediate residuals.
The [projection kernel](../../shaders/qwen-asr/asr_encoder_project/) also
handles Q/K/V and attention output. The tower ends with device-resident
BF16 rows of 1,024 channels. The [benchmark](README.md#complete-audio-encoder)
compares fresh command recording with replay and reports throughput,
scratch, output bytes and process peak memory.

## 4. Decode on Level Zero

In `decoder`, consume projected audio rows at the pad positions on GPU.
Check the full prompt plus generation budget against the configured capacity
and 65,536-position model limit. Use the same sequential position on all
three rotary axes. Verify sections [24, 20, 20] and base 1,000,000 against
the [model config](https://huggingface.co/Qwen/Qwen3-ASR-0.6B/blob/5eb144179a02acc5e5ba31e748d22b0cf3e303b0/config.json).

Run 28 causal Qwen3 layers at width 1024 with RMSNorm epsilon `1e-6`,
16 query heads, 8 KV heads, head width 128, per-head Q/K normalization
and a 3072-wide SiLU-gated MLP. The query projection width is 2048.
Apply final RMSNorm, the vocabulary projection and greedy argmax on GPU.
Read selected IDs for stopping and text assembly. Reserve full logits
readback for checks. Compare full prefill with chunked prefill plus cached
steps at several split points. Test reset, cancellation and repeated use.

**Row 9 implemented.** The [decoder](decoder.cpp) and encoder share a Level
Zero context. The encoder projects directly into the audio span of the
prompt. Only text and control IDs need an embedding lookup. The comparison
path copies separate device rows during embedding. The decoder reserves
4 KiB of BF16 KV per position in the prompt plus the generation budget for
this layer. It keeps scores in local memory through 512 keys and bounds
longer prefill tiles to 8 MiB of score scratch. The cached-step benchmark
releases the encoder and stem after prefill and processes one fixed token.
See the [correctness and performance checks](README.md#first-causal-decoder-block).

**Row 10 implemented.** The tiled head saves 75% of the output scratch
with comparable latency. The [benchmark and reference tests](README.md#full-decoder-and-greedy-selection)
cover both projection modes. Write rotated keys and values directly into their final KV
slots. For greedy selection, project only the final live prompt row and
each new decode row. Compare a reusable logits vector with per-tile
maxima and a final GPU reduction. Preserve tie-breaking and verify every
logit in a diagnostic run. Keep intermediate scores and token feedback on
device. Never allocate a prompt-length by vocabulary logits matrix for
ordinary transcription.

Use `ZeContext`, `ZeBuffer`, `ZeBatch` and the existing module loader.
Keep weights, activations and KV in `ZeMemory::device`. From the first GPU
stage, compare recording per call with replay. Key reusable lists by the
dimensions, mode and addresses they capture. Test full and partial windows,
different audio at the same length and changes of capacity. Invalidate
lists before moving bound buffers. Share scratch across serialized lists
and isolate simultaneous requests. Budget KV as
`2 * 28 * 8 * 128 * bytes_per_element` per position, plus allocation
overhead. Compare right-sized reservations with incremental growth. Avoid
reserving the model maximum for every clip. Measure first use, steady state and
peak combined memory with Qwen4 separately.

Add a `qwen_asr_ze` target and register `asr_*` kernels from
`shaders/qwen-asr/` with `zero_ze_kernel`. Specify element layouts, byte
offsets, valid lengths and dispatch dimensions together. Follow
[AGENTS.md](../../AGENTS.md) for C++23, checked factories, `[[nodiscard]]`
results, RAII and exception-free error handling. Bootstrap each kernel
once and maintain Xe assembly thereafter. Test SIMD8 execution and chosen
logical subgroups per kernel, register usage and zero spills/fills.
Keep independent CPU implementations of model operations in references
and tests. Host file decoding and PCM preparation are separate from inference.

## 5. Expose one engine to callers

The [transcriber](transcriber.hpp) owns a serial GPU context and model weights.
Each transcription allocates independent decoder state. Accept a borrowed PCM span with its sample format,
channels and rate, including normalized mono input. Keep each block alive
and immutable until its copy or final direct GPU read completes, including
on cancellation. Accept language, optional context, output budget and
cancellation. Return language, text and completion status.
Keep generated IDs and timing available to
the benchmark. Use this same implementation for all entry points.

1. **Offline CLI implemented.** `zero asr` is registered in [main.cpp](../main.cpp). Leave automatic language detection
   on when the language is omitted.

   ```sh
   ./build/zero asr --model "$ASR_DIR" --audio speech.wav
   ./build/zero asr --model "$ASR_DIR" --audio speech.wav --language German --output json
   ```

2. **Long recordings complete for offline PCM16 WAV.** The [planner](chunks.cpp)
   selects one low-energy boundary at a time and preserves source offsets.
   The file path releases consumed pages after encoding. PCM16 downmix has a
   fixed scale across the recording. Each prompt and output budget must fit
   the decoder context before submission. The [1,201-second bilingual check](README.md#long-recordings)
   reproduced both isolated transcripts. On [three minutes of sustained speech](README.md#sustained-speech),
   a 30-second target cut median latency by 53% and peak decoder KV by 56%.
   All 541 normalized words matched the continuous decode. A 60-second
   target changed some wording away from the joins.
   Keep 1,200 seconds by default and offer shorter targets through
   `--chunk-seconds`. These offsets describe source samples. Word timestamps
   still require a separate aligner.
3. **Serving in validation.** [HTTP transcription](README.md#http-transcription)
   implements `--asr-model DIR`, opt-in `POST /v1/audio/transcriptions` and
   ordered user `input_audio` parts. The separate context has no waiting
   queue. Benchmark simultaneous Qwen4 and ASR with all experts resident
   when memory permits.
   Return JSON or text. Keep paths and remote URLs out of uploads. Cover
   body limits, malformed multipart, cancellation, overload and idle unload.
   Keep [chat capabilities](../serve/routes.cpp) accurate. Advertise chat
   audio only when ordered `input_audio` parts actually work. Pass final
   transcripts as escaped user content before tokenization and cache lookup.
   Isolate ASR state from Qwen4 slots. Verify concurrent users cannot share
   transcripts or KV. Compare separate contexts with shared context and
   independent submissions under concurrent load. Share immutable weights
   across ASR requests. Bound queued audio bytes and release completed ASR
   scratch before Qwen4 prefill. Transfer only transcript text across the
   model boundary. Allocate no ASR resources when disabled.
4. **Streaming in validation.** [The CLI and C++ API](README.md#streaming-transcription)
   implement replay and reuse. [Paired runs](README.md#streaming-benchmarks)
   matched native replay, including the late peak and short tail. The
   [three-minute streaming experiment](README.md#streaming-with-independent-windows)
   found growing latency with continuous history. Independent 30-second
   streams met the two-second update deadline and had fewer word edits
   than five-second streams on one reading. Streaming now resets after
   100 ms of relative quiet between 25 and 35 seconds, with a hard cutoff
   at 35 seconds. All 91 emitted events matched replay on the same reading.
   Check multi-speaker recordings and the frontend punctuation difference before
   declaring reference parity. Mirror the [reference streaming behavior](https://github.com/QwenLM/Qwen3-ASR/blob/7c6daf77a2421100f5fb066495372c00129d39ff/qwen_asr/inference/qwen3_asr.py)
   with two-second updates, two initial chunks without a fixed prefix,
   five-token rollback and a final partial-chunk flush. Track provisional
   versus finalized text and UTF-8 boundaries. Establish full replay first.
   Reuse state only after proving equivalence when new audio changes
   normalization, right-edge features or the last attention window.
   Append PCM in blocks without copying the entire history per update.
   Compare every partial and final output against replay. Invalidate
   affected features and dependent KV when the peak, padding, window or
   token prefix changes. Include a late loud sound and an incomplete final
   hop in tests. Bound per-stream storage and report limits explicitly.

## 6. Verification and performance evidence

Use small deterministic fixtures in fast tests. Run these gates from the
repository root after each implementation change.

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

Keep model checks and timing opt-in. Save fixture provenance, hashes,
commands, software revisions, device, memory, raw samples and benchmark
logs under `build/`. Use an independent reference to capture PCM, mel
frames, masks, convolution outputs, window boundaries, projected rows,
prompt IDs, first and subsequent logits, token IDs and parsed transcripts.
Require bit-identical native results throughout tuning. Investigate any
reference discrepancy and agree on numerical changes before accepting them.
Report word or character error rate against human transcripts separately
from model parity. Include clean and noisy speech, silence, multiple
languages, code switching, numbers and proper names.

Add a C++ stage harness and a proposed `zero bench asr` mode in
`src/bench/`. Time single requests first. Cover short speech, the
eight-second boundary, 30 seconds, several minutes and a long-form split.
Report real-time factor as wall seconds divided by audio seconds, with
values below 1 indicating faster-than-real-time processing. Separate model
load, input preparation, encoder, prefill, first token, subsequent decode
and total latency. Report p50 and p95 with sample counts for interactive
runs. Ensure output length and language agree before comparing throughput.

For integration, repeat [unprofiled `zero bench`](../../docs/inference-benchmark.md)
pp and tg with ASR disabled and enabled, plus fresh image controls when
vision is loaded. Keep all Qwen4 experts resident before timing. Use
`--expert-cache-max-slots 0` and verify JSON reports
`runtime.max_expert_cache_slots_per_layer == 0`,
`runtime.expert_cache_file == null` and `runtime.profiling == false`.
Report a memory shortfall if the models do not fit. Collect traces separately.

After the 0.6B path passes, evaluate [Qwen3-ASR-1.7B](https://huggingface.co/Qwen/Qwen3-ASR-1.7B)
with its own schema, shard handling, memory budget and the same corpus.
Compare accuracy gains against latency and residency cost before adopting it.
Environmental sound classification and speech synthesis are separate tasks.
