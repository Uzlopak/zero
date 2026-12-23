# Proof in the engine

zero is its own inference engine, so there is no framework to capture or patch. `xe-forge run`, `capture`, `calibrate`,
`patch`, `upstream` and `fuse` are not used. Their job here is done by the engine's own tools.

## Scope from the workload

- Decide what should get faster: prompt (pp), decode (tg), or drafted decode (MTP, DFlash 2). Measure them apart.
- Prefer `-ctk nvfp4 -ctv nvfp4`, the KV type to check first; the CLI default is f32.
- Run with all experts resident (`--expert-cache-max-slots 0`). Free memory is `MemAvailable` + `GPUReclaim`. If the
  model does not fit, report the shortfall instead of streaming.
- Find the hot kernels with `qwen4_ze_check --profile` before picking one.

## Correctness in the model

`qwen4_ze_check` compares the engine's paths on real weights. It takes token IDs, `--prompt FILE` or `--text FILE`.

```sh
build/qwen4_ze_check MODEL ENGRAM build/ze [--layers N] [--nvfp4] [--batched] [--draft] [--qsa K] TOKEN...
build/qwen4_ze_check MODEL ENGRAM build/ze --speculate N [--drafts D] [--temp T] [--dflash2 DIR] TOKEN...
```

After changing a shipped kernel, compare real-model tokens and states against one-at-a-time decoding: greedy, sampled,
NVFP4, DFlash 2 and checkpoints, as far as they use the kernel. Name the paths that were not run.

## Performance in the model

Ask before running. Freeze a baseline copy of the binary and its kernels first: the runner loads kernels from `ze`
next to the executable, or from `$ZERO_KERNELS`.

```sh
build/zero bench -m MODEL.gguf --ple ENGRAM -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 \
    -p 512 -n 128 -r 5 -o json
```

- Check that the JSON reports `runtime.max_expert_cache_slots_per_layer` as 0 and `runtime.expert_cache_file` as null.
- Alternate baseline and candidate, with the same settings, and keep the raw JSON.
- Accept on unprofiled throughput, for both pp and tg ([contract](../../../../docs/inference-benchmark.md)).
- Drafted decode: `zero bench --generate` ([guide](../../../../docs/generation-benchmark.md)). Report accepted and
  proposed tokens with throughput.

## Evidence to keep

| Evidence | Where |
| --- | --- |
| Variants, including losers | `studio/<kernel>/variants/` |
| Studio timings | `studio/<kernel>/results/*.jsonl` |
| Findings and the decision | `studio/<kernel>/README.md` |
| Trial tree, raw bench JSON | `build/` (temporary) |
