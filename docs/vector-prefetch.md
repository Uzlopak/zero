# Rejected vector Gate/Up preload experiment

Baseline: commit `062ec6b`, Arc 140T, ordinary single-token decode. This checks
another route toward the remaining complete-decode performance goal; it does
not improve or qualify the existing XMX candidate.

The hypothesis was to overlap the next readonly payload/scale load with current
NVFP4/Q8 dequantization and FP32 products. The
[trial shader](experiments/inkling-moe-gate-prefetch.comp) retains the original
FMA and reduction order, guards the first load for empty K chains and guards
the future load at the final panel. Source placement alone does not establish
native instruction scheduling or latency hiding.

A regression case for hidden size 64 was added and passed against the original
shader first. Half the K chains are empty. Existing hidden-size-192 coverage
checks unequal chain lengths; the independent CPU oracle, changed-input replay
and output guards remain. Candidate numerical tests and all root gates passed:
164 tests passed, one runtime-validation test skipped, out of 165. Compiler
diagnostics report 24 registers and zero spills/fills, versus 20 registers in
the previously profiled vector shader. Those counts do not measure occupancy.

The decisive pilot freezes a separate executable/shader directory for each arm
and runs control/candidate/candidate/control with the same QA200 prompt, greedy
64-token output, packed prefill 64 and no speculation. XMX MoE and route/pack
are explicitly disabled; Q8 batched-head selection is held fixed. Timed decode
includes the entire production graph and host work; loading and prefill are
excluded. There is no profiler in the throughput processes.

| Arm | First process, tok/s | Second process, tok/s |
| --- | ---: | ---: |
| Original vector | 14.545 | 14.536 |
| Future-panel preload | 14.504 | 14.543 |

All four 64-ID streams agree; all processes and the immutable launcher exit
zero without guard stops. Minimum available system memory is 6,789,054,464
bytes. These observations establish no material E2E improvement. The production
shader is restored to the committed original. No claim is made about a stall
counter changing; counters and native scheduling were not measured in this run.
After restoration, configure/build and all 165 registered tests pass again
(164 passed, one runtime-validation skip, 62.07 seconds). The restored SPIR-V
matches the frozen control byte for byte. Logs are `restore-configure.log`,
`restore-build.log` and `restore-ctest.log` in the evidence directory below.

Raw evidence is in `build/vector-prefetch/`: the exact `launcher.sh`, frozen
arms under `control/` and `e2e/candidate/`, per-process logs, ID streams, memory
records and binary hashes. The trial SPIR-V SHA-256 is
`c52ea97ee59aa8054a469882bbbdc5da77b779cb33f5de6efcd78c5f680693ef`;
the restored control is
`1d30445f5446c4f7e605c1fd1d87847c3372b53153503fd7dc8e272d6b23055e`.

To reproduce the rejected shader, compile the archived source into an isolated
`build/inkling_moe_gate_decode.spv` using the project's GLSLC, Vulkan 1.3 target
and `src/`/`shaders/` include paths. Run the independent `engine_tests
inkling_moe` gate before timing. Use the same frozen production command in both
arms (`--no-speculative --prefill-batch 64 --no-prefill-fallback --max-tokens 64
--trace-token-ids`), compare every ID, alternate the arms and retain the original
shader for the default build.
