# dit_attn_pack

The DiT's attention (`shaders/qwen-image/dit/dit_attn_pack`). Its history up to shipping is in `../dit_attn/README.md`.
The cases compare with the shipped bytes.

## `dpas-macro` (2026-12-26): 1.05x, shipped

It is the kernel in `shaders/` now; the one before is `variants/shipped-no-macro`.

The 16 `dpasw` of a step's scores are two chains that take turns. The variant makes each neighbouring pair a macro (`{Atomic}` on the first), so
the tokens `$0` and `$1` alternate from pair to pair. Same bits in all cases. 20 rounds, three processes:

| Case | ms, shipped → variant | x shipped |
|---|---|---:|
| `image4096` (4,096 image tokens) | 13.36 → 12.61 | 1.05-1.07 |
| `image1024` | 0.93 → 0.91 | 1.03-1.04, range 0.93-1.18: not proven |
| `partial` (1,032 tokens) | 1.05 → 1.04 | 1.01-1.02 |
| `causal` (prompt pass, 40 tokens) | 0.08 → 0.08 | 0.99, noise |

## Soak in the model

`soak.cpp` keeps the DiT's real weights loaded and repeats the prefix (the causal pass) and two denoising steps from fixed inputs.
Compile it in `build/` against `libqwen_image_ze.a` and what `qwen_image_dit_gpu_test` links; run `soak DIT.gguf KERNEL_DIR ROUNDS`
once with the old kernel folder and once with the new one. It does not cover reference pictures: compare a `zero image --image` run.

After shipping (2026-12-26): 544 of 544 tests passed, the four cases gave `same` against `shipped-no-macro`, and two `zero image`
pictures (text, and an edit with a reference picture) were byte-identical between the old and the new build. The soak at 256, 396,
1,024, 1,020 and 4,096 image tokens, 80 rounds each: old kernel 0 rounds differ; new kernel 0 rounds
differ, with the same hash at every size.
