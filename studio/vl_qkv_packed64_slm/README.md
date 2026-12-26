# vl_qkv_packed64_slm

Vision QKV projection. 29 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 1.14 ms at 1,200 patches, 3.64 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `rows-pass32-dpasw-ahead` | rows first inside passes of 32 row blocks, `dpasw`, loads ahead | **1.57** | **1.62** |
| `rows-pass16-dpasw-ahead` | the same with passes of 16 | 1.36 | 1.59 |
| `rows-pass32`, `rows-pass16` | rows first inside passes | 1.20-1.32 | 1.28-1.36 |
| `rows-first` | grid rows first | 1.22 | 0.73 |
| `rows-first-slm32k` | the same with `slm_size` 32 KB | 1.09 | 0.76 |
| `dpasw`, `dpasw-ahead` | thread pairs share the activation tiles | 1.01 | 1.04-1.06 |
| `pass256`, `pass512`, `slm8k`, `slm16k`, `slm-load256*` | | 0.96-1.00 | 0.97-1.03 |
| `slm32k`, `slm64k` | | 0.74-0.77 | 0.74-0.83 |
| `grf256*` | 256 registers | 0.68-0.72 | 0.72-0.78 |

Sizes (shipped: 0.141, 0.303 and 0.984 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `rows-pass32-dpasw-ahead` | 1.00 | 1.33 | 1.56 | 1.57 | 1.62 |

`rows-pass32-dpasw-ahead` ships (2026-12-26): no size loses in the studio. It takes another grid: `{32, 27, ceil(blocks / 32)}`, where blocks =
`ceil(rows / 64)`; the engine's change is in `src/qwen-vl/qkv_packed.cpp`.

## In the engine (2026-12-26)

The kernel that "shipped" means above is now `variants/shipped-columns-first`. In the encoder (`vl::Pipeline`, profiled medians): 9.23 → 6.58, 33.6 → 24.0 and
104 → 65.9 ms at 256, 1,024 and 4,096 patches, with the old build's output bits.

**The new order slows the readers at 1,024 patches.** `vl_rope_interleave` and `vl_attention_packed_out` read this output.
Against the same new kernels with this one writing in the old order (`dpasw-ahead`; `vl_mlp_up_fused` was in its old order in that run too):

| Patches | Order | `qkv` | `rope` | attention | Sum (ms) |
|---:|---|---:|---:|---:|---:|
| 256 | old | 9.48 | 3.00 | 5.60 | 18.1 |
| 256 | rows first | 6.58 | 3.06 | 5.65 | 15.3 |
| 1,024 | old | 33.5 | 11.7 | 76.0 | 121.1 |
| 1,024 | rows first | 24.0 | 17.5 | 81.0 | 122.5 |
| 4,096 | old | 97.4 | 42.5 | 710 | 850 |
| 4,096 | rows first | 65.9 | 42.5 | 710 | 818 |

So rows first pays at 256 and 4,096 patches and is level or slightly behind at 1,024. The studio cannot show this: it times one kernel at a time.
Open: an order that suits both, or a choice by row count.

The cause, so far (2026-12-26). It is not which channels stay in the L2: `variants/chunks-last-first` writes Q, which `rope` reads first, last (same
bytes) and left `rope` at 17.5 ms against 17.7, the other kernels unchanged. Counters of one `vl_rope_interleave` call at 1,024 patches (`unitrace`):

| `qkv` order | Time | Clock | Stalled | Read from memory |
|---|---:|---:|---:|---:|
| old | 0.47 ms | 2,246 MHz | 64 % | 4.2 MB |
| rows first | 0.67 ms | 2,256 MHz | 72 % | 4.2 MB |

So it waits longer for the same loads. Not established why. `rope` is stalled 64 % of its time even behind the old order.
