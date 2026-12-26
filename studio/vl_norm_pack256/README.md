# vl_norm_pack256

Vision layer norm with FP16 output. 6.3 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 0.128 ms at 1,200 patches, 0.415 ms at 4,096.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `slm8k`, `slm16k`, `slm32k` | `slm_size`, fewer threads in flight | 0.98 | 0.99 |
| `grf256`, `slm64k` | 256 registers, `slm_size` 64 KB | 0.68 | 0.74 |

Nothing ships.
