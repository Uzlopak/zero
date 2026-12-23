# Arc 140T and llama.cpp

This workflow applies to `/home/aras/workspace/xmx-mul-mat` and the local patched llama.cpp stack. Use the repository's current `AGENTS.md` for build and GPU rules and `findings.md` for current stage coverage, shape dispatch, model runs and known failures. Keep prototype builds and raw logs under the repository's ignored build or results directories. Keep changes to the port and reproducible harness in the repository when requested. [Repository guidelines](/home/aras/workspace/xmx-mul-mat/AGENTS.md), [Measurement history](/home/aras/workspace/xmx-mul-mat/findings.md).

## Check the target and start small

- Target Intel Arc 140T, Arrow Lake-H Xe-LPG+, Linux `xe`. Confirm the Level Zero device selection and installed driver and tools before running. Record oneAPI and Level Zero versions, AOT or JIT, and which Gather, SLM and Native-2D paths the build and runtime select. The standalone Arrow Lake-H AOT target is `12.74.4`.
- Use the supported 8-wide DPAS probe before starting a new GPU validation batch. Require `"passed":true` from the probe plus a successful process exit. Use the small Q8_0 comparison before expanding a standalone matmul suite. For a llama.cpp patch follow with a small operator using its normal dispatch. CTest covers host tests. The repository's GPU probes require explicit invocation.
- Run GPU workloads serially with bounded time and memory. On a hang, reset or `DEVICE_LOST`, stop further GPU tests and retain stdout, stderr and `journalctl -k` for that run's window. If a trace service was paused for performance measurement, restore its previous state. Read the repo setup and experimental build flags before trying graph, SLM or Native-2D changes.

```bash
./build.sh --aot 12.74.4 --build-dir build-aot
(
    source /opt/intel/oneapi/setvars.sh --force
    export ONEAPI_DEVICE_SELECTOR=level_zero:0
    ./build-aot/xmx_dpas_probe --run-gpu --n 8 --accumulator &&
        ./run-tests.sh --build-dir build-aot --gpu --type q8_0 --rows 16 --cols 1 --k 1024
)
```

## Reproduce the native Q8_0 FFN comparison

Run from the repository root. Use the existing `build-ffn-prototype` binary for reproduction when its build record matches the intended sources and flags. For a new build, `./build.sh --aot 12.74.4 --build-dir build-xe-forge` creates `xmx_ffn_benchmark`. Then substitute that directory in the command. The Python process should use Xe-Forge's PyTorch XPU environment. Start it from a shell without oneAPI already sourced. The adapter loads oneAPI for the C++ child and respects `ONEAPI_SETVARS` when set. Pass the actual device selector if `level_zero:0` would select a different card.

```bash
xe-forge-skill benchmark tests/ffn_benchmark.cpp tests/ffn_benchmark.cpp \
    --dsl sycl --device xpu --variant 2048,6144,8,128,staged_graph,paired_split \
    --external-benchmark 'python3 scripts/xe_forge_ffn.py build-ffn-prototype/xmx_ffn_benchmark {variant} --output build-ffn-prototype/forge-n8.jsonl'
```

