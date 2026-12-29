# hc_up_mix_gdn

Called `hc_up_mix_pack16` until 2026-12-23; commits and the archive use that name.

Same loop as `hc_up_mix_batch16`. Findings for both, up to the shorter waits, are in `studio/hc_up_mix_batch16/README.md`.
Runs in prompts only, before DeltaNet, for chunks of 32 to 1,024 tokens. One thread computes 8 channels for 32 tokens.

## What limits it (2026-12-23)

At 1,024 tokens, 1.39 ms, with parts removed (the results are then wrong, only the time counts):

| Removed | Time |
|---|---:|
| the activation loads | 1.31 ms |
| the final mix (sigmoid, residual, packing) | 1.15 ms |
| the products | 1.58 ms |

The products are fixed by the bits: about 36,900 float instructions a thread, 1.03 ms on 128 units at 2.3 GHz. The float unit is active 68 % of the
time. Without the products the loads alone fill the time: each fetches 8 values of 8 tokens from 8 cache lines and uses half of every line.

## Activations in tiles of eight tokens (2026-12-23, ships)

`hc_down_prefill` wrote its rank rows a token a row. Before DeltaNet it now writes value 0 of eight tokens, then value 1 of eight tokens, and so on, so that
one block load replaces the eight-line load. The tiles go to `mixed`, which is idle until this kernel has run, so no memory is added. The four gates stay in `low`,
where `hc_pack`, `moe_hc_pack` and `hc_combine` read them.

Same values and planes, bit for bit, at 32, 64, 256, 512 and 1,024 tokens. Ranges of the medians of three runs, us (`compare/chain.cpp`):

| Tokens | `hc_down_prefill` before | now | `hc_up_mix_gdn` before | now | both |
|---:|---:|---:|---:|---:|---:|
| 1,024 | 1,504-1,510 | 1,504-1,509 | 1,420-1,424 | 1,369-1,375 | 1.015-1.016x |
| 512 | 784-789 | 785-789 | 733-737 | 716-723 | 1.011-1.019x |
| 256 | 417-424 | 417-425 | 408 | 398-399 | 1.009-1.013x |
| 64 | 147-148 | 147-149 | 139-140 | 135-136 | 1.002-1.013x |
| 32 | 108-116 | 110-119 | 102-111 | 101-110 | 0.990-0.999x |

In the model (`zero bench`, old and new alternating, 5 repetitions a run) there is no measurable gain. Prompt tokens per second:

| Test | Rounds | Old | New | Difference by round |
|---|---:|---:|---:|---|
| nvfp4, 2,048 | 4 | 642.0 | 655.5 | +0.1, +2.8, +6.5, -0.8 % |
| nvfp4, 1,024 | 4 | 672.4 | 671.2 | -1.2, +0.7, -0.8, +0.7 % |
| f32, 2,048 | 2 | 643.9 | 638.9 | -1.0, -0.6 % |

The kernel times predict about 0.2 %, far below this noise. Generation is unchanged. Greedy, sampled, `--draft`, DFlash 2 and f32 give the same text as before.

`hc_up_mix_batch16` still reads a token a row; it has the same loop and may gain as much. It would also need
`hc_up_mix_batch` changed, which takes a remainder of eight tokens.

## What lost

Timed with the activations a token a row. The seven variants of that order no longer fit the cases. They are in
`studio/_archive/hc_up_mix_pack16/`; each `BROKEN` file names the last commit where it ran.

- `mix-loads-ahead`: fetches the next token's residual while the current one is mixed. 0.99x; other threads already fill the wait.
- `quarter-pairs-looped`: the four unrolled quarters as two passes of two, 25 KB instead of 36. 0.99x at 1,024 tokens, 1.02x at 64.
- `stores-uncached` (2026-12-25): the stores of `x16`/`x16lo` past L1 and L3 (`0x2202B504`). 0.92-0.96x at 1,024 tokens, 1.00x at 256. The same change
  helps `hc_up_mix_batch16` (see its notes).
- `stores-streamed` (`0x220CB504`): 1.00x at 256 and 1,024 tokens.

## Bits

`WRONG` by 7e-03 against the CPU reference is rounding. The kernel writes a half-precision value and, in a second plane, its rounding error. Where the value lies between two
halves, the last bit decides which one is taken, and both planes jump. Their sum is what counts: over 1.6 million values it differs
by at most 1.9e-06, or 6.4e-07 of the size of the four terms it adds up (`compare/planes.cpp`). With large gates, where the sigmoid is 0 or 1, only 32 of 0.8 million differ.

## `banks` (2026-12-29): shipped, `banks` findings of `asm-check --report`

The token tail's parity swap of `hc_up_mix_batch16` (its README). Same bits as the shipped kernel, level on the plain list (0.991-1.004).
The 16 collisions of `r30` with the sums stay for the reason given there.
