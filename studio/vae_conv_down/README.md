# vae_conv_down

The halving convolution of the VAE encoder: 3x3 with stride 2, added to the block's shortcut. Its input comes from
[vae_prep_down](../vae_prep_down/README.md). Until 2026-12-25 the encoder ran three kernels for this: `vae_prep` (copy),
`vae_conv` at full size and `vae_down` step 1, which kept every second row and column of the result and added it.

- `parity-planes` ships (`shaders/qwen-image/vae/vae_conv_down`). It is `vae_conv` (`threads-in-step`) with other addresses:
  the input's even and odd columns lie apart, and a column tap ends by moving to the other half of the row. The pixels of
  an output add their terms in the same order, so the result has the old chain's bits.
- `check.cpp` compares the two chains bit for bit and `vae_prep_down` with the CPU, then times them. Run with `IN`, `H`, `W`:
  `check build/ze build/studio ROUNDS`. The same bits at all four engine shapes and at widths, heights and tile counts that
  are no multiples of the kernels' tiles (2x2 up).

Timed 2026-12-25, median of 15, at the encoder's four halvings of a 1024x1024 picture:

| Channels, input | Old: `vae_prep`, `vae_conv`, `vae_down` | New: `vae_prep_down`, `vae_conv_down` | Gain |
|---|---:|---:|---:|
| 96, 1024^2 | 8.36 + 9.36 + 5.83 = 23.5 ms | 9.12 + 5.77 = 14.9 ms | 1.58x |
| 192, 512^2 | 4.22 + 7.18 + 2.93 = 14.3 ms | 4.69 + 3.06 = 7.7 ms | 1.85x |
| 384, 256^2 | 2.13 + 7.87 + 1.45 = 11.4 ms | 2.30 + 3.46 = 5.8 ms | 1.99x |
| 768, 128^2 | 1.10 + 8.86 + 0.73 = 10.7 ms | 1.16 + 3.01 = 4.2 ms | 2.56x |

Together 60.0 ms became 32.6 ms. The whole encoder takes about 0.6 s; it was not timed again end to end.

Not tried: `dpasw` is inherited from `vae_conv`; other splits of the work, other message sizes, and reading the FP32
tensor in the convolution (which would save the copy, but load twice the bytes, three times over).
