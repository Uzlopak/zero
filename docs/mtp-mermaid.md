# MTP graph variants

The separate [router-fusion comparison](router-fusion.md) and its
[measured diagram](../mermaid/router-fusion/summary.mmd) compare the actual
selected candidate with split routing for active M2/capacity M4 and active M8.
Those fresh timestamp captures intentionally mark cache/stall counters as
unavailable; they do not inherit counters from the historical variants below.

[Overview](../mermaid/mtp_variants.mmd) shows the draft, target and acceptance
stages. Four separate captures show the actual selected target dispatch graphs,
including per-dispatch timestamps, L1/L3 and GPU memory byte counters, workgroups,
logical subgroups, compiler GRFs, SLM and spill/fill information where available.
Each graph also has a separate GPU-wide OA section for target-execution stalls.
These are new graphs, not an annex to the historical `decode.mmd`.

Here **M names the number of active target input rows**, including the pending
token. It does not name the number of draft tokens or always equal the allocated
verifier capacity.

| Actual target graph | Active rows | Draft tokens verified | Verifier capacity | GPU mean | Wall mean |
| --- | ---: | ---: | ---: | ---: | ---: |
| [M1](../mermaid/mtp_m1.mmd) | 1 | 0 | 1 | 72.226 ms | 72.675 ms |
| [M2](../mermaid/mtp_m2.mmd) | 2 | 1 | 4 | 121.379 ms | 122.454 ms |
| [M4](../mermaid/mtp_m4.mmd) | 4 | 3 | 4 | 165.974 ms | 166.935 ms |
| [M8](../mermaid/mtp_m8.mmd) | 8 | 7 | 8 | 253.999 ms | 255.023 ms |

There is no native M2 verifier. Two active rows select M4. The normal maximum
of **two draft tokens means three active rows in M4**, not the M2 capture above.
Five through eight active rows select M8. The DSpark backbone itself keeps eight
rows for bidirectional attention; its Markov heads run sequentially at M1.
A zero-proposal greedy round may already have paid for drafting before trimming.

## Measurement scope

These are instrumented **target-only** captures from 2026-12-04 on Arc 140T, driver 109064193,
with `prompts/qa200.txt` (200 encoded tokens), one excluded warmup and two measured
samples per variant. Each replay resets and prefills the same context, generates
a fixed greedy draft prefix outside the timing window, then executes the selected
production `forward()` or `verify()` path. The capture checks actual graph
capacity and stable active visible logits across resets. Ordinary eight-row
prefill, drafting, acceptance and rollback are excluded; the target's MTP context
update is included. Each graph records its source/tree identity and workload hash.

The captures use the selected production kernels, including the default tiled
MoE finish and compact M4 QKV controller. Down-finish fusion is off because its
qualification runs regressed. Each graph retains the source revision and dirty
capture-tool fingerprint from the build that produced it.

Hardware byte counters use `VK_KHR_performance_query` through the same engine
collector as ordinary decode. Timestamp samples finish first. Each compatible
single-pass counter group then repeats the same reset, prefill and target inputs;
only the target execution collects queries. The capture checks active visible
logits and graph/workload identity across all phases before attaching counter
statistics. Counter replay wall times never enter the timestamp heat map.
Counter-enabled initialization selects the collector's performance-query queue
family (0 in these captures); the earlier timestamp-only captures used family 1.
Both timing and counter phases of each new capture use family 0. These refreshed
times therefore do not establish a speedup over the earlier exports. Use
`--no-cache-counters` to retain the ordinary queue-selection path.

The graphs report the driver's L1 `Load Store Cache Byte Read/Write` (excluding
SLM), `L3 Byte Read/Write` and `GPU Memory Byte Read/Write` labels. They do not
infer hit rates, cache residency or DRAM bandwidth. L2 and CPU cache counters
are unavailable. Invalid samples, including suspected unsigned wrap, are
quarantined per counter; their raw values and rejection counts remain visible.
See the [counter interpretation notes](../scripts/mermaid_oa_usage.md) for known
driver behavior.

## Stall metrics

Three additional Level Zero OA replays are enabled by default for each variant:

| Group | Named metrics | Scope |
| --- | --- | --- |
| Ext13 | `L3_SUPERQ_FULL_L3BANK0` through `3` | L3 request queues waiting for responses, banks 0–3 |
| Ext14 | `L3_SUPERQ_FULL_L3BANK4` through `7` | Same, banks 4–7, in a separate replay |
| Ext173 | `XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0` | One sampled thread waiting for a SEND to write a GRF |

Each group records one target forward/verification after one excluded warmup.
Synchronized START/ACK and END/ACK exclude model setup, prefill and drafting;
target readback and the MTP context update remain inside the window. Vulkan
performance queries are disabled during OA collection. The replay retains the
primary queue selection, source/tree identity, active rows, device and exact
graph/workload identity; mismatches are rejected. OA times never replace the
primary dispatch timestamps or byte-counter series.

