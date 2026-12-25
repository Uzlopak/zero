# text_gemm

The text encoder's projections (Q8_0 weights, INT16 activations): six a layer, 217 MB of weights, 36 layers.
For a picture from text alone it takes 0.24 s of a 276 s image at 1024 x 1024 (`zero image --trace-graph`, 2026-12-24). With
input pictures the prompt has thousands of tokens and it was 18.6 s of an edit with three (`token-passes` below).

## `token-passes` (2026-12-25)

A prompt with pictures has about 1,100 tokens a 1024x1024 picture, and `loads-ahead` then slowed down far more than the token
count grew: 510 ms a layer at 3,072 tokens. The grid's x is the block of 64 tokens and goes by fastest, so all token blocks
were in flight together, and every block of 32 output rows read all their activations again: 26 MB at 3,072 tokens, against
an L2 cache of 8 MB. Gate and up alone read 768 times that, 19.7 GB, which at 69.5 GB/s is the 280 ms measured.

`token-passes/kernel` is `loads-ahead` with a third grid dimension: the token blocks are taken in passes, all output rows for
the blocks of one pass, then the next. The pass size is a new argument, so the folder is not under `variants/`. It gives the
bits of `loads-ahead`. A layer in ms, `timing/layer.cpp` with `mb=X` (X MB of activations a pass), median of 7:

| Tokens | `loads-ahead` | 2 MB | 4 MB | 7 MB |
|---:|---:|---:|---:|---:|
| 512 | 10.4 | 12.8 | 13.2 | 10.1 |
| 1,024 | 40.2 | 25.3 | 23.1 | 22.2 |
| 3,072 | 510.7 | 78.5 | 66.0 | 65.0 |

A second run for the pass size, in ms:

| Tokens | `loads-ahead` | 4 MB | 6 MB | 7 MB |
|---:|---:|---:|---:|---:|
| 768 | 21.9 | 18.4 | 20.0 | 18.0 |
| 896 | 30.0 | 20.0 | 19.7 | 20.9 |
| 1,536 | 145.7 | 34.5 | 32.8 | 33.0 |

7 MB ships (`TextGpu::kPassBytes`); passes were never slower than `loads-ahead` from 512 tokens on.
Passes that are too small read the weights once more each, hence the loss with 2 and 4 MB at 512 tokens. The DiT's `dit_proj_*`
and `dit_swiglu` already take their tokens in passes of 512.

## State (2026-12-24)

`loads-ahead/kernel/` is written by hand and ships since 2026-12-24, with `text_pack` (the old `dit_pack` with the new order of the bytes). "shipped" below is the old kernel,
now in `studio/_archive/text_gemm`; both give the same bits. The cases in `tests/` and `bench/` belong to the old one. In an image of 39 tokens it takes 164 ms instead of 284.

A layer in ms, the median of 9 rounds, four layers with their own weights, without `dit_pack` (`timing/layer.cpp`):

| Tokens | shipped | `paired-dpasw` | `loads-ahead` | shipped / `loads-ahead` |
|---:|---:|---:|---:|---:|
| 8 | 3.37 | 3.32 | 3.22 | 1.04 |
| 16 | 3.64 | 3.68 | 3.28 | 1.11 |
| 32 | 5.31 | 4.95 | 3.36 | 1.58 |
| 64 | 9.15 | 8.18 | 3.98 | 2.30 |
| 128 | 17.14 | 10.23 | 4.49 | 3.82 |
| 256 | 25.69 | 17.39 | 6.53 | 3.94 |
| 512 | 41.98 | 31.49 | 11.58 | 3.63 |

Reading the weights alone takes about 3.1 ms at 69.5 GB/s, so up to 32 tokens nothing is left to gain. A second run with 15 rounds gave
3.36, 3.64, 4.04, 5.41 and 10.34 ms for 32 to 512 tokens.

## What set the pace

