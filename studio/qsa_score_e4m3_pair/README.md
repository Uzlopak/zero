# qsa_score_e4m3_pair

**Shipped 2026-12-27** (`wide-setup-shift-decode`); the old kernel is `variants/shipped-serial-setup`. zero bench with NVFP4: level (commit 4940b9c9); soaked in the model with the old hashes and tokens. Where the text below says
"not shipped" or compares with "shipped", it speaks of the old kernel.

Scores two query rows against the pooled E4M3 keys. The engine uses it for NVFP4 prompts of 128 tokens or more in place of
`qsa_score_e4m3`. `src/layers/qsa_pair_test.cpp` compares every score bit with that kernel; it takes a kernel folder, so it also
tests a variant: put its `.bin` there beside `qsa_score_e4m3.bin` and `qsa_select.bin`.

## A review of the block loop (2026-12-27): interleaved sums and load-ahead, shipped

The review assumed 8 heads and 32 FLOPs a byte; there are 4 heads, 128 `mul`/`mad` a block, so 16. Its load-ahead into
`r64`-`r67` would overwrite live keys and a running sum. Renaming registers does not shorten a chain of additions, only
interleaving several does. Three of its points are built, each with the same order of additions, and the last two together:

- `direct-results`: the last `mad` of a sum writes its result register, and the eight `add ... 0.0` are gone. Only a -0 could
  differ.
- `interleaved-chains`: the same, and seven sums run beside each other, each in its own result register, so a `mad` is six or
  seven instructions after the one it waits for, not one or two.
- `load-ahead`: the next block loads into `r103`-`r106` after their last read and is copied to `r64`-`r67` at the loop start.
  The `sync.allwr` before the jump back stays.
- `interleaved-load-ahead`: both. This is the shipped kernel now; the one before is `variants/shipped-serial-sums`.

Three rounds of 30 runs, times faster than the kernel before:

| Rows, first position | direct-results | interleaved-chains | load-ahead | interleaved-load-ahead |
|---|---|---|---|---|
| 8, 4096 | 1.01-1.02 | 1.03-1.04 | 1.18-1.19 | 1.24-1.25 |
| 128, 2048 | 1.01 | 1.01-1.02 | 1.00-1.01 | 1.02 |
| 1,024, 2048 | 1.02 | 1.03 | 1.01-1.02 | 1.04-1.05 |
| 1,024, 4096 | 1.02 | 1.02-1.03 | 1.01 | 1.04 |
| 1,024, 16384 | 1.02 | 1.02-1.03 | 1.01-1.03 | 1.03-1.04 |

All four: the same bits in `qsa_pair_test` (four runs each) and in the six studio cases; `check_ze_waits`, the pointer and the
carry check pass. The winner alone also matched the CPU reference with its buffers across a 4 GiB boundary.

Shipped after the full `ctest` (544 of 544) and a soak in the model with an NVFP4 cache (`.claude/skills/tune-kernel/repeat.cpp`):
80 rounds each of 128, 1,144 and 2,048 tokens, every one with the logits of the kernel before. No `zero bench` run.

## The word moves of the query and key setup in one `mov` each (2026-12-27): shipped

Before the loop over blocks, the compiled kernel moved 16-bit words through `r106`:

- 64 registers kept their odd words, with two 8-lane `mov`s each. Now one `mov` in place. The upper half of those registers, which
  nothing reads, keeps its old words instead of what `r106` held.
- 32 registers got their even words and then their odd words, with three `mov`s each. Now one
  `(W) mov (16|M0) r<1>:uw r<1;8,2>:uw` in place (`studio/_opcodes`, "Even then odd words").

128 instructions fewer of about 1,100 lines, run once a thread. The one before is `variants/shipped-scratch-word-moves`.

Same bits in `qsa_pair_test` (five kinds of data, 1-129 rows) and in the six studio cases. Three rounds of 30 runs, shipped before
against shipped now; every one of the 15 was faster:

| Rows, first position | Faster by |
|---|---|
| 8, 4096 | 1.014x |
| 128, 2048 | 1.006-1.019x |
| 1,024, 2048 | 1.003-1.007x |
| 1,024, 4096 | 1.004-1.005x |
| 1,024, 16384 | 1.001-1.003x |

Not soaked in the model; no `zero bench` run.

## Setup and decode rewritten by hand (2026-12-27): `wide-setup-shift-decode`, not shipped yet

