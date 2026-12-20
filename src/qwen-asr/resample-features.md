# Experimental resampling through log-mel

The standalone recorder appends fused 44.1/48 kHz resampling, clip-wide peak
normalization and the existing five native feature dispatches to one ordered
batch. Its resampled FP32 device buffer is `FeatureBuffers::wave`; the STFT
reads it directly. The timed Xe path performs no host waveform readback or
second full waveform copy. A separate 16 kHz entry records the existing PCM
conversion and feature stages without the resampler. The optional comparison
harness uses pinned CPU libsoxr as an independent reference; the recorder has
no libsoxr dependency.

Input, two block FFT buffers and per-block twiddles live through resampling;
the normalized wave lives through STFT; power lives through sparse mel; mel
lives through scale and the next consumer. Constants and recorded commands
remain live throughout replay. The prototype retains all FFT blocks and
repeats twiddles per block; it has no bounded streaming or production engine
integration. The checked recorder rejects overlapping inputs and outputs, but
other ownership and resource-lifetime duties remain with the caller.

## Build and verification

First follow [the fixed-rate build instructions](soxr_port/experimental/README.md).
With the same `ZERO_SOXR_SRC` and `ZERO_SOXR_LIB` values, build the benchmark:

```sh
scripts/bench_asr_resample_features_build.sh
scripts/bench_asr_resample_features_tests_build.sh
```

The first builds the optional comparison benchmark; the second builds the
CPU shape, 16 kHz GPU, and fixed-rate GPU tests. They use the isolated
`zero_ze`, `zero_core` and `rapidyaml` libraries; no shared CMake target has
been added. With those two binaries in `build/qwen-asr`, run:

```sh
scripts/bench_asr_resample_features_test.sh "$PWD/build/qwen-asr/resample-peak"
```

The script holds `build/qwen-vl/gpu.lock`. The 44.1/48 kHz comparison verifies
waveform and final normalized log-mel bits against pinned CPU libsoxr feeding
the same native feature recorder, then repeats with changed PCM. It checks
poisoned waveform and mel guards and invalid channels/overlap. The independent
16 kHz test compares the wrapper to the existing PCM plus features dispatches.
The reflection boundary remains 201 samples. Cross-library Torch tolerance
is unrelated to these strict native and CPU-resampler checks.

## Paired timing

The standalone runner times borrowed PCM through device-ready normalized mel,
including CPU reference output upload or Xe input staging and each graph's
completion. CPU output is written directly into reusable host-USM before device
upload. Xe stages PCM into reusable host-USM; no extra full waveform copy is
made. Setup includes context and module loading, allocation, immutable filter
planning and FFT, and graph recording. Results are not end-to-end inference.

```sh
scripts/bench_asr_resample_features.sh 48000 1 480001 "$PCM16" 6
scripts/bench_asr_resample_features_sweep.sh "$FIXTURE_DIR" "$OUTPUT_DIR" 6
```

Each process holds the shared GPU lock, performs exact parity and changed-input
replay first, and alternates ABBA/BAAB; each round provides two samples per arm.
The sweep uses 4,800-frame short cases, 1, 10, 30 and 60 seconds, and tiles the
one-second seed for longer cases. An external Xe-Forge adapter is available as
`scripts/bench_asr_resample_features_forge.sh`; set `ZERO_ASR_FEATURE_RAW` to a
raw output path and pass a variant `rate,channels,frames,absolute-PCM-path`.

On Arc 140T the repeated CPU/Xe medians in milliseconds were:

| Input | Mono 1s | Stereo 1s | Mono 60s | Stereo 60s |
| --- | ---: | ---: | ---: | ---: |
| 44.1 kHz | 0.456 / 0.333 | 0.457 / 0.325 | 16.606 / 15.770 | 17.637 / 16.506 |
| 48 kHz | 0.366 / 0.311 | 0.399 / 0.326 | 15.118 / 15.953 | 16.680 / 17.286 |

Each value combines 48 samples per arm over two process runs. Ranges overlapped
for long shapes, and short cases include large CPU outliers, so close cases do
not establish a win. In a separate 48 kHz mono 10-second Xe-Forge run, CPU/Xe
medians were 2.735/1.971 ms. At 48 kHz, the earlier short medians favored CPU
and the 60-second repeats favored CPU; the equal-or-faster gate remains open.
Setup in the broader sweep was approximately 48–72 ms. Reported allocation
records sum explicitly created ZeBuffers only: 60-second cases reached about
46.5 MiB device and 14.6 MiB pinned host. Fixture, planning, validation and
libsoxr host allocations are excluded, so these are not total peak memory.

