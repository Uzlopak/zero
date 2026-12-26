# vl_rope_interleave

Vision rope and key/value packing. 10.6 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 0.80 ms at 1,200 patches, 2.61 ms at 4,096.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `grf256`, `slm8k`, `slm16k`, `slm32k` | 256 registers, or `slm_size` | 1.00-1.01 | 0.98-0.99 |
| `slm64k` | | 0.80 | 0.83 |

Nothing ships.

## Its time depends on who wrote the input (2026-12-26)

In the encoder this kernel reads what `vl_qkv_packed64_slm` just wrote. Since that kernel takes rows first, the same binary takes 17.5 ms instead of 11.7 at
1,024 patches; at 256 and 4,096 patches nothing changes. It reads the same bytes from memory at the same clock and only stalls more. Numbers and what
was tried: `studio/vl_qkv_packed64_slm/README.md`.
