# vl_patch_conv_post

Vision patch embedding. Small: 1.2 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 0.67 ms at 1,200 patches, 2.33 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `fused-dpasw` | EU fusion on, thread pairs share the activation tiles | **1.55** | **1.88** |
| `fused` | EU fusion on (`require_disable_eufusion` removed) | 1.26 | 1.34 |
| `fused-slm8k`, `fused-slm16k` | fused, with `slm_size` | 1.18-1.22 | 1.32-1.46 |
| `fused-grf256`, `fused-slm32k` | | 0.91-1.03 | 1.09-1.23 |
| `slm8k`, `slm16k`, `slm32k` | `slm_size` only | 0.89-0.97 | 0.91-0.99 |
| `grf256`, `slm64k`, `fused-slm64k` | | 0.58-0.66 | 0.58-0.65 |

Sizes (shipped: 0.100, 0.231 and 0.590 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `fused-dpasw` | 1.28 | 1.56 | 1.57 | 1.55 | 1.88 |
| `fused` | 1.04 | 1.22 | 1.27 | 1.26 | 1.34 |

`fused-dpasw` ships (2026-12-26): it wins at every size. Same grid as the kernel before.

In the encoder (`vl::Pipeline`, profiled medians): 0.35 → 0.26, 0.80 → 0.56 and 2.41 → 1.55 ms at 256, 1,024 and 4,096 patches, with the old build's output
bits. "Shipped" in the tables is the kernel before, now `variants/shipped-unfused`.
