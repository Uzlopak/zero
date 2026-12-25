# vae_prep

`slm-8192` ships since 2026-12-25; the old kernel, with other arguments and `vae_border` after it, is in `studio/_archive/vae_prep`. The same bits
(`studio/vae_block/check.cpp`, stage `prep`; only the unread padding of widths that are no multiple of 8 differs: now zero). ms, norm and SiLU unless noted,
`vae_border` included for the old one:

| Shape | Old | `whole-lines` | `whole-lines-256` | `slm-4096` | `slm-8192` |
|---|---:|---:|---:|---:|---:|
| 1152, 64^2 | 0.94 | 0.72 | 0.68 | 0.69 | 0.49 |
| 1152, 128^2 | 6.38 | 2.90 | 2.81 | 2.73 | 1.71 |
| 1152, 256^2 | 26.2 | 11.3 | 11.6 | 11.5 | 7.00 |
| 576, 256^2 | 8.73 | 5.55 | 5.31 | 3.31 | 3.29 |
| 576, 512^2 | 33.2 | 24.7 | 21.8 | 13.7 | 12.9 |
| 288, 512^2 | 14.6 | 13.0 | 6.56 | 6.48 | 6.48 |
| 288, 1024^2 | 59.3 | 48.0 | 27.4 | 26.7 | 26.2 |
| 144, 1024^2 | 26.3 | 15.0 | 12.9 | 12.8 | 12.6 |
| 288, 512^2 to 1024^2, nearest | 34.5 | - | 13.95 | 13.8 | 13.5 |
| 576, 256^2 to 512^2, nearest | 19.2 | - | 7.09 | 6.94 | 6.92 |
| 1152, to 128^2, nearest | 11.7 | - | - | - | 3.46 |
| 288, 1024^2, copy | 58.1 | - | - | - | 25.5 |

- `whole-lines`: a thread takes eight stored columns, border included, and writes whole 64-byte lines. The border needs no kernel of its own.
- The norm reads a thread's input twice. With all threads at work that is more than the 8 MB of L2, and the second pass reads RAM again. Fewer threads fix it:
  256 registers halve them, and `slm_size` in `.ze_info` limits them further. The kernel uses none of that memory.
- 1024^2 is at the memory limit: 1.81 GB for 288 channels are 26 ms at 69.5 GB/s.
