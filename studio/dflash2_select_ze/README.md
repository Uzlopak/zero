# dflash2_select_ze

The draft head's walk (`src/dflash2/ze_draft.cpp`): for each of 7 rows and each of 16 previous candidates it scores 16
candidates (a 256-term sum), takes a pick and its softmax share, then follows the picks from the anchor.
`dflash2_select_ze.cl` is the reference, `ctest` `dflash2_ze_select` compares with the CPU (1 to 8 rows, greedy and sampled).

## 2026-12-30: `two-threads-pairs-of-rows`, shipped

Hand-written, in place of the compiler's kernel (128 items at SIMD8, the sums in SLM, 79 asm-check findings):

- 16 SIMD16 threads, two to a row, each with 8 of the previous candidates. Thread t takes row `min(t % 8, rows - 1)`, so
  a fused pair works on two rows and loads no line twice.
- Sums stay in registers and accumulators; gathers of 16 bytes through 32-bit surface offsets, one chunk ahead.
- Picks and confidences go through SLM (1,088 bytes), one barrier; every thread walks the chain, thread 0 stores.
- With one row the other 7 states are never read: the loop stops after the first pair of states.

The bits are the compiled kernel's: the four cases here, ties and NaN and infinite scores among them, and 48,000 output
words of 3,000 random walks (1 to 8 rows) that did not differ.

| Engine's list (`--repeat 30 --plain 50`), ms a call | compiled | `row-per-thread` | `two-threads-a-row` | `two-threads-pairs-of-rows` |
|---|---|---|---|---|
| 7 rows, greedy (`bench/engine.yaml`, the engine's shape) | 0.121 | 0.020 | 0.012 | 0.012 (10x) |
| 7 rows, sampled (`bench/sampled.yaml`) | 0.121 | 0.019 | 0.012 | 0.012 |
| 1 row (`bench/one-row.yaml`) | 0.012 | 0.020 (slower) | 0.012 | 0.008 (1.5x) |

An unchanged copy read 1.00x. `two-threads-row0-short` times like the shipped one and skips by row instead; its fused
pairs load the same succ lines. The probe `probes/own-succ-lines` (results wrong) showed that this cost nothing (0.99x);
pairing two rows removed the asm-check note for free.

`row-per-thread` computed every state of row 0 in the thread that owns it, 32 times the compiled kernel's work on row 0,
and so lost at one row. The engine always asks for 7 rows.

## asm-check, what is left (report level)

- `matrix`: the multiply-adds take FP32 weights (`pred * gate`); this chip's matrix unit has no FP32.
- `stall`, twice: two sums take turns, so a `mad` still waits for the one before. Not tried: four sums in turns, which
  needs two of them in registers (128 registers have `acc0..3`).

## Row counts 1 to 7 (2026-12-30)

Old compiled kernel against the shipped one, `--repeat 30 --plain 50`, ms a dispatch, same output at every count. The bench
cases hold 1 and 7 rows; the others were copies of `engine.yaml` with the ninth argument changed. The engine always drafts 7.

| Rows | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---:|---:|---:|---:|---:|---:|---:|
| old | 0.013 | 0.030 | 0.048 | 0.066 | 0.084 | 0.102 | 0.121 |
| shipped | 0.009 | 0.012 | 0.012 | 0.012 | 0.012 | 0.012 | 0.012 |

## `sums-filled` (2026-12-30, shipped)

The six `mov`s that bring the next pair of states forward now stand between the additions of the two running sums, which
wait for each other (`asm-check` `stall`: 91 clocks a turn before, 68 now; the rest is the two serial sums, whose order is
the bits). `check` of 48,000 words against the kernel before: 0 differ; the four `bench/` cases exact. Time on the plain
list, 200 repeats: 0.998-1.000x.

## `loop-reordered` (2026-12-30, shipped): the `stall` findings

The same instructions in another order, by hand, with new waits (`asm-check --renamed` against `sums-filled`: 0 of 39 sources differ).

- One-time stretch: the address arithmetic of the output is interleaved (27 clocks, gone).
- The loop: two NaN compares and two bookkeeping adds fill the max tree; the lane of each state's best runs between the running
  sums; `1 / sum` sits in the OR chain; at the end the confidences' chain and the picks' chain take turns, with the next
  states' copies between them. `asm-check` 68 clocks to none.
- 48,000 words with 0 differences; `one-row`, `edges`, `engine`, `sampled`: same output, 1.00-1.01x of the shipped kernel before.

What the tries taught: moving the best-lane chain out of the running sums altogether cost more (27 to 53 clocks); two-register
copies there cost more than they fill; `math` with a token takes `{@n,$t}`, not `{I@n,$t}` (the assembler rejects it).
