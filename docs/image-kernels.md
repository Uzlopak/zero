# Image generation kernels in call order

The order for one Qwen-Image 2.1 Turbo image, as recorded by
[text_gpu_record.cpp](../src/qwen-image/text_gpu_record.cpp),
[dit_gpu_blocks.cpp](../src/qwen-image/dit_gpu_blocks.cpp),
[vae_gpu.cpp](../src/qwen-image/vae_gpu.cpp) and
[vae_gpu_blocks.cpp](../src/qwen-image/vae_gpu_blocks.cpp), and run by
[pipeline.cpp](../src/qwen-image/pipeline.cpp) (state of 2026-12-24).

- Three stages run one after another. Each loads its weights when it starts and
  frees them when it ends.
- Weights are read straight from the SSD, past Linux's page cache, by `TensorReader`
  ([read_ahead.hpp](../src/format/read_ahead.hpp)): the text encoder's a layer ahead
  of their use, the DiT's a block ahead. Only the files' headers go through their mappings.
- `×3` means called that many times in a row.
- Every dispatch waits for the one before it. None overlap, not even Q, K and V.
- Kernels are in `shaders/qwen-image/{text,dit,vae}/`. `dit_rows` and `dit_attn` also
  serve the text encoder; `dit_attn` runs only there.
- The DiT, `text_gemm`, `vae_conv`, `vae_conv_down`, `vae_prep`, `vae_prep_down` and `vae_conv_prep` kernels are
  written by hand and have no `.cl`.

One 1024×1024 image, 8 steps, GPU time from `--trace-graph` (2026-12-24). The image
is the same, byte for byte:

| Stage | Before | Now |
|---|---:|---:|
| Text encoder, 39 tokens | 0.36 s | 0.19 s |
| DiT | 239.7 s | 28.0 s |
| VAE decoder (now: 2026-12-25) | 10.2 s | 1.0 s |

Wall time of the three stages: 272.8 s before, 47.7 s now, of which about 17 s are
loading weights.

