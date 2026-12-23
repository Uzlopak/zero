# hc_down_prefill

Runs in the prompt path, twice a layer, at 8 to 1,024 tokens: about 1.63 ms each at 1,024. One group computes 8 of the 260 output rows for 32 tokens.

## What limits it (2026-12-23)

At 1,024 tokens, with parts of the shipped kernel removed (the results are then wrong, only the time counts):

| what | time |
|---|---|
| shipped | 1.66-1.75 ms |
| without the arithmetic | 1.32 ms |
| without the token loads | 1.57 ms |

Arithmetic and loads are both close to the total, so removing part of one gives less than its share. The 33 row groups each read all
tokens, 1.1 GB from the cache. The float operations (128 products, 24 + 7 additions and 8 scalings a token and part) are fixed by the bits.
The float unit is active 72 % of the time and stalled 22 %.

## Winner: `rows-in-lanes-shifted`

In `shaders/` since 2026-12-23, so it runs as `shipped`. The kernel it replaced is the variant `shipped-channels-in-lanes`;
"shipped" in the numbers below means that old kernel.

- **Rows in lanes.** Shipped, a vector holds eight channel blocks of one row, and the sum over the blocks moves values between lanes. Here a
  vector holds eight rows, the activation is a scalar, and the sum is plain additions in the same order. Alone this gives 0-2 %: the moves
  ran in the integer unit beside the float work.
- **Shifted weights.** A weight and its activation sat in registers with equal low bits, so both reads hit the same bank. Channel c is now in
  register c ^ 4. Shifts of 2 to 14 are all equal, 1 gives nothing, 8 a little less.

Times in a loop with warm caches, same process, us:

| tokens | shipped | shifted-weights | rows-in-lanes-shifted | rows-in-lanes-64-tokens-shifted |
|---|---|---|---|---|
| 8 | 65 | 65 | 63 | 63 |
| 32 | 109-110 | 110-111 | 103-104 | 106-107 |
| 64 | 155-158 | 154-157 | 144-151 | 170-172 |
| 128 | 250-251 | 246-248 | 237-240 | 251-253 |
| 256 | 445 | 433 | 421-422 | 424-425 |
| 1,024 | 1,614-1,643 | 1,541-1,577 | 1,497-1,566 | 1,485-1,518 |

Same bits as shipped at 8, 16, 24, 32, 40, 56, 64, 72, 104, 128, 256 and 1,024 tokens, 20 runs each (`compare/check.cpp`), and in all studio cases.
Grid, group and arguments are unchanged.

## What lost

- `rows-in-lanes-64-tokens-shifted`: converts the weights half as often. 0.6 % faster at 1,024 tokens, but 10 % slower at 64: its 33 groups
  are one more than the GPU runs at once. A version that took 32 or 64 tokens a group, depending on the number of groups, gained nothing over 32.
- Two calls of 32 tokens instead of one of 64: they run one after the other, 215 us instead of 170.
- Eight sums side by side instead of four: `chains8` was slower, and with shifted weights the difference is 0.2 %.
- `residual-input`: see `studio/hc_pack/README.md`.

Not built: the last group computes four rows and repeats them in the upper lanes. A path of its own could save about 1 %.

## Loose by 4e-7

The sums match the CPU reference bit for bit (the gate case stays exact). Only SiLU rounds differently. Over a billion inputs from -1e37 to
1e37 (`compare/silu.cpp`) the kernel and the reference differ by at most 3.6e-07 relative. Against the exact result the kernel is off by at most 3.1e-07,
the reference by 1.7e-07; only for inputs near the smallest floats are both off by more, by the same amount. The shipped kernel and
`rows-in-lanes-shifted` gave the same figures over the first 100 million.

The limit is relative only and applies to every row, so a mistake in the sums below 4e-7 is left to the gate case, which covers the last row
group, and to the "same as shipped" mark. These mistakes still show WRONG: a lost product, two parts added in the wrong order, 0.250001
instead of 0.25, SiLU without the low part of ln 2, and 1.442694 instead of 1.442695.

## Compacted code

`rows-in-lanes-shifted-compacted` is the winner with `{Compacted}` wherever the assembler allows it (18.3 to 13.1 KB of code): 1.542 ms against 1.562
at 1,024 tokens, ranges overlap. Compacting the shipped kernel changed nothing (1.640 against 1.636).

## In the model

Measured together with the new `hc_up_mix` kernels: +0.9 % on a 2,048-token prompt, see `studio/hc_up_mix_batch16/README.md`.
