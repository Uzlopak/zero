# Inkling decode checkpoint

This checkpoint consolidates model-correctness fixes, Arc 140T experiments and
the measured DSpark/Q8 follow-up. It does not declare the original complete-model
performance goal achieved. Ordinary decode remains the fastest tested option.

## Runtime behavior

| Area | Behavior at this checkpoint | Details |
| --- | --- | --- |
| GGUF and routing | Correct signed metadata reads, additive router epsilon and zero-scale semantics; reject unsupported projection/activation scales, K/V width mismatch and negative log-scale alpha | [Correctness corrections](inkling-model-correctness.md) |
| DSpark correctness | Validate supported configuration and layer IDs; retain FP32 hidden correction and apply the original shared head without an FP16 folded table; preserve RNG through warmup | [Correctness corrections](inkling-model-correctness.md), [MTP measurements](mtp-draft-benchmark.md) |
| Sampling | Top-p one automatically omits nucleus search while preserving the original sum order; other nuclei retain the general path | [Full-distribution follow-up](mtp-adaptive.md#top-p-one-follow-up) |
| NVFP4 M1 XMX | Experimental, defaults off; `ZERO_MOE_DECODE_XMX` selects K splits, not a universal speed setting | [RFC](rfc-arc140t-xmx-decode.md), [Tuning audit](xmx-decode-tuning.md) |
| Batched Q8 head | Eligible MTP M4/M8 heads default to guarded INT8 XMX; `ZERO_Q8_HEAD_INT8=0` opts out. M1 retains vector computation and unsupported cases retain the reference | [Q8 batch experiment](q8-int8-batch.md), [M1 investigation](q8-int8-decode.md) |
| Small-window Q8 MoE | Eligible M8 target graphs automatically select token-input FP16 XMX; M4 retains vector after inconclusive trials | [Selection, tests and 3.87% M8 pilot](q8-small-verifier.md) |
| Adaptive DSpark | `--mtp` defaults to staged proposals, p/q verification when sampling and eligible Q2 screening with original Q8 selected-row rescoring; explicit zero flags retain the controls | [Implementation, flags and benchmarks](mtp-adaptive.md) |

MTP remains opt-in via `--mtp`, which defaults to two drafts and M4 verification.
Explicit counts up to seven remain available and choose a sufficient verifier
width automatically. Seven has not outperformed the two-draft configuration.
Ordinary decode remains the default without `--mtp`.

M4/M8 now split the MoE finish into two token jobs automatically. The
[Basalt-port measurements](basalt-ports.md) show a warm operator improvement;
the complete MTP pilot remains close and does not establish a broad E2E gain.
The eligible M4 QKV controller also shares packed weights across token pairs
automatically; the rank projection and single-branch controller retain their
prior selection after the broader trial regressed those stages.
The implemented Down/finish fusion is slower and remains a comparison option
via `ZERO_MOE_WINDOW_FINISH=1`; normal MTP retains the separate finish.

The [BF16 router/Top8 fusion investigation](router-fusion.md) removes 48
dispatches and API barriers in actual M4/M8 trial graphs, but establishes no
repeatable E2E gain. Split routing remains the production selection; the
[new comparison diagram](../mermaid/router-fusion/summary.mmd) accounts for
the measured routing intervals and gaps rather than assuming a barrier cost.

## What the measurements establish

The QA200/64-token pilot improved the prior MTP-2/M4 control by 5.84% for greedy
decode and approximately 9.3% at temperature 0.7. Those results are complete
decode-step wall times, excluding loading and prefill. They are two-process
observations per arm on one prompt, not the full corpus/paired acceptance gate.
Ordinary decode remains faster, and no faster total-request latency is claimed.

The [llama.cpp diagnostic](llama-mtp-vulkan.md) and
[Basalt source investigation](basalt-inkling-strategy.md) distinguish reference
comparisons, source-derived ideas and measurements actually made on this GPU.
The historical Mermaid capture in `mermaid/decode.mmd` retains its captured
revision, workload and instrumentation; it is not a measurement of every
current experimental flag combination. Profiling reproduction is described in
[the OA/export guide](../scripts/mermaid_oa_usage.md).

The [MTP variant guide](mtp-mermaid.md) links separate measured target graphs
for 1, 2, 4 and 8 active rows and a draft/verification/acceptance overview.
Two active rows use capacity M4; the default two drafts use three active rows.
These captures include separate L1/L3/GPU byte-counter replays and GPU-wide OA
stall replays. They measure target processing, not end-to-end emitted-token throughput.

A subsequent [vector Gate/Up preload experiment](vector-prefetch.md) passed
numerical checks but did not improve complete decode. Its production shader
change was rejected; the empty-K-chain regression and trial evidence remain.

The [logical subgroup 16 Gate/Up comparison](vector-sg16.md) also establishes no
E2E gain. `ZERO_MOE_DECODE_GATE_SUBGROUP=16` retains the tested opt-in variant;
the default remains 8. Both NVFP4 and Q8 numerical checks pass without spills.

The [M1 Q8 head tuning measurements](q8-head-m1-tuning.md) test address factoring,
prefetch/epilogue scheduling, unrolling and two-row SLM reuse, including a native
Xe-Forge trial. None establishes a production gain; the original head remains
selected. Concurrent-YouTube timings are excluded explicitly.

Raw captures, binaries, model files and profiler outputs remain ignored.
Maintained CPU oracles, regression tests, capture/benchmark tools and commands
reproduce the experiments; the reports retain negative results and stop rules.
The rejected [bitonic shortlist shader](experiments/q2-head-select-bitonic.comp)
is archived for reproduction and is not part of the production shader build.

## Verification

From the repository root:

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

The checked checkpoint has 172 registered tests: 171 pass and the unavailable
runtime-validation test skips. Serialize GPU benchmarks with both repository
locks and `scripts/benchmark_gpu_guard.sh`. Freeze binaries, shaders, fixtures
and the launcher before a comparison; run profiling separately from timing.
