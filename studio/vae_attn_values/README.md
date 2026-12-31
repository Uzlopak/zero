# vae_attn_values

Attention values of the VAE: `out = p v`, 4,096 tokens and 1,152 channels at 1024x1024. Decoder and encoder run it once a
picture.

## What ships (2026-12-27)

Two threads a group. Thread t takes channel group `2 * group_y + t`, and each thread takes two query tiles, so that a
value block is loaded once for both. The two threads share each tile's weight rows (`dpasw`).

- Grid `{block, (groups + 1) / 2, tiles / block}`, group 16. A group is number `u = x + z * (groups along x)` and takes
  tiles `2u` and `2u + 1`; groups past half the tiles end at once. An odd last tile is done twice (same bytes).
- The kernel counts the tiles as `group_count.x * group_count.z`, so `block` must divide them. The engine takes the
  largest divisor up to 32 (`vae_gpu_blocks.cpp`). A block of x groups meets every channel group before the next does:
  its weights stay in the L2.
- Two loops, chosen from the key groups and the block. One loads the **values** of the next key group ahead and still
  waits for the weights; it takes up to 224 key groups, and up to 384 with a block of 12 tiles or more. The other waits
  for both. See "Why loading ahead can lose".
- The arguments did not change.
- `vae_attn_values.cl` is the reference implementation. It computes the same result with the old work split.

The tiles of a picture are `height / 16 * ceil(width / 128)`, so the block is small for some formats (1184x800: 518
tiles, block 14).

| Picture | tiles | block | before | shipped | factor |
|---|---:|---:|---:|---:|---:|
| 256x256 | 32 | 32 | 0.074 ms | 0.060 ms | 1.2x |
| 512x512 | 128 | 32 | 0.444 ms | 0.29 ms | 1.5x |
| 768x768 | 288 | 32 | 3.55 ms | 0.90 ms | 3.9x |
| 1024x1024 | 512 | 32 | 34.4 ms | 3.36-3.38 ms | 10.2x |
| 1328x800 | 550 | 25 | 39.8 ms | 4.06 ms | 9.8x |
| 1536x1536 | 1152 | 32 | 179 ms | 23.5 ms | 7.6x |
| 2048x2048 | 2048 | 32 | 560 ms | 158-165 ms | 3.5x |

Studio, same bytes at every size. "Before" and "shipped" are from separate runs of the same day; 2048 is noisy.

## Variants

| Variant | What it changes | 1024 px |
|---|---|---:|
| `shipped-simd8` | the kernel before | 34.4 ms |
| `dpasw-pairs` | two channel groups a thread group, weights shared (`dpasw`) | 17.9 ms |
| `tile-blocks` | grid `{block, groups, tiles / block}`: a block of tiles at a time | 6.59 ms |
| `dpasw-pairs-tile-blocks` | both | 6.09 ms |
| `...-macro` | the two `dpasw` as one `{Atomic}` macro | no difference |
| `...-wide-loads` | a value block in one message of 256 bytes | no difference |
| `...-load-ahead` | one key group ahead, two register sets | 5.1 ms |
| `two-tiles` | two tiles a thread, waits for each step's loads | 4.48 ms |
| `walk-addresses` | the same; addresses stepped instead of computed (16 scalar instructions become 8) | no difference |
| `two-tiles-load-ahead` | two tiles a thread, always one group ahead | 3.67 ms, 3x slower at 1536 |
| `switch-at-288` | both loops, ahead up to 288 key groups whatever the block | 3.65 ms |
| `both-ahead-by-block` | the same, ahead up to 208, or 288 with a block of 24 or more | 3.65 ms |
| `load-ahead-values` | only the values one group ahead | 3.37 ms, 2x slower at 1536 |
| `load-ahead-weights` | only the weights one group ahead | 3.70 ms, 2x slower at 1536 |

Block widths at 1024 px for `dpasw-pairs-tile-blocks`: 8: 6.96, 16: 6.83, 32: 6.43, 64: 6.15, 128: 7.57 ms.

