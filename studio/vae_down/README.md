# vae_down

The shortcut of the VAE encoder's downsampling blocks. Step 0 writes the mean of each 2x2 square; step 1 adds x to y at the odd rows and columns.

- `block-messages` ships (`shaders/qwen-image/vae/vae_down`). It is the first version, written by hand; no other was built.
- `tests/` checks it alone against `reference/`, bit for bit: the mean, the mean into the odd channels, the add, and a width of 12.
- Timed 2026-12-25 at the encoder's first halving, 96 channels from 1024x1024 (`bench/`, three runs of 20): the mean 7.33 ms at 69 GB/s,
  the add 5.89 ms. The add reads only every second row of x, so it moves 404 MB, also 69 GB/s. Both are at the memory limit: a better
  kernel cannot be faster.
- The engine no longer runs step 1, the add. Its full-size convolution and this add were replaced by `vae_prep_down` and
  `vae_conv_down`, a convolution with stride 2 that adds the shortcut itself ([vae_conv_down](../vae_conv_down/README.md)).
  The kernel keeps the step, and `tests/add.yaml` still checks it.
