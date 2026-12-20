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
The standalone frontend has no integrated speech encoder or transcript decoder.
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

## Feature and transcript comparison

The optional GPU tests assemble six Xe kernels from `shaders/qwen-asr/`.
They cover PCM conversion, STFT power, the safety check for sparse filters,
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