## Findings

- The memory traffic came from the grid order, not from the kernel: each channel group read all weights again. In blocks of
  tiles the kernel reads 119 MB a call instead of 2,353.
- After that only the loads set the pace (copies of the two-tile kernel, 1024 / 1536 px): 4.50 / 24.4 ms as is, 4.32 / 24.9
  ms without the `dpasw`, 1.38 / 5.8 ms without the loads. Memory is not the limit (165 MB a call at 1024); the threads
  wait for the caches. The value rows are most of what a thread loads, hence two tiles a thread.
- Load-ahead: `send`s read their address registers late. The first version rewrote them for the next step and gave wrong
  values at 1024 px that changed from run to run, while every small case was exact. `check_ze_waits` does not see this.
  Each register set has its own address registers.

## Why loading ahead can lose

**Where it loses, it reads 2 to 4 times as much from memory** (counters, MB a call; "both" loads weights and values
ahead):

| key groups, block | waits | both | values only | weights only |
|---|---:|---:|---:|---:|
| 256, 16 | 211 | 214 | 225 | 202 |
| 256, 32 | 166 | 138 | 164 | 146 |
| 256, 64 | 204 | 368 | 207 | 323 |
| 256, 128 | 341 | 939 | 337 | 683 |
| 400, 32 | 476 | 1367 | 659 | 618 |
| 576, 32 | 1240 | 4876 | 3348 | 3353 |

- The rows in use at one time set it. 512 thread groups are at work: with block `B` they are on `2 B` tiles of weights
  and `2 x 512 / B` of the 72 channel groups of values (all of them below B = 15). At B = 32 that is 32 KB a key group,
  so it reaches the 8 MB L2 at 256 key groups. Blocks 64 and 128 were run as a test of this: at 256 key groups they need
  more, and loading ahead lost there as predicted.
- With only one side moving (the other address held still, output wrong, bytes counted) waiting and loading ahead read
  about the same; only together do they overflow (475 against 205 MB at 256 key groups, block 8).
- Once the rows do not fit, what counts is how far apart the threads drift. Threads that wait for a load move as a pack
  and share each line. Loading ahead takes that brake away. **This last step is inferred** from the table (a loop reads
  less the more it waits, and waiting for the weights is enough where the weights are the larger part); the spread of
  the threads was not measured.
- Fewer threads at work (`slm_size`) did not help: it lowered what the loop that loads ahead reads, not to the level of
  the one that waits, and made the latter read more.

The limits of the switch are measured points, not this estimate. Factor of loading the values ahead against waiting:

| key groups | block | factor | key groups | block | factor |
|---:|---:|---:|---:|---:|---:|
| 144 | 32 | 1.33 | 282 | 12 | 1.00 |
| 172 | 8 | 1.23 | 296 | 16 | 1.01 |
| 185 | 10 | 1.24 | 305 | 10 | 0.81 |
| 212 | 8 | 1.11 | 324 | 27 | 1.06 |
| 236 | 8 | 0.98 | 329 | 14 | 0.97 |
| 246 | 12 | 1.08 | 336 | 32 | 1.07 |
| 256 | 8 | 0.85 | 352 | 32 | 1.04 |
| 256 | 32 | 1.29 | 384 | 32 | 1.00 |
| 258 | 12 | 1.04 | 400 | 32 | 0.96 |
| 265 | 10 | 0.92 | 576 | 32 | 0.52 |

Left on the table: at 256x256 (16 key groups) the loop that loads both was faster, 0.052 against 0.060 ms; a third loop
for it was not built.

## Not tried

- More than two tiles a thread (needs 256 registers): four would load 256 bytes a tile and step instead of 384.
- A block above 32 where the tiles divide badly (507 tiles: 13 now, 39 would be possible).
- A soak in the model (the load order changed).

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops nine `mov`s into `r6` and `r8` that were overwritten or never read. The `F@2` of the `mach`
lines was there for one of those reads; it is left as it is.
Same bits on every `bench/` and `tests/` case.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
