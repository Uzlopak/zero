# Standalone Qwen3-ASR input checks

These opt-in tests cover the input, model and frontend contracts in the
[ASR plan](PLAN.md). The input and model checks run on the CPU. The frontend
tests also need the Level Zero device and the assembled ASR kernels.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4
ctest --test-dir build -R '^(qwen_asr_|ze_asm_asr_)' --output-on-failure
# Optionally validate the local Qwen3-ASR-0.6B directory as well
ZERO_ASR_TEST_MODEL="$ASR_DIR" ctest --test-dir build -R '^qwen_asr_' --output-on-failure
```

The optional directory contains `config.json`, `generation_config.json`,
`preprocessor_config.json` and `model.safetensors`. The [configuration
checks](config.cpp) cover model, generation and feature settings.
[Weight validation](weights.cpp) checks the schema of all 612 BF16
tensors using the checked file spans from `SafeTensorsFile`. A successful
schema check cannot verify payload contents or establish weight tying.
Verify the full checkpoint hash separately when preparing the reference.
The optional model test also compares the embedding and output-head bytes;
storage can only be shared after the validated configuration and payloads
both permit it. The comparison reads mapped bytes without making a copy.

[WAV parsing](../audio/wav.cpp) returns a borrowed view of interleaved mono or
stereo PCM16 data in a RIFF/WAVE buffer at 8–192 kHz. Keep the original bytes alive
and unchanged for the duration of the view. The caller supplies the
maximum number of frames. Silence is valid and an empty stream fails.
`encoder_rows` takes the number of valid mel frames and returns the
number of audio pad tokens. Resampling, feature extraction and
transcription are separate stages.

## Mermaid traces

The standalone ASR frontend accepts 16 kHz mono or stereo PCM16 WAV input.
Build and trace it from the repository root with

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4 --target asr_trace
scripts/trace_graph_asr.sh --audio "$WAV" --trace-graph build/trace
```

Open `build/trace/asr.mmd` in [the Mermaid viewer](../../scripts/mermaid_viewer.html).
The six GPU dispatches cover PCM conversion, STFT power, filter validation,
log-mel, peak reduction and scaling. The summary counts output mel frames.
Timing starts with device-resident input and ends with device-resident features.
With `--model "$ASR_DIR/model.safetensors"` the same batch continues through
the three convolutions, input projection and positional addition. Add
`--encoder` to continue through the first attention residual. The trace
groups convolution dispatches by chunk and attention dispatches by window.
The script uses the same optional hardware counters as the text tracing scripts.
Set `ZERO_COUNTERS=0` for timestamps only, or run `build/asr_trace --audio "$WAV"`
for a stderr report alone.

For the [experimental resampler](resample-features.md), build its independent
comparison harness first. Set `ZERO_ASR_TRACE_GRAPH` to an output directory
to include the 44.1 or 48 kHz resampling stages in `asr.mmd`. For example,
with a one-second mono raw PCM16 file at 48 kHz, run

```sh
ZERO_ASR_TRACE_GRAPH=build/trace/48k scripts/bench_asr_resample_features.sh \
  48000 1 48000 "$PCM16" 1
```

This mode traces the original GPU input, runs the normal reference and replay
checks, and skips benchmark timing loops.

## Convolution and input projection

The [stem](stem.cpp) reads the device FP32 mel matrix in place. The first
convolution rounds inputs to BF16 and handles chunk padding during the load.
All three convolutions apply bias, round to BF16 and apply the reference
GELU before storing. A 6 KiB [lookup table](gelu_bits.inc) covers the nonlinear
range. The last convolution writes the projection order directly. Scratch
stays at 3,840,000 bytes across clip lengths. Convolutions one and three
share the larger of two buffers. Weights are packed once during upload.

The projection uses eight time steps per tile, reducing in 1,024-element
blocks. When the entire clip produces one row the pinned CPU model uses a
matrix-vector reduction instead. A dedicated kernel preserves that order.
The output is a device BF16 matrix of 896 values per live row.

Run the model comparison in the pinned CPU reference environment with at
least 11 seconds of speech. The test captures the actual inputs to encoder
layer 0 at twelve lengths from 1 to 1,100 frames, including both sides of
the 100- and 800-frame boundaries. It supplies the same FP32 mel matrix to
the GPU and checks the positioned rows bit for bit, including replay.

```sh
HF_HUB_OFFLINE=1 python tests/asr/compare_stem.py --model "$ASR_DIR" "$WAV"
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors"
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --bench-runs 16
scripts/bench_asr_stem.sh build-base build "$ASR_DIR/model.safetensors" "$WAV"
```

The last two commands time unprofiled device PCM16 through device encoder
inputs. They exclude loading, recording and one warm replay. The comparison
script expects two builds with ASR tests enabled and alternates their order.
On Arc 140T with the 11-second JFK clip, the first native version measured
106.12 ms median (102.67–110.89 ms) and the tiled version measured 29.23 ms
(27.85–33.72 ms), 16 samples each. These are local stage measurements.
External performance parity and transcription throughput remain open.

