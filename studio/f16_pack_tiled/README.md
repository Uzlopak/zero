# f16_pack_tiled

Runs in delta-net layers whose packing is not fused into `hc_up_mix_pack16`: every MTP verify pass, and prompts with DFlash taps, vision, paired
sequences or widths that are no multiple of 32.

## Whole cache lines (2026-12-23): ships `rows2`

The old kernel (`rows1`) stored 32 bytes a thread, half a cache line, so the line was first read from memory: 16.2 MB read for 8.4 MB of
input at 1024 tokens (`tile8`: 9.1 MB). All variants give the same bits. Speed against `rows1`, two runs:

| variant | 1024 x 2048 | 8 x 2048 (verify) | 1 x 2048 |
|---|---|---|---|
| rows1 | 0.34 ms | 9 us | 6 us |
| rows2 | 1.43 | 1.16 | 1.06 |
| rows4 | 1.43 | 1.09 | 0.86-0.87 |
| tile8 | 1.42-1.43 | 1.02 | 0.74-0.75 |
| lines (8 rows) | 1.41-1.43 | 0.99 | 0.61-0.62 |

The `-grf256` versions are never better by more than 1 %. 
`zero bench` with both packers changed (this one and `q16_pack`), old and new alternating, four runs each: pp2048 609.2 to 611.7 tok/s (+0.4 %;
old 608.4-610.2, new 609.8-613.6), tg64 23.93 to 23.90. MTP, two runs each: 70.0 to 70.1 ms a round on bench-code, 59.8 to 59.6
on bench-prose, same tokens.
