# q16_pack

Packs the activations of a prompt chunk or MTP verify pass as INT16 for the matrix engine: 2048 channels, or 512 with SiLU for the
shared expert.

## Whole cache lines (2026-12-23): ships `rows2-staged`

The old kernel (`rows1`) stored 32 bytes a thread, half a cache line, so the line was first read from memory: 12.5 MB read for 8.4 MB of
input at 1024 tokens. Two token rows a thread fill the line (`lines`, eight rows: 8.8 MB read). All variants give the same bits. Speed against `rows1`,
two runs:

| variant | 1024 x 2048 | 1024 x 512 SiLU | 8 x 2048 (verify) | 8 x 512 SiLU (verify) | 1 x 2048 | 1 x 512 SiLU |
|---|---|---|---|---|---|---|
| rows1 | 0.233 ms | 0.090 ms | 6-7 us | 6 us | 5 us | 6 us |
| rows2-staged | 1.26 | 1.14-1.15 | 0.97 | 0.91 | 0.93 | 0.91-0.93 |
| rows2 | 1.26 | 1.14 | 0.98-1.02 | 0.81-0.83 | 0.88-0.89 | 0.84-0.85 |
| rows4 | 1.25 | 1.13 | 0.72 | 0.52 | 0.59-0.60 | 0.54-0.55 |
| lines (8 rows) | 1.26 | 1.14-1.15 | 0.47 | 0.34-0.35 | 0.37-0.38 | 0.36 |
| grf256 | 1.05-1.06 | 1.02 | 0.97-1.00 | 1.00 | 1.00 | 1.00-1.02 |
| pair | 1.00 | 0.99 | 0.87-0.90 | 0.72 | 0.74-0.75 | 0.71 |

More rows a thread leave too few threads busy on one tile. `rows2-staged` runs both rows through each stage together, which halves the
loss of `rows2` on one SiLU tile. `WRONG` in these cases is the CPU reference; `same` is the bits against the shipped kernel.

`zero bench` with both packers changed (this one and `f16_pack_tiled`), old and new alternating, four runs each: pp2048 609.2 to 611.7 tok/s (+0.4 %;
old 608.4-610.2, new 609.8-613.6), tg64 23.93 to 23.90. MTP, two runs each: 70.0 to 70.1 ms a round on bench-code, 59.8 to 59.6
on bench-prose, same tokens.

## Block loads and a short executed path (2026-12-27): not shipped yet

All variants below give the shipped bits (`same`); `WRONG` is again the CPU reference.

What sets the pace:

- At 1024 rows, memory: 12.85 MB in 0.186 ms is 69 GB/s. No variant moves it.
- In small passes, the thread itself. An empty dispatch (m = 0) takes 3.4-3.5 us shipped, 1.8 us with `short`.
- The code a thread has to pass matters there. Probe `probes/nops-before-end`: about 65 more `nop`s before the end label of
  `block-loads-rows1-inline`, which a thread without a token jumps over, took the empty pass from 1.89x to 1.44x and one row from 1.27x to
  1.00x. The same number of `nop`s behind the last instruction changed nothing.

Variants:

- `block-loads`: each row is one `d32x32t` block load (lane l of register i holds channel 8i + l), the high and low bytes go to the payload
  by byte regions, a shift replaces the float division for power-of-two block counts (the others take it out of line), no local ids,
  arguments by one send.
- `block-loads-inline`: the arguments come as inline data, so there is no send and no relocation. Faster only on an empty pass (1.46x
  against 1.19x).
- `short`: `block-loads-inline` with the SiLU part and the generic division behind the end, a row past the last one loading row a again
  instead of being zeroed in registers, and `{Compacted}` where it fits. Same grid, group and arguments as shipped. 282 instructions
  shipped, 182 here; 16,856 bytes shipped, 6,472 here. Which of these changes gives the gain over `block-loads-inline` was not separated.
- `short-rows1`, `block-loads-rows1`, `block-loads-rows1-inline`: one row a thread, grid `ceil(rows * blocks / 16)`, for m <= 8 only
  (0.80-0.88x at 1024 rows: half a cache line a store).
