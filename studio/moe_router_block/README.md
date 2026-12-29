# moe_router_block: decode tuning (2026-12-25)

Built, passes the wait, carry and pointer checks, **never run** (no bits, no time): loads-ahead and loads-ahead-l1uc (next tile's loads ahead, sums in accumulators; l1uc: weights L1 uncached).

## `loads-ahead-l1uc` shipped (2026-12-29)

Both variants ran for the first time: same bits as the CPU reference and the shipped kernel at 128, 256, 384 (1000 rows) and 2048
columns, at one row and on the FP32 path, which neither changes. `probes/loads-ahead.cpp`, generation's shape (256 experts by 2048,
BF16), sixteen router matrices in turn, medians of 1000 rounds, the same in every run:

| Kernel | Plain list | Timed list |
|---|---:|---:|
| shipped before | 16.46 us | 16.57 us |
| `loads-ahead` | 16.23 us (1.014x) | 16.42 us (1.009x) |
| `loads-ahead-l1uc` | 16.12 us (1.021x) | 16.32 us (1.015x) |

Three `nop`s in front of either kernel changed neither time. In `zero bench` (NVFP4, all experts resident) tg128 is level, 23.78-23.79
before and 23.79-23.81 t/s after: 0.34 us a layer is below what it resolves. `ctest` 596/596.
