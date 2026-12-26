# vl_mlp_up_fused

Vision MLP, first matrix with its activation. 51 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 2.01 ms at 1,200 patches, 6.49 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `rows-pass32-dpasw-ahead` | rows first inside passes of 32 row blocks, `dpasw`, loads ahead | **2.03** | **2.08** |
| `rows-pass16-dpasw-ahead` | the same with passes of 16 | 1.80 | 2.10 |
| `rows-pass32`, `rows-pass16` | rows first inside passes | 1.58-1.74 | 1.78-1.79 |
| `rows-first` | grid rows first | 1.66 | 0.90 |
| `rows-first-slm32k` | the same with `slm_size` 32 KB | 1.32 | 1.02 |
| `pass256`, `pass512`, `slm8k`, `slm16k` | | 1.00-1.02 | 1.00-1.01 |
| `dpasw`, `dpasw-ahead` | thread pairs share the activation tiles | 0.98-1.00 | 0.97-1.00 |
| `slm-load256`, `-ahead` | one 256-byte load a tile | 0.89-0.97 | 0.92-0.97 |
| `slm32k`, `slm64k` | | 0.57-0.64 | 0.56-0.63 |
| `grf256*` | 256 registers | 0.54-0.57 | 0.53-0.57 |

`rows-pass32-dpasw-ahead` reads 55 MB a call at 4,096 patches, the shipped kernel 324 MB: each pass stays in the L2.

Sizes (shipped: 0.193, 0.496 and 1.73 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `rows-pass32-dpasw-ahead` | 1.08 | 1.43 | 2.00 | 2.03 | 2.08 |

It wins at every size and ships (2026-12-26). It takes another grid: `{32, 34, ceil(blocks / 32)}`, where blocks = `ceil(rows / 64)`; the engine's change is
in `src/qwen-vl/mlp.cpp`.

## In the engine (2026-12-26)

The kernel that "shipped" means above is now `variants/shipped-columns-first`. In the encoder (`vl::Pipeline`, profiled medians): 14.6 → 10.7, 78.6 → 29.5 and
238 → 102 ms at 256, 1,024 and 4,096 patches, with the old build's output bits. With `dpasw` in the old order it stays at 14.5, 81.3 and 240 ms: the whole gain
is the new order. `vl_mlp_down`, which reads this output, is 13 ms slower at 4,096 patches than behind the old order.
