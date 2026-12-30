# dflash2_attn_ze

Softmax attention of the DFlash 2 draft: 16 query heads over 2 KV heads of 128, a block of 8 rows, FP32 keys and values in a
ring of 2048, one group of 128 rows of lanes a head and row (grid 16 x 8). `dflash2_attn_ze.cl` is the reference.

## What ships (2026-12-29)

`variants/values-ahead-clear`: context values 14 keys a turn, and no bank finding left.

Old kernel (`variants/shipped-pair-loop`) against the shipped one, one run, 100 repeats, milliseconds a dispatch:

| Context keys | timed list | plain list |
|---:|---|---|
| 0 | 0.022 -> 0.022 (1.01x) | 0.013 -> 0.013 (1.00x) |
| 9 | 0.029 -> 0.030 (0.97x, 0.93-1.02) | 0.017 -> 0.017 (1.00x) |
| 15 | 0.028 -> 0.026 (1.08x) | 0.018 -> 0.016 (1.13x) |
| 29 | 0.033 -> 0.029 (1.17x) | 0.025 -> 0.021 (1.21x) |
| 100 | 0.072 -> 0.050 (1.43x) | 0.055 -> 0.039 (1.42x) |
| 300 | 0.167 -> 0.104 (1.60x) | 0.149 -> 0.104 (1.43x) |
| 1024 | 0.567 -> 0.363 (1.57x) | 0.425 -> 0.292 (1.49x) |
| 2047 (position 2500) | 1.123 -> 0.696 (1.62x) | 0.759 -> 0.523 (1.48x) |

Not measured: the DFlash 2 draft as a whole in `zero bench`.

## Variants

- `shipped-pair-loop`: the kernel before. Context values two keys a turn; each turn waited for memory.
- `values-ahead`: a loop in front of the pair loop. While 14 keys remain it sends their 14 value loads and two score loads,
  then adds. 1.4-1.6x from 100 keys on. The pair loop finishes the rest and rechecks after each pair. Keys still add in their
  order, to the same two sums in turns, so the bits are the old ones. The ring row is wrapped per lane by a predicated add; a
  jump around the ring's end was tried first and `asm-check` warned that it may split a thread pair.
- `values-ahead-banks`: `values-ahead` with two pairs of query registers swapped (13 collisions and 22 one-parity reads left
  of 15 and 23). 1.00x.
- `values-ahead-clear`: every bank finding gone, the integer ones of `--report` too. Three query pairs swapped, 26 partial
  sums renamed in the score loop (the sum registers were chosen by the parity and bank of the one query register that reads
  them), `r120`/`r121` became `r120`/`r123`, and a few registers outside the loops, with one added `mov`. 0.995-1.02x of
  `values-ahead`: no gain, shipped because a kernel without collisions that loses nothing is preferred (the user).

- `values-ahead-16`: 16 keys a turn instead of 14. The two score loads are back long before the 15th value address is made,
  so keys 14 and 15 reuse their tokens. Same bits (checked like the shipped one). Not shipped: the keys a turn does not fill go
  to the two-key loop, and that rest is up to 15 keys instead of 13.

  | Context keys (16 sizes each, plain list) | against shipped, mean (worst-best) |
  |---|---|
  | 32-47 | 0.99x (0.92-1.04; 0.92-0.94 at 42-47) |
  | 96-111 | 1.01x (1.00-1.07) |
  | 304-319 | 1.00x (1.00-1.03) |
  | 1024-1039 | 1.02x (1.00-1.03) |
  | 2047 | 1.01x |

  At 42-47 keys the shipped kernel takes a third turn and this one leaves 10-15 keys to the two-key loop. It is worst at
  14-15 keys, where the shipped kernel takes a turn and this one none: 0.86x at 15 (0.92x at 29, position 29). A last turn
  that takes any count would remove that for both; not tried.
- `values-ahead-compact`, `values-ahead-16-compact`: the two with `scripts/studio_add_compacted.sh` (78 and 88 tags more;
  `.text` 14,024 to 13,400 bytes for the shipped one). Same bits. Not shipped: 1.00-1.01x from 100 keys on, and 0.93-0.97x at
  0 and 9 keys in two runs of 200 repeats.

So the banks do not set the pace here: 19 clocks a turn of the score loop could not be measured.

