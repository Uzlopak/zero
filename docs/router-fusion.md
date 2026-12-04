# BF16 router / Top8 fusion investigation

The proposal removes one dispatch boundary between the BF16 router projection
and Top8 selection per logical target block. It targets M4/M8 verifiers with
H2304, 128 experts and Top8. Ordinary M1 and draft Top2 routing are outside this
experiment. This is separate from the retained Q8 MoE change described in
[q8-small-verifier.md](q8-small-verifier.md).

## Correctness before timing

`router_bf16_fused_test` first failed because the candidate module did not yet
exist. The implementation then passed an independent double-precision router
and stable-selection oracle, and exact comparison of logits, selected IDs and
weights with the existing BF16 projection plus Top8 shaders. Fixtures include
ordinary values, equal scores, all selected logits -20, nonfinite error flags,
all active tails at capacity M4/M8, output guards and replay.

Each subgroup retains the previous projection's two sets of eight FP32 chains
and reduction order. The selected-probability denominator retains additive
`1e-20`, selection-order accumulation and divide-then-scale order. Logical
subgroup size is eight; this does not assert a physical execution width.

For multiple workgroups, coherent logits are released before a device-scope
acquire/release arrival counter. The last arriving workgroup consumes them;
a workgroup barrier propagates its acquire to its consumer lanes. Other groups
return uniformly without spinning. Power-of-two grids preserve the modulo
uint32 replay epoch, including counter wrap; inactive tokens do not advance it.
The one-workgroup variant omits the arrival counter. These are internal shader
synchronization costs even when an API barrier disappears.

