# GPU metrics in Mermaid exports

The all-views export collects Intel Level Zero OA metrics by default for decode,
prefill and expert prefill. Each of these views uses one primary capture and
five additional workload replays. Use `--no-mermaid-global-metrics` to skip
the replays. Single-view exports enable them with `--mermaid-global-metrics`.

```sh
scripts/export_mermaid_all.sh --prompt-file prompts/qa200.txt
scripts/export_mermaid_decode.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
scripts/export_mermaid_prefill.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
scripts/export_mermaid_expert_prefill.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
```

## Reading a graph

The primary export records dispatch timestamps and the requested Vulkan
byte counters. The separate `global_oa` section describes the whole profiled
workload. Each replay uses the same model, prompt, mode and warmup and measures
one forward or prefill. The CLI sample count controls the primary export and
has a minimum of two.

| OA group | Quantity | Measurement scope |
| --- | --- | --- |
| Ext6 | L3 hit events | Individual banks 0–7 and their sum |
| Ext236 | L3 miss events | Individual banks 0–7 and their sum in a separate replay |
| Ext13 / Ext14 | Time with all L3 request queue slots waiting for responses | Banks 0–3 / 4–7, per bank |
| Ext173 | XVE stalls with a thread waiting for a SEND to write a GRF | XeCore0/XVE0/Thread0 probe |

The collector waits until model initialization, uploads, warmup and decode's
prompt prefill have completed. Synchronized START/ACK and END/ACK surround
the measured work, including submission and readback. The OA sampling period
limits the precision of the window boundaries. Other GPU clients can contribute
during a capture. Percentages are API means weighted by `GpuTime`.

Hits and misses come from different replays. A measured hit rate would require
comparable events and a common observation interval. Attributing stalls to a
specific dispatch or to DRAM requires additional measurements.

## Reproducing the capture

The optional collector requires a C++23 compiler, Level Zero development headers
(`level_zero/ze_api.h` and `zet_api.h`), `libze_loader` and runtime access to the
time-based metric groups. The exporter checks the workload, graph, vendor and
device identifiers against the primary capture. Missing dependencies, ambiguous
device selection, dropped reports, API warnings and protocol failures produce an
unavailable entry in the diagram. A collector/child boundary has a 120-second
timeout.

The export scripts acquire `/tmp/zero-arc140t-gpu-$UID.lock` before configuring
or compiling and hold it through the primary capture and all OA replays. An outer
`flock` can pass its locked descriptor to the exporter. Builds default to two
jobs. Set `CMAKE_BUILD_PARALLEL_LEVEL` to select an explicit job count.

## Local measurement files

The `.mmd` renders on its own. Each export also writes an adjacent
`OUTPUT.mmd.oa/` directory. Git ignores these directories under `mermaid/`.

- `Ext*.identity` records the workload and graph identifiers after a successful match.
- `Ext*.log` records the API values, units, sample counts, sampling period and dropped-report status.
- `provenance.txt` records the replay command, effective sample count, Git revision and hashes of the tools, model, prompt and primary graph.
- `Ext*.stderr`, `Ext*.mmd` and `build.log` retain diagnostics and intermediate output.

## Arc 140T baseline

The checked-in [decode](../mermaid/decode.mmd), [prefill](../mermaid/prefill.mmd)
and [expert-prefill](../mermaid/expert_prefill.mmd) captures used the 200-token
qa200 workload at clean revision `5c69447`. Each has five primary timing samples,
five samples per Vulkan counter group, one excluded warmup and five validated OA
replays. No OA reports were dropped. The decode GPU pass median was 72.634 ms.
This is an instrumented graph baseline. Use alternating uninstrumented runs to
measure user-visible throughput.
