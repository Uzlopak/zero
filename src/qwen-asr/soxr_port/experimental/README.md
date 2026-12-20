# Fixed-rate Xe resampling experiment

This research prototype supports PCM16 mono or stereo at 44.1 or 48 kHz.
It is not production integrated and is not a general libsoxr implementation.
The CPU comparison uses an externally supplied libsoxr pinned to the revision
in `../PROVENANCE`. Its output is compared bit for bit before timing. The
parent directory contains the upstream license and component notices. The
OpenCL programs here are compiler-generated trial sources. The fused framing
kernel is maintained separately as Xe assembly under `shaders/qwen-asr/`; it
is an experimental candidate and is not production integrated. The runtime has no libsoxr dependency; the benchmark's
independent CPU reference does.

Build the repository's `zero_ze`, `zero_core` and `rapidyaml` libraries in an
isolated build directory, and separately build the pinned libsoxr static library.
Then, from the repository root:

```sh
ZERO_SOXR_SRC=/absolute/path/to/soxr ZERO_SOXR_LIB=/absolute/path/to/libsoxr.a \
  ZERO_ASR_CORE_BUILD=/absolute/path/to/zero-build scripts/bench_asr_resample_xe_build.sh
scripts/bench_asr_resample_xe.sh 48000 1 48001 /absolute/path/to/mono.pcm16 6
```

The input must be raw interleaved little-endian PCM16 with the given channel
count; it is repeated to the requested frame count. Timings are interleaved
ABBA/BAAB and include synchronous transfer as indicated in each record. Setup
includes context creation, module loading, allocation, filter planning, filter
FFT and graph preparation. `submit_sync_ms` is host submit-to-completion, not a
GPU hardware timestamp. `output_ready_ms` ends when the declared output
residency is ready; the metadata identifies device or host-USM output. CPU and
Xe timings use the same output residency. `ZERO_ASR_PINNED_INPUT=1` selects an
experimental host-USM input copy instead of a synchronous upload.
The build writes a manifest with library and binary hashes. This benchmark
requires Arc 140T and `ocloc`; no source or dependency is downloaded.

`bench_asr_resample_xe_forge.sh` is a Xe-Forge external adapter. It requires
`ZERO_ASR_XE_RAW` as a raw-record output path and a variant formatted as
`rate,channels,frames,absolute-PCM-path`.

## Results and limitations

On Arc 140T, the current preferred experimental path for a device-ready output
uses `ZERO_ASR_PINNED_INPUT=1`. It copies the borrowed input into a reusable
host-USM buffer on the CPU and lets the framing kernel read it, eliminating a
synchronous input upload. If the application already owns PCM in host-USM,
`ZERO_ASR_BORROWED_INPUT=1` measures that distinct starting condition.
`ZERO_ASR_PINNED_OUTPUT=1` writes the final waveform to host-USM, allowing a
host consumer to use it after graph completion without a readback submission;
this is a host-output comparison, not a device-ready one. In either output
mode the CPU reference writes directly into reusable host-USM, and for a
device output it uses the same synchronous upload operation as the candidate.

A paired, unprofiled repeat used 12 ABBA/BAAB rounds in each of two process
runs, with bitwise checks before timing. The 1-second fixtures contained
44,101 or 48,001 PCM frames; the 10-second inputs repeat those fixtures. Median
CPU/Xe device-ready times in milliseconds were:

| Input | Mono 1s | Stereo 1s | Mono 10s | Stereo 10s |
| --- | ---: | ---: | ---: | ---: |
| 44.1 kHz | 0.283 / 0.204 | 0.298 / 0.217 | 1.739 / 0.827 | 1.866 / 0.869 |
| 48 kHz | 0.234 / 0.199 | 0.227 / 0.202 | 1.532 / 0.860 | 1.693 / 0.813 |

A broader earlier sweep found 48 kHz short and 60-second regressions with this
path, and repeated timings showed occasional large outliers. The results are
resampling-only; they do not establish end-to-end feature or transcription
speedups. These kernels are compiler-generated prototypes; no hand-tuned Xe
assembly or broad rate support is implied. The host-USM frame and final-output
paths passed native bitwise checks, changed-input replay and poisoned guards.

A single shared FFT twiddle table removed about 3.6–4.0 MiB of repeated device
allocation at 60 seconds and passed bitwise tests, but produced mixed timing
results; it was not promoted. Four candidate kernel binaries remain only in the
local ignored build directory. The retained baseline still duplicates the table.
The current graph uses 17 dispatches, has no streaming interface, and stores
all FFT blocks, so long-clip memory use remains substantial.

## Frame and first FFT pass fusion

