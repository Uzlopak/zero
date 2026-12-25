# vae_down

The shortcut of the VAE encoder's downsampling blocks. Step 0 writes the mean of each 2x2 square; step 1 adds x to y at the odd rows and columns.

- `block-messages` ships (`shaders/qwen-image/vae/vae_down`). It is the first version, written by hand; no other was built.
- `tests/` checks it alone against `reference/`, bit for bit: the mean, the mean into the odd channels, the add, and a width of 12.
- Timed 2026-12-25 at the encoder's first halving, 96 channels from 1024x1024 (`bench/`, three runs of 20): the mean 7.33 ms at 69 GB/s,
  the add 5.89 ms. The add reads only every second row of x, so it moves 404 MB, also 69 GB/s. Both are at the memory limit: a better
  kernel cannot be faster.
- What could go is the work itself. `vae_down`'s add keeps every second row and column of a convolution computed at full size, at all four
  halvings. A strided convolution that adds the shortcut itself would compute a quarter as much and drop the add. Not built: the whole
  encoder takes about 0.62 s of an edit of about a minute, and the convolution is only a part of that.
