# MTP graph variants

[Overview](../mermaid/mtp_variants.mmd) shows the draft, target and acceptance
stages. Four separate captures show the actual selected target dispatch graphs,
including per-dispatch timestamps, workgroups, logical subgroups, compiler GRFs,
SLM and spill/fill information where available. These are new graphs, not an
annex to the historical `decode.mmd`.

Here **M names the number of active target input rows**, including the pending
token. It does not name the number of draft tokens or always equal the allocated
verifier capacity.

| Actual target graph | Active rows | Draft tokens verified | Verifier capacity | GPU mean | Wall mean |
| --- | ---: | ---: | ---: | ---: | ---: |
| [M1](../mermaid/mtp_m1.mmd) | 1 | 0 | 1 | 72.709 ms | 73.327 ms |
| [M2](../mermaid/mtp_m2.mmd) | 2 | 1 | 4 | 124.057 ms | 125.197 ms |
| [M4](../mermaid/mtp_m4.mmd) | 4 | 3 | 4 | 167.564 ms | 168.405 ms |
| [M8](../mermaid/mtp_m8.mmd) | 8 | 7 | 8 | 260.288 ms | 261.157 ms |

There is no native M2 verifier. Two active rows select M4. The normal maximum
of **two draft tokens means three active rows in M4**, not the M2 capture above.
Five through eight active rows select M8. The DSpark backbone itself keeps eight
rows for bidirectional attention; its Markov heads run sequentially at M1.
A zero-proposal greedy round may already have paid for drafting before trimming.

## Measurement scope

These are instrumented **target-only** captures on Arc 140T, driver 109064193,
with `prompts/qa200.txt` (200 encoded tokens), one excluded warmup and two measured
samples per variant. Each replay resets and prefills the same context, generates
a fixed greedy draft prefix outside the timing window, then executes the selected
production `forward()` or `verify()` path. The capture checks actual graph
capacity and stable active visible logits across resets. Ordinary eight-row
prefill, drafting, acceptance and rollback are excluded; the target's MTP context
update is included. Each graph records its source/tree identity and workload hash.

The captures use the selected production kernels, including the default tiled
MoE finish and compact M4 QKV controller. Down-finish fusion is off because its
qualification runs regressed. Source identity is commit `805372d` plus the dirty
capture-tool fingerprint recorded in the files; these captures were produced
before committing the exporter itself.

Two samples describe these captures; they do not establish a performance gain.
The different row counts also perform different work. Do not convert these times
into emitted tokens/s without measuring drafting, accepted tokens, policy,
rollback and the full round. Hardware cache counters and runtime occupancy were
not collected. Compiler GRFs and SLM are resource information, not occupancy
measurements. The conceptual overview's acceptance branches describe the runtime
but are not themselves captured by these target-only graphs.

## Reproduce

From the repository root:

```sh
./scripts/export_mermaid_mtp.sh --samples 2
```

The wrapper builds the checked C++ capture tool, serializes GPU access and runs
the memory/time guard. Defaults use the local target GGUF and DSpark checkpoint;
`--gguf`, `--mtp`, `--prompt-file` and `--output-dir` override them. `--dry-run`
prints the command without loading a model. Raw logs and memory-guard reports
are written under ignored `build/mtp-mermaid/`; graph outputs are maintained in
`mermaid/`. Open the `.mmd` files in a Mermaid viewer, for example
`scripts/mermaid_viewer.html`.

The option/capacity tests were written first and observed failing before the
implementation. The root configure/build/CTest gates then passed: 168 registered,
167 passed and one runtime-validation test skipped. The guarded four-variant
capture also completed successfully. It does not claim adaptive-round profiling
or end-to-end MTP throughput. All five diagrams were rendered successfully with
Mermaid 12.3.0 in headless Chrome.
