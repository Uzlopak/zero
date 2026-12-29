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

## Proofs

- `check.cpp`: 8,269 positions from 0 to past two ring lengths, six ring and window shapes, rows 1, 3, 8, heads 16/2, 8/1
  and 4/4, NaN, infinity and denormal values, guards behind the output; `ring_v` across a 4 GiB boundary at 511 splits.
- Two wrong copies of `values-ahead` failed it: two swapped additions (from position 14) and a dropped carry (first split).
- `tests/context.yaml`: 15, 100 and 2047 keys, each loop past its first turn and the ring's end.
- `build/asm-check --renamed values-ahead values-ahead-clear`: 0 differences. It caught a skipped edit and a change to `r3`,
  which is also a barrier message's header; the wait rule caught a write to a register a `mad` still read.
- ctest 595/595 with the shipped file.

## Open

- `asm-check --report`: the loads of the score loop and of the pair and block loops are waited for soon after they are sent
  (the score loop's 11 instructions after). Not tried.
