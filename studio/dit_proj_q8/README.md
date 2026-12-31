# dit_proj_q8, dit_heads_q8, dit_swiglu_q8

The Q8_0 forms of `dit_proj_q5k`, `dit_heads_q5k` and `dit_swiglu`, for the normal Qwen-Image 2.1 (2026-12-25). All three share one loop.
Ships as `scales-apart-early`. Against the Q5_K loop:

- The weight bytes go to `dpasw` as loaded, without unpacking.
- Q8_0 has no minimum, so the activations' sums are not loaded and that `mad` is gone.
- Weights take 64 registers a step instead of 32. Each pair of row tiles is loaded again as soon as its last `dpasw` has read it.
- The scales lie between the weights in load order, so one address register walks all of them.

## Variants

All four give the same bits in all three kernels.

| Variant | What | Made |
|---|---|---|
| `bytes` | The weight's scale goes through `acc0`-`acc7`, eight lanes at a time | by a script that edited the Q5_K and Q4_K assembly |
| `wide-scales` | 16 lanes at a time, without `acc` | by the same script |
| `scales-apart` | `bytes` with the rows' scales in `r12`-`r19`, so that no `mul` reads two colliding registers | by hand |
| `scales-apart-early` | The same; the first `dpasw` of a pair starts before the wait for the last float instruction | by hand |

In the hand-written ones the shared loop was written once and copied unchanged into the other two kernels. What comes before and after it is the shipped
Q5_K or Q4_K text, edited by hand.

## Checks

`qwen_image_dit_proj_test` and `qwen_image_dit_gpu_test` against the CPU reference: relative error 1.9e-5 to 5.3e-5 (Q4_K and Q5_K: 6.0e-5 to 1.5e-4).
One wrong scale register in one `mul` of any of the three makes them fail.

## Times

`check.cpp` at 4,096 tokens, alone on the GPU. Time over `bytes`, mean of 8 processes of 20 runs each, in alternating order, and the range of the processes:

| Step | `scales-apart` | `scales-apart-early` |
|---|---:|---:|
| q, k, v | 1.029 (0.98-1.18) | 1.012 (0.96-1.08) |
| output projection | 1.003 (0.96-1.06) | 0.990 (0.90-1.03) |
| gate and up | 1.007 (1.00-1.02) | 1.013 (0.99-1.04) |
| down projection | 1.011 (0.98-1.04) | 1.003 (0.93-1.05) |

- Avoiding the collisions gained nothing measurable. `scales-apart` was slower than `bytes` in 8 of 8 processes for gate and up, by 0.7 %.
- `scales-apart-early` is level with `bytes` within the noise. The clock moves a lot between processes: the same step took 42 or 61 ms.
- Over three earlier processes `bytes` took 4 % less to 15 % more time than Q4_K, and less than Q5_K in every step both have.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the eight addresses of its first load in another register than the one that load answers in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). No studio case; checked by the engine test. `asm-check --renamed`: 0 differ. Shipped; not timed.