## `block-scores` (2026-12-30, shipped)

The 16 scores of a turn came in two gathers of eight neighbouring floats (`lanes`). Now one `load.slm.d32x16t` from the
first one's address brings them; the address is only dword aligned. One load and three address instructions fewer a turn.

Bits: `check.cpp` against `values-ahead-clear`, 8,269 positions and 511 splits, all equal; `tests/context.yaml` exact and
the same bytes. Time, two runs each at 300, 1024 and 2500 positions: 1.00-1.01x (unchanged copy 1.00x).

## `sel-address` (2026-12-30, shipped): no jumps for the ring or in the exp loop

Three changes on `block-scores`, towards `asm-check`'s findings (52 to 11, with two rules corrected: `pairs` no longer lists
a `(W)` load of local memory, `diverge` no longer lists a jump around a loop):

- The partial sums are stored without the two jumps on the lane number (`no-lane-jumps`).
- The exp loop takes the same turns in both threads of a pair and jumps for no lane; a lane past the last key stores into a
  spare dword at byte 8800 (`slm_size` 8864) (`exp-turns`).
- A ring key or a block key is picked by `sel` (row and base), not by a `goto` around two copies of the address
  arithmetic.

Bits: `check.cpp` against `block-scores`, 8,269 positions and 511 splits, all equal. Time against it at 0, 9, 15, 29, 100,
300, 1024 and 2500 positions, 100 repeats: 1.00-1.02x; an unchanged copy is within 1 %.

Tried and not shipped:

| Variant | What | Result |
|---|---|---|
| `uniform-loops` | the score loop too without jumps for lanes: turns of a pair of threads together | 10 findings, same bits, 0.97-0.99x up to 100 keys |
| its first form | without the pair's common turn count: dead lanes read their own ring rows | 0.48-0.59x up to 29 keys |
| `loads-first` | the 16 loads of local memory before the lanes' `goto`, so that no `(W)` send is inside it | 0.98-0.99x up to 29 keys: threads with no key then load for nothing |

The score loop's two cases (probes `score-only`, `exp-only` in `probes/`): the whole loss of `uniform-loops` is the score
loop's, the exp loop's change alone is level.

## `tail-loops` (2026-12-30, shipped): the 14-key loop tested at its end

The pair loop was a block the 14-key loop jumped over (`cold`). Now the 14-key loop is tested before and after, the pair
loop stands behind it and repeats by itself, the shift for a row's bytes is made once, and the scalar bookkeeping sits
between the multiply-adds (`stall`). 10 findings. Same bits (8,269 positions, 511 splits); time against `sel-address`
1.00-1.01x at the eight positions.

## Tried: cache settings and the ceiling of loading ahead (2026-12-30)

Time against the shipped setting (`0x04403580` keys, `0x04100580` values: the default, L1 and L3 cached), same bits:

| Variant | Setting | Result |
|---|---|---|
| `keys-uc-l1` | keys past the L1 | 0.65-0.76x |
| `values-uc-l1` | values past the L1 | 0.87-0.94x |
| `keys-ca-l1`, `values-ca-l1` | L1 and L3 cached, spelled out | 1.00x |

Probes that change only addresses (wrong results), against the shipped kernel:

| Probe | Every load of | 100 | 300 | 1024 | 2500 |
|---|---|---|---|---|---|
| `score-one-address` | the score loop from one address | 1.56x | 1.84x | 1.84x | 2.01x |
| `values-one-address` | the 14-key loop from one address | 1.05x | 1.19x | 1.20x | 1.23x |

So the score loop's pace is its keys, not its arithmetic. The keys fit the L2 and are read 64 times a dispatch (8 query
heads by 8 rows for each KV head), about 670 GB/s at 2,500 keys by the sizes; 2,048 threads fill the GPU already. The loop
sends its 32 loads in two waves and holds them in registers, so a turn cannot ask for the next turn's keys without
rescheduling the whole turn. Sharing one read of a key between rows or heads would be a new kernel. Neither is built.

## Proofs

- `check.cpp`: 8,269 positions from 0 to past two ring lengths, six ring and window shapes, rows 1, 3, 8, heads 16/2, 8/1
  and 4/4, NaN, infinity and denormal values, guards behind the output; `ring_v` across a 4 GiB boundary at 511 splits.
