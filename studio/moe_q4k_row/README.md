# moe_q4k_row

Down projection of the routed experts for one token (Q4_K), on the matrix units.

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`.
Same bits, same speed: three runs of 25 rounds, eight experts: 0.993-1.000x, no more than an unchanged copy varies.

## Next channels loaded ahead (2026-12-24): `loads-in-step` replaced

A thread works through 512 channels in two rounds of 256 and waited for all loads of a round inside it. Now each group of registers is loaded for the second round
as soon as it was read in the first. It still fits in 128 registers. Same bits. Three runs of 60 rounds, other experts in every dispatch, order changed; an
unchanged copy varies 0.998-1.002x:

| Experts | `loads-in-step` | **shipped** | `group-of-eight-threads` |
|---:|---:|---:|---:|
| 8, as in the engine | 69.5 us, 68 GB/s | 1.008-1.009x | 0.998-1.000x |
| 4 | 35.7 us, 66 GB/s | 1.014-1.017x | 0.998-1.001x |
| 2 | 20.3 us, 58 GB/s | 1.025-1.029x | 0.997-1.001x |
| 1 | 12.5 us, 47 GB/s | 1.027-1.030x | 0.998-1.003x |

Eight experts are almost at the memory limit, so little is left. Not measured in the model.
