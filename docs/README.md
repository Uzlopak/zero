# Documentation

| Document | Contents |
| --- | --- |
| [web-tools-coordination-plan.md](web-tools-coordination-plan.md) | Same-host coordination and shared rate limits for stdio Web Tools processes |
| [web-tools-production-readiness.md](web-tools-production-readiness.md) | Work and verification for a production Web Tools rollout |
| [server.md](server.md) | `zero serve`: the OpenAI-compatible endpoint, its options and `/metrics` |
| [mmproj.md](mmproj.md) | Qwen4 image input, web chat, tests and vision performance across engines |
| [Qwen-VL implementation plan](../src/qwen-vl/PLAN.md) | Replace mtmd with a native Level Zero image encoder and projector |
| [Qwen-ASR implementation plan](../src/qwen-asr/PLAN.md) | Native Qwen3-ASR transcription, per-stage benchmarks and Qwen4 integration |
| [qwen-image-2.1.md](qwen-image-2.1.md) | Plan: Qwen-Image 2.1 text-to-image (Turbo first) on Level Zero, with editing, CFG and server later |
| [arc140t.md](arc140t.md) | What the Arc 140T can do: topology, memory, compute rates, data types and open questions, each marked by how it is known |
| [asm-check-plan.md](asm-check-plan.md) | Plan: one checker for the Level Zero assembly, from the existing scanners and the known bad forms |
| [integer-dpas.md](integer-dpas.md) | Proposal: exact low-bit weights on the integer matrix engine; FP16, INT16 or INT8 activations for Qwen4 prefill and the Qwen-Image DiT |
| [Intel NPU experiments](npu.md) | Test npunlock on Linux and measure ASR and vision offload alongside GPU inference |
| [protocols.md](protocols.md) | OpenAI Responses and Anthropic Messages, streaming, tools and token counts |
| [sampling.md](sampling.md) | GPU sampling order, top-k, min-p, bias and output probabilities |
| [advanced-sampling.md](advanced-sampling.md) | DRY, typical sampling, XTC and sampler order |
| [slot-control.md](slot-control.md) | Authenticated slot save, restore and erase |
| [continuations.md](continuations.md) | Assistant continuations and Qwen code infill |
| [memory-fitting.md](memory-fitting.md) | Estimate memory and choose expert placement |
| [sampling-optimization.md](sampling-optimization.md) | Before and after GPU filter throughput, exact cutoff search and verification |
| [feature-benchmarks.md](feature-benchmarks.md) | Arc 140T measurements for sampling, drafting, prompt reuse and server latency |
| [generation-benchmark.md](generation-benchmark.md) | Compare real drafting and synthetic acceptance on the same fixtures |
| [joint-decoding.md](joint-decoding.md) | Packed NVFP4 correctness, shared-pass counters and two-request throughput |
| [disk-cache.md](disk-cache.md) | Bounded disk checkpoints, eviction and restart behavior |
| [ram-ttft.md](ram-ttft.md) | Cold, same-slot and cross-slot time to first token with two and four concurrent requests |
| [Multi-agent cache implementation plan](multi-agent-cache.md) | Route returning agents, share KV prefixes and benchmark more conversations than execution slots |
| [Multi-agent replay benchmark](agent-replay.md) | Generate versioned traces, check fork parity and compare cache reuse and memory |
| [Checkpoint RAM sharing](checkpoint-pool.md) | Compare shared and split budgets across busy and idle slots |
| [Checkpoint placement](checkpoint-placement.md) | Measure the cost of retaining forks, short turns and edited prompts |
| [Shared prefix lookup and cold prefill](prefix-prefill.md) | Compare linear and compressed lookup and coordinate simultaneous requests |
| [Private KV copies](private-kv-copy.md) | Compare host and device restores from one parent into private child slots |
| [Resume routing](resume-routing.md) | Compare live extensions, checkpoint reuse and measured routing costs |
| [Checkpoint transfer results](checkpoint-transfers.md) | Reproduce batched Level Zero copies and compare checkpoint latency with synchronous transfers |
| [Level Zero page sharing on Arc 140T](kv-alias.md) | Driver limits, GPU correctness checks and costs of sharing versus copying a prefix |
| [cache-identity.md](cache-identity.md) | When saved state is compatible with a model and engram |
| [idle.md](idle.md) | Release a loaded model and wake it on demand |
| [cli-schema.md](cli-schema.md) | JSON Schema and recursive GBNF constraints in the CLI |
| [presets.md](presets.md) | Named INI presets and command-line overrides |
| [download.md](download.md) | Explicit public Hugging Face file downloads |
| [agentic.md](agentic.md) | OpenCode setup, reproducible coding tasks and integration results |
| [tool-calls.md](tool-calls.md) | Tool argument validation, JSON Schema profile and pending GPU constraints |
| [inference-benchmark.md](inference-benchmark.md) | `zero bench`: llama-bench-style throughput, its timing and logits contracts |
| [decode-performance.md](decode-performance.md) | Qwen4 decode tuning handoff, measured gains, failed experiments and parity checks |
| [prefill-unification.md](prefill-unification.md) | Plan: check NVFP4's prompt attention paths; leave f32's where they are |
| [decode-unification.md](decode-unification.md) | Plan: check the NVFP4 decode path; leave f32 where it is |
| [simd8-performance.md](simd8-performance.md) | Arc 140T kernel tuning, register budgets, measured gains and failed experiments |
| [repeat-penalty.md](repeat-penalty.md) | Repetition, presence and frequency penalties for generation, serving and benchmarks |
| [qwen4-plan.md](qwen4-plan.md) | Qwen4-35B-A3B on Level Zero: plan and status |
| [rfc-dflash2-qwen4.md](rfc-dflash2-qwen4.md) | DFlash 2 block drafter for Qwen4 |
| [jinja.md](jinja.md) | Hugging Face chat templates and the Rust MiniJinja engine |
| [task.md](task.md) | Milestone details, used only when a milestone is declared active |
| [others.md](others.md) | Ideas from other engines for Qwen4, ranked |
| [colibri-new.md](colibri-new.md) | colibri ideas: tool-call parsing, an n-gram lookup guard, reloading cached experts |
| [llama-cpp-roadmap.md](llama-cpp-roadmap.md) | llama.cpp feature comparison, implementation status and remaining work |
| [expert-streaming.md](expert-streaming.md) | Disk-backed Qwen4 experts, cache sizing, conditional jumps and benchmarks |
| [expert-residency.md](expert-residency.md) | Which experts stay resident and how to wait less for the others; plan, stages 1 to 6 built |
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

