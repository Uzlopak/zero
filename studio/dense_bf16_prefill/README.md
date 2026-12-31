# dense_bf16_prefill

y = W x for prompt chunks: W is BF16, x FP32. The engine runs it in slices of 512 tokens by 2,048 values, for the engram key (8,192 rows) and
value (2,048 rows), and in each of the ten attention layers for the index keys (128 rows) and queries (512 rows, sparse only). Decoding does not use
it. By studio times it was about 60 ms of a 1,024-token piece of about 1.7 s, and is now about 26 ms.

## What ships (2026-12-23): `simd8-w64`

8 rows by 4 tokens a thread, SIMD8, 128 registers, groups of 64 rows by 4 tokens, grid `{m / 4, n / 64}`. The bits are those of the old kernel
(`group16x16`), which took 2 rows by 16 tokens a thread. k must be a multiple of 64 (it was 16); below 64 nothing is written.

- **Tile.** Both need 64 registers of sums, but 2 x 16 loads 2.1 bytes per multiply-add and 8 x 4 loads 1.0.
- **BF16 in the `mad`.** No widening, half the weight registers, so a step loads 64 weights a row in one message and the values in two halves.
- **Group.** 64 rows share four tokens while they are cached.
- **Less around the loop.** Pointers move on while the loads are under way. Eight rows leave in one store.

FPU busy went from 36 % to about 58 % (counters of `r8t4-bf32-tight-g64x4`; not read again since).

## Variants

Median ms of one run of 15 rounds, 512 tokens; the last column is the speed against `group16x16`. All give the same bits. Repeated runs move by
2 to 10 %, `key` also with the clock: read differences below that from the interleaved runs named under the table.

| variant | key | value | queries | keys | speed |
|---|---:|---:|---:|---:|---|
| simd8-hoist (`simd8-w64` came after this run) | 6.25 | 1.48 | 0.447 | 0.169 | 2.06 / 2.18 / 2.17 / 2.44 |
| r8t4-bf32-tight-g128x4 (128 rows a group) | 6.18 | 1.65 | 0.494 | 0.181 | 2.08 / 1.95 / 1.96 / 2.28 |
| r8t4-bf32-tight-g64x4 (labelled SIMD16) | 6.43 | 1.54 | 0.450 | 0.167 | 2.00 / 2.10 / 2.15 / 2.47 |
| r8t4-bf32-g64x4 (loads ahead) | 7.00 | 1.68 | 0.450 | 0.153 | 1.84 / 1.92 / 2.15 / 2.70 |
| r8t4-bf32 (groups of 16 by 16, loads ahead) | 8.07 | 2.08 | 0.525 | 0.182 | 1.59 / 1.55 / 1.85 / 2.27 |
| r8t4 (weights widened, 16 values a step) | 10.06 | 2.46 | 0.593 | 0.204 | 1.28 / 1.31 / 1.64 / 2.02 |
| r4t8-bf32 | 7.94 | 2.05 | 0.508 | 0.177 | 1.62 / 1.57 / 1.91 / 2.34 |
| r16t2-bf32-tight-g128x2 | 8.31 | 1.99 | 0.555 | 0.186 | 1.55 / 1.62 / 1.75 / 2.22 |
| r8t8-grf256-tight-g64x8 | 7.80 | 1.83 | 0.504 | 0.162 | 1.65 / 1.76 / 1.93 / 2.55 |
| r16t4-grf256-g128x4 | 7.60 | 1.85 | 0.522 | 0.159 | 1.69 / 1.75 / 1.86 / 2.60 |
| r32t2-grf256-g128x4 | 11.41 | 2.75 | 0.668 | 0.208 | 1.13 / 1.17 / 1.45 / 1.99 |
| r64t1-grf256-g128x4 | 26.25 | 6.60 | 1.635 | 0.429 | 0.49 / 0.49 / 0.59 / 0.96 |
| group16x16 (old) | 12.87 | 3.22 | 0.970 | 0.413 | 1 |

The other folders are the same tiles with other groups or load orders; their times are in `results/`.

- **`simd8-w64` against `simd8-hoist`**, two interleaved runs of 40 rounds: 1.08 on `key`, 1.05 `value`, 1.06 queries, 1.09 keys. Sixteen messages for
  64 values instead of 24. It needs 129 registers as written; two value pointers therefore live in `r2` and `r4`, whose contents wait in `r3`.
  Groups of 128 rows (`simd8-w64-g128x4`): 1.04 / 1.00 / 0.99 / 0.95. Interleaving the tokens here too (`simd8-w64-inter`): 0.995 to 1.005 of
  `simd8-w64`, so the `F@7` marks are not stalls: sixteen instructions already lie between two uses of a sum.
- **256 registers lose.** They halve the threads, and waiting rises from 26 % to 38 % and more. More rows do not help either: rows times tokens is
  capped by the sums, so 64 rows leave one token, each weight is used once, and 65 loads a step compete for 16 message ids.