- `block-loads-cache2`, `-cache6`: cache settings on the tile stores, no difference.

Speed against the shipped `rows2-staged` (records labelled `q16-short` in `results/`, and earlier runs the same day):

| rows x channels | shipped | `short` | `short-rows1` | `rows1` |
|---|---|---|---|---|
| 1 x 2048 (decode) | 5.7-5.8 us | 1.26-1.29 | 1.25 | 1.08 |
| 1 x 512 SiLU (decode) | 6.4-7.4 us | 1.21-1.24 | 1.38 | 1.09-1.11 |
| 8 x 2048 (verify) | 6.8-6.9 us | 1.19-1.22 | 1.12 | 1.03-1.05 |
| 8 x 512 SiLU (verify) | 6.3 us | 1.17-1.19 | 1.32 | 1.09-1.11 |
| 64 x 2048 | 15-17 us | 1.05 | 0.90 | 0.87-0.89 |
| 64 x 512 SiLU | 12-13 us | 1.06-1.10 | 1.02 | 1.00 |
| 1024 x 2048 | 186 us | 1.00-1.01 | 0.79 | 0.80 |
| 1024 x 512 SiLU | 79 us | 1.01 | 0.88 | 0.87 |

`short` covers the old wish for `rows1` at m <= 8 without a second kernel: it is faster than `rows1` in all four of those shapes. A one-row
kernel beside it would gain only at 512 channels (about 0.5 us a dispatch) and needs its own host grid. Not run in the model.

Arithmetic alone, on copies without loads and stores (`probes/no-memory-*`, not for correctness): 1024 x 2048 takes 0.024-0.025 ms
shipped, 0.017-0.018 `block-loads`, 0.014 `short`; 1024 x 512 SiLU 0.011, 0.009, 0.008.

Not built: a matrix reader that takes the FP32 source. `q8_xmx_a16` reads each INT16 tile of 32 rows once for every block of output rows,
so it would redo the block maximum and the quantisation in each of those threads (reasoned from its code, not measured).

Checks: `check_ze_waits`, `check_ze_pointer`, `check_ze_carry`, `pair_jumps.py --jmpi` and `check_ze_asm.sh` pass on `short` and
`short-rows1`; both test files five times; `--boundary 1` on the test, row, 8-row and 1024-row cases; the 100M-value case `1g`
(k = 12288, no engine shape; `short` 0.997x there). The one-row variants write row 0 only in the `row` cases, so those were compared with
the old `rows1` binary. `probes/edge-inputs/` has the small and 8-row cases with `fill: bits` (raw patterns: NaN, infinity and denormals
among them) and `fill: edges` (signed zeros, +-1, +-3e38, 1e-20, 2^24; none of the three): all 17 kernels `same`. They compare with the
shipped bits only; the CPU reference does not define those inputs.

### After review: `addresses-in-load-wait-pair-scales`, the one to ship

- `addresses-in-load-wait`: the address arithmetic of the scale words and of the tile, which needs no data, runs behind the load sends.
  Same instructions in another order. No difference.
- `addresses-in-load-wait-pair-scales`: on top, a row's two scale words go out by one (1|M0) `d32x2t` store from r76 instead of six setup
  instructions and an 8-lane scatter; an odd tail stores one word (`d32x1t`, under f1.1). 6,400 bytes.

Against the shipped kernel, three runs, all four in the same runs, all `same`:

| rows x channels | `short` | `addresses-in-load-wait` | `...-pair-scales` |
|---|---|---|---|
| empty pass (m = 0) | 1.89-1.94 | 1.89-1.94 | 1.89-1.94 |
| 1 x 2048 | 1.26-1.28 | 1.26-1.28 | 1.27-1.28 |
| 1 x 512 SiLU | 1.22-1.24 | 1.22-1.23 | 1.36-1.38 |
| 8 x 2048 | 1.20-1.21 | 1.19-1.20 | 1.20 |
| 8 x 512 SiLU | 1.16-1.18 | 1.16-1.18 | 1.28-1.31 |
| 64 x 2048 | 1.04-1.05 | 1.05 | 1.05-1.06 |
| 64 x 512 SiLU | 1.05-1.06 | 1.04-1.07 | 1.09-1.10 |
| 1024, both | 1.00-1.02 | 1.00-1.02 | 1.00-1.02 |

