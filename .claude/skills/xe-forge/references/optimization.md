# Optimization and profiling

## The method

The [Xe-Forge paper](https://arxiv.org/abs/2605.26118v1) starts from a working kernel, selects the stages whose problem
is present, and verifies every change. Its retry loop (CoVeR) is: one change, build, run, compare outputs, measure, and
feed the first concrete failure into the next edit. Keep the case and the reference fixed throughout. Its evaluation was
on Battlemage with Triton, so its speedups and tile settings are not evidence for the 140T.

| Stage | On a zero kernel | Accept when |
| --- | --- | --- |
| Analysis | Find the kernel and shapes the engine launches, and its share of a token. | Shapes and timings reproduce. |
| Algorithmic | Hoist uniform work, drop repeated arithmetic. | Bits are unchanged; the order of float sums is kept. |
| Discovery | A workload-specific invariant, such as reusing a weight statistic. | Its owner, invalidation and payoff are written down and measured. |
| Fusion | Fold in a producer or consumer; skip a buffer. | No other reader needs it, and the removed launch outweighs added register or SLM pressure. |
| Memory access | Block loads, loads issued ahead, more work per byte. | Partial tiles and guards pass; no spills. |
| Device tuning | SIMD8 `dpas.8x8`, 128 or 256 GRFs, grid, group, SLM. | Timed on every engine shape. |

Precision changes (the paper's dtype stage) need the user's explicit request. There is no autotuning: a winner is a
specific assembly with a specific launch.

## Hypotheses for the 140T

Read [docs/arc140t.md](../../../../docs/arc140t.md) first.

- **Too little parallel work.** Count work-groups including tails. Smaller tiles or split-K can help if the added
  reduction and scratch traffic pay for themselves.
- **Spills or high register use.** Shorten lifetimes or shrink accumulator tiles. 256 GRFs halve the threads per EU,
  so a memory-bound kernel must then keep more loads in flight itself.
- **Memory-bound.** Compare GB/s with this machine's ~69.5 GB/s streaming figure before tuning further.
- **Compute-bound.** A `dpas.8x8` takes about 16 clocks per EU. Count how far the loop is from that.
- **Matrix-engine rewrite.** `dpas`-heavy kernels run at a lower clock: judge by time, not cycles. FP32 inputs split
  into BF16 parts do not reproduce FP32 results.
- **Many small launches.** Fuse within the dependency and state contract; check that readers see the latest write.
- **Lanes and order.** Read lanes by constant index to fix a sum's order. Hoist broadcasts out of per-lane branches.

The assembly pitfalls in [docs/kernel-studio.md](../../../../docs/kernel-studio.md) and tune-kernel apply to every edit.

## Profiling

Profile separately from the timing that decides. Profiling is a timing run too, so ask first.

```sh
scripts/studio_bench.sh studio/<kernel>/bench/<case>.yaml        # times, then counters
~/.local/bin/unitrace -q -g ComputeBasic -o DIR/q.txt CMD        # clock, EU, XMX, send, SLM per kernel; DIR must exist
build/qwen4_ze_check MODEL ENGRAM build/ze --profile TOKEN...    # per-kernel GPU time in the model
```

Compare rows at the same clock (about 2298 MHz), for the same launch role in both arms. A counter that is missing is
not a counter that reads zero. A GPU-time gain under `--profile` on one prompt may not carry over to `zero bench`.

For static facts, disassemble with `ocloc disasm` and read GRF count, spills, sends and SLM size in `.ze_info`.
