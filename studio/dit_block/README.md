# dit_block

`check.cpp` compares the DiT's fused kernels with the kernels they replaced, stage by stage (swiglu, project, norm, heads, attention), and times them. `layout.hpp`
converts between the old and new orders. The old kernels are in `studio/_archive/` (`dit_pack`, `dit_gemm`, `dit_qkv`); assemble them into one folder with
`dit_attn` and `dit_rows` and pass it as OLD.
`tile_weight` in the engine now writes the new order. The check needs the old one, which is in commit 0007466f (`src/qwen-image/dit_tiles.cpp`), so it does not build as it stands.

| Step (ms, 4,096 tokens) | Old | New | Ships as |
|---|---:|---:|---|
| q, k, v, norm, RoPE, Q4_K | 152.6 | 19.1 | `dit_heads_q4k` |
| the same, Q5_K | 155.5 | 23.5 | `dit_heads_q5k` |
| attention and packing | 126 | 12.0 | `dit_attn_pack` |
| 4096 -> 4096, Q4_K | 48.4 | 6.5 | `dit_proj_q4k` |
| 4096 -> 4096, Q5_K | 49.5 | 8.0 | `dit_proj_q5k` |
| gated add, LayerNorm, packing | 11.8 | 5.1 | `dit_norm_pack` |
| gate/up, SwiGLU, packing | 297.4 | 37.4 | `dit_swiglu` |
| down 12288 -> 4096 | 177-282 | 18.6-19.0 | `dit_proj_q4k` |

What gave the speed:

- Threads that miss the same L1 line together each fetch it from L2. Splitting the lines among the threads and loading them a few steps ahead fixes it. Prefetch messages did nothing.
- The projection loop is limited by instructions issued. 16-lane integer `mad`s and conversions halve them, and u4 weights go into `dpasw` without widening.
- A split barrier that keeps the threads of a group in step helps `vae_conv` (17.0 -> 13.9 ms) but not these loops, see `studio/dit_gemm/README.md`.
