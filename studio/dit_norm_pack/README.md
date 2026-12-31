# dit_norm_pack

Ships as `dit_norm_pack` (`slm-8192`, the code of `kernel` with fewer threads, see below) since 2026-12-25. Untested: four threads a token.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.
Numbers: `studio/dit_block/README.md`.

## Fewer threads (2026-12-25)

`slm-8192` ships: `slm_size: 8192` in `.ze_info`, memory the kernel never uses, so that fewer threads are alive. A thread reads its row three times (16 KB a
row at 4,096 channels); with all threads at work the rows overflow the 8 MB L2 and passes 2 and 3 read RAM again. Same code, same bits.

One step of 8 (64 kernel runs), Q4_K model, 64 text tokens, profiled, ms:

| Latent | No SLM | `slm-8192` |
|---|---:|---:|
| 16x16 | 16.2 | 19.2 |
| 32x32 | 79 | 65 |
| 48x80 | 304 | 247 |
| 64x64 | 326 | 263 |
| 80x80 | 517 | 411 |

At 64x64: `slm-1024`, `-2048`, `-4096` 282-285, `-6144` 261-266, `-12288` 264, `-16384` 266, `-32768` 350, `-65536` 600.

- Unprofiled steps, 4 pairs: 3.685 to 3.662 s at 64x64 and 866 to 851 ms at 32x32. The step's noise (+-150 ms, a compiler running) is larger than the gain.
- The same setting on `dit_rows` (12 to 22 ms) and `dit_dense` (32 to 107 ms) only loses.
- The kernels with 64 threads a group (`dit_swiglu`, `dit_proj_*`, `dit_heads_*`, `dit_attn_pack`) fill a core with one group, so SLM does not limit them
  further.


## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves one result to `r8`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Checked by the engine test. Shipped. Timed old against new (`ze_studio --repeat 30`) on `bench/image-1024.yaml` (added with this): same output, old/new 1.003, level.
