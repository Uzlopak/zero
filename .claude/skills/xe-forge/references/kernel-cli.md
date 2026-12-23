# Xe-Forge CLI and trials

## Installation

The checkout is `~/opt/xe-forge`, with its tools in `.venv/bin/` and links in `~/.local/bin/`.

```sh
command -v xe-forge-skill
xe-forge-skill benchmark --help
xe-forge-skill trial --help
git -C ~/opt/xe-forge rev-parse HEAD     # record it with results
```

These notes were checked against revision `0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc`. Flags can change.

## What fits assembly kernels

`benchmark --external-benchmark` and `trial` work. `analyze`, `validate`, `--builtin-benchmark`, `profile` and the
`xe-forge` engines expect Triton or PyTorch modules, so do not use them on zero's kernels. The studio's
[case files](native-benchmarks.md) take the place of Xe-Forge's workload specs, and the CPU reference in
`studio/<kernel>/reference/` takes the place of its semantic reference.

## Trials

```sh
T=build/xe-forge/trials
xe-forge-skill trial init <kernel> shaders/<group>/<kernel>/.text.<kernel>.asm --trials-dir $T
xe-forge-skill trial save <kernel> studio/<kernel>/variants/<name>/.text.<kernel>.asm \
    --strategy '<name>: one change and why' --trials-dir $T
xe-forge-skill trial status <kernel> --trials-dir $T
xe-forge-skill trial best <kernel> --trials-dir $T
xe-forge-skill trial finalize <kernel> build/xe-forge/winner.asm --trials-dir $T --require-measured
```

- IDs are `t0`, `t1`, …. `--parent ID` branches from an earlier trial.
- A saved trial is a copy of the `.asm` alone. The launch, `.ze_info` and the rest stay in the studio folder.
- `benchmark --trial-id t0 --kernel-name <kernel> --trials-dir $T` records the measured result.
- A tree is pinned to its first measured variant contract. Use another `--trials-dir` for another case or shape.
- `trial result` adds notes but cannot satisfy `--require-measured`.
- A correct tie can be finalized; a correct but slower trial cannot.
- `finalize` writes a file. It ships nothing: follow step 6 of [tune-kernel](../../tune-kernel/SKILL.md).

## Verdicts

The gate decides, not Xe-Forge's `BENCHMARK_MIN_EFFECT`. See [the gate table](../SKILL.md#the-gate). Read the verdict
and timings as well as the exit code. Do not reuse a cached `--baseline-us`: the gate times the shipped kernel in the
same run, and the clock moves between runs.

One gate call covers one shape. Where the engine runs the kernel at several, gate each case and keep a slower shape
visible, not averaged away.

## Keeping the record

`build/` is ignored by git and can be removed. What matters goes into `studio/<kernel>/README.md`: what was tried,
the numbers, what ships and why, including what lost. Losing variants stay in `studio/<kernel>/variants/`.
