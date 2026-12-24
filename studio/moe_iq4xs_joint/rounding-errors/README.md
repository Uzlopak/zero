# moe_iq4xs_joint with rounding errors (test, not shipped)

The shipped kernel multiplies activations rounded to FP16. This one also takes their rounding errors and adds `error * weight` in the same matrix
steps, and it writes the rounding errors of its own output. The purpose is a fair comparison of speed and KL with engines that apply this correction.

`paired/` is the current version. Values and errors share one buffer, for each half tile (four tokens, 32 channels) first the values, then the errors.
A thread reads its half in one 512-byte load and its pair calculates with `dpasw`; two tiles are always under way.

`check.cpp` (2026-12-24, `check ROUNDS SHIPPED_DIR CORRECTED_DIR` from the repository root): with the errors zero, and with the values zero and the
numbers in the error half, the results have the shipped kernel's bits at 8 to 2,048 tokens. Relative error of the output against an exact calculation:
3.6e-04 shipped, 2.0e-04 with the correction, 2.7e-07 with the output's own error added.

GPU time a layer in us, 3 layers with their own weights. Against the shipped kernel (`dpas`):

| Tokens | shipped | corrected | extra time |
|---:|---:|---:|---:|
| 8 | 880-882 | 909-911 | 3 % |
| 32 | 1,888-1,890 | 1,947-1,949 | 3 % |
| 128 | 2,673-2,675 | 2,792-2,797 | 5 % |
| 256 | 3,016-3,018 | 3,212-3,219 | 7 % |
| 512 | 3,472-3,476 | 3,807-3,808 | 10 % |
| 1,024 | 4,440-4,443 | 5,001-5,007 | 13 % |
| 2,048 | 6,832-6,859 | 8,467-8,471 | 24 % |

In another run against the variant `dpasw`, which also shares its tiles between two threads, so that the rest is what the errors cost:

| Tokens | `dpasw` | corrected | extra time | errors to read and write | at 69.5 GB/s |
|---:|---:|---:|---:|---:|---:|
| 8 | 938-941 | 967-973 | 30 (3 %) | 2.3 MB | 33 |
| 32 | 1,929-1,932 | 1,984-1,994 | 58 (3 %) | 4.9 MB | 70 |
| 128 | 2,704-2,711 | 2,831-2,833 | 124 (5 %) | 9.5 MB | 136 |
| 256 | 2,997-2,998 | 3,203-3,206 | 207 (7 %) | 14.6 MB | 209 |
| 512 | 3,404 | 3,826-3,840 | 429 (13 %) | 25.0 MB | 359 |
| 1,024 | 4,117-4,124 | 4,999-5,035 | 896 (22 %) | 45.5 MB | 654 |
| 2,048 | 5,937-5,941 | 8,445-8,461 | 2,514 (42 %) | 87.0 MB | 1,251 |

Up to 256 tokens the extra time is what RAM needs for the errors, so no kernel that reads them from there gets faster. At 1,024 and 2,048 tokens
about 0.2 and 1.3 ms a layer are left. What was tried or timed for those, at 1,024 and 2,048 tokens (corrected kernel: 5,007 and 8,462 us):

- A copy without the tile loads takes 3,645 and 5,228 us, one without the matrix steps 4,880 and 8,301 us. So the loads set the pace, not the arithmetic.
- Fetching the weights 256 channels ahead into the cache: 0.99-1.02x, no difference beyond noise.
- Errors that are all zero, or as large as the values, take the same time as real ones. Tiny numbers cost nothing extra.

`kernel/` is the first version: errors in their own buffers (arguments 9 and 10), whole tiles, `dpas`, one tile ahead. It had the same bits and took
6,710 us at 1,024 and 11,924 us at 2,048 tokens. The corrected packing (`studio/moe_tile_f16/rounding-errors`) and down projection
(`studio/moe_q4k_f16/rounding-errors`) still use its tile order; `check.cpp` now knows only the order of `paired/`.
