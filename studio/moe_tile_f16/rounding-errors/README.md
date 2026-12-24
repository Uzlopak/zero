# moe_tile_f16 with rounding errors (test, not shipped)

The shipped kernel rounds the activations of every expert's list to FP16 and writes them in tiles. This one also writes what the rounding dropped, in the
same tile order (argument 10). It takes plain values only (swiglu 0), a divisor that is a power of two and k a multiple of 256. It feeds
`studio/moe_iq4xs_joint/rounding-errors/kernel`; the newer `paired/` there needs another tile order, which this kernel does not write yet.

`check.cpp` (2026-12-24): every value and every error equals the CPU's at 8 to 2,048 tokens, with a list capacity of T and of 1,024. GPU time a layer in us:

| Tokens | shipped | with errors |
|---:|---:|---:|
| 8 | 36 | 64 |
| 32 | 79 | 142 |
| 128 | 152 | 268 |
| 256 | 231 | 456 |
| 512 | 454 | 897 |
| 1,024 | 971 | 1,764 |
| 2,048 | 2,317 | 3,646 |

FP32 becomes packed FP16 eight values at a time. With 16 at a time the first eight results were wrong.
