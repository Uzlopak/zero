# GPU metrics in Mermaid exports

The all-views export collects Intel Level Zero OA metrics by default for startup,
decode, prefill and expert prefill. Each of these views uses one primary capture and
six additional workload replays. Use `--no-mermaid-global-metrics` to skip
the replays. Single-view exports enable them with `--mermaid-global-metrics`.

```sh
scripts/export_mermaid_all.sh --prompt-file prompts/qa200.txt
scripts/export_mermaid_startup.sh --mermaid-global-metrics
scripts/export_mermaid_decode.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
scripts/export_mermaid_prefill.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
scripts/export_mermaid_expert_prefill.sh --prompt-file prompts/qa200.txt --mermaid-global-metrics
```

Decode exports can match a production packed-prefill prelude explicitly, for
example `--prefill-batch 64`. This selects the context preparation outside the
decode timing window; the recorded workload identity includes that selection.
Without it, the existing ordinary eight-row prelude is retained. The wrapper
forwards this option to both the primary capture and any OA replay.

## Reading a graph

The primary inference export records dispatch timestamps and the requested Vulkan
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
| ComputeOverview | L3 and memory bytes read and written | GPU-wide window totals; its XVE percentages read zero on Arc 140T and are omitted |

The collector waits until model initialization, uploads, warmup and decode's
prompt prefill have completed. Synchronized START/ACK and END/ACK surround
the measured work, including submission and readback. The OA sampling period
limits the precision of the window boundaries. Other GPU clients can contribute
during a capture. Percentages are API means weighted by `GpuTime`.

Hits and misses come from different replays. A measured hit rate would require
comparable events and a common observation interval. Attributing stalls to a
specific dispatch or to DRAM requires additional measurements.

On the Arc 140T (device ID 32081, Vulkan driver version 109051912), an
isolated `lm_head_q8_decode` comparison used identical shaders and inputs.
For 201024 output rows and 2304 input channels, the Q8 weights and scales
total 492.11 MB. Vulkan `GPU Memory Byte Read` reported a median of 123.05 MB
over 16 baseline dispatches. Level Zero `ComputeOverview/GPU_MEMORY_BYTE_READ`
reported 491.70–492.63 MB per dispatch in two separate 32-dispatch windows.
Both APIs reported roughly 500 MB of L3 reads.

The two drivers use different byte multipliers on this device. Mesa ANV 26.0.8
multiplies the A36 read counter by 32. Intel Metrics Discovery 1.14.182 uses
the 32-bit stream counter at byte offset 160 and multiplies its delta by 128.
Reconstructing the Vulkan values from the driver's accumulators and the Level
Zero values from raw OA reports reproduced both APIs' byte counts exactly.
The L3 read equations on both paths use 64 bytes per event.
[Mesa Arc 140T counter definitions](https://gitlab.freedesktop.org/mesa/mesa/-/blob/mesa-26.0.8/src/intel/perf/oa-arlgt2.xml)

In four separate runs of the isolated head, the two CPU memory-controller
read counters together measured 500.8–503.3 MB per dispatch system-wide.
Subtracting estimated background traffic from adjacent idle intervals gave
487.4–492.7 MB per dispatch. This supports roughly 492 MB of DRAM reads for
this head and driver combination. Keep each API's reported value and scope
in the graph. Calibrate other workloads and driver versions independently
before deriving physical bandwidth from their counters.

The captures recorded at `5c69447` contain two invalid Vulkan L3 Byte Read
samples. They affected the mean and P95 for D642 in the decode view and D728
in the expert-prefill view. Both P95 values are near 2^64 bytes. Those graphs
retain only the aggregates, so a fresh capture is needed to recompute the
statistics from valid samples.

## Startup window

Startup retains one initialization per process: no prompt, warmup or inference.
The first normal capture supplies the primary `startup_wall_ms`; the six
instrumented initializations run in separate processes and never replace that
time. Static export does not capture OA metrics.

For each startup replay, START/ACK precedes GGUF opening and the root
`StartupTrace` scope. END/ACK follows the initialized runner, synchronized
one-shot weight preparation and the completed root scope, before graph
serialization or teardown. The tiny handshake-to-trace gaps and the OA sampling
period limit boundary precision. Each group shows its OA window, report count,
sampling period and separate instrumented `Replay startup_wall_ms`.

Startup identity compares the model path, file size, tensor and vocabulary
counts, revision/tree state, device, context capacity, prefill batch and
`expert_prefill` configuration. It excludes the independently observed wall
time. There is no inference graph or invented dispatch identity to match.

CPU loading, file I/O and GPU-idle intervals may dominate startup wall time.
`GpuTime` sums the intervals reported by OA, not GPU busy time; valid zero events
are retained. The metrics include GPU preparation where present and unrelated
GPU clients can contribute throughout this window. These are repeated starts
with OS page caches and driver caches left intact, **not cold-start measurements**.

## Reproducing the capture

The optional collector requires a C++23 compiler, Level Zero development headers
(`level_zero/ze_api.h` and `zet_api.h`), `libze_loader` and runtime access to the
time-based metric groups. The exporter checks the inference workload/graph or
startup identity, plus vendor/device identifiers, against the primary capture. Missing dependencies, ambiguous
device selection, dropped reports, API warnings and protocol failures produce an
unavailable entry in the diagram. A collector/child boundary has a 120-second
timeout.

Each group must provide its complete named schema: eight hit banks for Ext6,
eight miss banks for Ext236, four queue probes for Ext13 or Ext14, and the exact
XeCore0/XVE0/Thread0 SEND probe for Ext173, and the four L3/memory byte totals
for ComputeOverview. Units, sample counts, weighted durations
and successful/non-dropped child status must agree. A partial or different schema
is unavailable. A rerun removes previous per-group evidence before attempting a
new capture, including when the optional collector build fails.

The export scripts acquire `/tmp/zero-arc140t-gpu-$UID.lock` before configuring
or compiling and hold it through the primary capture and all OA replays. An outer
`flock` can pass its locked descriptor to the exporter. Builds default to two
jobs. Set `CMAKE_BUILD_PARALLEL_LEVEL` to select an explicit job count.

## Local measurement files

The `.mmd` renders on its own. Each export also writes an adjacent
`OUTPUT.mmd.oa/` directory. Git ignores these directories under `mermaid/`.

- `Ext*.identity` records the inference workload/graph or startup identity after a successful match.
- `Ext*.startup.mmd` preserves each successful additional startup trace, separate from the primary startup time.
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

## MTP target variants

`./scripts/export_mermaid_mtp.sh` exports the actual target graphs for 1, 2, 4
and 8 active rows. Two active rows use verifier capacity M4. These captures
include target timestamps, compiler resources and separate per-dispatch L1/L3/GPU
byte-counter replays by default. `--no-cache-counters` disables those byte queries.
Each variant also runs three separate GPU-wide Level Zero OA stall captures
(Ext13, Ext14 and Ext173) by default. `--no-mermaid-global-metrics` skips these;
combine it with `--no-cache-counters` for timing-only output. OA percentages
have no per-dispatch attribution. Emitted-token throughput is not measured.
See [the scope and measured variants](../docs/mtp-mermaid.md)
and [the MTP overview](../mermaid/mtp_variants.mmd).