These are GPU-wide observations, with **no attribution to individual dispatches**.
Other GPU clients can contribute despite the cooperative lock. Percentages are
GpuTime-weighted API means, not fractions of total execution time lost. The XVE
metric probes only XeCore0/XVE0/Thread0. Bank values are reported separately;
they do not prove DRAM saturation or establish a cause for a specific kernel.
OA window boundaries have sampling-period resolution. L3 hit/miss groups are
not part of these three stall captures.

### Recorded target-wide stalls

| Active rows | L3 banks 0 / 1 / 2 / 3 (%) | L3 banks 4 / 5 / 6 / 7 (%) | SENDWR probe (%) | OA reports: Ext13 / Ext14 / Ext173 |
| ---: | --- | --- | ---: | --- |
| 1 | 15.98 / 15.08 / 16.90 / 15.88 | 14.99 / 14.29 / 15.66 / 15.16 | 68.54 | 109 / 97 / 96 |
| 2 | 7.29 / 6.79 / 7.63 / 7.23 | 8.10 / 6.84 / 8.65 / 7.37 | 56.79 | 173 / 190 / 184 |
| 4 | 7.02 / 6.29 / 7.46 / 6.70 | 7.48 / 6.41 / 7.96 / 6.82 | 59.76 | 225 / 225 / 231 |
| 8 | 5.92 / 5.15 / 6.24 / 5.47 | 6.04 / 5.24 / 6.39 / 5.63 | 65.34 | 351 / 348 / 352 |

All twelve OA replays passed identity/schema checks and reported zero dropped
reports. Report counts are time-based OA intervals from one executed target
workload per group, not independent benchmark runs. The overview is a curated
snapshot; the wrapper regenerates the four detailed graphs.

Each `.mmd.oa/` companion directory retains raw logs, checksums, commands,
successful replay graphs and per-replay memory/time-guard reports. A failed
replay produces an explicit unavailable node and clears prior successful
fragments. Reruns replace the OA section rather than appending duplicate results.

Two primary timing samples per variant describe these captures; they do not
establish a performance gain.
The different row counts also perform different work. Do not convert these times
into emitted tokens/s without measuring drafting, accepted tokens, policy,
rollback and the full round. Runtime occupancy was not collected.
Compiler GRFs and SLM are resource information, not occupancy
measurements. The conceptual overview's acceptance branches describe the runtime
but are not themselves captured by these target-only graphs.

## Target LM-head counter example

These are means for **one target LM-head dispatch**, not totals for the whole
verifier or MTP round. M1 uses `lm_head_q8_decode`; M2/M4/M8 use the selected
`q8_int8_batch` XMX head. Values are decimal MB and retain the driver labels.

| Active rows | L1 read / write | L3 read / write | GPU memory read / write |
| ---: | ---: | ---: | ---: |
| 1 | 254.86 / 0.40 | 500.21 / 0.93 | 123.05 / 0.23 |
| 2 | 621.93 / 0.81 | 499.55 / 1.65 | 123.17 / 0.47 |
| 4 | 620.60 / 1.63 | 499.59 / 3.30 | 123.16 / 0.88 |
| 8 | 985.97 / 3.20 | 571.08 / 6.61 | 123.07 / 1.69 |

All six head counters have two valid samples per variant. No dispatch counter
samples were quarantined in these captures. The four guarded runs completed
without a guard stop; minimum available host memory across all sixteen guarded runs was 6,501,298,176 bytes.

## Reproduce

From the repository root:

```sh
./scripts/export_mermaid_mtp.sh --samples 2
```

The wrapper builds the checked C++ capture tool, serializes GPU access and runs
the memory/time guard separately for each variant and each OA replay. Hardware
byte counters and the three OA stall replays are enabled by default.
`--rows 2` captures just the two-active-row M4 workload. `--no-cache-counters`
disables the Vulkan byte counters; `--no-mermaid-global-metrics` skips OA replays.
Use both for timestamp/resource-only output.
Defaults use the local target GGUF and DSpark checkpoint;
`--gguf`, `--mtp`, `--prompt-file` and `--output-dir` override them. `--dry-run`
prints the command without loading a model. Raw logs and memory-guard reports
are written under ignored `build/mtp-mermaid/` and `<output>.mmd.oa/`; graph outputs are maintained in
`mermaid/`. Open the `.mmd` files in a Mermaid viewer, for example
`scripts/mermaid_viewer.html`.

The option/capacity tests were written first and observed failing before the
implementation. The root configure/build/CTest gates then passed: 170 registered,
169 passed and one runtime-validation test skipped. The guarded four-variant
capture also completed successfully. It does not claim adaptive-round profiling
or end-to-end MTP throughput. All five diagrams were rendered successfully with
Mermaid 12.3.0 in headless Chrome.