So it beats `short` by about 1.11x at 1 and 8 rows of 512 SiLU and 1.04x at 64, and is level elsewhere. At 8 rows it now takes the 4.8 us
that `short-rows1` took at 512 SiLU, without a second kernel.

To ship it: copy `.text.q16_pack.asm`, `.ze_info`, `.symtab`, `sections.txt` and the notes of this folder over
`shaders/qwen4/dense/q16_pack/` and delete its `.rel.text.q16_pack` and `.spv`. No host change.

## The engine's plain list, and `asm-check --report` (2026-12-28): ships `scales-off-bank`

Shipped before this round: `addresses-in-load-wait-pair-scales` (`7dc7ead0`; the headings above say "to ship"). All numbers
above come from the studio's timed list, which misses the L2. `chain/check.cpp` times the plain list. Kernel of that day, us:

| rows x channels | studio's timed list | plain list |
|---|---|---|
| 1024 x 512 SiLU | 80 | 12.3 |
| 512 x 2048 | 95 | 15.7 |
| 1024 x 2048 (10.3 MB, past the L2) | 187 | 182 |

What sets the pace below the L2, 2048 channels (`probes/plain-*`, wrong results; `empty` is `m = 0` on the same grid):

| rows | empty | loads only | stores only | scale store only | tile stores only | full |
|---|---|---|---|---|---|---|
| 64 | 1.3 | 1.9-2.5 | 2.1-2.5 | 1.9 | 2.3 | 3.3 |
| 256 | 2.6 | 5.1 | 6.2 | 3.5 | 5.2 | 8.1-9.2 |
| 512 | 4.2 | 8.7 | 10.8 | 6.0 | 9.4 | 15-16 |

Without the arithmetic (`plain-no-arithmetic`) it is no faster, so messages and dispatch set the pace, not the ALUs. The
store columns come from a different run than the rest of their rows.

The three findings of `asm-check --report`:

- `banks`: `r75` collided with `r10` and `r11`. `variants/scales-off-bank` keeps the scales in `r87`. Same bits, no
  difference in time at any size, also not on copies without any send to memory (`probes/no-sends-*`: 2.15 and 2.15 us
  at 256 rows of SiLU, 8.00 and 8.00 at 1024). Shipped anyway: it is the correct code.
- `stall` (81 clocks, once): fixed, see the next section.
- `diverge` on the `goto`: the condition is the same in all lanes, and the `goto` keeps a fused pair apart. Nothing to do.

Also tried on the plain list, no gain:

- Store cache settings (`block-loads-cache2`, `-cache6` against `block-loads`).
- More rows a thread with the old loads: `rows4` is level with `rows2-staged` from 256 rows on and slower below; `lines`
  (8 rows) is 1.16x of `rows2-staged` at 512 x 2048 and 1.05x at 1024 x 512 SiLU, and 1.7-2x slower at 8 rows. Not
  rebuilt with block loads.
- Newest rows first (`probes/newest-rows-first`), with `hc_pack` in front writing the input (`PRODUCER=`): the pair takes
  1256-1268 us at 1024 rows in either order, and the same at 64-768.

Checks of the shipped `scales-off-bank`: the three tests and the eight `probes/edge-inputs/` cases three times each, all
21 kernels `same` (the `WRONG` edge cases are against the CPU reference, which does not define those inputs);
`asm-check` and `--renamed` against the old kernel; `ctest` 593 of 593. `--boundary 1` and the model were not run.

## Stalls and the banks of the maxima (2026-12-28): ships `peak-pairs-across-banks`

Three steps, each the one before with one change:

- `shorter-peak-chain`: the last four lanes of each row's maximum go by scalar `sel`s (two steps, not three), and the
  zero-block `sel` became a predicated `mul`. The report's model: 227 to 214 clocks for the main stretch, the finding
  stays (83). No difference in time.
