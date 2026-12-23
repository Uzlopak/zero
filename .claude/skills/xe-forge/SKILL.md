---
name: xe-forge
description: Use Intel Labs Xe-Forge with zero's Level Zero assembly kernels - gate a kernel studio variant through xe-forge-skill benchmark, keep a trial tree of variants, or apply the Xe-Forge paper's staged method to an asm kernel. Use when the user names xe-forge, xe-forge-skill, a trial tree or CoVeR; for ordinary kernel tuning use tune-kernel.
---

# Xe-Forge in zero

zero's kernels are hand-kept Xe assembly for the Arc 140T. The **kernel studio** builds variants, checks their bits against
a CPU reference and times them. Xe-Forge sits on top of it: it records which variant was tried, why and what it scored.
It replaces nothing in [tune-kernel](../tune-kernel/SKILL.md), which stays the workflow for changing a kernel.

Read first: [docs/arc140t.md](../../../docs/arc140t.md), [docs/kernel-studio.md](../../../docs/kernel-studio.md),
`studio/<kernel>/README.md` and [AGENTS.md](../../../AGENTS.md).

## What applies here

| Xe-Forge feature | Use in zero |
| --- | --- |
| `benchmark --external-benchmark` | Yes, through [studio_gate.sh](scripts/studio_gate.sh) |
| `trial init / save / status / best / finalize` | Yes, as a record of a tuning session |
| `benchmark --builtin-benchmark`, `analyze`, `validate`, `profile` | No: they expect Triton or PyTorch modules |
| `xe-forge` engines (`--engine ...`), autotuning | No: they generate Triton, and may send code to an LLM endpoint |
| `run`, `capture`, `calibrate`, `patch`, `upstream`, `fuse` | No: they drive frameworks zero does not use |

For counters use `unitrace` directly, or `scripts/studio_bench.sh`, which collects them in a second run.

## Rules

- **Ask before any timing run.** `studio_gate.sh` times the GPU, and so does `xe-forge-skill benchmark` when it calls it.
  Say what will run and wait for a yes. Building variants and checking outputs (`build/ze_studio` without `--repeat`) times nothing.
- One timing at a time, on mains power, with no build or test beside it.
- Results stay bit-identical. Never propose lower precision or another approximation; see AGENTS.md.
- No Python in `./scripts/`. The adapter is shell and `jq`.

## Trial loop

Make the variant as tune-kernel describes (`studio/<kernel>/variants/<name>/`, listed in the case file), check its bits,
and ask for the timing. Keep trial trees under `build/`, which git ignores. `<kernel>`, `<case>` and `<name>` are yours to fill in.

```sh
T=build/xe-forge/trials
base=shaders/<group>/<kernel>/.text.<kernel>.asm
new=studio/<kernel>/variants/<name>/.text.<kernel>.asm

xe-forge-skill trial init <kernel> $base --trials-dir $T          # once
xe-forge-skill trial save <kernel> $new --strategy '<name>: one change and why' --trials-dir $T   # prints t0, t1, ...

xe-forge-skill benchmark $base $new --dsl opencl --device xpu --variant <name> \
    --external-benchmark "$PWD/.claude/skills/xe-forge/scripts/studio_gate.sh studio/<kernel>/bench/<case>.yaml {variant}" \
    --kernel-name <kernel> --trial-id t0 --trials-dir $T

xe-forge-skill trial status <kernel> --trials-dir $T
```

- `--variant` is the studio variant's folder name. It is what gets timed; the two file arguments are bookkeeping.
  Check that the saved trial and the folder hold the same source.
- `--dsl opencl` is a placeholder, as Xe-Forge has no assembly choice. Its tree calls the baseline "PyTorch"; ignore that.
- The baseline is always the case's `shipped` row, whatever `$base` says.
- One tree per kernel and case. Another shape needs another `--trials-dir`.

## The gate

`studio_gate.sh CASE.yaml VARIANT [rounds]` runs `scripts/studio_bench.sh` and reads only the rows of that run.

| Output | When |
| --- | --- |
| `CORRECTNESS: fail` | wrong output, different bits, spills, or no row for the variant |
| `FASTER` | the 10th percentile of the speedup is at least 1.02 |
| `SLOWER` | the 90th percentile is at most 1/1.02 |
| `INDISTINGUISHABLE` | anything between; no speedup is reported |

The full test cases (`studio/<kernel>/tests/`) are not part of the gate. Run them before believing a `FASTER`.

A `FASTER` verdict is one run of one shape. Repeat it, time the other engine shapes, and claim a speedup for the engine
only from `zero bench`, as tune-kernel says. A finalized trial is not shipped: copy it to `shaders/` as tune-kernel step 6
describes, and record the finding in `studio/<kernel>/README.md`, since `build/` does not keep the tree.

## The paper's method on assembly

The [Xe-Forge paper](https://arxiv.org/abs/2605.26118v1) optimizes in stages and, within each, proposes one change, builds,
compares outputs, measures, and feeds the first failure into the next edit. Keep that loop. It was evaluated on Battlemage
with Triton, so its numbers and tile settings are not evidence for the 140T.

| Stage | Question for a zero kernel |
| --- | --- |
| Analysis | Which kernel does the engine launch, at what shapes, and how much of a token is it? |
| Algorithmic | Is anything computed per lane or per token that is uniform, or computed twice? Does the order of float sums stay the same? |
| Fusion | Can the producer or consumer be folded in, saving a launch or an SLM round trip? Do other readers still get their buffer? |
| Memory access | Block loads in place of scattered ones, loads issued ahead, more work per byte loaded. |
| Device tuning | SIMD8 `dpas.8x8`, 128 against 256 GRFs, group size and grid, SLM use. Zero spills. |

The paper's dtype stage does not apply without the user's explicit request.

## Report

Name the case, variant, shipped baseline, verdict, median times with p10 and p90, the toolchain, and what was not run.

## References

| File | Contents |
| --- | --- |
| [native-benchmarks.md](references/native-benchmarks.md) | Studio runs, the gate protocol and fair comparisons |
| [kernel-cli.md](references/kernel-cli.md) | Xe-Forge commands, trials and verdicts |
| [optimization.md](references/optimization.md) | The paper's stages, 140T hypotheses and profiling |
| [framework.md](references/framework.md) | Correctness and performance proof in the engine |
| [hugging-face.md](references/hugging-face.md) | What to borrow from the `xpu-kernels` skill |
| [arc140t-llama.md](references/arc140t-llama.md) | Target and coverage checklist |
