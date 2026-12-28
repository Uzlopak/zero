# vae_attn_scores

Attention scores of the VAE decoder: `scores[query][key] = scale * q . k` over `8 T` tokens of 1152 channels, stored as `T` tiles
of 8 rows and `G = 72` channel groups. `T` = latent rows x (latent columns rounded up to 8) / 8: 32 (256px), 128, 288,
512 (1024px), 550 (1328x800), 1152 (1536px), 2048 (2048px). The softmax reads the scores next.

## Ships: `tiles4x4-dpasw-ahead-pairs4` (2026-12-27)

In `shaders/` and in `vae_gpu_blocks.cpp` with the grid below. `shipped-simd8` is the kernel before it.

Studio, 2026-12-27, same bits as shipped at every shape. Medians of one run of the winner against shipped (30 rounds, 10 at
1536px, 4 at 2048px, `--variants` holding only the winner); GPU clock swings move single medians by up to 10 %.

| Picture | `T` | shipped ms | winner ms | speed (p10-p90) |
|---|---:|---:|---:|---|
| 256px | 32 | 0.102 | 0.068 | 1.51x (1.47-1.53) |
| 512px | 128 | 0.983 | 0.304 | 3.24x (3.06-3.31) |
| 768px | 288 | 3.76 (3.03 in another run) | 1.12 (same in both) | 2.7x and 3.4x in two runs |
| 1024px | 512 | 31.5 | 2.03 (1.93-2.09) | 15.7x (14.9-16.3) |
| 1328x800 | 550 | 41.0 | 2.36 (2.25-2.44) | 17.6x (16.7-18.2) |
| 1536px | 1152 | 372 | 8.91 | 41.6x (41.3-42.1) |
| 2048px | 2048 | 1177 | 29.8 | 39.9x (38.1-39.9) |

What it does, against the shipped kernel (128 GRF, one thread a query tile and key tile, grid `{T, T}`):

- **Blocks the query tiles.** The shipped grid sweeps all query tiles for every key row: 2.06 GB read at 1024px, 80 GB at
  2048px (`q` and `k` are 9.4 and 38 MB). Blocks of 256 query tiles: 37 MB read at 1024px, 478 MB at 2048px.
- 256 registers. A thread takes 4 query tiles x 4 key tiles with `dpasw.8x8` (threads 2n and 2n + 1 load four query rows each)
  in `{Atomic}` macros of four, and loads one channel group ahead into a second register set.
- A group is four such pairs (64 threads) that read the same key tiles.
- A query row of the four key tiles is one 128-byte store (`d32x32t`). `T < 4` takes a `d64x4t` path.

Host side (`src/qwen-image/vae_gpu_blocks.cpp`):

    const uint32_t rows=(tiles+15)/16;                 // query tiles in sixteens, one thread group each
    const uint32_t passes=(rows+17)/18, block=(rows+passes-1)/passes;
    dispatch("vae_attn_scores",scores,{block,(tiles+7)/8,passes},{...same args...},64);

The kernel finds its query tiles from grid x + z * group_count.x, so grid x is the block width. Groups and pairs past the end
jump out. Arguments are unchanged; `.ze_info` adds the driver's `group_count` payload argument and `reqd_work_group_size` 64.
Copy the dump (`.text.*.asm`, `.ze_info` and the other sections) to `shaders/qwen-image/vae/vae_attn_scores/`.

The shipped stage of every studio case (`bench/`, `tests/`) has this grid and group
`[64, 1, 1]`: they say `{T, T, 1}` with group 8, which the new binary must not get. `shipped-simd8` keeps `{T, T}` and group 8.

What the formula picks, and the same binary with blocks of 16 rows against it (scores followed by the softmax, two runs,
`vae_softmax` itself level):

| `T` | grid | with 16 rows | scores ms, 16 rows -> formula | sum of the two |
|---:|---|---|---|---|
| 32 | `{2, 4, 1}` | the same | | |
| 128 | `{8, 16, 1}` | the same | | |
| 288 | `{18, 36, 1}` | `{16, 36, 2}` | 0.81-0.85 -> 0.76-0.79 (7 % faster) | 2 % faster |
| 512 | `{16, 64, 2}` | the same | | |
| 550 | `{18, 69, 2}` | `{16, 69, 3}` | 2.38-2.41 -> 2.31-2.34 (3 %) | 1 % |
| 1152 | `{18, 144, 4}` | `{16, 144, 5}` | 9.09 -> 8.98-9.00 (1 %) | 0.5-0.7 % |
| 2048 | `{16, 256, 8}` | the same | | |

The studio cases give `tiles4x4-dpasw-ahead-pairs4` this grid (`T = 273`: blocks of 16, for a second pass); the table above and
the store and SLM variants were timed with blocks of 16.

## Variants, in the order built

1024px medians. Every one gives the shipped bytes.

