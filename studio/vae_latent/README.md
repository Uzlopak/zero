# vae_latent

The first dispatch of the VAE decoder: the planar latent times each channel's deviation plus its mean, as FP16 in
the blocked layout. Status, 2026-12-24: read and planned; nothing built or timed.

## Where it runs

Once per image, in `vae_gpu.cpp`. 64 channels, a latent of image side / 16 each way. A thread takes eight pixels of
one row and one channel: grid (width / 8, height, channels).

| Image | Threads | Read | Written | Floor at 69.5 GB/s |
|---|---:|---:|---:|---:|
| 512x512 | 8,192 | 0.26 MB | 0.15 MB | 6 us |
| 1024x1024 | 32,768 | 1.05 MB | 0.56 MB | 23 us |

One 1024x1024 image took 261 s, so nothing done here can show in that.

## The shipped kernel

About 50 instructions and four loads or stores a thread:

- eight floats of the latent, gathered one address a lane although they are contiguous;
- the channel's mean and deviation, one float each;
- eight halves stored 32 bytes apart, as a pixel's 16 channels lie together.

## Variants to build

Only `shipped-simd8`, an unchanged copy, exists.

- `block-load`: the row of the latent as one block read. Widths that are no multiple of 8 then read past the row,
  into values that are not stored.
- `channel-group`: a thread takes eight pixels by 16 channels, so its stores are 256 contiguous bytes and there are
  16 times fewer threads. Same arguments, grid (width / 8, height, channels / 16).

## Cases

`tests/vae_latent.yaml` against the CPU reference; `bench/512.yaml` and `bench/1024.yaml` at the engine's shapes.
