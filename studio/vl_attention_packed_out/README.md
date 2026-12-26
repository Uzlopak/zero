# vl_attention_packed_out

Vision attention, the largest vision kernel: 93 of 255 ms at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 4.03 ms at 1,200 patches, 35.57 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `resident-queries-dpasw` | 256 registers; each thread keeps its 8 query rows of the QK products in registers, loaded once a head; `dpasw` | 1.08 | **1.36** |
| `resident-queries-dpasw-ahead` | the same; two value loops ask for the next block right after the `dpasw` before | 1.10 | 1.35 |
| `resident-queries-fused` | resident queries, EU fusion on, `dpas` | 1.08 | 1.27 |
| `fused-dpasw` | EU fusion on, `dpasw` | 1.10 | 1.22 |
| `fused`, `fused-slm32k`, `fused-grf256` | EU fusion on | 0.92-1.05 | 1.12 |
| `slm32k` | `slm_size` 32 KB | 1.00 | 1.00 |
| `resident-queries` | 256 registers without fusion | 0.78 | 0.76 |
| `grf256`, `slm64k` | | 0.66-0.71 | 0.65 |

Sizes (shipped: 0.049, 0.302 and 3.53 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `resident-queries-dpasw-ahead` | 1.08 | 1.18 | 1.13 | 1.10 | 1.35 |
| `resident-queries-dpasw` | 0.94 | 1.15 | 1.12 | 1.08 | 1.36 |
| `resident-queries-fused` | 0.99 | 1.15 | 1.12 | 1.08 | 1.27 |
| `fused-dpasw` | 1.02 | 1.06 | 0.98 | 1.10 | 1.22 |

`resident-queries-dpasw-ahead` ships (2026-12-26): no size loses. Without loading ahead it loses 6 % at 32 patches. `dpasw` needed no rewrite: the two
threads of a fused pair already work on the same query rows.

The counters of the shipped kernel show it waiting, not computing: stalls 39-61 %, matrix unit 4-7 % busy, about 1 GB/s of memory traffic at
4,096 patches. Absolute times vary between sessions (55.8 ms at 4,096 patches in a first run with a spread of 40-61 ms); compare within one run.

## In the engine (2026-12-26)

The kernel that "shipped" means above is now `variants/shipped-gathered-queries`. In the encoder (`vl::Pipeline`, profiled medians, three alternating
processes each): 6.67 → 5.65, 87.7 → 81.0 and 964 → 710 ms at 256, 1,024 and 4,096 patches. At 1,024 patches it would be 76.0 ms with `vl_qkv_packed64_slm`
still writing in its old order (see that README).

With the other five vision kernels of the same day, the whole encode (unprofiled wall time) went from 50 to 38 ms at 256 patches, 294 to 221 ms at
1,024 and 1,632 to 1,144 ms at 4,096; 2-4 % at 32-68 patches, where the fixed costs dominate. The outputs have the old build's bits: 100 rounds of 11 picture
sizes and groups.
