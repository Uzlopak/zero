# qsa_score_e4m3

Scores one query row a token against the pooled E4M3 keys. The engine uses it in decode, in the MTP check and in prompt pieces
under 128 tokens (`qsa_score_e4m3_pair` takes NVFP4 prompts from 128 tokens). Grid `{min(64, stride / 128), 1, rows}`
(`src/layers/attn.cpp`, `qwen4_qsa_groups`). `reference/` is the CPU reference. `--boundary` and `qsa_pair_test` work on any
variant; for the latter put its `.bin` in a kernel folder as `qsa_score_e4m3.bin`.

## Follow-up after review (2026-12-27): `per-column-shared-token` is the best, not reviewed

`load-ahead-shift-decode` (reviewed: ship) waits for all 16 query gathers before the first block. This variant issues them
column by column, waits for column 0 before the loop and for columns 1-3 on their first `mul`. Columns 11 and 15 share `$14`;
`$2` stays the key load's and `$3` the store's. 40 runs (30 for the two tests), times faster than shipped, one run:

| Case (groups) | load-ahead | per-column-shared-token |
|---|---|---|
| edges | 1.27 (1.24-1.32) | 1.32 (1.28-1.35) |
| one-group | 1.21 (1.18-1.24) | 1.27 (1.25-1.29) |
| m1 p2051 (64) | 1.26 (1.20-1.29) | 1.28 (1.23-1.34) |
| m1 p4096 (64) | 1.13 (1.09-1.17) | 1.19 (1.15-1.23) |
| m1 p8192 (64) | 1.13 (1.09-1.18) | 1.18 (1.14-1.21) |
| m1 p16384 (64) | 1.11 (1.07-1.13) | 1.12 (1.08-1.14) |
| m1 p32767 (64) | 1.06 (1.03-1.09) | 1.06 (1.03-1.09) |
| m2 p4096 (16) | 1.11 (1.08-1.14) | 1.17 (1.14-1.20) |
| m8 p2051 (8) | 1.10 (1.06-1.13) | 1.11 (1.07-1.16) |
| m8 p4096 (8) | 1.16 (1.14-1.19) | 1.18 (1.14-1.21) |
| m8 p4096 (64) | 1.09 (1.06-1.11) | 1.17 (1.13-1.19) |
| m8 p16384 (64) | 1.17 (1.15-1.21) | 1.20 (1.18-1.25) |
| m64 p4096 (64) | 1.05 (1.05-1.06) | 1.15 (1.14-1.15) |

Proof: run alone first, then three rounds of `edges` and `one-group` exact and `same`, `qsa_pair_test` and `qsa_fp8_test`
pass, the 4 GiB boundary passes on all 13 cases, the static checks pass. Same `.ze_info`, arguments and grid.

Lost: `per-column-query-waits` (heads 2 and 3 of column 3 gathered by one 16-lane `send`; 1.02 at m1 p2051 against 1.26, 1.11
in `edges` against 1.27). `merged-gather-all-waited` is the probe that shows the merged gather is the cause: with every gather
waited for before the loop it is as slow (0.98, 1.09).

## Hand-written block loop (2026-12-27): `load-ahead-shift-decode`, reviewed: ship

- The next key block is loaded ahead.
- The E4M3 bytes are decoded by shifts: `shl` 24/16/8, `asr` 4, mask `0x87F00000`, times 2^120.
- One NaN test covers a block, the head chains of a column stay in `acc0`-`acc3`, the lane sums are reduced transposed, and the
  score is one predicated scalar store.
- Same additions in the same order. Same `.ze_info`, arguments and grid: shipping means copying its `.asm`.

40 runs, times faster than the shipped kernel (both variants in one run, after the GPU resets of that morning). Rows are `m`,
positions `p`:

