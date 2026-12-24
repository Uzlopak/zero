# dense_proj_q8_m8

`dense_proj_q8` for the 2 to 8 tokens of an MTP check. 16 lanes, one row a thread.

## Tiles of eight rows (2026-12-24)

New weight order: `studio/q8_xmx_a16/README.md`. Two versions with the shipped bits, against the kernel that read rows in order, 4 tokens, one large
allocation:

| Version | 4,096 x 2,048 | 2,048 x 8,192 | 2,048 x 512 | 512 x 2,048 | 256 x 8,192 |
|---|---:|---:|---:|---:|---:|
| **shipped**: 16 lanes | 1.047x | 1.011-1.017x | 1.014x | 0.947x | 0.997x |
| `simd8-two-rows-ahead`, 256 registers | 1.00x | 1.01x | 0.96x | 0.90x | 1.046x |

At 8 tokens the shipped kernel has 0.98-0.99x (2,048 x 8,192) and 1.012x (2,048 x 512), the SIMD8 version 0.88-0.89x.
