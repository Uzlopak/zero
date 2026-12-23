# Native and external benchmarks

## Keep the host in control of measurement

Use the project's existing build, oracle, and timing harness for an existing native kernel, a family of patches, multiple translation units, graph replay, or a complete model. Xe-Forge invokes the harness and records its verdict. The host is responsible for selecting the correct binaries, dispatch modes, inputs, synchronization and numerical checks.

```bash
xe-forge-skill benchmark baseline.cpp candidate.cpp --dsl sycl --device xpu \
    --variant decode-n8 \
    --external-benchmark 'python3 scripts/compare.py {baseline} {trial} {variant}'
```

The source paths can both designate the same file when a frozen native harness selects distinct arms within a single binary. Pass the mode names explicitly and on both arms verify which dispatch actually ran. For source-specific trial tracking, compile from the saved candidate snapshot and keep its binary or build manifest. Record hashes and the loaded shared library for model A/Bs. A same-file source argument establishes bookkeeping, so the host adapter must identify the arm that executed.

- `--external-benchmark` overrides `EXTERNAL_BENCHMARK` or `external.benchmark` in Xe-Forge config. The benchmark placeholders in the pinned code are `{kernel}`, `{baseline}`, `{trial}`, `{optimized}`, `{spec}`, `{variant}`, `{device}`, `{dsl}`, and `{workspace}`. Baseline, candidate and spec paths are made absolute. `{workspace}` is the caller's working directory. In an external single-shape call, pass `--variant` explicitly when the harness expects it. The benchmark placeholder is empty when no variant was forwarded.
- Xe-Forge splits the command template into arguments before substituting placeholders and invokes the resulting argument vector directly. Paths containing spaces remain one argument. Put pipes, environment setup, directory changes and error handling inside a wrapper executable or a deliberately invoked shell. Quote the template itself in the caller's shell. Distinguish shell expansion in the calling terminal from placeholder substitution by Xe-Forge.
- `--external-validate` on `validate` delegates to a build or validation command. It can use `{trial}`, `{kernel_file}`, `{kernel}`, `{dsl}`, `{stage}`, and `{workspace}`. Use the native repository's build and diagnostic output if it already provides the relevant checks. The external validator preserves output and exit status after the completion check.
- The outer `EXTERNAL_TIMEOUT` defaults to 1800 seconds at the pinned revision. Use a smaller bound in the child harness when practical, especially for GPU probes. Save the attempted command, stdout, stderr and exit status even when it fails. [External command contract](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/external.py), [External benchmark implementation](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/skills/benchmark.py).

## Adapter output protocol

Print one instance of each applicable field and finish with `DONE` as the last nonempty stdout line. Send supplementary logs to separate files or stderr, keeping protocol field names out of diagnostics. Xe-Forge checks for the completion marker and consumes the summary. Preserve the raw measurements independently of this interface.

```text
CORRECTNESS: pass
BASELINE_US: 105.200000
TRIAL_US: 98.300000
SPEEDUP: 1.071000
TIMER: paired host submit-to-completion after warm-up
VERDICT: FASTER
DONE
```

Use microsecond latencies for the same unit of work, and a factor `baseline_latency / candidate_latency` for speedup. Above 1 favors the candidate. In a paired experiment `SPEEDUP` can be the median of per-pair ratios, while the two displayed times are individual arm medians. Require finite positive times and ratio in the adapter. For a timing tie, print both arm times and `VERDICT: INDISTINGUISHABLE` with no `SPEEDUP`. A decisive regression may report a factor below 1 and `VERDICT: SLOWER`. A correctness, build or timing failure should emit `CORRECTNESS: fail`, a diagnostic, an appropriate failure verdict, `DONE` if the adapter reached orderly failure handling, and a nonzero exit. An aborted process without `DONE` is treated as incomplete. Avoid emitting a speedup for any failed case.

## Design a fair paired run

