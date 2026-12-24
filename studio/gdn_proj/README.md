# gdn_proj

The output projection of a delta-net layer for one token (4,096 x 2,048, Q8_0), added to the residual streams.

It is as fast as its memory: 30 layers of weights at 70 GB/s. Since 2026-12-24 it reads tiles of eight rows (`studio/q8_xmx_a16/README.md`), with the
same bits: 0.996x in two runs. The variants `compiled`, `direct-cvt` and `x64` read rows in order and are in `studio/_archive/gdn_proj/`.

## Why the test case is loose

The gate uses the GPU's approximate `math.exp` and `math.inv`: at most 3.7e-07 off over 120 gate settings, values up to 30 either way. The limit is
4e-07. The projection is exact, which the zero-gate case checks without any limit. Broken kernels still show `WRONG`: a gate too large by 4.8e-07
(5.9e-07 measured), an exponent without its low part (4.0e-06), a lane added twice (27).
