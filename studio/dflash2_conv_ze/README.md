# dflash2_conv_ze

The drafter's two-sided dynamic convolution over a block's rows, FP32: grid {hidden / 128, rows}, group 128, window 2, group
16. Four dispatches a layer, five layers. 0.2 % of the GPU time of a DFlash 2 generation (2026-12-30).

`tests/` holds the engine's block shape for both sides, a window of 3 with group 32, and windows of 1 and 5: with 8 rows the
loop over the window ends at every turn it can end at. `bench/` holds a block (`block`, `block-out` for side 1) and prompts
of 256 (`ingest`) and 2048 rows (`ingest-long`).

## `simd16-ahead` (2026-12-30, shipped)

`simd16`, with the loop over the window written by hand. Against the shipped SIMD8 kernel, two runs each (unchanged copy
0.999-1.001x), same bytes on the five test cases:

| shape | `simd16` | `simd16-ahead` |
|---|---:|---:|
| 8 rows, side 0 | 1.50, 1.61 | 1.59, 1.65 |
| 8 rows, side 1 | 1.55, 1.50 | 1.59, 1.58 |
| 256 rows | 2.00, 2.00 | 2.19, 2.19 |
| 2048 rows | 1.31, 1.31 | 1.31, 1.31 |

- SIMD16 is logical on this chip. The gain is 16 channels a thread: 8 threads a group instead of 16. A SIMD8 kernel with 16
  channels a thread would run the same instructions and needs group 64 in the engine; not built.
- Two sets of load registers take turns, so the next turn's loads are under way while a turn is summed (`ahead`, `latency`).
  Offsets of the next turn are the last ones plus a row, not a new multiply.
- The last turn leaves by `jmpi` to its own sum, so no message is predicated.
- One register of the `mad` moved, for three of one parity (`banks`). Whole 64-byte lines a thread now (`lines`).
- Stateful 32-bit addressing, as the SIMD16 build has it: every buffer is far below 4 GB. The shipped SIMD8 kernel was built
  for more than 4 GB (`.misc.buildOptions`).

Left: `cache` (report), the global messages in the loop take the default setting.

## `simd8-two-channels` (2026-12-30, kept, not shipped)

Is SIMD8 as fast as SIMD16 here? `simd16-ahead` declared SIMD8 with group 64: 8 threads, a lane takes two channels, every
vector instruction and message 16 wide with `(W)`. Same bytes on the five test cases. Time against `simd16-ahead`, three runs
each (unchanged copy 0.998-1.002x): 8 rows 0.96-1.00x, 256 rows 0.98-0.99x, 2048 rows 1.00x. So the two are the same speed,
and SIMD16 ships: it needs no change of the engine's group size.

On the way: `add3 (8) d r3<0;0>:d r1<1;0>:uw r1<1>:uw`, a packed word as the third source, gave wrong values without an
error, as `mad` does. `shl` and then `add3` with `:d` sources was right.

## Cache settings (2026-12-30, the `cache` finding, nothing to ship)

`loads-uc-l1` (loads past the L1, `0x24240500`) is 0.75-0.91x over the four `bench/` shapes; `loads-ca-l1` (L1 and L3
cached spelled out, `0x24280500`) is 1.00x. The default stays.

## `loads-ca-l1` (2026-12-30, shipped): the `cache` finding

The global loads that took the default setting now ask for L1 and L3 cached (`ca.ca`, descriptor bit 0x80000); nothing else
changes. Exact, same output and level with shipped in every bench case (0.98-1.01x, 1.0 inside each range).
