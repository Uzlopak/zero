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

## Unpacking waits (2026-12-23)

Each of the 128 conversions of weights to floats waited for the instruction before it (`{A@1}`), although it needs only the byte copy made 1 to 3 integer
instructions earlier. It now waits for that copy alone (`I@3`, `I@2`, `I@1`). The old waits are the variant `unpack-full-waits`. Medians in a loop, us:

| tokens | `unpack-full-waits` | shipped | `unpack-two-rows` |
|---|---|---|---|
| 8 | 63-67 | 61-66 | 62-67 |
| 32 | 106-107 | 104-105 | 104-105 |
| 256 | 418-424 | 415-422 | 413-421 |
| 1,024 | 1,527-1,533 | 1,516-1,523 | 1,515-1,521 |

About 0.7 % at 1,024 tokens, in every run. Same bits at 12 token counts from 8 to 1,024, 20 runs each. `A@4` in place of `I@3` gave wrong
results: `A@n` counts back in each unit separately, so it skipped the copy it had to wait for.

The kernel also returns at once for 0 tokens and for groups past the last token. Before, such a group looped 4 billion times or read
past the buffers. The engine never sends one. `hc_tiled_test` covers it.

## What lost

- `unpack-two-rows`: copies the bytes of two registers before converting them. No faster than one.
- `reduce-in-acc`: the sum over the 16 parts in `acc` registers instead of `r96`-`r99`. No difference.
- Eight sums over the parts instead of four, added at the end: not built, it changes the order of the additions and so the bits. The four are
  two tokens times two streams; more would need twice the local memory.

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

## Two output orders (2026-12-23)

With `tiled` = 1 the 256 rank rows go to `tiles` in tiles of eight tokens, and only the gates go to `y`. The engine does this before DeltaNet, where
`hc_up_mix_pack16` reads them. It costs this kernel nothing from 64 tokens up and 1-3 us at 32: see `studio/hc_up_mix_pack16/README.md`.
The studio cases run `tiled` = 0; `src/layers/hc_tiled_test.cpp` checks that both orders hold the same bits.
