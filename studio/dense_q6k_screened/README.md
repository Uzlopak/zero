# dense_q6k_screened

The exact scores of the MTP draft head's screened greedy choice (`src/layers/screen.cpp`, `finish()`): of 248,320
vocabulary rows, those within 5 logits of the 2-bit screen's best are scored as `dense_q6k` does, every other row gets
-inf. In the model few rows are kept: median 3, mean 16, p95 74, most 519 (`evidence/draft-accuracy-20261216`). So the
kernel is nearly all skip path.

## What ships (2026-12-27): `rows8-fused-load`

Eight rows a thread, a lane a row, instead of one row a thread: 31,040 threads instead of 248,320.

- A gather of the lanes' `screen` values and one masked store of -inf for the thread. Lanes past the last row do
  neither.
- The kept rows of a thread are scored one after another by the old loop, unchanged, so the bits are the same.
- EU fusion stays on. The loop over kept rows is a `goto`/`goto.b` loop: a thread without rows left has its lanes off
  and runs along with its partner. Its `(W)` loads then read the weights of the last row it scored (row 0 before the
  first), so they stay inside the buffer. A thread past the last row has no jump of its own.
- Grid: `ceil(rows / 128)` groups of 128 (16 threads).

Arc 140T, ms, 40 runs, the screen written by `tap_copy` in the same batch so that it is in L2 as in the model:

| kept rows | one row a thread | shipped | |
|---|---:|---:|---:|
| none (`best[0]` = -1) | 0.115 | 0.074 | 1.55x |
| 3 | 0.205 | 0.080 | 2.6x |
| 16 | 0.211 | 0.080 | 2.6x |
| 74 | 0.218 | 0.084 | 2.6x |
| 519 | 0.222 | 0.117 | 1.9x |
| 64 in a row | 0.209 | 0.107 | 1.95x |

In an older MTP trace (`evidence/decode-verify-50ed33b/built-mtp.trace`) the rescore took 0.156 ms a token, 0.6 % of the
GPU time, so the gain there is about 0.4 %.

In the model (2026-12-27): `zero bench --generate --modes mtp -ctk nvfp4 -ctv nvfp4 -n 128 --warmups 1 -r 3 --seed 42`,
old and new build in turn, three processes each, output tokens per second (median of 9 repetitions):

| prompt | one row a thread | shipped |
|---|---:|---:|
| `bench-code.txt` | 34.83 | 35.47 |
| `bench-prose.txt` | 22.73 | 22.86 |

No loss, and no gain that can be claimed: every process was faster than the one before it, on both sides, and the new
build always ran second in its pair. Against the next old process, which ran later, the new one was -0.6 to +1.1 %.
Proposed and accepted tokens and decode passes were the same in all six (318/279/111 and 336/153/228).

Soak (`soak.cpp`, `prompts/bench-code.txt`, NVFP4 cache): a round is 48 `speculate()` steps and 16 `draft()` steps, and its
hash takes the tokens and all draft logits (37 rows kept a read on average). The shipped kernel gave the old build's
hash (`bff355d3f2af5117`) in 80 of 80 rounds. Not run: several sequences (`screen_pair`), sampling, images.

## Why the old kernel was slow

Each thread waited for `best[0]` and then for `screen[pick]` and `screen[row]`: two round trips one after the other on
248,320 threads. The time did not depend on the kept rows (0.444-0.466 ms with the screen cold).

## Tried

Times with 3 / 519 kept rows.

| variant | ms | |
|---|---:|---|
| `shipped-one-row` | 0.205 / 0.222 | the old kernel |
| `rows8` | 0.084 / 0.144 | fusion off, `jmpi` loop |
| `rows8-fused` | 0.080 / 0.119 | fusion on; the threshold from the screen's best key (`best_` + 8), so `screen[pick]` is not loaded |
| `rows8-fused-load` | 0.079 / 0.121 | as `rows8-fused`, loading `screen[pick]`: same time, no tie to the layout of `best_`. **Shipped** |
| `rows16-fused` | 0.098 / 0.133 | sixteen rows a thread: a thread's kept rows run one after another (64 in a row: 0.173) |

- With the screen cold (a bench with `screen` as a plain input) every version pays 1 MB from memory, and `rows8` showed
  only 2x. Probes then: exit at once 0.015 ms, the old kernel without its screen loads at 31,040 threads 0.036 ms, the
  variant without its gather 0.070 against 0.168 ms. In the model the screen kernel writes these values just before.
- Removing `sync.allwr`/`sync.allrd` at the top of the row loop changed nothing.
- A review suggested `xor` in place of `and ... -r16` for the -inf lanes. `-` on a logic instruction's source is a
  bitwise NOT here, so both give the same bits; without the `-` the tests say `WRONG`.
- Not done: reloading x for each kept row and loading weights ahead in the row loop. Both cost only kept rows: 519 rows
  add about 40 us over 3.

## Cases

`bench/*.yaml` take the engine's shape; `screen_src` is noise and the margin keeps the number of rows in the name
(`cluster64`: the first 64). `tests/*.yaml` are small: a row count that is no multiple of 8, few rows kept, all rows
kept, and no pick. The reference writes `y` and the raised best, both exact. `best` also holds the screen's key at
dword 3 for `rows8` and `rows8-fused`.

## `bank-free` (2026-12-31): shipped, level

The bank, wait, `bfn` and `hoist` findings of `asm-check` are gone, same bits:

- One value of each colliding pair in the sum tree moved to a register that is free across the tree; each has one reader.
- Two `and` of the pick mask are one `bfn`. The row stride and `lsz` words are computed before the loop over picked rows,
  as nothing in it writes what they read.
- The head of the block loop and the join behind it wait `A@1`, where only the jump gave the time.

Level in all six bench cases (0.99-1.01x, the shipped copy moving as much). Left: `shared`, `lanes`, `pairs`, `atomics`,
`cache`, and integer bank collisions.

## Integer bank collisions (2026-12-31): shipped

`variants/bank-free-int`: the row offsets moved from `r112` to `r126`, and the `0x0F0F0F0F` mask from `r106.5` to `r112.5`, which shares no bank with `r42` and `r43`. `asm-check --renamed`: no value differs; every case exact; 0.996-1.009x on `k3`, `k74`, `k519` and `none`, two rounds. Shipped as a bank-free version that is nowhere slower.
