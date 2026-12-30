# dflash2_bf16_prefill

The DFlash 2 drafter's widest projection (`src/dflash2/ze_pass.cpp`, ingest: more than 8 rows into 2048 or more outputs).
It was `four-rows-weights-streaming-converted` of `dflash2_bf16`; its history is in `studio/dflash2_bf16/README.md`. The
cases here are `dflash2_bf16`'s with this kernel and its group of 64.

## `no-bank-collisions` (2026-12-30, shipped)

`asm-check` listed 48 bank collisions in the loop (a sum or an activation in the converted weight's bank group). Each quarter
of a round now converts the weights into those of `r224`-`r255` that miss both. Registers only: `asm-check --renamed` 0 differ,
and all 10 `tests/` give the reference's bits. Plain list, 25 rounds (unchanged copy 0.996-0.999x):

| case | shipped ms | speed |
|---|---:|---:|
| block q (8, 2048, 2048) | 0.040 | 1.06x |
| fc 16 | 0.623 | 1.00x |
| fc 32 | 0.728 | 1.01x |
| fc 64 | 1.277 | 1.01x |

## `whole-lines` (2026-12-30, shipped): the `lines` finding

The same change as in `studio/dflash2_bf16`: each of the four threads stores the 16 columns of tokens `s` and `s + 4`,
after the threads swap their four columns through local memory (512 B) behind one barrier. Same bytes in all ten test
cases. Level at all four bench shapes (0.984-1.015x against the kernel before, five rounds).

## `two-blocks` (2026-12-30, shipped): the `slots` report

With 4 threads a group `whole-lines` raised `slots`. The shipped kernel is `probes/two-blocks`: a group of 128, 8 threads,
two blocks of 16 columns, with the same exact bits and as fast (0.995-1.007x of the kernel before, all four bench shapes).
The host dispatches `n / 32` groups across, so a column count must be a multiple of 32, as every released size is. The
cases list every older variant with its grid of `n / 16` groups.
