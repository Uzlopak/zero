# vl_mlp_down

Vision MLP, second matrix. 37 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 1.30 ms at 1,200 patches, 5.41 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `dpasw-ahead` | `dpasw`, next block loaded ahead | **1.14** | **1.32** |
| `dpasw` | thread pairs share the activation tiles | 1.07 | 1.23 |
| `rows-pass32-dpasw-ahead` | rows first inside passes of 32 row blocks, `dpasw`, loads ahead | 1.15 | 0.92 |
| `rows-pass16-dpasw-ahead` | the same with passes of 16 | 1.04 | 1.26 |
| `rows-pass16`, `rows-pass32` | rows first inside passes | 0.89-0.97 | 1.06-1.18 |
| `slm-load256-ahead`, `slm-load256` | one 256-byte load a tile | 1.00-1.05 | 1.15-1.16 |
| `pass256`, `pass512` | rows in passes of 256 or 512 | 0.97-0.98 | 1.00-1.01 |
| `rows-first` | grid rows first | 0.96 | 0.70 |
| `slm8k`, `slm16k` | `slm_size` in `.ze_info` | 0.99 | 0.99-1.02 |
| `slm32k`, `slm64k` | | 0.42-0.64 | 0.54-0.88 |
| `grf256-ahead`, `grf256` | 256 registers | 0.63-0.70 | 0.87-0.98 |
| `grf256-slm*`, `pass256-slm32k`, `rows-first-slm32k` | combinations | 0.63-0.65 | 0.67-0.88 |

Sizes (shipped: 0.244, 0.367 and 1.23 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `dpasw-ahead` | 0.98 (0.96-1.01) | 1.14 | 1.10 | 1.14 | 1.32 |
| `rows-pass16-dpasw-ahead` | 0.75 | 1.06 | 1.23 | 1.04 | 1.26 |
| `rows-pass32-dpasw-ahead` | 0.88 | 1.10 | 1.22 | 1.15 | 0.92 |

`dpasw-ahead` ships (2026-12-26): no size loses beyond the spread. The `rows-pass` forms lose at 32 patches. Same grid as the kernel before.

In the encoder (`vl::Pipeline`, profiled medians): 10.1 → 9.22, 50.6 → 49.6 and 150 → 126 ms at 256, 1,024 and 4,096 patches, with the old build's output
bits. "Shipped" in the tables is the kernel before, now `variants/shipped-dpas`. Part of the gain is eaten by `vl_mlp_up_fused` writing its rows first:
behind the old order this kernel takes 112 ms at 4,096 patches. The pair is still far faster.