A scratch fusion of spectrum multiplication with inverse PFFFT preprocessing
passed captured-stage and full-waveform bitwise checks. Balanced full-frontend
measurements produced mixed gains and regressions, including a 44.1 kHz mono
one-second regression from 0.343 to 0.379 ms and a 48 kHz stereo ten-second
regression from 1.955 to 2.076 ms. The candidate was removed; its local trial
records remain under `build/qwen-asr/spectrum-preprocess/`. The retained path
keeps the original global ordering and numerical operations.

A separate two-pass peak reduction was also tested. It matched pinned values,
signed-zero cases, replay and guards, but the 48 kHz repeat showed large
short-case regressions and only small, noisy minute-long gains; the 44.1 kHz
minute case also regressed in an earlier run. The trial was not retained.
The candidate and raw data remain in `build/qwen-asr/absmax-partial/`.

## Optional local-memory FFT trial

`ZERO_ASR_RADF4_THREE_AUTO=1` enables an optional candidate at 45 seconds or
longer; shorter clips use the original three dispatches. It combines forward
PFFFT radix-4 passes 2–4 in one 256-thread workgroup per FFT block, preserving
the per-pass FP32 operation order and output layout. It uses two 2,048-float
local arrays (16 KiB SLM), SIMD8, 128 GRFs and no reported spills or private
memory. The maintained assembly under `shaders/qwen-asr/asr_resample_radf4_three/`
is bootstrapped from the adjacent OpenCL source and assembles without `.spv`.
The build script assembles a copy of the source; it does not regenerate it.

Captured-stage tests matched 73,728 FP32 values at 44.1 kHz and 69,632 at
48 kHz, including replay and output guards. Full resampling and mel output
matched the independent CPU path bitwise with poisoned scratch and changed
input immediately below and at the 45-second boundary for both rates and
channel counts. A separate diagnostic profile of 48 kHz mono at 60 seconds
reported the three original forward passes at approximately 687 + 696 +
709 µs and the fused pass at 868 µs. Profiled results identify a cost and are
not the performance acceptance measurement.

In reversed-order unprofiled pairs, baseline/fused full-frontend medians were
15.005/13.464 ms and 16.534/15.067 ms for 44.1/48 kHz mono at 60 seconds;
stereo was 15.661/14.564 and 17.247/15.400 ms. Forty-five-second pairs at the
exact selection boundary favored the fused path in all four cases, but their
ranges overlapped; the identical-path control just below the boundary differed
by roughly 2–3% from order noise. Each full-frontend result includes PCM input
staging and device-ready mel completion. Model inference and peak unified
memory have not been tested. Shorter paths retain the original dispatch after
an earlier 10-second stereo regression.

A manually edited assembly variant removed a redundant prologue instruction
and passed exact checks, but its full-frontend timings were mixed, so the edit
was not retained. A separately compiled 256-GRF variant passed bitwise tests
but had slower 60-second medians in all four rate/channel combinations; the
128-GRF variant remains. These alternatives remain only in the ignored build
directory. To run the captured-stage and dispatch-boundary checks after
building the isolated tests:

```sh
scripts/bench_asr_resample_features_radf4_test.sh \
  "$PWD/build/qwen-asr/resample-long" \
  "$PWD/build/qwen-asr/soxr-inverse-44100" \
  "$PWD/build/qwen-asr/soxr-inverse-48000"
```

For paired unprofiled comparison of the baseline and guarded local FFT on a
single shape, with the lock held across the entire ABBA group:

```sh
scripts/bench_asr_resample_features_radf4_compare.sh \
  48000 1 2880001 "$PCM16" "$OUTPUT_DIR" 6
```

A separate Xe-Forge external run with this guard enabled and a 60-second mono
input reported CPU/Xe medians of 17.074/15.293 ms at 44.1 kHz (1.12× in that
run), and 15.163/15.176 ms at 48 kHz (indistinguishable). Each arm had 16
samples; the wider 48 kHz long-input gate remains open.
