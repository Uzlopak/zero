# Standalone Qwen3-ASR input checks

These opt-in CPU tests cover the input and model contracts in the
[ASR plan](PLAN.md). They run without the GPU, a model download or an
audio recording.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4 --target qwen_asr_config_test qwen_asr_weights_test qwen_asr_wav_test
ctest --test-dir build -R '^qwen_asr_' --output-on-failure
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

[WAV parsing](../audio/wav.cpp) returns a borrowed view of the PCM16
data in a mono 16 kHz RIFF/WAVE buffer. Keep the original bytes alive
and unchanged for the duration of the view. The caller supplies the
maximum number of frames. Silence is valid and an empty stream fails.
`encoder_rows` takes the number of valid mel frames and returns the
number of audio pad tokens. Resampling, feature extraction and
transcription are separate stages.
