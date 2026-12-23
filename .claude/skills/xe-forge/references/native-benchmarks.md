# Studio and external benchmarks

## The studio does the measuring

zero's harness is the kernel studio: a case file names the kernel, its launch, its buffers and a CPU reference
([docs/kernel-studio.md](../../../../docs/kernel-studio.md)). Xe-Forge only invokes it and records the verdict.

```sh
cmake --build build --parallel 4          # shipped kernels in build/ze
scripts/build-studio.sh                   # ze_studio and the variants

build/ze_studio studio/<kernel>/tests/<case>.yaml --kernels build/ze --variants build/studio   # bits only, not timed
scripts/studio_bench.sh studio/<kernel>/bench/<case>.yaml                                      # timing: ask first
```

`studio_bench.sh` times the case, then collects counters in a second run, and appends both to
`studio/<kernel>/results/<case>.jsonl`, which is tracked.

## Through Xe-Forge

```sh
xe-forge-skill benchmark <shipped.asm> <variant.asm> --dsl opencl --device xpu --variant <name> \
    --external-benchmark "$PWD/.claude/skills/xe-forge/scripts/studio_gate.sh studio/<kernel>/bench/<case>.yaml {variant}"
```

- `{variant}` is filled from `--variant`. The gate times the studio folder of that name; the two source arguments are
  bookkeeping, so check that they match what was built.
- Xe-Forge splits the template into arguments before filling the placeholders. Other placeholders are `{kernel}`,
  `{baseline}`, `{trial}`, `{workspace}`, `{device}` and `{dsl}`. Pipes and environment setup belong in a script.
- The outer timeout is `EXTERNAL_TIMEOUT`, 1800 s by default at
  [the pinned revision](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/external.py).

## Protocol

The gate prints this, with `DONE` as the last line and its diagnostics on stderr:

```text
CORRECTNESS: pass
BASELINE_US: 12.064
TRIAL_US: 11.128
SPEEDUP: 1.08491
TIMER: kernel studio, 40 rounds; speedup p10 1.04545, p90 1.12381
VERDICT: FASTER
DONE
```

A tie has `VERDICT: INDISTINGUISHABLE` and no `SPEEDUP`. A failure prints `CORRECTNESS: fail` and exits 1.
`SPEEDUP` above 1 favours the variant. The baseline is always the case's `shipped` row.

## A fair comparison

1. Build both arms from the same tree with the same toolchain, and note the commit.
2. Check bits before timing: edge values, 0 tokens, partial tiles, other head counts, guards behind each output.
   An output that is also an input must be listed under `outputs:`, or it is not reset between variants.
3. Use the shapes and grids the engine launches. A `1g` case may match none of them.
4. The studio interleaves variants, because the clock swings 770–2298 MHz. Never compare numbers from separate sessions.
5. One timing at a time, on mains power, GPU otherwise idle.
6. Repeat near the threshold. A difference within the range of repeated runs is no difference.

## Scopes

| Scope | Tool | What it supports |
| --- | --- | --- |
| One kernel | kernel studio, `unitrace` | a claim about that kernel at that shape |
| Verification or drafting step | `qwen4_ze_check --speculate N --profile` | where GPU time goes |
| Engine | `zero bench` | a speedup claim for pp or tg |

## When the gate fails

| Symptom | Check |
| --- | --- |
| `VERDICT: ERROR` | No new row: battery power, a variant missing from the case, a failed build. Read stderr. |
| `VERDICT: FAILED` | Wrong output, different bits or spills. The row is printed on stderr. |
| `ocloc asm` seems to succeed, module fails to load | It exits 0 on errors. Read its output and disassemble the binary. |
| GPU hang or reset | Stop all GPU work and keep the output and `journalctl -k` for that window. |