- `addresses-among-peaks`: the 13 address instructions stand in the gaps of the float chain. Model 151, finding 20 (the
  reporting floor). Over 12 processes, SiLU on 512 channels is 2.7-3.8 % faster at 1-64 rows; 2048 channels and 128-1016
  rows are level. The model counts no load latency, so most of the 81 clocks were not there to gain.
- `peak-pairs-across-banks`: each `sel` of the maximum tree read two registers of one bank (`r10` with `r11`), which
  `asm-check` did not look for. It now pairs 0 with 2 and 1 with 3. Level with the step before (within 1.5 % over 8
  processes; 0.996 over 16 at 64 rows).

Re-pairing a maximum tree changes which NaN survives. A tree that keeps the first and the last value where they were
gives the same bytes. Noise and the case files never fill a 32-channel block with NaNs. `ctest` `qwen4_ze_pack_decode`
holds such a block, and `chain/check.cpp` takes `NANS=1` to fill a whole input. A copy with the two operands of the last
`sel`s swapped says `same` on noise, `differs` on NaNs and fails that test at the block's scale word. The shipped order
does the same as the old kernel's, also in `shorter-peak-chain`'s scalar `sel`s.

Checks of the shipped kernel: the three tests three times and `--boundary 1`, the eight edge cases, the NaN input at 1-1024
rows, `asm-check`, `ctest` 593 of 593. The model and `zero bench` were not run.

### Tests

- `tests/q16_pack.yaml` and `q16_pack_silu.yaml` compare with the CPU reference on exact inputs (`words:`): every block's peak is a power of
  two, in varying lanes and with both signs, one block is all zeros, and in the SiLU case the gate is 0 or at least 18. Then `math.inv` and
  the reference's divide give the same bits. The old noise inputs showed `WRONG` for the shipped kernel, so ctest failed.
- They therefore do not check the exp constants, or SiLU between 0 and 18. `q16_pack_silu_noise.yaml` does, without a reference: variants
  against the shipped bits.
- All three: all 19 kernels `same` (the two with a reference also `exact`, five runs each and with `--boundary 1`).
- Wrong copies in the shipped kernel's place, each one changed line: the INT16 scale constant (`WRONG` in both exact cases), a dropped
  `(abs)` in the peak (`WRONG` in both), `add 1.0` made `add 2.0` in SiLU (`WRONG` in the SiLU case; the plain case has no SiLU). As a
  variant in the noise case, the wrong scale and the wrong SiLU show `differs`. A changed exp constant was not tried against the exact
  cases; they would not see it.

Checks on the two new variants: `check_ze_waits`, `check_ze_pointer`, `check_ze_carry` and `pair_jumps.py --jmpi` pass; each ran alone
first. For `...-pair-scales` also `check_ze_asm.sh`, the send tokens by hand, the eight `probes/edge-inputs/` cases (`same`) and
`--boundary 1` on the three tests and the row, 8-row, 64 x 512 and 1024-row cases (no buffer goes wrong; the bench cases' noise is `WRONG`
against the reference, as for the shipped kernel). Not run in the model.

### `addresses-before-silu-pair-scales`

In `...-pair-scales` the address block sat behind `Lplain:`, so with SiLU it ran after the SiLU part and not during the load wait. Here it
stands between the load sends and the flag test (SiLU reads and writes none of its registers); the same instructions otherwise. All `same`:
the three tests three times each, the silu and 8-row edge-input probes, `--boundary 1` on the tests and the 1, 8, 64 and 1024-row SiLU
cases, after the usual checks and a first run alone.

Against shipped, three runs: 64 x 512 SiLU 1.10-1.14 against 1.09-1.13 for `...-pair-scales`, level in every other shape (1 and 8 rows of
512 SiLU, 1024 x 512, the empty pass, 2048 channels). So there is no clear gain and no loss; either may ship, this one is the tidier.
The same runs timed m = 1 (the second row of the thread loads row a again): 1.40x at 512 SiLU and 1.31-1.32x at 2048 channels, where `short`
has 1.23-1.24x and 1.30-1.32x.
