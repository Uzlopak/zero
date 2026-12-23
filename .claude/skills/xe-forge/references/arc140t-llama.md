# Arc 140T and zero

The file name dates from an earlier llama.cpp workflow. This is the target and coverage checklist for zero.
Hardware facts are in [docs/arc140t.md](../../../../docs/arc140t.md); rules are in [AGENTS.md](../../../../AGENTS.md).

## Target

- Intel Arc 140T (Arrow Lake-H, Xe-LPG+), Linux `xe`, `ocloc` device `arl-h`.
- SIMD8 is native: write `(8|M0)` and `dpas.8x8`. No FP8 or FP4 matrix operands.
- Level Zero only. Record driver and IGC versions with results (`ocloc --version`, the package list).

## Running safely

- Serialize GPU work. No build or test run beside a timing.
- Ask before any timing or profiling run, and say when the GPU is free again.
- `scripts/benchmark_gpu_guard.sh LABEL LOG COMMAND...` stops a run after 180 s or below 4 GiB of available memory.
- On a hang, reset or device loss, stop GPU work and keep stdout, stderr and `journalctl -k` for that window.

## Cover what the engine runs

| Change touches | Include in the checks |
| --- | --- |
| Decode projections, experts | 1 token, plus the widths verification uses; row and column tails; real grids |
| Prefill kernels | full 1024-token chunks, partial tails, one and two chunks sharing experts |
| Attention and KV | FP32 and NVFP4 caches, QSA on and off, 16 key and 32 value heads, causal boundary, segment edges |
| DeltaNet | state and convolution history across steps, rollback of rejected drafts |
| Drafting (MTP, DFlash 2) | each draft width, rejected suffix, the decode step that follows |
| Sampling | greedy and sampled, penalties and filters on and off |

A kernel can pass at small size and fail in the model, so follow studio checks with the
[model checks](framework.md). Compare every output and state buffer, and guard unused space behind them.

## Prove a result

1. Bits in the studio against the CPU reference and the shipped kernel, several times over.
2. Real-model tokens and states with `qwen4_ze_check`.
3. Full `ctest`.
4. Unprofiled `zero bench`, alternating baseline and candidate.