- **Review of `r8t4-bf32-tight-g64x4`.** Moving the pointers on right after the loads: `key` 6.49-6.52 to 6.29-6.31 ms, the rest level (two
  interleaved runs of 25 rounds). Interleaving the tokens (`simd8-inter`) and more scratch registers in the reduction (`simd8-scratch`): no difference.
  Its endless loop for k below 32 was real. (Both reviews call `d32x16t` a 32-byte load; it is 64.) An early exit for idle threads was not built: the engine sends whole groups only.

## In the engine

The `zero bench` numbers are from `simd8-hoist`; `simd8-w64` was not benched. The answers were compared with `simd8-w64`, which also runs the last 8 tokens.

`zero bench`, pp2048, old and new alternating, 6 samples a run: NVFP4 medians 620.5 to 627.3 tok/s (+1.1 %, four runs each), FP32 634.5 to 630.7
(-0.6 %, two runs each). Single runs spread by 4 to 5 %, so the expected 1 to 2 % is not proven. Generation is unchanged.

Old and new gave the same answers for a 2,675-token prompt and 160 tokens: greedy with saved state, sampled, MTP and DFlash 2 with NVFP4; greedy with
saved state and MTP with FP32. Not run: `zero serve` and image input.

## The other BF16 projections

All compute y = W x, in two summation orders that agree only to rounding. Median ms at 2,048 values, two runs of 60 rounds:

| rows | `ple_bf16_batch`, 8 tokens | this kernel, 8 tokens | `dense_bf16_decode`, 1 token | `dense_bf16_verify`, 1 token |
|---:|---|---|---|---|
| 8,192 | 0.743-0.744 | 0.479-0.480 | 0.473-0.474 | 0.471-0.475 |
| 2,048 | 0.192-0.193 | 0.125-0.126 | 0.119-0.120 | 0.119-0.120 |
| 512 | 0.112-0.116 | 0.074 | 0.054 | 0.060-0.061 |
| 128 | 0.091 | 0.051 | 0.021 | 0.034 |

- Sixteen partials: this kernel and `ple_bf16_batch`, which the engine ran only for the last 8 tokens of a piece. Same bits, so this one took over
  and the other is in `studio/_archive/`.
- Eight partials: `dense_bf16_decode` (decoding) and `dense_bf16_verify` (MTP verify). Same bits for a token, but `_m` is slower for one token on the index matrices.

## `partials-crossed` (2026-12-29): shipped, the `banks` findings of `asm-check --report`

A `mad` whose sum, weights and values all lie in odd or all in even registers reads them slower: 104 did. Each row's two partial sums have traded
places (k 0-7 of a step now in the even register), and the adds of the reduction name them in the other order, so that k 0-7 still comes first.
Three of one parity 104 to 0, collisions 48 to 46, clocks lost 81 to 26 a pass. `--renamed`: no difference. Same bits, 1.000-1.003x at the four
engine shapes: arithmetic does not set the pace of this kernel.

## `bank-free` (2026-12-31): shipped, 1.030-1.042x

`partials-crossed` left 46 bank collisions, 26 clocks a pass. Renaming the registers removes all of them: weights of rows 0-3 in r32-r47 and of
rows 4-7 in r64-r79, values of token t in r48 + 4 t, sums in r16-r31 and r80-r127, each `mad`'s sum in another bank than its two sources and the
three not all of one parity. `--renamed`: no difference; exact and `same` on the three tests, and across a 4 GiB boundary.

| `--plain 16`, 40 rounds | index keys | index queries | engram value | engram key |
| --- | --- | --- | --- | --- |
| `bank-free` | 1.032 | 1.030 | 1.042 | 1.041 |
| the shipped kernel again (control) | 1.000 | 1.005 | 1.006 | 0.999 |

So arithmetic does set part of this kernel's pace, which `partials-crossed`, level, had not shown.

## `pointers-between-sums` (2026-12-31): 0.987-0.992x, not shipped

The `stall` report said the loop waited 192 clocks a turn and that the address updates could fill them. Moving the updates between the first sums
(0 differ, waits clean) was 0.987-0.992x at the engram shapes in six runs, the control 0.999-1.003x. The updates ran while the weights were still
on their way, so they cost nothing where they stood. `asm-check` no longer counts work between a global load and the wait for its data.

## `cached-loads` (2026-12-31): level, shipped

`.ca.ca` written on all 20 loads instead of the default setting: 0.999-1.002x, same bits. It clears the `cache` report.

## What `asm-check` still reports (2026-12-31)

`shared` 8 (below), `edges` 4 (the predicates that stop the loads ahead at the last step) and one `stall` of 406 clocks in the final reductions,
once a thread against about 20,000 clocks of work: not tried.

## The `shared` findings of `asm-check --report` (2026-12-29): no gain to take

The eight threads of four tokens load the same value lines in every step. `probes/values-still/` (wrong output) keeps every message and lets
the value addresses stand still, so that all steps after the first hit L1: an upper bound for splitting or loading those lines ahead. Against
the shipped kernel, plain list, 30 rounds: index keys 1.035 (0.98-1.09), index queries 1.015, engram value 1.024, engram key 1.004. Level, so
nothing was built.
