# vae_conv

`threads-in-step` ships since 2026-12-24; the old kernel is in `studio/_archive/vae_conv`. All give its bits (`studio/vae_block/check.cpp`, which needs the old `Planes` and `pack_conv` of commit 0007466f and
so does not build as it stands). ms, 3x3 unless noted, median of 3:

| Shape | Old | `shared-pixels` | `threads-in-step` |
|---|---:|---:|---:|
| 1152 -> 1152, 64^2, added | 22.1 | 5.20 | 3.79 |
| 1152 -> 1152, 128^2 | 361 | 19.9 | 14.2 |
| 1152 -> 1152, 256^2, added | 1376 | 78.6 | 54.7 |
| 1152 -> 576, 256^2 | 679 | 39.8 | 25.3 |
| 576 -> 576, 256^2, added | 308 | 14.9 | 13.7 |
| 576 -> 576, 512^2, added | 1179 | 54.0 | 57.8 |
| 576 -> 288, 512^2 | 600 | 27.4 | 24.6 |
| 288 -> 288, 512^2, added | 79.0 | 14.6 | 14.2 |
| 288 -> 288, 1024^2, added | 269 | 66.0 | 67.5 |
| 288 -> 144, 1024^2 | 162 | 30.6 | 29.1 |
| 288 -> 144, 1024^2, 1x1 | 89.8 | 18.5 | 17.8 |
| 144 -> 144, 1024^2, added | 59.1 | 22.3 | 22.5 |

- 1152 -> 1152 at 128^2: `shared-line-loads` 17.0. The threads drift apart, because an EU prefers its oldest one, and the shared lines are evicted. A split barrier every two steps keeps them together:
  13.9, and 13.4 with the lines loaded four steps ahead instead of six. Without loads 11.4.
- From 512^2 with few channels memory sets the pace. Next: `vae_prep` (0.65 s an image, now as much as `vae_conv`), or fusing it with the convolution.
