# vae_prep_down

The FP16 input of `vae_conv_down`: a copy of the block's FP32 output that keeps the even and the odd columns of a row
apart. The convolution has stride 2, so each of its three column taps then reads neighbouring pixels.

- `block-messages` ships (`shaders/qwen-image/vae/vae_prep_down`). It is the first version, written by hand; no other was
  built. A thread loads 16 pixels with two 512-byte messages and stores 8 even and 8 odd ones.
- `tests/` checks it alone against `reference/`, bit for bit. `../vae_conv_down/check.cpp` checks it with the convolution.
- Times are in [vae_conv_down](../vae_conv_down/README.md). It takes what `vae_prep`'s copy of the same tensor takes
  (9.1 and 8.4 ms at 96 channels, 1024x1024), 66 GB/s: memory sets the pace.