| Variant | What it changes | ms |
|---|---|---:|
| (shipped), `shipped-simd8` | - | 31.5 |
| `dpasw-pairs` | two threads a group share the query rows (`dpasw`), shipped grid | 32.9 |
| `tile-blocks` | shipped code, only the grid: `{64, T, T / 64}` (`T` a multiple of 64) | 11.5 |
| `tiles4x4-dpasw` | 4 x 4 tiles a thread, `dpasw`, blocked, 256 GRF | 2.45-2.76 |
| `tiles4x4-dpasw-macro` | + `{Atomic}` macros | 2.39-2.47 |
| `tiles4x4-dpasw-ahead` | + next channel group loaded ahead | 1.97-2.15 |
| `tiles4x4-dpasw-ahead-pairs2` / `pairs4` / `pairs8` | 2 / 4 / 8 pairs a group | 1.95-2.08 / 1.93-2.15 / 1.98-1.99 |
| `pairs4-store-l1s`, `pairs4-store-l1uc` | store cache setting 6 / 2 on `pairs4` | 1.93-2.17 / 1.93-2.11 |
| `pairs4-slm32k`, `pairs4-slm64k` | `slm_size` on `pairs4`, fewer threads a core | 3.32 / 5.47 |
| `tiles2x2-dpasw-ahead-pairs4` | 2 x 2 tiles a thread, four times the threads, for few tiles; 64-byte stores | (below) |

- `dpasw-pairs` alone (2026-12-26) reads more, not less (2.24 GB against 2.06): the grid order was the fault.
- `pairs2` is 4 % ahead of `pairs4` at 256px (0.065 against 0.068 ms) and behind at 1024px. `pairs8` is 3 % behind at
  1328x800 and 2048px.
- Store cache settings: level with the default at 1024px, 9-12 % slower at 1328x800 in one run.
- Block width, `pairs4` at 1024px (query tiles a block: ms): 64: 2.34, 128: 2.07, 192: 2.13, 256: 1.98, 320: 2.01,
  384: 2.42, 512 (all): about 6. Read MB: 86 / 51 / 43 / 37 / 43 / 91.

## What sets the pace

At 1024px `scores` is 67 MB of writes plus 37 MB of reads, 104 MB in 1.93 ms (54 GB/s). Copies of `tiles4x4-dpasw-ahead`
(wrong results, not kept here): without stores 1.93 ms, without `dpas` 2.02 ms, against 2.09 in that run; without `dpas` and
with the load addresses standing still (3 MB read) 1.16 ms. So the memory traffic sets it, mostly the writes, which are the
output itself. Counters for `tiles4x4-dpasw-ahead`: 75 % stall, 18 % XMX.

## Few tiles: 2 x 2 a thread

At 256px only 64 threads of `pairs4` run. `tiles2x2-dpasw-ahead-pairs4` runs 256, and gains little. 72 channel groups, 50 rounds,
two runs, ms:

| `T` | shipped | `pairs4` | `tiles2x2` | `tiles2x2` against `pairs4` |
|---:|---:|---:|---:|---|
| 32 (256px) | 0.101 | 0.067-0.068 | 0.063-0.064 | 1.06x |
| 64 | 0.246-0.300 | 0.111-0.142 | 0.123-0.157 | 0.90x |
| 96 | 0.43 | 0.153-0.161 | 0.208-0.213 | 0.74x |
| 128 (512px) | 0.98 | 0.30-0.31 | 0.456 | 0.67x |

13 us of each time are the empty dispatch. Four times the threads with a quarter of the work each gave 6 % at `T = 32`, so the
72 steps a thread runs one after the other set the time there, not the number of threads. Not worth a second kernel picked by
shape (4 us a picture).

## Proof

- `tests/edges-*.yaml` (T 1, 3, 4, 5, 6, 9, 17, 33, 67, 129, 273, 289; G 0-5, 7 and 72; 273 and 289 take two passes, the last
  one short), `tests/pairs.yaml`, `tests/vae_attn_scores.yaml`:
  all variants, three rounds, 210 of 210 rows `same` each time. The reference case stays `loose` with error 1.2e-06, as shipped.
- Every bench shape, with the formula's grid: `tiles4x4-dpasw-ahead-pairs4` and `tiles2x2-dpasw-ahead-pairs4` `same`.
- 4 GiB boundary (`--boundary 1`, winner in the kernel's place): T/G 3/2, 5/3, 129/72, 550/72, no buffer named.
- `check_ze_waits`, `check_ze_pointer`, `check_ze_carry`, `pair_jumps.py --jmpi` on every variant: clean. The pair variants have
  one jump on `thread >> 1`, equal in the two threads of a pair.
- Not run: the model (`zero`, `zero bench`), ctest, a stress run beside other dispatches.

## Not tried

- Loading two channel groups ahead for few tiles (see above; at 256px 55 of the 68 us are above the empty dispatch).
- 128 registers with smaller tiles a thread; other splits than 4 x 4.
- Fusing with the softmax: the 67 MB of scores are written here and read back next.
