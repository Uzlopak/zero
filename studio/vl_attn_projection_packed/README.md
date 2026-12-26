# vl_attn_projection_packed

Vision attention output projection. 22 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 1.03 ms at 1,200 patches, 3.12 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `fused-dpasw` | EU fusion on, thread pairs share the activation tiles | **1.76** | **1.91** |
| `fused` | EU fusion on (`require_disable_eufusion` removed) | 1.44 | 1.55 |
| `fused-slm8k`, `fused-slm16k` | fused, with `slm_size` | 1.31-1.38 | 1.40-1.47 |
| `fused-grf256`, `fused-slm32k` | | 0.99-1.02 | 1.00-1.04 |
| `slm8k`, `slm16k`, `slm32k` | `slm_size` only | 0.92-1.00 | 0.90-0.99 |
| `grf256`, `slm64k`, `fused-slm64k` | | 0.60-0.65 | 0.58-0.64 |

Sizes (shipped: 0.119, 0.331 and 0.915 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `fused-dpasw` | 1.24 | 1.63 | 1.75 | 1.76 | 1.91 |
| `fused` | 1.00 | 1.33 | 1.41 | 1.44 | 1.55 |

`fused-dpasw` ships (2026-12-26): it wins at every size. Same grid as the kernel before.

In the encoder (`vl::Pipeline`, profiled medians): 7.21 → 4.31, 24.7 → 14.1 and 84.5 → 44.6 ms at 256, 1,024 and 4,096 patches, with the old build's output
bits. "Shipped" in the tables is the kernel before, now `variants/shipped-unfused`.

## `dpas-macro` (2026-12-26): no difference

`{Atomic}` on the one adjacent pair of `dpasw` (`r56`, `r64`). Same bits. 20 rounds, 32 to 4,096 rows: 0.99-1.00x. Not shipped. The first of the
pair waited for its previous round only by reusing its token; without the token it needs `sync.nop null {$2.dst}` before the pair.
