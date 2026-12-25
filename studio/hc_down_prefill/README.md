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
`hc_up_mix_gdn` reads them. It costs this kernel nothing from 64 tokens up and 1-3 us at 32: see `studio/hc_up_mix_gdn/README.md`.
The studio cases run `tiled` = 0; `src/layers/hc_tiled_test.cpp` checks that both orders hold the same bits.

## Compacted code ships (2026-12-24)

The kernel in `shaders/` is now the compacted one. The one before is the variant `uncompacted`. Same bits; worth about 0.15 % of a prompt by estimate.

## `dpasw`: about twice as fast, but other rounding (2026-12-25)

`dpasw-partial-sums` is in `shaders/` as `hc_down_prefill_long`, a byte copy apart from the name. `src/runner/hc_prefill.hpp` uses it from 128 tokens on and keeps
`hc_down_prefill` below. The recording for any length holds both, and the live token count starts one. Not yet measured in the model: KL, `zero bench`, soak.
Because of the other rounding, prompts of 128 tokens and more no longer give the bits of generating with an NVFP4 cache.

These versions do the products in the matrix unit. 32 threads (256 registers, 64 KiB of local memory) take 32 tokens and all 260 rows, so each token is
read from RAM once and then shared through local memory. Shipped, 33 row groups each read all tokens. Its grid is
`{1, (m + 31) / 32, 1}` with groups of 256.

| tokens | shipped | `dpasw` | `-loads-in-quarters` | `-quarters-staggered` | `-quarters-staggered-past-l1` |
|---:|---:|---:|---:|---:|---:|
| 8 | 0.060 | 0.204 | 0.140 | 0.143 | not timed |
| 32 | 0.102 | 0.277 | 0.209 | 0.210 | not timed |
| 64 | 0.140 | 0.267 | 0.199 | 0.197 | not timed |
| 128 | 0.226-0.240 | 0.294 | 0.212-0.214 | **0.197-0.198** | 0.208-0.212 |
| 256 | 0.404-0.418 | 0.364 | 0.273-0.276 | 0.254-0.258 | **0.241-0.245** |
| 1,024 | 1.46-1.52 | 0.938 | **0.665-0.670** | 0.699-0.706 | 0.670-0.694 |

Medians in ms. Ranges: 2-13 processes each. Another program used the GPU for part of that time; runs with p90 above 1.25 x p10 are left out, and so is
one of 2.07 ms. The others are one process of 15 rounds. Below about 128 tokens the shipped kernel stays faster.

- `dpasw`: each thread asks for its next 1 KB at once.
- `dpasw-loads-in-quarters`: the same 1 KB as four loads, spread over the arithmetic. The largest single gain.
- `dpasw-quarters-ahead`: asks a whole chunk earlier. No faster than the quarters.
- `dpasw-quarters-staggered`: as before, and thread pairs take turns. 9-11 % better than `-ahead` at 128 and 256 tokens.
- `-past-l1`: the RAM loads skip L1 (cache setting 2), as the data goes to local memory anyway. Helps from 256 tokens, costs 5 % at 128.
- `dpasw-spread-prefetch`, `dpasw-prefetch-three-ahead`: loads without a destination register. They read nothing on this GPU, see `docs/arc140t.md`.

### What limits it at 1,024 tokens

- Copies of `quarters-ahead`: loads alone 0.53-0.57 ms, activations cached 0.41, weights cached 0.58-0.64, both cached 0.45.
- Clock counts inside the kernel (gate rows cut out): 27-31 % of a thread's time is waiting for activations in local memory, 23-27 % the matrix steps, 13-14 %
  fence and barrier, 30-32 % the rest. Direct waits for RAM are under 1 %. With activations and weights cached, the local-memory wait falls from 173,000 to
  21,000 clocks: the RAM loads hold up the local-memory loads behind them.
- Weights as one contiguous block instead of eight rows: slower at 1,024 tokens (0.76-0.78 ms), 15 % faster at 64. Not worth a new weight order.
- Weights past L1 or streamed: no difference.

### Rounding

All `dpasw` versions give the same bits as each other (8 to 1,024 tokens, up to 20 runs each). They differ from the shipped kernel, because the matrix unit takes FP16
activations scaled per token and adds in another order. `compare/exact.cpp` compares with the exact result in double, rms relative to the typical value:

| | shipped | `dpasw` |
|---|---:|---:|
| rank rows | 1.2-1.4e-07 | 2.9-3.9e-07 |
| gate rows | 1.0-1.35e-07 | 1.1-1.7e-07 |

The rank rows are worse because 256 FP32 additions follow one another. `dpasw-partial-sums` fixes most of that.

**`dpasw-partial-sums`** is `-quarters-staggered-past-l1`, but starts a new sum every four chunks (32 blocks). The total so far waits in the group's own part of `y`,
which gets its real values only behind the last barrier. Rank rows: 1.47-1.61e-07 (worst value 1.1-1.7e-06 at 8, 40 and 256 tokens, shipped 0.7-1.1e-06). What is left comes
from the additions inside a block and from SiLU; starting anew every two chunks would gain little by calculation.

- Same time as before the change at 256 tokens (0.243-0.245 ms), 2-3 % slower at 64 and 128, 1-4 % at 1,024 (0.675-0.736 against 0.668-0.699, two speeds).
- The area must start on a cache line. Unaligned, three of four runs at 1,024 tokens took 0.73-0.74.
- A group whose token count is no multiple of 8 skips the partial sums (the area could reach past the end) and keeps 3.3e-07.
- With `tiled` = 1 the rank rows of `y` now hold partial sums, where the short kernel leaves them alone. Nothing reads them there.
- With an odd token count the two threads of a pair used to jump differently; the second one now repeats its partner's token.
- `compare/exact.cpp` refuses to run the short kernel with other than multiples of 8 tokens: one token hangs the GPU.

Until 2026-12-25 all `dpasw` versions rounded the number of tiles down, so tokens past the last multiple of 8 were wrong. Fixed in all of them; `dpasw-partial-sums` was
checked at 1, 3, 7, 8, 12, 31, 36, 40, 100, 256, 1,001, 1,016 and 1,024 tokens, 30 runs each.
The studio prints `WRONG 4.6e-03` at 1,024 tokens: its inputs give sums up to 60,000 that partly cancel, and the error is divided by max(1, |value|). By that measure the shipped
kernel is 3.4e-03 off the exact result.
