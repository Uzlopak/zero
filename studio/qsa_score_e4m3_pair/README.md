# qsa_score_e4m3_pair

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