The shipped kernel asks for the activations of 8 tokens and waits for them, about 1,500 clocks, before each matrix step. Its threads were stalled 94 %
of the time at 32 tokens. Copies of `paired-dpasw` with a part removed, speed at 32 / 256 tokens: without the activation loads 1.40x / 2.35x, without the
weight loads 2.16x / 1.54x, without any loads 5.6x / 3.1x.

## `loads-ahead`

- Two threads a group, 16 rows each, up to 64 tokens, EU fusion on, `dpasw`. Grid `(ceil(m / 64), n / 32)`, group 16; `n` must be a multiple of 32.
- The activations of all 64 tokens stay in registers. Each group of 8 tokens is loaded again for the next 32 columns as soon as its last product is there,
  and the next weights as soon as the last product of the step is. The last step loads nothing.
- Weights: per 16 rows and 32 columns 16 scales, then rows 0-7, then rows 8-15 (one 512-byte load instead of two).
- Activations: per 8 tokens and 32 columns the high and low bytes of tokens 0-3, then of tokens 4-7, so that a thread's half is one 256-byte load.

Copies with one change, time of `loads-ahead` / time of the copy:

| Tokens | 32 | 64 | 128 | 256 | 512 |
|---|---:|---:|---:|---:|---:|
| nothing compacted (28.2 KB instead of 25.2) | 1.000 | 0.996 | 0.990 | 0.962 | 1.003 |
| waits and address additions compacted too (24.7 KB) | 1.002 | 0.998 | 0.999 | 0.992 | 1.000 |
| no weight prefetch | 1.005 | 1.003 | 0.973 | 0.982 | 0.983 |
| prefetch 4 steps ahead instead of 8 | 1.003 | 0.999 | 1.002 | 0.998 | 0.998 |
| prefetch 16 steps ahead | 1.002 | 0.999 | 0.999 | 1.002 | 1.007 |
| weight loads past L1 (`0x2304F700`) | 1.004 | 1.001 | 0.997 | 0.993 | 0.983 |

`ocloc` cannot compact the integer `mad` with 256. Without any loads in the loop it is 1.82x, 1.44x and 1.42x as fast at 128, 256 and 512 tokens, so memory
still costs time there.

## Variants with the shipped layouts

Both are the compiler's assembly with two threads a group, 16 rows each, EU fusion on, and the same grid.

- `paired`: nothing else. 3.75, 4.90, 7.84, 9.76, 16.56, 33.14 ms at 16 to 512 tokens (shipped in that run: 3.63, 5.39, 9.46, 17.09, 25.84, 42.12).
- `paired-dpasw`: each thread loads half of the activations and runs `dpasw`. 3.68, 4.99, 8.06, 9.84, 15.77, 31.01 ms in the same run.
- Prefetching the weights 2, 4 or 8 steps ahead in `paired-dpasw` gave nothing.

## Checks

- `loads-ahead`: no wrong value against the shipped kernel at 24 token counts from 1 to 511 (`C=3` and `C=6`), all six projections. A copy with one
  wrong token scale was caught. `check_ze_carry.sh`, `check_ze_pointer.sh` and `find_missing_waits.py` find nothing.
- `paired` and `paired-dpasw`: the shipped bits in the test case, in two bench cases and in `timing/layer.cpp`.
- Not done: buffers across a 4 GiB boundary, a run with other kernels beside it, a run in the model.

`timing/layer.cpp` converts the inputs for versions marked `:halves`. The build script skips `loads-ahead/`: copy the folder to `build/`, assemble it there with
`ocloc asm -file text_gemm.bin -dump COPY -device arl-h`, and read what it prints.

    T="32 128" C=2 build/tail/text_layer 9 shipped=build/ze:16:8 ahead=COPY:32:16:halves

## To ship it

- `tile_q8` has to write the new weight order (on the CPU; `text_gpu.cpp` calls it for each layer when it loads the weights).
- `dit_pack` also feeds `dit_gemm`. Either both kernels take the new activation order, or the text encoder gets its own pack kernel.
