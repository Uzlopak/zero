# vae_down

The shortcut of the VAE encoder's downsampling blocks. Step 0 writes the mean of each 2x2 square; step 1 adds x to y at the odd rows and columns.

- `block-messages` ships (`shaders/qwen-image/vae/vae_down`). It is the first version, written by hand; no other was built or timed.
- Checked only through the whole encoder (`qwen_image_vae_gpu_test`): relative rms 3.7e-4 to 4.3e-4 against the CPU reference on small random
  weights, 5.4e-3 with the real weights at 256x256.
- The whole encoder takes about 0.62 s at 1024x1024. This kernel's share was not measured.
- Missing: a case for the kernel alone.