The tables are for a picture from text alone; [Editing a picture](#editing-a-picture) adds to them.

## Stage 1: text encoder, once per image

The prompt's tokens go through Qwen3-VL-8B (36 layers, Q8_0 weights). One
layer's dispatches are recorded once for each of two sets of weight buffers and
run 36 times, the sets taking turns: while the GPU runs a layer, the CPU tiles the
next layer's weights into the other set. The buffers are host memory, which the
kernels read as fast as device memory, so nothing is copied.

### Start

| Kernel | Purpose |
|---|---|
| `text_embed` | Decode the tokens' rows of the Q8_0 embedding table |

### Each of the 36 layers, part 1: attention

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_rows` | RMS norm of the residual |
| 2 | `text_pack` | Pack it as INT16 |
| 3 | `text_gemm` ×3 | Q, K and V projections |
| 4 | `text_qkv` | Query and key norms, rotary positions, FP16 attention operands |
| 5 | `dit_attn` | Causal attention; 32 query heads share 8 key/value heads |
| 6 | `text_pack` | Pack as INT16 |
| 7 | `text_gemm` | Output projection |
| 8 | `dit_rows` | Add to the residual |

### Each layer, part 2: feed-forward

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_rows` | RMS norm |
| 2 | `text_pack` | Pack as INT16 |
| 3 | `text_gemm` | Gate and up projections, as one weight |
| 4 | `text_pack` | SiLU(gate) × up, packed as INT16 |
| 5 | `text_gemm` | Down projection |
| 6 | `dit_rows` | Add to the residual |

After the last layer the first 14 tokens (the system prompt) are dropped and the
rest goes to stage 2. There is no final norm.

## Stage 2: diffusion transformer (DiT)

32 blocks. The Turbo file has Q4_K and Q5_K projections, the normal model's file Q8_0;
each type has its own kernels. The normal model runs with `--sigmas flux --steps 40`. The text and the image tokens are handled
in two passes: the text once, then the image once per denoising step, attending
to the text's saved keys and values.

### Text pass, once per image

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_rows` | RMS norm of the text encoder's output |
| 2 | `dit_dense` | Text input projection |
| 3 | `dit_rows` | GELU |
| 4 | `dit_dense` | Second text projection |
| 5 | time embedding | For time 0, see below |
| 6 | `dit_rope` ×2 | Rotary tables of the text and the image |
| 7 | 32 blocks | See below, causal; each block saves its K and V |

With guidance (`--cfg-scale` above 1) there is a text pass for each of the two prompts, and every step runs the image
blocks once against each before `dit_rows` combines the two velocities.

### Then `dit_rows`, once

The noise goes from planar channels to one row per image token.

### Each of the 8 steps

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_dense` | Image input projection |
| 2 | time embedding | For this step's sigma |
| 3 | `dit_dense` | Scale of the final norm |
| 4 | 32 blocks | See below |
| 5 | `dit_rows` | Final LayerNorm and scale |
| 6 | `dit_dense` | Output projection: the velocity |
| 7 | `dit_rows` | Velocity back to planar channels, for checks |
| 8 | `dit_rows` | Euler step: add (next sigma − sigma) × velocity |

After the last step `dit_rows` turns the rows back into planar channels.

### Time embedding

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_rows` | Sinusoidal features |
| 2 | `dit_dense` | First time projection |
| 3 | `dit_rows` | SiLU |
| 4 | `dit_dense` | Second time projection |
| 5 | `dit_rows` | SiLU |
| 6 | `dit_dense` | Modulation: four rows shared by all blocks |
| 7 | `dit_rows` ×5 | 1 + scale and tanh(gate) of them, for `dit_norm_pack` |

### Each of the 32 blocks

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `dit_norm_pack` | Gated add of the block before; LayerNorm and scale; pack as INT16 |
| 2 | `dit_heads_q4k`, `_q5k` or `_q8` | Q, K and V projections, query and key norms, rotary positions, FP16 attention operands |
| 3 | `dit_attn_pack` | Attention to the text's keys, then the image's; pack as INT16 |
| 4 | `dit_proj_q4k`, `_q5k` or `_q8` | Output projection |
| 5 | `dit_norm_pack` | Gated add; LayerNorm and scale; pack as INT16 |
| 6 | `dit_swiglu` (Q4_K) or `dit_swiglu_q8` | Gate and up projections, SiLU(gate) × up, pack as INT16 |
| 7 | `dit_proj_q4k` or `_q8` | Down projection |

The last block's gated add is a `dit_rows` after it. In the text pass the last block
stops after `dit_heads`, as only its keys and values are read again.

### Data between them

- INT16 activations: per 16 tokens and 32 channels 1,152 bytes: 16 scales, 16 sums,
  then high and low bytes of tokens 0-3, 8-11, 4-7 and 12-15.
- Weights: per 64 rows and 32 columns one piece, see `dit_tiles.hpp`. Q4_K nibbles go
  and Q8_0 bytes go to `dpasw` as they are; Q8_0 has no minimum to add.
- Keys and values share a buffer: 8,192 bytes per head and 16 tokens, in the order
  `dit_attn_pack` reads them.
- Positions: `dit_rope` writes a table of cos and sin once per image, for the text
  and for the image.
- `dit_norm_pack` reserves 8 KB of SLM a group that it never uses. That limits the threads: each reads its row three
  times, and with all threads at work the rows no longer fit the L2 cache.

The DiT's weights are tiled once per image, one at a time, into host memory and copied
from there to device memory. This starts as soon as the prompt is tokenized, beside the
text encoder, when both models fit in memory (and not with `--trace-graph`).
Its copies and zero-fills then go to the GPU's copy engine: on the compute queue each one would wait for the encoder
layer that is running.

## Stage 3: VAE decoder, once per image

One recording, from the latent to RGBA pixels. Convolution inputs are FP16 and
outputs FP32, both blocked by 16 channels, [row][group][column][16], with a zero border. `vae_prep`
writes that border itself. `vae_conv_prep` does not and is followed by `vae_border`,
which the tables leave out.

### Start

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_latent` | De-normalize the latent |
| 2 | `vae_conv` | 1×1 convolution (`post_quant`) |
| 3 | `vae_prep` | Copy to FP16 |
| 4 | `vae_conv` | Input convolution, to 1,152 channels |

### Middle: residual block, attention, residual block

The residual blocks are described below. The attention, between them:

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_prep` | RMS norm |
| 2 | `vae_conv` | Q, K and V as one 1×1 convolution |
| 3 | `vae_attn_pack` | Matrix-engine operands |
| 4 | `vae_attn_scores` | Scores of every position against every other |
| 5 | `vae_softmax` | Softmax |
| 6 | `vae_attn_values` | Weighted values |
| 7 | `vae_conv` | 1×1 output convolution, added to the input |

### Five upsampling stages

| Stage | Channels | Upsamples |
|---:|---:|---|
| 0 | 1,152 | yes |
| 1 | 1,152 | yes |
| 2 | 576 | yes |
| 3 | 288 | yes |
| 4 | 144 | no |

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_dup` | Shortcut of the whole stage at twice the size. Stages 0–3 |
| 2 | 3 residual blocks | See below |
| 3 | `vae_prep` | Nearest-neighbour 2× upsampling. Stages 0–3 |
| 4 | `vae_conv` | 3×3 convolution, added to the shortcut. Stages 0–3 |

### Each residual block

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_prep` | RMS norm and SiLU |
| 2 | `vae_conv` | First 3×3 convolution |
| 3 | `vae_prep`, `vae_conv` | 1×1 shortcut, only where the channel count changes |
| 4 | `vae_prep` | RMS norm and SiLU |
| 5 | `vae_conv` | Second 3×3 convolution, added to the input or the shortcut |

With 112 to 288 output channels, at most 288 input channels and a width that is a multiple of 8, `vae_conv_prep` does
steps 2 and 4 in one (`fuses()` in `vae_planes.cpp`): most blocks of stages 3 and 4.

### End

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_prep` | RMS norm and SiLU |
| 2 | `vae_conv` | 3×3 convolution to 4 channels |
| 3 | `vae_rgba` | RGBA8 pixels |

### Large pictures: strips

Below 1024×1024 pixels the decoder runs over the whole picture. From there up it runs stages 2 to 4 and the end over
horizontal strips of 256 rows, one after another (`decoder_strip_rows` in `pipeline.hpp`). Everything before,
the attention included, still runs once over the whole latent.

- Stage 2 is the first that narrows, so its first block only reads its input, which the strips share.
- Each strip takes 12 more rows of that input on either side (48 output rows), which is as far as the convolutions behind
  it reach. Convolution inputs have a zero border, so a strip's edge rows come out wrong, and those are the extra ones:
  the bytes are those of the whole picture. The test fails with one row less.
- Whole, the memory grows with the picture, and the largest tensor passes the driver's 4 GB limit for one allocation at
  about 3.7 megapixels.
- The attention's scores take their turn in the shared working memory. Where that needs more than 4 GB, the first block
  is as large as the driver allows and takes most tensors; before, each large one got a block of its own.
- Thinner strips save little more and cost time: at 2048×2048, 128 rows took 5.7 GB and 8.9 s against 6.1 GB and 6.8 s,
  and 64 rows took more memory again.
- A convolution's weights are packed once, for all strips. The pipeline gives its decoder up to `create`, which releases
  the 1 GB of weights in ordinary memory as soon as the GPU has them, before the large block is allocated.

The real decoder on a random latent, one run each. Strips gave the bytes of the whole picture at the three sizes that
were decoded both ways (1024×1024, 1280×1280, 1920×1088). Past about 3.7 megapixels the whole picture does not fit.

| Size | Whole: GPU memory, decode | Strips | In strips: GPU memory, decode |
|---|---|---:|---|
| 1024×992 | 3.4 GB, 1.0 s | | |
| 1024×1024 | 3.5 GB, 1.0 s | 4 | 2.1 GB, 1.2 s |
| 1280×1280 | 6.0 GB, 1.9 s | 5 | 2.8 GB, 2.2 s |
| 1920×1088 | | 5 | 3.8 GB, 2.9 s |
| 2048×2048 | | 8 | 6.1 GB, 7.0 s |
| 2752×1536 | | 6 | 7.1 GB, 7.0 s |
| 2528×1696 | | 7 | 7.0 GB, 7.1 s |

## Editing a picture

With one to three pictures, two things run before the stages above, and stages 1 and 2 do more
(`look()` in `pipeline.cpp`). Each picture is first resized to whole cells of 32×32 pixels.

### Vision tower, once per picture

Qwen3-VL's vision tower turns the picture into one row for the text encoder per cell, and three sets of
extra features. Its kernels are the engine's `vl_*` ones, listed in `vision_gpu.cpp`. It is loaded once for
all pictures.

### VAE encoder, once per picture

From pixels to the reference latent ([vae_encoder_gpu.cpp](../src/qwen-image/vae_encoder_gpu.cpp)). It takes
about 0.6 s for a 1024×1024 picture.

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_conv` | Input convolution, to 96 channels |
| 2 | five downsampling stages | 96, 192, 384, 768 and 768 channels |
| 3 | residual block, attention, residual block | As in the decoder |
| 4 | `vae_prep`, `vae_conv` | RMS norm and SiLU; 3×3 convolution |
| 5 | `vae_prep`, `vae_conv` | 1×1 convolution with the latent's normalization in its weights; only the means |

Each downsampling stage:

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `vae_down`, mean | Shortcut: the mean of each 2×2 square. The last stage copies with `vae_prep` instead |
| 2 | 2 residual blocks | As in the decoder |
| 3 | `vae_prep_down` | Copy to FP16, the even columns of a row apart from the odd ones |
| 4 | `vae_conv_down` | 3×3 convolution with stride 2, added to the shortcut |

The last stage does not halve: a 1×1 `vae_conv` adds its shortcut.

### Text encoder

The picture's rows replace the prompt's placeholder tokens, and rotary positions count rows and columns there.
After each of the first three layers, one `dit_rows` adds the picture's extra features to its tokens.

A 1024×1024 picture adds about a thousand tokens. `text_gemm` then takes the tokens in passes whose activations
fit the L2 cache, all output rows for one pass before the next (`TextGpu::kPassBytes`).

### DiT

The reference latents join the text in the first pass, so their keys and values are computed once per image.
Step 4 of the text pass above, the second text projection, becomes:

| Kernel | Purpose |
|---|---|
| `dit_dense` | Second text projection, for each run of text between pictures |
| `dit_rows`, `dit_dense` | Each picture: planar latent to rows, then the image input projection |

In its 32 blocks `dit_attn_pack` takes a list of how many keys each token may see: text tokens up to
themselves, a picture's tokens up to the end of their picture.

## Profiling and variants

- `zero image --trace-graph DIR` writes one Mermaid flowchart per stage, with
  GPU time per dispatch.
- Each kernel has a case in `studio/<kernel>/`
  ([kernel-studio.md](kernel-studio.md)).
