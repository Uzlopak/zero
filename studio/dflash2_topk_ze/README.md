# dflash2_topk_ze

The draft head's split stage: each row of 248,320 logits over 32 groups, each group keeps the 16 best of its range for
`dflash2_topk_merge_ze`. `dflash2_topk_ze.cl` is the reference.

## 2026-12-30: `one-thread`, shipped

The compiler's kernel ran 128 items a group (SIMD8), each keeping its own sorted 16 and merging them through SLM with a
barrier a round: 2,082 instructions and 150 asm-check findings. `one-thread` is hand-written, one SIMD16 thread a group,
no SLM and no barrier:

- It reads 64 logits a step, the next block asked for a step ahead, and compares all 64 with its 16th best.
- Only the values above it are taken one by one. The 16 entries stay sorted in registers, so an insert is one compare and
  four predicated moves, and the output needs no selection at the end.
- A block starts at min(position, vocab - 64), so no load passes the row's end (vocab >= 64); lane masks cut the range.

| Engine's list (`--repeat 30 --plain 50`), ms a call | shipped before | `one-thread` | unchanged copy |
|---|---|---|---|
| 7 rows (`bench/engine.yaml`) | 0.564 | 0.036 (15.3x) | 1.001x |
| 1 row (`bench/one-row.yaml`) | 0.085 | 0.034 (2.4x) | 1.000x |

Same bits (noise). `ctest` `dflash2_ze_topk` compares split and merge with the CPU on ties, all-equal rows and, new with
this kernel, rows of which nine entries in ten are -inf or NaN. asm-check: no findings.

**The worst case is slower than before.** The serial part runs once for every value above the 16th best so far. On logits
that rise steadily with the token id every value is one, and one thread inserts all 7,760 of a group. Wall clock of a
dispatch alone, synthetic logits:

| ms | random | falling | rising |
|---|---|---|---|
| before, 1 row | 0.288 | 0.175 | 0.239 |
| `one-thread`, 1 row | 0.070 | 0.055 | 1.122 |
| before, 7 rows | 0.854 | 0.518 | 0.720 |
| `one-thread`, 7 rows | 0.135 | 0.133 | 1.018 |

## Notes from writing it

- `math.inv` needs its token and a `sync.nop {$n.dst}` before the reader; `{A@1}` alone read the value before it was
  there (chunk came out as 7,947,233).
- `r4.7:uw` is word 7 of r4, inside a pointer, not the group count in `r4.7:ud`: `r4.14:uw`.

## Row counts 1 to 7 (2026-12-30)

Old compiled kernel against `one-thread`, `--repeat 30 --plain 50`, ms a dispatch (32 groups a row), same output at every
count. The bench cases hold 1 and 7 rows; the others changed the grid. The engine always drafts 7.

| Rows | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---:|---:|---:|---:|---:|---:|---:|
| old | 0.082 | 0.161 | 0.239 | 0.318 | 0.396 | 0.473 | 0.551 |
| one-thread | 0.034 | 0.034 | 0.035 | 0.035 | 0.035 | 0.036 | 0.036 |

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves one result to `r8`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Same bytes on both `bench/` cases, run with a group of 16: the case files still say 128, which the kernel has refused since 1cf41604. Shipped. Timed old against new (`ze_studio --repeat 30`) on both `bench/` cases: old/new 0.995 and 1.000, level.
