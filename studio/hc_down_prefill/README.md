# hc_down_prefill

The kernel in `shaders/` since 2026-12-26 was studied in `../hc_down_prefill_xmx/README.md`. The one before it, with its cases, reference and
variants, is in `../_archive/hc_down_prefill_old/`.

`check.cpp`: bits and time of a new kernel against an older one (usage at its top; `one` for two kernels with the same grid).

## `gate-row-groups` (2026-12-29, not shipped)

A group a gate row, as in `hc_down_decode` and `hc_down_verify`: 20 groups a block of eight tokens for 17. Same bits (112 runs), but
slower at some counts: 260 rows 1.03x at 8 tokens, about level at 16-32, 0.93-0.96x at 40, 0.96-1.02x at 64-120. The likely reason:
this kernel has 256 registers and at most 32 groups run at once, and its time goes up in steps of 32 groups, so more groups a block
start another step sooner. Gate rows folded into the rank groups are not tried.

Timed again on top of `no-findings` (`variants/gate-row-groups-no-findings`, same bits), every block count from 8 to 120 tokens,
two runs of 100, beside one run of the old pair. Median of the three at 260 rows: 1.03x at 8 tokens; 0.99-1.01x at 16, 24, 32, 48,
64, 80, 96 and 112; 0.95-0.97x at 40, 56, 72, 88, 104 and 120, the odd block counts from five on. The 256-row runs, where both send
the same groups, stayed at 0.98-1.03x. At each of those odd counts 20 groups a block need more rounds of 32 groups than 17 do, but
so do 10, 12 and 14 blocks (80, 96, 112 tokens), which are about level, so the rounds explain only part.

## `no-findings` (2026-12-29, shipped)

The bank renames and the level by level unpack of `hc_down_verify`. Same bits (112 runs: 8 to 120 tokens, 256 and 260 rows, y and
tiled). 260 rows: 1.02x at 8 tokens, 1.00x at 16-32, 1.01-1.02x at 40-120. 256 rows: 1.00-1.02x.

Left as reports: the w lines both threads load (as in `hc_down_verify`), 14 copies into dpas operands, and a set-up chain run once a
thread. `passes` does not apply: under 128 tokens the input stays far below the L2.

`variants/no-findings-weights-l1uc` (built, not shipped): the weight loads uncached in L1, as `hc_down_decode` has them. Same bits,
0.97-1.02x from memory in one run, mostly below 1.00x at 256 rows. Not timed with the weights in cache.
