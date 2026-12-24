# moe_iq4xs_row

Gate and up projection of the routed experts for one token (IQ4_XS), on the matrix units. No studio case yet; `iq4xs_row_bench OLD_ZE NEW_ZE` compares
bits and time of two kernel folders.

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`.
Same bits, same speed: three runs of `iq4xs_row_bench`, 1.000-1.004x, no more than an unchanged copy varies.

## Activations loaded ahead (2026-12-24): not shipped

The weights are already loaded ahead: `r32` and `r48` take turns, each 64 channels before it is used. Only the activations of a round of 256 channels were waited for
inside that round. `activations-ahead` loads each half of them for the next round as soon as it was read. Same bits. Four runs over all eight cases of
`iq4xs_row_bench`: 0.995-1.001x, an unchanged copy 0.996-1.000x.

Eight experts take about 132 us for 8.9 MB, 67.5 GB/s. That is almost the memory limit, so nothing is left to hide.
