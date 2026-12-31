# q8_xmx_row

Q8_0 projections for one token on the matrix units. Cases: `studio/q8_xmx/tests/q8_xmx_{row,row_dstart,one_token}.yaml`. `decode_projection_bench OLD_ZE NEW_ZE q8` compares bits and time of two kernel folders.

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`.
Only the path for 512 channels and 2,048 rows (`Dloop`) wasted them, and it also cleared the 28 registers of the unused rows. The general path needs
all eight rows: each belongs to its own 32 channels.
Same bits, same speed: three runs of `decode_projection_bench`, 512 x 2,048: 1.000-1.006x, no more than an unchanged copy varies.

## Loads ahead and larger groups (2026-12-24): not shipped

Same bits. Three runs of 40 rounds with the order swapped every round; an unchanged copy varies 0.992-1.004x:

| Channels x rows | Shipped | `short-path-ahead` | `group-of-sixteen-threads` |
|---|---:|---:|---:|
| 512 x 2,048 | 18.2 us, 61 GB/s | 0.986-0.988x | 0.998-0.999x |
| 2,048 x 512 | 18.3 us, 61 GB/s | same code | 0.998-1.001x |
| 2,048 x 128 | 6.5 us, 43 GB/s | same code | 0.986-0.991x |
| 256 x 40 | 3.6 us | same code | 1.012-1.022x |
| 4,096 x 2,048 | 129 us, 69 GB/s | same code | 0.998-1.000x |
| 2,048 x 8,192 | 250 us, 71 GB/s | same code | 0.996-0.998x |

- `short-path-ahead`: the 512 x 2,048 path loads the next 64 channels while it multiplies the current ones. The longer code costs more than the waits.
- `group-of-sixteen-threads`: 16 threads a group instead of 4. 256 x 40 is a test shape; no projection of the engine is that small.
- Shipped: the 512 x 2,048 path does eight rows a thread, but the engine started groups for one row a thread, 512 instead of 64. The other 448 ended at
  once. Without them the shape takes 1.005-1.009x.
- Shipped: `k` = 0 returns at once.

## Alternating loads (2026-12-24): `weights-first-loads` replaced

As in `studio/q8_xmx_verify/README.md`: all threads read the same activations, and loading the weights first made them ask at the same moment. Now the two
alternate in the general path. Only the order of the lines changed, same bits. GPU time over the old order: 1.01x (4,096 x 2,048), 1.00x (2,048 x 8,192),
1.02x (2,048 x 512). The gain is small because this kernel already reads about 69 GB/s, the memory limit. The path for 512 channels and 2,048 rows
kept its order: four other orders were 0.1-1.4 % slower there.

## Threads in pairs (2026-12-24): `paired-threads` not shipped

Without `require_disable_eufusion: true` the bits are the same, but it is slower in all four shapes: 0.98x (4,096 x 2,048), 0.99x (2,048 x 8,192),
0.98-0.99x (2,048 x 512), 0.98x (512 x 2,048).

Why: a copy without loads was 1.43x faster in pairs at 2,048 rows and 1.69x at 8,192, so the arithmetic gains, but it is only 9 of 66 us and
27 of 248 us. The copy with only the loads was 1-2 % slower in pairs from 1,024 rows on, as in the whole kernel. With alternating loads pairs win only at
2,048 x 512 (1.03x) and lose 0.6-3 % elsewhere.

## 64-bit pointers and inline arguments (2026-12-25): `a64-compact-wl1` wins, not yet shipped

Harness: `build/decode-tune/A/proj` (engine grids, 16 dispatches a batch with barriers, fresh weights each, 30 rounds), three runs, all alone. Speed over
the shipped kernel; every variant has the same bits at the four shapes and in the three test cases.

| Channels x rows (calls a token) | 2,048 x 512 (100) | 512 x 2,048 (40) | 4,096 x 2,048 (40) | 2,048 x 8,192 (10) |
|---|---:|---:|---:|---:|
| Shipped, us | 18.7-19.5 | 18.0-20.1 | 126.8-127.2 | 246.3-247.9 |
| `a64-compact-wl1` | 1.059-1.066x | 1.069-1.085x | 1.006x | 1.001-1.004x |
| `a64-compact` | 1.055-1.067x | 1.061-1.079x | 1.005-1.007x | 1.001-1.004x |
| `a64-inline` | 1.058-1.067x | 1.073-1.077x | 1.005-1.007x | 1.002x |
| `inline-args` (surfaces) | 1.023-1.031x | 1.014-1.018x | 1.002-1.003x | 1.000-1.001x |
| `weights-l1-uncached` (surfaces) | 1.001-1.008x | 1.003-1.009x | 1.000-1.002x | 1.000-1.001x |
| `store-stream` (surfaces) | 0.998-1.003x | 0.985-0.990x | 1.000-1.001x | 1.000-1.001x |
| `shared-rows-dpasw` | 0.991-0.998x | 0.968-0.972x | 0.996-0.997x | 0.990-0.991x |

- Winner: about 0.19 ms a token of 10.5. The two large shapes read 70-72 GB/s with their scales: memory sets the pace.
- A dispatch costs a fixed part: 256 x 512 (one panel) takes 5.82 us shipped, 4.58 us with pointers (one run, 20 rounds). `inline-args` shows that about
  half of the difference is the cross-thread load, the rest the surfaces.
- Winner also exact with its buffers across a 4 GiB boundary (`--boundary 1` runs only `--kernels`, so it was run as the kernel itself). No GPU reset.
- `{Compacted}` (`a64-compact`, 10,192 to 9,184 bytes): no measurable change.
- `shared-rows-dpasw`: `dpasw` needs the shared operand repeated, so the activations become the repeated operand and the weights the per-lane one (one
  gather a panel); EU fusion on. A thread loads four of the eight 32-channel activation blocks, but they lie 512 bytes apart: eight 32-byte loads a panel
  instead of two gathers. The activations are 4 KB a token and hit L1, so halving them saves nothing. The 512 x 2,048 path multiplies one 32-byte row an
  operand (`dpas.8x1`): there are no eight rows to split, and `dpasw` is verified on this GPU at 8x8 only.
- To ship: copy `a64-compact-wl1`'s `.text` and `.ze_info` (stateless arguments, the pointers to words, weights and scales plus k and n inline). Arguments
  and grids are unchanged; no host change.
- Not tried: a general path with a row a lane (as the 512 x 2,048 path), fusing `q16_pack` or the gate and up projections, loading the next dispatch's
  weights ahead.

## Shipped (2026-12-25)

`a64-compact-wl1` is now the kernel in `shaders/`; the surface version it replaced is `variants/shipped-surfaces`.
In the model (NVFP4, 64 generated tokens, three alternating profiled pairs) its time relative to the unchanged `dense_q5k_row` and
`dense_q6k_head` fell by 3.5 %, about 0.37 ms a token. `zero bench` (12 processes each, tg128) went from 22.78 to 22.96 t/s with
`moe_iq4xs_row`'s change in the same build: +0.8 %, about 1.8 standard errors, after leaving out one run that a compile overlapped
(+0.2 % with it). Data: `build/decode-tune/ab/` (not in Git). Full `ctest`: the only failures were another session's unfinished serve tests.

Soak (2026-12-25): 80 rounds of 64 one-token steps after a 64-token prompt, NVFP4, and 20 rounds with f32: no round differs, and
the logits hash equals the old kernels' (`build/decode-tune/ab/soak.cpp`).

## Weights asked early on the 512 x 2,048 path (2026-12-29): not shipped

A second try at loads ahead on the current kernel, without `short-path-ahead`'s second register set and long code: the next step's weights
go into the same registers once `dpas` has read the current ones. Same bits (`row`, `row_dstart`, `one_token`, `row-k512-n2048`).
`build/decode-tune/A/proj`, `SHAPES=512x2048`, three runs of 100 rounds; an unchanged copy gives 1.000x.

| Variant | When a step's weights are asked for | Speed |
|---|---|---:|
| `weights-after-dpas` | block 0 after its `dpas`, block 1 after its own | 0.967-0.970x |
| `weights-after-step` | both together, after block 1's `dpas` | 0.973-0.993x |

- Not code position: shifted by `nop`s, `weights-after-dpas` gave 0.954-0.968x and the shipped kernel 1.006-1.007x.
- Counters, shipped against `weights-after-dpas`: 94.7 and 95.2 % stalled, 1.2 MB read by both. The kernel takes 16.7-17.1 us for 1.11 MB,
  about 66 GB/s with the start of the dispatch in it, so memory sets the pace and there is no wait to hide.
- The loss is larger when the two blocks are asked for apart. The order of requests at the memory is the likely reason; the counters here
  cannot show it. The older finding that this path prefers its order (four others 0.1-1.4 % slower) points the same way.
- `asm-check` warns of a load open at the end and of a store address being a load's source: the sends are switched off by `f0.1` on the
  last step, which it does not follow.

## `y` as one block store (2026-12-31): shipped, the `lanes` finding of `asm-check`

The decode path stored a thread's eight rows with an 8-lane scatter, though they are neighbours. `y-block-store` sends one `store.ugm.d32x8t.a64`
from the first lane's address. Exact on the `row_dstart`, `row`, `one_token` and `row-k512-n2048` cases; level at 512 x 2,048 (1.000x).

Left of `asm-check`: `latency` (the decode loop waits for its loads at once; `short-path-ahead` above loads ahead and was 1.2 % slower) and `fusion`.

## `stall-order` (2026-12-31): shipped

The 64-bit address additions of the three address blocks take turns instead of running one chain after another, and the row and lane
offsets of the setup do the same (`asm-check`, `stall`: up to 212 clocks a thread in one turn of each loop, now 21). `asm-check --renamed`
finds no value changed; the three test cases and five bench shapes are exact, also with each buffer split at a 4 GiB boundary (the three
tests). Two rounds: 1 GB 1.000-1.001x, 2,048 x 8,192 0.998-1.001x, 4,096 x 2,048 0.98-0.99x beside an unchanged copy at 0.98-1.01x,
512 x 2,048 1.063-1.074x, 2,048 x 512 1.002-1.058x.