- The 32 query gathers go eight at a time, with the step loads and the first key block ahead of them.
- The query is packed to BF16 by `(W) mov (16|M0) :uw <- r.1<2;1,0>:uw` (E4M3 queries have zero low halves).
- The keys are decoded by shifts, one NaN test covers a block, the eight head sums are reduced transposed, the store offsets are
  kept and advanced.
- Same additions in the same order. Same `.ze_info`, arguments and grid: shipping means copying its `.asm`.

40 runs, times faster than the shipped kernel (both in one run):

| Rows, first position | Faster by | ms shipped, new |
|---|---|---|
| 8, 2051 | 1.69 (1.66-1.72) | 0.055, 0.033 |
| 8, 4096 | 1.64 (1.61-1.67) | 0.084, 0.051 |
| 128, 2048 | 1.52 (1.50-1.56) | 0.085, 0.056 |
| 1,024, 2048 | 1.55 (1.47-1.57) | 0.561, 0.357 |
| 1,024, 4096 | 1.47 (1.44-1.49) | |
| 1,024, 16384 | 1.42 (1.41-1.45) | |

The small test cases (`tests/`, 5 rounds of 10 runs) are 1.56-1.90x. Proof: exact and `same` in `tests/` and `bench/`,
`qsa_pair_test` with the shipped single kernel and with `load-ahead-shift-decode` as the oracle, the nine test and bench cases
with the buffers across a 4 GiB boundary, `check_ze_waits`, pointer, carry and `pair_jumps.py --jmpi`; send tokens read by hand.
Not soaked in the model; no `zero bench` run.

A copy without the two score stores is 1.15-1.29x faster than this variant from 128 rows on (1,024 rows at 2048: 0.355 to
0.276 ms), so the stores cost 13-22 % there. `stores-l1-uncached`, `-writethrough` and `-streaming` (cache settings 2, 4 and 6 of bits 17-19):
same bits, no difference at any shape.

## One store for four blocks: `four-block-stores`, built on `wide-setup-shift-decode`, lost

A thread takes four consecutive blocks at a time and stores each row's four scores with one predicated SIMD8 `store.d32` (the
chunk step is active groups x 64 blocks). Exact and `same` in the four edge tests and the test case (three times) and at one row
with 1 to 128 visible blocks; static checks pass. The first build was wrong: `r5.6<0;1,0>:uw` is word 6, not dword 6 (`r5.12`).
40 runs, times faster than shipped, `four-block-stores` against `wide-setup-shift-decode`: m8 p2051 1.56 against 1.66, m8 p4096
1.51 against 1.62, m128 p2048 1.50 against 1.53, m1024 p2048 1.48 against 1.49, m1024 p4096 1.41 against 1.47, m1024 p16384
1.38 against 1.43, `edges-long` 1.55 against 1.87. So 2-9 % slower (17 % in `edges-long`), though exact, across 4 GiB too.

## Follow-up after review (2026-12-27): four ideas, none ships

40 runs (30 for the edge tests), against `wide-setup-shift-decode` in the same run. All exact and `same`, run alone first,
`qsa_pair_test` passes, the 4 GiB boundary passes on 11 cases. The winner stays `wide-setup-shift-decode`.

- `late-store-waits` (the loop no longer waits for the stores' sources at its end, but before the next stores): 0.96-1.00x.
  That wait is not what the stores cost.
- `interleaved-row-chains` (row A's and row B's eight head chains of a column side by side, same additions in the same
  order): 0.96-0.99x at 1024 rows, level elsewhere (0.99-1.01x).
- `consecutive-block-stores` (`four-block-stores` with far less bookkeeping a block: predicated SIMD8 instructions instead
  of about twenty `{A@1}` scalar ones): better than `four-block-stores`, still 0.93-0.99x on the long cases; `edges-short`
  1.16x, `edges-one-row` 1.10x, `edges-select` 1.00x.
- `transposed-chunk-stores` (the same, but a full chunk goes out by one `store.d32x4t`, the lane store only for the chunk
  the visible count cuts): 0.93-0.99x on the long cases; `edges-short` 1.39x, `edges-one-row` 1.36x, `edges-select` 1.02x.
  `x8t` was not built.

The short cases' gain is probably from chunks, not from the send: fewer threads get a block, and one without a block leaves
before the query gathers (read from the code, not measured). It does not explain why the transposed send adds to it there.
A prompt is past these lengths after its first few hundred tokens (m8 p2051 already loses 4-6 %).
