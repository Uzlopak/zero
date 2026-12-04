# Logical subgroup 16 Gate/Up experiment

This opt-in experiment compares two logical subgroup widths in the production
single-token vector Gate/Up path. It does not use XMX or change the default:
`ZERO_MOE_DECODE_GATE_SUBGROUP=8` (also the unset behavior). Set it to `16` to
select `inkling_moe_gate_decode16` for packed NVFP4/Q8, hidden size 2304,
intermediate size 1152, top-eight routing and batch one. Other shapes retain
their existing selection. An enabled MoE XMX path retains its existing priority;
disable it when comparing these vector variants. Invalid width settings fail
scratch initialization rather than silently selecting another width.

Both kernels use 128 threads. SG16 maps its two eight-lane halves to adjacent
four-row tiles, retaining K positions, packed weight addressing and producer
FMA order. A padded shared-memory array exchanges partial sums, followed by
XOR shuffles within each eight-lane half. Logical subgroup width is distinct
from Arc 140T's hardware execution width. Subgroup size control and shuffle
support are checked before selecting the new kernel. The shuffle semantics
come from the [Khronos subgroup specification](https://github.com/KhronosGroup/GLSL/blob/main/extensions/khr/GL_KHR_shader_subgroup.txt).

Regression tests preceded the implementation; the first runtime screen failed
on the missing new shader. Tests now cover both weight formats, empty and
unequal K-chain lengths, changed-input replay, expert order, output guards,
the complete handoff against the SG8 control, and selected outputs against an
independent CPU reference. The numerical bound is absolute error `2e-5`.
Production dispatch tests verify the width selection, top-two fallback and
invalid-setting rejection. No byte-identity claim is made for all handoff values.

| Format | SG8 registers | SG16 registers | Spills / fills |
| --- | ---: | ---: | --- |
| NVFP4 | 20 | 40 | Zero for both |
| Q8_0 | 25 | 50 | Zero for both |

These are compiler diagnostics, not occupancy measurements. The complete-model
pilot uses the NVFP4 checkpoint and QA200 prompt with 64 greedy output tokens,
ordinary decode, packed prefill 64 and no profiler. A single frozen executable
and shader set is shared by both arms; only the subgroup setting changes.
The order is SG8, SG16, SG16, SG8.

| Width | First process, tok/s | Second process, tok/s |
| --- | ---: | ---: |
| SG8 | 14.554 | 14.475 |
| SG16 | 14.480 | 14.432 |

SG16 is approximately 0.4% slower by the two-process means. This small pilot
establishes no performance advantage and is not the full paired acceptance
protocol. All four 64-token ID streams match. All memory guards exit zero
without stopping a process; minimum available system memory is 6,668,292,096
bytes. These observations do not measure GPU allocation or a memory reduction.
There is no Q8 complete-model performance claim from the numerical Q8 tests.

Raw evidence is ignored under `build/vector-sg16/`: `red.log`,
`all-formats.log`, the build and CTest logs, and `e2e/` with the immutable
launcher, frozen executable/shaders, hashes, prompt, outputs, token IDs and
memory records. Reproduce with the same model and common command in both arms:

```sh
env ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 \
  ZERO_Q8_HEAD_INT8=1 ZERO_MOE_DECODE_GATE_SUBGROUP=8 \
  ./build/zero --gguf /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  --prompt "$(cat prompts/qa200.txt)" --no-speculative --prefill-batch 64 \
  --no-prefill-fallback --max-tokens 64 --trace-token-ids
```

Repeat with width 16 in balanced order, freeze inputs first, serialize with both
GPU locks and use `scripts/benchmark_gpu_guard.sh`. Compare every emitted ID.
Run the independent `engine_tests inkling_moe` gate before timing. SG16 remains
an experimental comparison option; SG8 remains the production default.

Final consolidation gates (`cmake -S . -B build`, `cmake --build build
--parallel`, `ctest --test-dir build --output-on-failure`) pass: 164 tests pass
and the unavailable runtime-validation test skips, out of 165 registered tests.
Removing unused fallback preprocessor branches from the new shader preserves
the benchmarked SPIR-V byte for byte (SHA-256
`10d6fa94e2d15fd8dc1294b1b5a5e55c0e0e7f4b2816b4f481737ca5c57ba4a5`).
