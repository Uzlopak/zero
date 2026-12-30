# gdn_out_q16

Normalizes, gates and packs the delta-net output as INT16, in the 30 recurrent layers of every prompt chunk and MTP verify pass.

## Two tokens a thread from 40 tokens (2026-12-25): `rows2` ships as `gdn_out_prefill`

With fresh weights a layer, `rows2` against the shipped kernel, same bits:

| tokens | 1 | 8 | 16 | 24 | 32 | 40 | 64 | 256 | 1,024 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| speed | 0.81 | 0.895 | 0.91 | 0.90 | 0.945 | 1.077 | 1.136 | 1.173 | 1.184 |

So the engine records `gdn_out_q16` below 40 tokens and `gdn_out_prefill` from 40 on (`prefill_record.cpp`; a gate on the
live rows picks in the flexible recording).

## Whole cache lines (2026-12-23): `rows2` built, not shipped then

The shipped kernel stores 32 bytes a thread, half a cache line, so the line is first read from memory. It runs at the memory limit
(72 GB/s), so those reads cost time. `rows2` packs two tokens a thread. Same bits. Speed against the shipped kernel, two runs:

| variant | 1024 tokens | 8 tokens | 2 tokens | 1 token |
|---|---|---|---|---|
| shipped | 0.70-0.71 ms, 42.0 MB read | 17-18 us | 13 us | 12 us |
| rows2 | 1.19-1.20, 34.1 MB read | 0.89-0.90 | 0.82 | 0.81 |
| rows2-early (gates loaded up front) | 1.19 | 0.85 | 0.81-0.82 | 0.79-0.80 |
| rows2-grf256 | 1.20-1.21 | 0.93 | 0.85 | 0.83 |

Shipping it for all widths would save about 3.5 ms of a 1690 ms prompt chunk and cost about 0.07 ms of a 60-70 ms MTP round.
At one token the outputs differ by design: `rows2` also writes the second, unused row of the tile.

## Bank collisions (2026-12-30), shipped

The `rsqt` result moved from `r42.3` to `r97` (it shared a bank with `r10`), and one side of three `sel`s from `r11` to `r99`
(`variants/banks/`). No instruction added. Same bits in both test cases and four bench shapes; times level. The CPU reference of the
studio cases reports `WRONG` for the shipped kernel as well (not looked into here; `ctest` checks this kernel on its own).