The variant fields are hidden rows, intermediate rows, activation columns, FFN tile, baseline arm and candidate arm. The harness rotates the variants in one process. `staged_graph` and `paired_split` are two of the native graph arms. The adapter checks shape, both CPU verdicts and complete paired rounds before reporting. The timer is synchronous SYCL graph replay from the host. To diagnose its device launches, run the C++ harness separately under Unitrace in the native runtime environment. Operator results here concern a synthetic Q8_0 FFN. Use captured model weights and a matched model A/B for a model-throughput claim. [FFN adapter](/home/aras/workspace/xmx-mul-mat/scripts/xe_forge_ffn.py), [FFN harness](/home/aras/workspace/xmx-mul-mat/tests/ffn_benchmark.cpp), [FFN results](/home/aras/workspace/xmx-mul-mat/findings.md#q8_0-ffn-mit-xe-forge).

## Use the validated stack as the control

The local fork baseline is `5937fc954`. Prepare an isolated checkout or build overlay and apply the `AGENTS.md` stack in the documented order, using `git apply --check` immediately before each patch application. Record the exact fork commit, actual patch sequence, candidate switch, build flags and the loaded backend library. Use the validated feature switches in the control. For an experiment vary the specific stage or dispatch under investigation. The generic upstream Xe-Forge llama.cpp capture uses its own launcher and can use eager execution. The local hypothesis must be proved with the existing graph settings and actual patched backend used by the workload. [Local stack](/home/aras/workspace/xmx-mul-mat/AGENTS.md), [Upstream launcher notes](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/frameworks/llama.cpp.md).

Map the tensor transitions from real traces before choosing a new fusion. The graph from token embedding to the LM head contains FFN prep, Gate/Up/SwiGLU, Down and residual, Gated DeltaNet, attention and KV writes, and normalization and packing shared among several consumers. Read the latest trace notes for the actual covered projections and formats. Record launches for each touched stage, matched shape, quantization, model layer count and fallback path. Count steady-state launches in a matched interval that excludes warm initialization. Record launch reductions separately from latency and throughput. [Decode transition review](/home/aras/workspace/xmx-mul-mat/findings.md#restarbeit-für-den-vollständigen-n1-decode).

## Cover the exercised dispatch

| Change | Put in the correctness and performance sweep |
| --- | --- |
| Decode matmul or graph fusion | `N=1` through `N=8`, where `N` is activation columns, `M` is output rows, `K` is reduction width. Include actual `M`, legal `K` and quantization for the two checkpoints. Test narrow DMMV and multi-column XMX according to traces. |
| Shared matmul, prefill or thresholds | Add widths and partial tiles outside decode if shared dispatch can select them. Sweep legal K values at quantization-block granularity when deriving a general rule, state any gaps, and repeat pairs around changes in the winner. Include tile tails and Split-K slice boundaries. |
| Q8_1 preparation and reuse | Use the format selected by the consumer's actual dispatch. Exercise AoS/SoA where used, alias writes, external consumers and multiple replays with changed input. Keep sharing within a graph execution and track invalidation at writes. Compare packed bytes and padding where the contract requires equality. |
| Attention, KV or DeltaNet | Compare output and state against the deterministic reference and existing SYCL path. Check rows, strides, aliasing, causal masks, Q8_0 KV writes or convolution history as affected, dependency order, changed row IDs, discarded suffixes, replay and post-rollback decode. Long-context packed KV attention needs its own experiment. |
| Dtype, epilogue or N=1 arithmetic | Include general FP32 activations, non-power-of-two scales and cancellation, especially in DMMV. Compare intermediate values when feeding a requantization boundary. Short binary fractions can miss real model divergence. |

An example is the Q8_0 DeltaNet Alpha/Beta projection. A prototype passed the small checkpoint and failed in the 27B model after a rounding change at `K=5120, M=48, N=1`. The validated implementation preserves DMMV row pairs with FP32 inputs at `N=1`, uses XMX at `N=2–8`, and separately validates the gate epilogue and replay. Confirm the active switch and shape eligibility in the current backend. [Alpha/Beta investigation](/home/aras/workspace/xmx-mul-mat/findings.md#alphabeta-paarprojektion-in-deltanet).

## Prove a model-level result

1. Use Qwen3.5-2B Q4_K_M for fast iteration, warm ordinary single-token decode and a small dispatch trace. Use Qwen3.8-27B UD-Q4_K_M as the target workload. Confirm available memory and actual target and draft GPU offload before the large run. Use this repo's `scripts/run_qwen38_spec.sh` for the existing `plain`, `dflash2` and `dspine` launch parameters. When testing a candidate build, confirm the script's binary path and effective library match it, including DSpine's separate backend build.
2. For fixed-token verification, replay identical tokens at each width `N=1–8`, checking logits, draft inputs and affected persistent state at the necessary precision. Include rejected suffixes, rollback and a following decode. Save the actual `N` and logit scope for each call. Use byte comparisons when data and arithmetic are intended to be identical.
3. For live DFlash2 or DSpine, measure actual accepted/proposed tokens, output agreement and target throughput. Record target and draft model, cache formats, context, offload, batch/microbatch, draft parameters, graph switches and actual width histogram. Pair the runs on the same prompts, settings and token counts where applicable. Keep live runs, fixed-token verification, ordinary decode and prefill as separate workloads.
4. Use Unitrace to prove the selected stage and count launches for a matched decode interval. Use GTPin or `ocloc` for an instruction-level question. Benchmark model throughput again without tracing, alternating arms and preserving raw process samples. Connect an operator win to the measured model impact and link evidence for each claim. [Draft launch script](/home/aras/workspace/xmx-mul-mat/scripts/run_qwen38_spec.sh), [Packed KV and speculative-decode review](/home/aras/workspace/xmx-mul-mat/findings.md#abgleich-mit-sitzung-01a1f436-d424-7341-9ea4-d3bec663285b).
