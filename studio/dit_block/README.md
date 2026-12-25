# dit_block

`check.cpp` compares the DiT's fused kernels with the kernels they replaced, stage by stage (swiglu, project, norm, heads, attention), and times them. `layout.hpp`
converts between the old and new orders, and holds the old weight order (`rows8`, the engine's until commit 0007466f).

To run it:

- Build it with `g++ -std=c++23 -fno-exceptions -I src -I studio/dit_block` against `libqwen4_ze`, `libzero_ze`, `libzero_core`, `librapidyaml`,
  `libsimdjson` and `ze_loader`.
- OLD holds `dit_pack`, `dit_gemm` and `dit_qkv`, assembled from `studio/_archive/`, plus `dit_attn` and `dit_rows` from `build/ze`.
- NEW holds `<kernel>/<variant>/<kernel>.bin` under the shipped names. `V` names the variants, and the name picks the weight order: `u4*` for Q4_K,
  `wide-unpack*` for Q5_K (`Q5=1`). `CAUSAL=1 T=18` is the prefix pass.
- `dit_swiglu` takes Q4_K only; the engine refuses Q5_K gate and up weights.

On 2026-12-25 every stage gave the old kernels' bits against the shipped ones: `swiglu` (Q4_K), `project` and `heads` (Q4_K and Q5_K), `norm`, and `attention`
in both passes. Times swing with the GPU clock (`heads` 19 to 64 ms in one run of 12); the fast ones match the table.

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