YAML parsing uses [rapidyaml 0.16.0](https://github.com/biojppm/rapidyaml/releases/tag/v0.16.0),
downloaded and verified by SHA-256 during configuration. For offline builds, set
`ZERO_RAPIDYAML_DIR` to a directory containing that release's `singlehdr.hpp` asset
renamed to `ryml.hpp`. New YAML readers should use `core/yaml.hpp`: it owns the parsed
input and returns parse errors through `Result` without exceptions or global callbacks.
The current reader extracts kernel register counts only from the ELF `.ze_info`
section and the exact `kernels[].execution_env.grf_count` field; missing or invalid
metadata produces the existing unknown value, 0.

Keep routine tests free of benchmark timing loops. Serialize GPU benchmarks with
`scripts/benchmark_gpu_guard.sh`, freeze binaries and the launcher before a comparison, and run
profiling separately from timing.

## Tracing

`zero --trace LIST` accepts `startup`, `vision`, `prefill` and `decode`, comma-separated.
It prints loading times, page faults, bytes and per-kernel GPU times to stderr for the selected phases.
`zero serve` takes `startup` only.
`--trace-graph DIR` also writes `DIR/PHASE.mmd`, a Mermaid flowchart per traced phase (the last turn's); open it with
`scripts/mermaid_viewer.html`. Its edges show execution order and barriers, not data flow.
`scripts/trace_graph.sh ZERO_ARGS...` runs `zero` with these options and the counters below set up.
`scripts/trace_graph_startup.sh`, `_vision.sh`, `_prefill.sh` and `_decode.sh` each trace one phase.
See [vision tracing](mmproj.md#vision-traces) for image prompts and
[ASR tracing](../src/qwen-asr/README.md#mermaid-traces) for the standalone audio frontend.
Each kernel's node gives its grid (workgroups)
and block (workgroup size), shared local memory, registers per thread, logical subgroup size and theoretical occupancy:
the share of the device's hardware threads its groups can hold at once, the lower of the thread and shared-memory
limits; nothing is measured. A core's shared memory is taken as the driver's 64 KB per-group limit, so a figure it
limits may read low. A grid a kernel writes reads N/A. The server serializes GPU
model calls; their native command queues may differ.

Nodes also give the idle gap before the kernel started (in the profiled run, within its batch) and `weight_bw`, the
weight bytes read over the run time as a share of the 69.5 GB/s the Arc 140T streams; activations and KV are not
counted, and a figure above 110% is dropped. `[MEM-BOUND]` marks a `weight_bw` of 70% or more, else
`[LATENCY/LAUNCH-BOUND]` a gap no shorter than the run. Where they apply, nodes also give the spill size, the hardware
threads launched and the shortest and longest time.

`ZET_ENABLE_METRICS=1` adds hardware counters (`ComputeBasic`) to the dispatches that already run alone; a query counts
the whole GPU, so those running side by side get none, and nothing is reordered to count them. Such nodes show
`compute` (XveActive), `stall`, `achieved_occ` (of the threads the kernel's register mode allows: 8 an EU at 128
registers, 4 at 256), FPU, XMX and send activity, IPC, clock and memory traffic `bw`, which then decides `[MEM-BOUND]`;
`[COMPUTE-BOUND]` marks `compute` or `xmx` of 70% or more. The traffic counters read a quarter on Intel Arc 140T
(PCI ID `8086:7d51`) and are scaled by 4 for that device only; other devices keep the driver's scale.
Event queries and continuous sampling select the lowest matching ComputeBasic domain, including groups with
multiple sampling capability bits. Query readout reuses scratch storage owned by each batch.
Set `ZET_ENABLE_METRICS=1` before process startup; the metrics tests receive it from CTest.
CTest runs `ze_metrics` with the Metrics Library in the CMake variable `ZERO_METRICS_LIB` (default: the directory
`scripts/trace_graph.sh` uses) and skips it if there is none that works.
The stock Metrics Library cannot make queries for this GPU with the `xe` driver (the graph then says so);
put one that can, such as the patched copy `unitrace` uses, first in `LD_LIBRARY_PATH`. Do not combine with `unitrace`.
Cache hit rates and stall reasons are not in the group. Tracing and counters add overhead (gaps grow), so measure
performance with `zero bench`.

For measured two-agent prefill and decode, build `qwen4_parallel_trace` and run:

```sh
ZERO_KERNELS="$PWD/build/ze" ./build/qwen4_parallel_trace MODEL PLE build/trace/two-agents-RUN --mtp
```

This uses two concurrent calls through the production API, sessions and scheduler
in one process, without HTTP sockets. Both slots have NVFP4 and 262144 capacity;
the actual fixtures are much shorter. `--mtp` enables MTP; omit it for Plain or
use `--dflash2 DIR` for that drafter. An unprofiled control must produce exactly
the same replies before the capture is accepted. `--tokens N` defaults to 64
(32..256); `--temp T` defaults to greedy.

`profiled/schedule.mmd` contains measured model-call order, slot IDs, wall
intervals, kernel-duration sums and gaps between calls. `prefill.mmd`,
`decode.mmd` and `mixed.mmd` contain the full kernel graphs with slot context.
`mixed` includes a joint pass that selects one prompt's first output alongside
another sequence's decode. Draft proposals are recorded separately inside the
same scheduling turn. Kernel sums may include overlapping work; wall includes
CPU, graph setup, memory copies and profiling. They are diagnostic timings,
not normal decode throughput or a measurement of CPU idle time. Inter-call
gaps can contain untraced copies and checkpoints. Proposal/selector/follow
segment numbers follow the listed slot order; `shared target` and `shared
commit` identify the common passes. A static weight-byte ledger can overcount
routed expert loads; prefer the hardware traffic counters where available.

Large captures can exceed the viewer's edge limit. Split them into native batch
graphs, retaining all original nodes, counters and edges:

```sh
scripts/split_trace_graph.sh build/trace/two-agents-RUN/profiled/decode.mmd build/trace/two-agents-RUN/profiled/decode-batches
```

The new directory's `index.txt` maps each file to its slot context. Open a batch
file or the schedule with `scripts/mermaid_viewer.html`. Each slice labels its
summary and time shares as whole-phase totals. Use the same Metrics Library environment as
`scripts/trace_graph.sh` to include hardware counters.
