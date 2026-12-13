# Documentation

| Document | Contents |
| --- | --- |
| [server.md](server.md) | `zero serve`: the OpenAI-compatible endpoint, its options and `/metrics` |
| [inference-benchmark.md](inference-benchmark.md) | `zero bench`: llama-bench-style throughput, its timing and logits contracts |
| [qwen4-plan.md](qwen4-plan.md) | Qwen4-35B-A3B on Level Zero: plan and status |
| [rfc-dflash2-qwen4.md](rfc-dflash2-qwen4.md) | DFlash 2 block drafter for Qwen4 |
| [jinja.md](jinja.md) | Hugging Face chat templates and the Rust MiniJinja engine |
| [task.md](task.md) | Milestone details, used only when a milestone is declared active |
| [others.md](others.md) | Ideas from other engines for Qwen4, ranked |
| [dflash2-others.md](dflash2-others.md) | DFlash 2: approaches still open |
| [web-ui.md](web-ui.md) | Web UI: assessment of other engines and a prioritized plan |
| [todo-prompt-cache.md](todo-prompt-cache.md) | Prompt cache and server prompt path: what is left |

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

## Tracing

`zero --trace LIST` takes `startup`, `prefill` and `decode`, comma-separated, and prints to stderr: the load phases with
their times, page faults and bytes, and each turn's GPU time per kernel. `zero serve` takes `startup` only.
`--trace-graph DIR` also writes `DIR/PHASE.mmd`, a Mermaid flowchart per traced phase (the last turn's); open it with
`scripts/mermaid_viewer.html`. Its edges show execution order and barriers, not data flow. Tracing adds profiling
overhead, so measure performance with `zero bench`.
