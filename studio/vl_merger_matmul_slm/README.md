# vl_merger_matmul_slm

Vision merger matrices (4,608 and 2,048 outputs a token). 3.5 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes (`dpasw` in five rounds of `tests/`). Shipped: 3.30 ms at 1,200 patches,
10.66 ms at 4,096. Speed is shipped time over variant time. The shipped kernel already runs with EU fusion on.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `dpasw` | thread pairs share the activation tiles: each thread gathers four of a tile's eight rows | 1.07 (0.99-1.09) | 1.07 (0.92-1.15) |
| `slm8k`, `slm16k` | `slm_size` in `.ze_info` | 0.83-0.92 | 0.79-0.81 |
| `grf256`, `slm32k`, `slm64k` | | 0.46-0.64 | 0.45-0.65 |

Nothing ships: the spread of `dpasw` includes 1.0. It needs more runs.
