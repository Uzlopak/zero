# moe_q4k_f16 with rounding errors (test, not shipped)

The shipped kernel multiplies activations rounded to FP16. This one also takes their rounding errors (argument 9, the same tiles) and adds
`error * weight` to the same `dpas` chain: values low, values high, errors low, errors high. The product with ones, for the minimum, does the same.
`r164..179` always hold a tile's values and `r197..212` its errors, so the next tile is loaded after the last product and no longer a whole tile ahead.

Nothing writes the errors yet: `moe_iq4xs_joint` would have to. The purpose is a fair comparison of speed and KL with engines that apply this correction.

`check.cpp` (2026-12-24): with the errors zero, and with the values zero and the numbers in the error input, the results have the shipped kernel's bits
at 8 to 2,048 tokens. GPU time a layer in us, 6 layers with their own weights, two runs:

| tokens | shipped | with errors | speed |
|---:|---:|---:|---:|
| 8 | 419-424 | 430-436 | 0.97-0.98 |
| 32 | 940-985 | 959-1,015 | 0.97-0.98 |
| 128 | 1,414-1,477 | 1,461-1,471 | 0.97-1.00 |
| 256 | 1,719-1,778 | 1,803-1,866 | 0.95 |
| 512 | 2,141-2,157 | 2,374-2,482 | 0.86-0.91 |
| 1,024 | 2,892-2,902 | 3,541-3,638 | 0.80-0.82 |
| 2,048 | 4,670-4,686 | 6,123-6,349 | 0.74-0.77 |
