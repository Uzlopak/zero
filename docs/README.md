# Documentation

| Document | Contents |
| --- | --- |
| [server.md](server.md) | `zero serve`: the OpenAI-compatible endpoint, its options and `/metrics` |
| [inference-benchmark.md](inference-benchmark.md) | `zero bench`: llama-bench-style throughput, its timing and logits contracts |
| [qwen4-plan.md](qwen4-plan.md) | Qwen4-35B-A3B on Level Zero: plan and status |
| [rfc-dflash2-qwen4.md](rfc-dflash2-qwen4.md) | DFlash 2 block drafter for Qwen4 |
| [jinja.md](jinja.md) | Hugging Face chat templates and the Rust MiniJinja engine |

Every model runs on Level Zero with hand-kept Xe assembly kernels from `shaders/` (`common`, `qwen4`, `dflash2`, `ngram`); see
[AGENTS.md](../AGENTS.md) for the kernel workflow and the engine's invariants.

## Verification

From the repository root:

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

Keep routine tests free of benchmark timing loops. Serialize GPU benchmarks with
`scripts/benchmark_gpu_guard.sh`, freeze binaries and the launcher before a comparison, and run
profiling separately from timing.