1. Freeze source revisions, baseline and candidate binaries, build flags and loaded libraries. Check device and offload. Use the same seed, weights, layouts, graph mode, arithmetic flags, allocation policy and synchronization. Reset mutable state to the same snapshot before each arm unless the experiment measures a real recurrent sequence and both arms process the same sequence.
2. Run both arms through a deterministic oracle. Cover full and partial tiles, shape and dispatch boundaries, and meaningful inputs such as representative activations, quantization scales and cancellation. Compare every relevant output and cache or scratch region. Guard padding or unused slots where the API promises to preserve them. Verify reused graph executables with changed inputs or row IDs when graph behavior matters.
3. Warm both arms equivalently. Keep initial JIT/import, autotuning, weight reorder, buffer creation and graph capture separate from warm execution unless the workload explicitly includes those costs. If those costs matter, add a separately measured cold run with a defined reset or cache state.
4. Alternate A/B and B/A rounds or use a balanced rotation for several variants. For each timing record save round, order, variant, iterations, shape, timing boundary and latency. Validate the key set before summarizing. A missing arm, duplicate round, invalid timing, mismatched iterations or wrong shape invalidates the pair. Avoid GPU contention and keep profilers out of timing runs.
5. Summarize per-arm medians and the median plus spread of the paired ratios. Use the repository's selection rule or define the minimum effect before measuring. Repeat candidate wins near thresholds with the proposed dispatch and representative inputs. Keep the workload distributions behind broad claims such as a new shape-dependent dispatch threshold.

The local Q8_0 FFN adapter uses the central half of paired ratios as a spread check. It calls `FASTER` if the lower quartile is at least `1.02` and `SLOWER` if the upper quartile is at most `1/1.02`. It reports `INDISTINGUISHABLE` otherwise. Use that rule when reproducing the FFN example. Label the quartiles as observed variation. Statistical confidence intervals require their own method. [Arc 140T and llama.cpp](arc140t-llama.md).

## Keep timing scopes explicit

| Scope | What to report |
| --- | --- |
| Single device kernel | Device event or Unitrace duration, launch identity and geometry, cache or batching conditions. |
| Whole operator or graph | Includes all launches and synchronization inside the declared boundary. Name the timer and say whether it includes host submission, copies and graph replay. |
| End-to-end inference | Untimed setup versus steady-state run, actual work and tokens per second. Report prompt processing, ordinary decode, fixed-width verification and live draft runs independently when measured. |
| Cold setup | Device/runtime initialization, JIT or AOT, reorder, allocations or capture. State what was reset between runs. |

For throughput measurements, preserve the measured elapsed time and amount of work. Do not send token/s as `BASELINE_US` or `TRIAL_US`. A decline in device execution time may be offset by extra launches, copies or CPU work. Use a paired model run to assess the total effect.

## Diagnose the gate

| Symptom | Next check |
| --- | --- |
| `NO_BENCHMARK_CONFIGURED` | Supply `--external-benchmark` or choose the built-in executor for a supported kernel. |
| `EXTERNAL_ERROR` or missing `DONE` | Check the rendered argv, working directory, timeout and child logs. In the SYCL case, check runtime libraries separately for Python and the child binary. |
| `NO_CORRECTNESS_VERDICT` or `INCOMPLETE_TIMING` | Fix the adapter protocol, using an explicit oracle verdict and both arm times for a reported factor. |
| `BASELINE_NOT_CAPTURED_KERNEL` | Reconcile binary, shape, dispatch and timing boundary with the original capture. |
| `INDISTINGUISHABLE` | Keep the reported timings and spread. Re-run with the same workload if a close call affects dispatch. |
| `SLOWER` or `SLOWER_ON` | Keep the failed candidate and its diagnostics. Inspect the regressing shape and try a narrower guard or revise the kernel hypothesis. |
| `DEVICE_LOST`, GPU hang or reset | Stop the GPU batch and apply the host repository's incident procedure. Preserve child output and the kernel journal for that interval. |