`ZERO_ASR_FUSED_FRAME=1` selects an experimental Xe assembly kernel
that combines PCM framing and the first radix-4 FFT pass. It preserves the
original arithmetic order and writes the same radix-4 layout, removing one
dispatch and one full framed-buffer write/read. Stage tests passed bitwise on
both input memory types, mono/stereo, both 44.1/48 kHz block schedules, short
and block-boundary frames, changed-input replay and poisoned output guards.
The full graph matched the pinned CPU output for 1, 10 and 60 seconds at both
rates and channel counts.

In four alternating ABBA process waves of six rounds each, the fused path was
faster in median device-ready latency on all twelve cases: 1.03–1.34× at 1s,
1.14–1.18× at 10s, and 1.05–1.13× at 60s. The timing ranges overlap in some
cases. These are exploratory unprofiled measurements of a single machine;
host-output performance and inference remain unmeasured. The retained assembly was bootstrapped from the compiler output and reports
SIMD8, 128 GRFs and zero spills/private memory. It has not been integrated into
production and should not be treated as an accepted production kernel.

To reproduce a device-ready comparison of the fused graph and CPU libsoxr,
use a raw mono PCM16 fixture with 48,001 frames. The harness tiles the
fixture to 480,001 input frames for this ten-second case.

```sh
ZERO_ASR_PINNED_INPUT=1 ZERO_ASR_FUSED_FRAME=1 \
  scripts/bench_asr_resample_xe.sh 48000 1 480001 "$PCM16" 6
```

In the fused runs, the median `output_ready_ms` values below include input
staging on Xe and upload of the CPU result. Each cell reports CPU / Xe
milliseconds across 24 samples per arm from two processes. Use this field
for device consumers. The Xe `ms` field also includes a host readback.

| Input | Mono 10s | Stereo 10s | Mono 60s | Stereo 60s |
|---|---:|---:|---:|---:|
| 44.1 kHz | 1.794 / 0.726 | 1.864 / 0.808 | 9.963 / 8.477 | 10.805 / 8.674 |
| 48 kHz | 1.528 / 0.718 | 1.641 / 0.703 | 8.801 / 9.220 | 9.793 / 9.783 |

The 48 kHz mono minute still favors CPU and stereo is close. An anomalously
slow CPU run in the one-second 48 kHz stereo comparison makes that ratio
unsuitable for a performance claim. Keep the CPU reference available.

A 2D-dispatch trial and a hand-edited assembly trial each passed the stage and
full-waveform bitwise checks. Separate profiles for one 10-second input showed
lower fused-stage times, but the paired unprofiled full-graph measurements had
mixed wins and regressions across both output residencies. Neither candidate
was retained. The traces were diagnostic and are not performance acceptance.

## No-SPIR-V assembly smoke test

The maintained fusion assembly has no `.spv` input. To assemble it in a fresh
ignored directory and run the checked stage comparison, first build the
standalone benchmark above to obtain the two unfused baseline binaries and the
Zero libraries. Then run from the repository root:

```sh
scratch=$(mktemp -d "$PWD/build/qwen-asr/fused-nospv.XXXXXX")
mkdir -p "$scratch/shader"
cp -R shaders/qwen-asr/asr_resample_frame_radf4/. "$scratch/shader/"
test ! -e "$scratch/shader/.spv"
ocloc asm -file asr_resample_frame_radf4.bin -dump "$scratch/shader" -device arl-h
scripts/check_ze_asm.sh shaders/qwen-asr/asr_resample_frame_radf4 \
  "$(command -v ocloc)" arl-h "$scratch/check"
TMPDIR="$scratch" c++ -O2 -std=c++23 -fno-exceptions -Isrc \
  src/qwen-asr/resample_frame_radf4_test.cpp \
  src/qwen-asr/soxr_port/resample_frame.cpp \
  src/qwen-asr/soxr_port/resample_frame_radf4.cpp \
  build/qwen-asr/cpu/libzero_ze.a build/qwen-asr/cpu/libzero_core.a \
  build/qwen-asr/cpu/librapidyaml.a -lze_loader -ldl -lpthread \
  -o "$scratch/resample_frame_radf4_test"
"$scratch/resample_frame_radf4_test" \
  build/qwen-asr/resample-xe-repro/bin/asr_resample_frame_pcm16_arl.bin \
  build/qwen-asr/resample-xe-repro/bin/asr_resample_radf4_first_arl.bin \
  "$scratch/shader/asr_resample_frame_radf4.bin"
```

The GPU test checks both host and device PCM input, both fixed-rate schedules,
mono and stereo, boundary sizes, changed-input replay, guard bytes, zero
spills/private memory, and rejected invalid buffer extents and overlaps.
