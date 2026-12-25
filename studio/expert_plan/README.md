# expert_plan

## What ships

Since 2026-12-25 (not yet committed) the planner evicts the resident expert with the lowest score, not the least recently used one.
Each call multiplies all 256 scores by 2^(-1/16) and adds each used expert's weight: 1 for a route, and for a prompt's counts the share of
its rows. [The plan](../../docs/expert-residency.md#score) says why. The state is 512 words: owners by slot, then scores by expert.

A call with a miss ranks twice: each missed expert among the misses, and each slot among the slot keys. Every lane counts how many of 256
values beat its own. It did that with one scalar local-memory load a value, up to 768 a lane. Now the lanes hold eight neighbouring
experts `8k .. 8k+7`, one transposed block load brings eight values, and each value is compared with all eight lanes' own at once.
Ties go to the lower index: below block `k` every index is lower than the lane's, above it none is, so the threshold moves by one there,
and the ties inside block `k` are added first. The ranking pass reads `rk[]` (count if missed, else 0), which the key phase writes at
local offset 4096. Values past the capacity are `~0`, so whole blocks are safe for any slot count.

All seven cases match the CPU reference bit for bit, also with `--boundary 1`. Dropping the threshold step, or one tie fix-up, shows `WRONG`.
In the model, logits with expert slots match all-resident and the engine reads what a replay of the score rule predicts. Its speed there
was measured only [together with the other residency changes](../../docs/expert-residency.md#measured-with-stages-2-to-5). The large case
has not run.

## Times

2026-12-25, `studio_bench.sh`, 40 rounds, GPU alone, median in ms:

| Case | scalar search | 32 a round | 8 a round (ships) |
| --- | ---: | ---: | ---: |
| decode, every route cached (64 slots) | 0.017 | 0.018 | 0.017 |
| decode, one miss (64 slots) | 0.057 | 0.023 | 0.022 |
| decode, one miss (128 slots) | 0.054 | 0.023 | 0.024 |
| prompt piece, 60 misses (128 slots) | 0.054 | 0.026 | 0.022 |
| 32 experts (`1g`) | 0.022 | 0.022 | 0.018 |

`expert_plan` runs once a layer and call, and only with `--expert-cache-max-slots`, so `zero bench`, which runs all experts resident,
does not see it. At 40 layers, 35 µs less a call is at most 1.4 ms of a decoded token that misses in every layer, of about 70 ms.

## Variants

- `shipped-scalar-search`: the planner with the scalar loops.
- `block-search`: 32 values a round, four unrolled blocks of eight (28.1 KB against 26.7). It read about 2 µs slower when every route was
  cached, where the search is jumped over: 0.018-0.019 against 0.016-0.017 in three runs of 60 rounds. A copy that only added the `rk[]`
  store was level with the old kernel, so the store is not the cause, and the smaller loop does not show it.
- `simd16` and `simd32` are the older least-recently-used planner as compiled for those widths, and are marked `BROKEN`. That planner
  itself is archived in [`_archive/expert_plan_old`](../_archive/expert_plan_old/README.md).
