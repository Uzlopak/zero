# MTP graph variants

[Overview](../mermaid/mtp_variants.mmd) shows the draft, target and acceptance
stages. Four separate captures show the actual selected target dispatch graphs,
including per-dispatch timestamps, L1/L3 and GPU memory byte counters, workgroups,
logical subgroups, compiler GRFs, SLM and spill/fill information where available.
These are new graphs, not an annex to the historical `decode.mmd`.

Here **M names the number of active target input rows**, including the pending
token. It does not name the number of draft tokens or always equal the allocated
verifier capacity.

| Actual target graph | Active rows | Draft tokens verified | Verifier capacity | GPU mean | Wall mean |
| --- | ---: | ---: | ---: | ---: | ---: |
| [M1](../mermaid/mtp_m1.mmd) | 1 | 0 | 1 | 71.395 ms | 71.944 ms |
| [M2](../mermaid/mtp_m2.mmd) | 2 | 1 | 4 | 121.965 ms | 122.905 ms |
| [M4](../mermaid/mtp_m4.mmd) | 4 | 3 | 4 | 163.856 ms | 164.553 ms |
| [M8](../mermaid/mtp_m8.mmd) | 8 | 7 | 8 | 256.491 ms | 257.349 ms |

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
driver behavior. GPU-wide Level Zero OA stall/hit/miss replays are separate
measurements and are not collected by this MTP exporter.

Two samples describe these captures; they do not establish a performance gain.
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
| 1 | 255.51 / 0.42 | 499.26 / 0.93 | 123.05 / 0.23 |
| 2 | 622.64 / 0.80 | 499.44 / 1.65 | 123.17 / 0.47 |
| 4 | 622.57 / 1.60 | 499.25 / 3.30 | 123.17 / 0.88 |
| 8 | 988.06 / 3.21 | 571.98 / 6.60 | 123.07 / 1.69 |

All six head counters have two valid samples per variant. No dispatch counter
samples were quarantined in these captures. The four guarded runs completed
without a guard stop; minimum available host memory was 6,687,330,304 bytes.

## Reproduce

From the repository root:

```sh
./scripts/export_mermaid_mtp.sh --samples 2
```

The wrapper builds the checked C++ capture tool, serializes GPU access and runs
the memory/time guard separately for each variant. Hardware byte counters are
enabled by default. `--rows 2` captures just the two-active-row M4 workload;
`--no-cache-counters` explicitly requests timestamp/resource-only output.
Defaults use the local target GGUF and DSpark checkpoint;
`--gguf`, `--mtp`, `--prompt-file` and `--output-dir` override them. `--dry-run`
prints the command without loading a model. Raw logs and memory-guard reports
are written under ignored `build/mtp-mermaid/`; graph outputs are maintained in
`mermaid/`. Open the `.mmd` files in a Mermaid viewer, for example
`scripts/mermaid_viewer.html`.

The option/capacity tests were written first and observed failing before the
implementation. The root configure/build/CTest gates then passed: 169 registered,
168 passed and one runtime-validation test skipped. The guarded four-variant
capture also completed successfully. It does not claim adaptive-round profiling
or end-to-end MTP throughput. All five diagrams were rendered successfully with
Mermaid 12.3.0 in headless Chrome.
