# dense_proj_q8

Q8_0 weights times one token of FP32 activations, for attention and the shared expert in decode. 16 lanes, two rows a thread.

## Tiles of eight rows (2026-12-24)

The weights come in tiles of eight rows (`studio/q8_xmx_a16/README.md`). Four versions for the new order, all with the shipped bits, against the
kernel that read rows in order. One large allocation, as in the engine:

| Version | 4,096 x 2,048 | 2,048 x 8,192 | 2,048 x 512 | 512 x 2,048 | 256 x 8,192 |
|---|---:|---:|---:|---:|---:|
| **shipped**: 16 lanes, two rows a thread | 1.00x | 1.03x | 1.04x | 1.00x | 1.02x |
| `simd8-one-row` | 0.945x | 1.02x | 0.98x | 0.935x | 0.99x |
| `simd8-two-rows-ahead`: loads the next piece early | 0.994x | 1.03x | 0.99x | 0.96x | 0.99x |
| `simd8-four-rows-ahead`: the same, 256 registers | 0.996x | 1.03x | 1.00x | 0.954x | 0.98x |

SIMD8 is preferred here, but 16 lanes stay because no SIMD8 version was as fast at every shape. A `(16|M0)` instruction runs as two halves, so
eight lanes save no arithmetic. What counts is how many rows share one load of the activations, and whether loads overlap the arithmetic.

With separate buffers under 2 MB, `simd8-one-row` looked 1.06x faster. That was wrong: such buffers get small pages.

## At the memory limit (2026-12-24)

70.2-70.6 GB/s on 2,048 x 8,192 and 4,096 x 2,048, 65 GB/s on 2,048 x 512 and 512 x 2,048. Two versions that load the next piece while computing gave
0.994-1.001x and 0.955-0.967x. If the three small matrices of each layer also reached the limit, a token would gain about 0.3 %. The output matrix is not
read by this kernel but by `dense_q6k_head`.

`lane-branches` was the shipped kernel until 2026-12-24. The compiler had written branches per lane (`goto`/`join`) although all 16 lanes take the same way,
and cleared the sums twice. The shipped version jumps once for the whole thread and has 45 lines less. Same bits; 1.00x on the two large matrices,
1.001-1.003x on 2,048 x 512 and 1.005-1.009x on 512 x 2,048 (two runs each). It returns without output unless `k` is a multiple of 256, as the packer demands;
before, it was 32.

The jump out for a row that does not exist stays `goto`/`join`: threads run in pairs and a `jmpi` takes one way for both. Here a thread takes two
rows and the matrices have whole tiles of eight, so a pair never splits today.

## `bank-free` (2026-12-31): shipped, `asm-check` findings

- The sources of the two FP16 `sel`s move to `r109`/`r111` and `r121`/`r123`, and two terms of the last reduction to `r114` and `r122` (6 `banks`).
- Four scalar `mov`s of the start are one `(4|M0)` (`widen`); the loads in the loop say `.ca.ca` (`cache`).
- The loop's first address lines wait with `A@1` for the last turn's `mad`s, not only by the jump (3 `waits` reports).
- The store of `y[first]` is predicated on `first < n` (`pairs`): a pair takes the `goto` at the top as one thread. On this GPU the old kernel did not
  write past `n` either (42 and 40 rows, `y` filled with noise), so this removes a dependence, not a seen fault.

Exact on `tests/`, the 42-row case and across a 4 GiB boundary; level at 4,096 x 2,048, 2,048 x 8,192, 2,048 x 512, 512 x 2,048 and `1g`
(plain list, 0.994-1.001x, control copy 0.998-1.001). Left: `shared` 4, both threads of a pair load the same activations.

## The `shared` findings (2026-12-31): no gain to take

`probes/x-once` (wrong output): the odd thread of a pair loads no `x`, which is more than sharing it could save. k = 2048 at 512, 2,048 and 8,192
rows and 1 GB: 0.96-1.005x, within the control copy's spread. See `studio/dense_q6k/README.md` for what a real exchange costs.
