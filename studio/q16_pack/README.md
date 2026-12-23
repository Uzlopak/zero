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