| Case | load-ahead | two-ahead |
|---|---|---|
| edges | 1.28 (1.25-1.30) | 1.45 (1.41-1.49) |
| one-group | 1.19 (1.15-1.24) | 0.97 (0.96-1.00) |
| m1 p2051 | 1.24 (1.20-1.27) | 1.74 (1.68-1.79) |
| m1 p4096 | 1.12 (1.08-1.15) | 1.12 |
| m1 p8192 | 1.15 (1.12-1.19) | 1.05 (1.01-1.08) |
| m1 p16384 | 1.08 (1.04-1.12) | 1.06 |
| m1 p32767 | 1.06 (1.04-1.09) | 1.07 |
| m8 p4096 | 1.11 (1.08-1.12) | 1.08 (1.06-1.10) |
| m8 p16384 | 1.17 (1.15-1.19) | 1.12 |
| m64 p4096 | 1.05 (1.04-1.06) | 1.04 |

Proof for both: exact against the CPU reference and `same` in every case, `qsa_pair_test` and `qsa_fp8_test` pass,
`check_ze_waits`, pointer, carry and `pair_jumps.py --jmpi` pass. `load-ahead` also ran with its buffers across a 4 GiB boundary
(edges, one-group, m1 p2051, m1 p16384, m8 p4096). Not soaked in the model; no `zero bench` run.

### Lost

- `two-ahead-shift-decode` (loop unrolled twice, two key buffers): better only in `edges` and at m1 p2051, worse with one group
  and at m1 p8192. Why m1 p2051 gains 1.7x is not known: probes ruled out the second prologue load, the exit path, the token
  wait and the load address.
- `row-capped-groups` (`load-ahead` that lets only 128 / rows groups work): same bits, slower (edges 0.83, m1 p2051 0.76, m8
  p4096 0.82, m8 p16384 0.97). The idle groups are still dispatched.

At long positions the key loads set the pace (a copy showed about 73 % stall there); at 8 rows the arithmetic still matters
(1.40x without it).

## The host's group count (2026-12-27): the larger lever, a change in `src/`, not made

`load-ahead-shift-decode` with other group counts, stride 8192, median ms of 20 runs, all exact. The engine sends 64.

| m, p | 64 | 32 | 16 | 8 | 4 | 2 | best over 64 |
|---|---|---|---|---|---|---|---|
| 1, 2051 | .011 | .008 | .009 | .009 | .011 | | 1.4x |
| 1, 4096 | .009 | .009 | .011 | .011 | .015 | | 1.0x |
| 1, 8192 | .012 | .013 | .014 | .016 | .024 | | 1.0x |
| 1, 16384 | .019 | .020 | .021 | .026 | .042 | | 1.0x |
| 1, 32760 | .033 | .034 | .034 | .043 | .076 | | 1.0x |
| 2, 4096 | .011 | .011 | .010 | .012 | .015 | .024 | 1.1x |
| 4, 4096 | .014 | .013 | .012 | .012 | .016 | .025 | 1.2x |
| 8, 2051 | .019 | .015 | .013 | .012 | .012 | .017 | 1.6x |
| 8, 4096 | .021 | .017 | .016 | .015 | .017 | .026 | 1.4x |
| 8, 16384 | .041 | .037 | .035 | .032 | .045 | .079 | 1.3x |
| 8, 32760 | .066 | .064 | .062 | .053 | .082 | .151 | 1.25x |
| 32, 4096 | .064 | .049 | .036 | .033 | .033 | .033 | 1.9x |
| 64, 4096 | .115 | .102 | .063 | .054 | .053 | .055 | 2.2x |
| 127, 2051 | .150 | .133 | .088 | .066 | .057 | .056 | 2.7x |

Eight groups is best or within 18 % of best from 4 rows on. With one row (decode) 64 is right from position 4096 on, and only
short positions gain from fewer. The rule after review: one row unchanged (64), 2-7 rows 16 groups, 8 rows or more 8, always
`min(that, qwen4_qsa_groups(stride))`; it is also right for the FP32 `qsa_score`. A change of the grid needs no change of the
kernel.