The Vulkan documentation MCP was consulted. The [compute synchronization
examples](https://docs.vulkan.org/guide/latest/synchronization_examples.html#_compute_to_compute_dependencies)
show why a producer's SSBO writes need a dependency before another dispatch
reads them. Fusion replaces this particular dependency inside the shader;
it does not justify removing downstream or indirect-argument dependencies.

## Isolated results

The maintained `router_bf16_fused_bench` compares the same synthetic packed
BF16 weights and activations, H2304/E128, two warmups and 24 balanced paired
rounds. It validates route parity. Whole-pass GPU timestamps are collected
without per-dispatch queries; profiling is a separate invocation. These are
warm operator results, not complete decode throughput.

| Threads/workgroup | Workgroups/active token | M4, three active: paired fused/control | M8, eight active: paired fused/control |
| ---: | ---: | ---: | ---: |
| 128 | 8 | 1.0485 | 1.1413 |
| 256 | 4 | 1.0381 | 1.1219 |
| 512 | 2 | 1.0436 | 1.0196 |
| 1024 | 1 | 1.2063 | 1.0058 |

A value above one is slower. These are separate tuning runs; ratios should not
be compared as if all four variants shared one stationary control process.
All tested variants used 24 GRF and zero spills/fills, versus 21 GRF for the
split projection and 18 for split Top8. The 64-GRF number is a test budget,
not an occupancy measurement. Fewer API barriers did not produce an isolated
operator win. The 512-thread variant was selected for the whole-model trial.

## Diagrams and model experiment

The whole-model trial directly selects the candidate in the recorded M4/M8
production graph; it is not an attached annex or an unselected shader timing.
Frozen control and candidate binaries/shaders use identical QA200/64-token
fixtures and greedy settings, with fixed two drafts/M4 and seven drafts/M8,
`ZERO_MTP_ADAPTIVE=0 ZERO_MTP_HEAD_PROXY=0 ZERO_Q8_HEAD_INT8=1`.
Control/candidate/candidate/control processes run under both GPU locks and the
same 180-second/4-GiB guards. Profiling runs separately from throughput.

Fresh diagrams distinguish three quantities: shader intervals, observed gaps
between dispatches, and API barrier counts. A gap is not a measurement of one
barrier's intrinsic cost. Compiler GRF/SLM statistics are not runtime occupancy.
Cache/OA observations are absent unless a separate capture supplies them;
historical SENDWR percentages must not be copied onto this candidate.

## Reproduction

Build/test from the root, then serialize each GPU invocation with both locks:

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
flock /tmp/zero-gpu-benchmark.lock \
  flock /tmp/zero-arc140t-gpu-$UID.lock ./build/router_bf16_fused_bench
flock /tmp/zero-gpu-benchmark.lock \
  flock /tmp/zero-arc140t-gpu-$UID.lock \
  ./build/router_bf16_fused_bench build/router-fusion/diagrams
```

The last invocation collects eight balanced per-dispatch profile pairs instead
of throughput timings and exports control/fused Mermaid graphs for three
active rows/capacity M4 and eight active rows/capacity M8. Source/tree identity,
shader hashes, grids, subgroup, GRFs, SLM, spills/fills and measured gaps are
included. It deliberately omits emitted-token throughput and unmeasured counters.

The workgroup sweep changes `INKLING_ROUTER_FUSED_LOCAL_SIZE` in the shared
specialization header to 128, 256, 512 or 1024 and rebuilds both harness and
shader; grid and counter tests derive their widths from that macro. Guard each
benchmark separately. Frozen model binaries, sources, manifests, raw logs,
guards and launchers remain ignored in `build/router-fusion/`; the maintained
oracles, harness, diagrams and report preserve the reproducible result.

## End-to-end decision

The first M4 pilot's small advantage did not repeat. M8 was effectively equal.
The production recorder therefore retains split BF16 routing. The tested
shader, independent tests and manual benchmark remain available for further
investigation; there is no new runtime flag. The retained Q8 M8 MoE optimization
is unaffected.

| Fixed greedy QA200 / 64 tokens | Control tok/s | Fused tok/s | Change of arm means |
| --- | --- | --- | ---: |
| Two drafts / M4, first ABBA | 12.286 / 12.235 | 12.382 / 12.425 | +1.17% |
| Two drafts / M4, independent ABBA | 12.353 / 12.319 | 12.270 / 12.417 | +0.06% |
| Seven drafts / M8, ABBA | 7.979 / 7.940 | 7.943 / 7.973 | -0.02% |

Every process emitted identical 64-token IDs within its comparison. Acceptance
was also unchanged: 59 proposed/32 accepted for two drafts and 173/36 for seven.
These are paired pilots on one prompt, not confidence intervals or a corpus gate.
The integrated trial passed all 172 registered correctness gates except the
unavailable runtime-validation skip (171 passed). No trial guard stopped and
no device loss occurred.

[The archived host selection patch](experiments/router-fusion-selection.patch)
reproduces selection in the actual small-window graph on the tested Arc 140T.
Apply it only to an experimental checkout, run the numerical/resource tests,
freeze each arm, and run captures/benchmarks before reverting it. It is not a
portable capability-qualified default: its purpose is preserving the tested
selection rather than making clean-checkout reproduction depend on ignored
binaries. Captured metadata retains the original frozen revision/dirty-tree
identities; it has not been relabeled as the later documentation commit.

## Where the time went in the measured target graphs

[The comparison diagram](../mermaid/router-fusion/summary.mmd) summarizes fresh
control and selected-candidate target captures. The complete graphs preserve
individual dispatches, barriers, timing distributions and source identity:

| Active rows / capacity | Control | Fused candidate |
| --- | --- | --- |
| 2 / M4 | [Actual graph](../mermaid/router-fusion/control-m2.mmd) | [Actual graph](../mermaid/router-fusion/fused-m2.mmd) |
| 8 / M8 | [Actual graph](../mermaid/router-fusion/control-m8.mmd) | [Actual graph](../mermaid/router-fusion/fused-m8.mmd) |

Each arm has one excluded warmup and two timestamp samples, without cache/OA
queries. Input workload hashes match across arms. These instrumented snapshots
are separate from unprofiled throughput and do not establish causal attribution.

| Per complete target pass | Two active, control → fused | Eight active, control → fused |
| --- | --- | --- |
| Dispatches | 1029 → 981 | 1053 → 1005 |
| API barriers | 856 → 808 | 880 → 832 |
| All 48 router/Top8 intervals | 1.651354 → 1.718463 ms | 1.923776 → 1.954635 ms |
| All observed positive gaps | 2.134948 → 2.121354 ms | 3.355677 → 3.333151 ms |
| Total target GPU pass | 120.465 → 120.564 ms | 237.513 → 239.356 ms |

For two active rows the routing intervals grow **67.1 µs (4.1%)** while total
observed gaps shrink only **13.6 µs**. Other shader intervals add 45.5 µs;
the complete pass changes by approximately +99 µs. Thus counting 48 fewer
barriers does not imply 48 times an assumed barrier cost saved.

For eight active rows, routing grows 30.9 µs and gaps shrink 22.5 µs. Most of
the snapshot's +1.843 ms total change lies in other shader intervals (+1.835 ms),
not routing. This should not be attributed to the fusion without more evidence;
the balanced unprofiled M8 comparison is effectively equal.

The fused shader has 24 GRF, 1032 SLM bytes and no spills/fills. It also reduces
workgroups per active token from eight to two and adds internal publication and
arrival synchronization. These are plausible causes to investigate, not measured
occupancy or stall attribution. The compiler budget was already satisfied.

Separate eight-pair operator profiles are also retained:
[M4 control](../mermaid/router-fusion/router_m4_active3_control.mmd),
[M4 fused](../mermaid/router-fusion/router_m4_active3_fused.mmd),
[M8 control](../mermaid/router-fusion/router_m8_active8_control.mmd),
[M8 fused](../mermaid/router-fusion/router_m8_active8_fused.mmd).
Two unprofiled warmups precede these samples. The M4 fused profile includes a
large outlier: mean summed shader interval 121.484 µs, median 75.052 µs and
p95 443.698 µs, versus control mean 71.172 µs and median 70.234 µs. Its mean
must not be treated as the explanation of the earlier 4% operator regression.
All samples remain included. Per-dispatch queries themselves add different
numbers of timestamps (two shader endpoints for fused versus four for split),
so these profiles locate work and variation; the unprofiled benchmark remains
the throughput decision. No SENDWR or occupancy cause is established.

## Next changes suggested by the documentation and code

The MCP's synchronization examples provide a useful concrete distinction:
**pure write-after-read (WAR) hazards need an execution dependency, without
availability/visibility access masks**. `KernelBatch::record()` currently uses
the same global storage-write → storage-read/write dependency for WAR and RAW.
A focused scheduler experiment can emit execution-only barriers for WAR.
It must retain outstanding writes until a later memory dependency publishes
them: clearing the current pending-write set after a WAR-only barrier would
incorrectly lose a later RAW hazard. Tests must cover read-X/write-Y → write-X
→ read-Y, indirect arguments, repeated submissions and buffer reuse.

The guide also notes that global memory barriers can be more efficient than
per-resource barriers. Replacing every global barrier with buffer barriers is
therefore not a justified optimization. Independent operations already share
dependency depths in this scheduler. Byte-range tracking could expose additional
independence within one VkBuffer, but requires precise alias/range ownership
and dedicated regression cases before changing the schedule.

Within the router prototype, an additional small experiment can cache the
already computed sigmoid probabilities in shared memory and reuse selected
probabilities after the existing sort barrier, avoiding repeated coherent-logit
loads and sigmoid evaluation. It needs no additional barrier, retains the
independent and split-parity numerical gates, and still needs paired timing.
These are proposed experiments, not implemented gains. The existing router
has no register spills to fix. The Intel-specific workgroup scheduling,
cache latency and SEND stalls require hardware evidence beyond the Vulkan spec.

The final retained-source configure/build/CTest run passed 171 tests with one
runtime-validation skip (172 registered), in 68.13 seconds. All nine new Mermaid
files were rendered successfully with Mermaid 12.3, independently of GPU timing.