## First encoder attention

[EncoderAttention](encoder.cpp) consumes device BF16 stem rows in independent
windows of up to 104 rows. Each window runs LayerNorm, a combined Q/K/V
projection, 14-head noncausal attention and the output projection with a
residual add. The last projection rounds to BF16 before the add.
The projections pack pairs of BF16 weights at upload. One 182 KiB buffer
holds normalized rows and then context, alongside 546 KiB of Q/K/V storage.
Attention keeps one query's scores and probabilities in local memory.
No recording-wide attention matrix or CPU handoff is needed.

The pinned CPU reference uses eager attention on each window separately.
This makes the boundary explicit even when eager attention ignores cumulative
lengths. The tests compare the three kernels on 1, 2, 13, 39, 103 and 104 rows.
They also compare the stem and first residual together on the twelve lengths
above, perturbing rows after the first window on a separate replay.
JFK and `asr_en` matched bit for bit with Torch CPU AVX2. The LayerNorm
reduction, softmax and single-row matmul depend on the reference arithmetic.

```sh
HF_HUB_OFFLINE=1 python tests/asr/compare_stem.py --encoder --model "$ASR_DIR" "$WAV"
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors" --encoder
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --encoder-only --bench-runs 20
scripts/bench_asr_encoder.sh build-base build "$ASR_DIR/model.safetensors" "$WAV"
```

The comparison expects two builds with row 6 enabled. It alternates ABBA
and BAAB after a warm replay per process. Isolated runs start with stem
rows on the GPU. The complete graph starts with device PCM16. Both end
at the first attention residual. Times below are unprofiled Arc 140T medians
in milliseconds on 16 kHz prefixes of JFK. Each arm has 80 isolated and
16 complete samples per length.

| Audio | Rows | First exact attention | Optimized attention | First complete graph | Optimized complete graph |
|---|---:|---:|---:|---:|---:|
| 1 s | 13 | 0.468 | 0.252 | 3.44 | 3.32 |
| 8 s | 104 | 2.154 | 1.168 | 23.52 | 22.42 |
| 11 s | 104 + 39 | 2.596 | 1.596 | 31.76 | 30.82 |

The first exact version used serial statistics and softmax and reloaded
weights for each output row. The retained kernels parallelize the statistics
and exponentials and reuse projection weights across eight rows. A separate
head-major Q/K/V trial reduced isolated 104-row latency from 1.22 to 1.04 ms
but took 23.54 versus 22.63 ms through the complete graph. At 143 rows the
isolated times were both about 1.49 ms. Keep row-major views. These results
cover the first attention residual only. The encoder MLP, remaining layers
and native decoder are still pending.

## Feature and transcript comparison

The six feature kernels in `shaders/qwen-asr/` cover PCM conversion,
STFT power, the safety check for sparse filters,
log-mel, the clip maximum and in-place scaling. The OpenCL files are the
original compiler inputs. Subsequent assembly edits belong in the saved
`.text.*.asm` files.

The reference test requires the pinned Qwen3-ASR checkout from the plan,
Transformers 4.57.6, Torch 2.9.1 CPU and the local 0.6B checkpoint. Run it
from the repository root in that reference environment. Supply local audio
clips with different languages and speakers, including noisy and mixed
speech. No reference package is linked into Zero.

```sh
HF_HUB_OFFLINE=1 python tests/asr/compare_transcripts.py --model "$ASR_DIR" \
  /path/to/corpus/*.wav > build/asr-transcript-comparison.jsonl
```

Each clip uses the same normalized waveform, prompt, frame mask, BF16 cast
and greedy reference model on both passes. Only the FP32 feature matrix
changes. The test reports the PCM hash, feature errors, generated tokens,
language and transcript for each clip. A failed feature check or a single
different token, language or transcript fails the run. This isolates the
GPU frontend. It does not validate a native encoder or decoder.

Allow a mean absolute error of at most `5e-7` per clip and require exact
silence. Each FP32 value must be within `4e-5`. A larger difference up to
`1e-4` is allowed only if both values round to the same BF16 encoder input.
These limits apply solely to the pinned reference comparison. Native
kernel variants must still match bit for bit.

The six initial fixtures (silence, three impulses, a tone and speech)
reached `2.60e-5` maximum and `2.62e-7` mean. Across 14 calibration clips
in nine languages, the largest difference was `3.16e-5`. Four additional
recordings exposed one larger error of `6.88e-5`. Both values rounded to
BF16 bits `0xbf03`. On all three clips with peaks above `3e-5`, Torch mel
processing on the GPU power matrix reproduced the native value at the
worst bin, localizing the difference to spectral power. All 18 generated
token sequences matched. This is a regression set, not a population-wide
accuracy estimate.
