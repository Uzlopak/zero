# vae_conv_prep

`vae_conv` and the `vae_prep` (norm, SiLU) after it in one kernel, so that the FP32 result never goes to memory. `ordered-turns` ships since 2026-12-25 for the
first convolution of residual blocks with 112-288 outputs and at most 288 inputs. The bits of the two kernels (`studio/vae_block/check.cpp`, stage `fused`).
ms, 3x3:

| Shape | `vae_conv` + `vae_prep` | `ordered-turns` |
|---|---:|---:|
| 144 -> 144, 1024^2 | 28.5 | 18.7 |
| 288 -> 144, 1024^2 | 41.4 | 32.4 |
| 288 -> 288, 512^2 | 21.0 | 16.4 |
| 576 -> 288, 512^2 | 41-48 | 42-49 |

- 576 -> 288: no difference, so the engine keeps the two kernels.
- The norm adds the squares of all channels of a pixel in order. The threads of a block of 64 pixels therefore take turns, a barrier each, and pass the
  sums on in shared local memory. All outputs must fit one group of 64 threads: at most 18 tiles of 16.
- `vae_conv` with half the bytes stored took 14.7 ms instead of 15.9 (144, 1024^2), so most of the gain is the read of `vae_prep` that is gone.
- The border of y is not written. `vae_border` follows it (0.05 ms).

The whole decoder at 1024^2, with the new `vae_prep`: 1,400 -> 1,010 ms (three processes each, alternating, eight decodes), the same pixels, 4,135 -> 3,529 MB.