- Two wrong copies of `values-ahead` failed it: two swapped additions (from position 14) and a dropped carry (first split).
- `tests/context.yaml`: 15, 100 and 2047 keys, each loop past its first turn and the ring's end.
- `build/asm-check --renamed values-ahead values-ahead-clear`: 0 differences. It caught a skipped edit and a change to `r3`,
  which is also a barrier message's header; the wait rule caught a write to a register a `mad` still read.
- ctest 595/595 with the shipped file.

## Open

- `asm-check`: the loads of the score loop and of the pair and block loops are waited for soon after they are sent (the score
  loop's 11 instructions after); the score loop's ceiling is 2x (probes above).
- The other findings: `cache` (tried, the default is best), `matrix` (FP32: the matrix unit takes no FP32 without changing
  the numbers), `diverge` (the score loop's back edge: tried as `uniform-loops`, slower), SLM `latency` in the exp loop,
  `lines`.

## `loads-ca-l1` (2026-12-30, shipped): the `cache` finding

The global loads that took the default setting now ask for L1 and L3 cached (`ca.ca`, descriptor bit 0x80000); nothing else
changes. Exact, same output and level with shipped in every bench case (0.98-1.01x, 1.0 inside each range).

## `one-pass-tail` (2026-12-30, shipped): the last keys without per-pair turns

The pair loop (the context keys left after the 14-key loop) is one pass now: all their loads, then the multiply-adds in the
same order, leaving at the last whole pair. The block's own keys likewise, up to 8 a turn, another turn only past 8 rows.
The own rows' base address moved to r24/r25 (bank findings). Same bits: `check.cpp`, 8,385 positions and shapes (now with
9, 16, 17 and 32 rows), 511 splits of `ring_v` and 67 of `block_v` across 4 GiB. Time, rows 8, against the shipped kernel:

| position | 5 | 13 | 27 | 111 | 300 | 307 | 1024 | 1035 | 2500 |
|---|---|---|---|---|---|---|---|---|---|
| x shipped | 1.03 | 1.13 | 1.11 | 1.06 | 1.01 | 1.02 | 1.01 | 1.00 | 1.00 |

Findings gone: both `ahead`, the two `latency` of the pair and block loops. New: one `latency` in the own-key turn, on the
path with 2 keys, where nothing lies between the send and the wait.

## `early-key-send`, `early-key-send-f5` (2026-12-30, not shipped): the score loop's `latency` finding

The next turn's first key load sent as soon as r30..33 are free, about 20 instructions earlier (`{A@4}`, then `{A@5}`: a send
with a token takes no `F@`). The finding goes and the bits stay (`--renamed`: 0 of 153 differ), but 13 keys lose time in all
six rounds (0.962-0.991x) and 300 keys with `{A@4}` too (0.974-0.984x); the other positions are level. Cause not known.

## `whole-lines` (2026-12-30, not shipped): the `lines` finding

A thread stores 8 floats, so a pair of threads shares each output line. The variant has every thread put its 8 floats in
local memory, and after a new barrier the even thread of a pair stores the whole line. Same bytes in the context test and
all nine bench cases, and no asm-check finding more. Speed against the shipped kernel, three rounds: `pos-2500`
1.02-1.03x, `pos-1024` 1.01-1.02x, most others level, but `tail-5` 0.94-0.97x and `tail-27` 0.98-0.99x (the barrier costs
where a group has little to do). Not shipped.

## The local-memory latency report (2026-12-30): `exp-ahead-scores-first` shipped

Two loads from local memory were used within a few instructions: a turn's slots in the softmax loop, and a turn's own
scores in the block's own-key loop. All variants below give the same bits as before (context test, 8,385 positions with
blocks of up to 32 rows, both 4 GiB splits).

- `exp-ahead`: each turn loads the next turn's slots into `r44` as soon as it has read its own; no wait at the end, as the
  `sync.allwr` below covers it. With the load in `r3` and a wait at the loop's end, `tail-27` was 0.988x.
- `slm-ahead`: also loads the own scores a turn ahead. `tail-13` 0.985x and `tail-27` 0.982x, five rounds. Not shipped.
- `exp-ahead-scores-first` (shipped): `exp-ahead`, and the own scores are asked for first in their turn, ahead of the
  value addresses. Nine shapes level (0.993-1.018x of the kernel before); the report is gone.
