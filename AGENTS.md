# Repository instructions

Use [task.md](task.md) for milestone details only when the user has declared a milestone active. Current user instructions take precedence over stale milestone notes.

## Code and invariants

- Engine C++ uses explicit `Result<T>` / `Status` error returns from
  `src/status.hpp`; owning objects with fallible initialization use checked
  factories. C++ exception handling, `#include <stdexcept>`, `throw`, and
  `try`/`catch` are forbidden throughout `src/`, including tests. Every engine
  target compiles as C++23 with `-fno-exceptions`. Validate indices before
  access, use checked lookup rather than exception-based `.at()`, and parse
  numbers with `std::from_chars()`. Propagate errors while preserving RAII
  cleanup; do not substitute unconditional process termination for recoverable
  input, file, Vulkan or model errors. Tests inspect expected failures directly;
  the test assertion helper may terminate a failing test process.
- Mark fallible `Result`/`Status` APIs `[[nodiscard]]`. The build treats ignored
  results as errors so a failed operation cannot silently disappear at a call site.
- Keep each implementation file focused on one responsibility. Aim for roughly 60–180 lines where appropriate and keep small interfaces concise. Place `*_test.cpp` beside its C++ module in `src/`. Keep shader sources in `shaders/` and generated SPIR-V and executables in `build/`.
- Per-token model work (embedding, sampling and argmax, draft preparation and acceptance) runs on the GPU. CPU implementations are only for references and tests; ask before adding any other.
- Keep the CPU reference independent of the GPU implementation. Share the production C++ modules, dispatch recording, queue submission, and mapped readback between the test and benchmark executables.
- Document these four contracts in brief comments at the points of use. Omit comments that restate individual statements.
  1. At the Q4_K decoder, explain block offsets, packed scale/min bits, nibble selection, and index units. At FP16 SLM packing, explain `channel / 2` as the word index and `channel & 1` as the half selector.
  2. At packed SLM loads, record the logical subgroup lane-to-word mapping, its relationship to the hardware execution width, and the stride that keeps accesses contiguous across banks.
  3. At the SwiGLU handoff, name the SSBO and barrier state. Explain how workgroup synchronization orders producer writes before device-scope publication and propagates the acquire to consumer lanes. Record the uniform abort condition.
  4. Use the macros from `src/specialization_ids.hpp` for both the GLSL declarations and the host specialization entries in `src/vk_pipeline.cpp`. Refer to the shared header at both sites.

- Level Zero kernels (`src/ze_*`) are hand-kept Xe assembly in `shaders/ze/<name>/`: an `ocloc disasm` dump whose `.text.<name>.asm` is the source of truth, assembled by `ocloc asm` into `build/ze/<name>.bin` and loaded natively. Never regenerate an `.asm` from a binary, because that drops any comments it carries. Comments in the `.asm` are optional and are not an acceptance criterion; where present they are `//` only. `scripts/check_ze_asm.sh` (a ctest per kernel) requires the comment-stripped file to assemble to the same bytes. Arc 140T executes SIMD8 natively, so write `(8|M0)` and `dpas.8x8`; subgroup 16 and 32 are logical. Keep weights, state and activations in `ZeMemory::device` buffers (fill and copy through `ZeContext`); shared USM is CPU-coherent and measurably slower for the GPU, so use it only for what the host touches each step (step, token ids, logits, selected token). A kernel whose buffers are all under 4 GB may start its `.cl` baseline with `// ze-options:` (empty flags) for stateful 32-bit addressing, which `scripts/ze_bootstrap.sh` honors; measure per kernel, since it is not always faster. Level Zero results must stay bit-identical to Vulkan until a numerics change is agreed: `build/ze_parity_test` per kernel, `build/qwen35_ze_check MODEL build/ze DECODE TOKEN...` for the whole model. Drafting is covered too: `ZERO_ZE_DRAFT=n [ZERO_ZE_SCREEN=1 ZERO_ZE_TEMP=t ZERO_ZE_P_MIN=p ZERO_ZE_N_MIN=n]` makes the check compare `speculate()` tokens and accept counts with Vulkan, and `ZERO_ZE_PROFILE=1` prints per-projection GPU time; judge any `q8_xmx` tiling change by that profile, not by `ze_xmx_bench` alone. The 2-bit draft screen is packed on the CPU once at load (`qwen35_ze_screen.cpp`); everything per token runs on the GPU.
- Quantization changes (lower-precision weights, activations, KV or other stored values, or any approximation of what a model computes) are considered, proposed or implemented only when the user explicitly says so. Do not suggest them as a speed option.
- Distinguish Arc 140T hardware execution width from Vulkan logical subgroup size. Logical subgroup 16 is supported and may improve performance; do not force subgroup 8 globally. Select the subgroup size per kernel and mode, keep host requests consistent with shader lane mappings, and validate correctness, register usage, and zero spills/fills. Retain subgroup 8 where needed to control register pressure; use comparable benchmark evidence for performance claims.

## Build and tests

Do not use Python for scripts in `./scripts/`, including Python invoked from
shell wrappers. Use shell scripts or compiled C++ tools instead.

Write the colocated tests first and use red–green–refactor. After building an implementation change, run the fast gates from the repository root.

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

Keep routine tests free of benchmark timing loops, warmups, and L2 eviction. Use [the milestone's benchmark commands](task.md#test-and-benchmark-commands) for performance acceptance. Collect profiler traces in separate runs. Use the same harness, fixtures, and timing settings for baseline and candidate comparisons.

## Parallel implementation

Agree on shared interfaces and the host–shader ABI before assigning work. Give each subagent exclusive ownership of its listed paths and start queued packages as slots free up. The orchestrator owns shared headers and the build definitions, coordinates interface changes, and serializes integrated GPU tests and benchmarks.

## Git checkpoints

When beginning an implementation that calls for Git checkpoints, initialize Git if the workspace has no repository. Create or extend `.gitignore` with `build/`, `*.spv`, `*.gguf`, and `*.bin`.

The orchestrator creates the milestone commits specified in [task.md](task.md). Stage new milestone files by explicit path and use `git commit --only` with the milestone paths to preserve unrelated staged changes. Use the checkpoint that passed the required correctness and performance checks as the tuning baseline.
