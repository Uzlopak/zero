# dense_q5k_m8

Multiplies Q5_K weights with 1 to 8 tokens of FP32 activations.

## Where it runs

- Until 2026-12-24 also the MTP check with `f32` key/value cache: the GDN projection, 12,288 rows of 2,048, 2 to 8 tokens. That is now
  `dense_q5k_gdn_verify`, the same kernel for weights with eight rows interleaved.
- MTP draft and its cache: `eh_proj`, 2,048 rows of 4,096. Those weights are the draft's own.

MTP drafts at most 4 tokens, so its check has at most 5. Longer drafts (DFlash 2, n-gram) reach 8.

## Baseline (2026-12-24)

The memory limit is about 71 GB/s here.

| Shape | GB/s |
|---|---:|
| GDN projection, 1 to 8 tokens | 71.1, 70.7, 69.2, 68.4, 66.8, 64.3, 58.2, 52.1 |
| `eh_proj` in the draft, 4 tokens | 62.8 |
| `eh_proj` in the draft cache, 4 and 8 tokens | 60.3, 42.9 |

Up to 5 tokens memory sets the pace. From 6 on arithmetic does.

## Tried

| Change | Speed |
|---|---:|
| `grf256` | 0.70-1.01x |
| `unroll2` | 0.96-1.00x |
| Activations loaded 16 lanes wide, old weight order | 1.00x |
| Eight rows a thread, new weight order, 1 to 5 tokens | 0.97-1.00x |
| Eight rows a thread, new weight order, 6, 7, 8 tokens | 1.03-1.06x, 1.12-1.16x, 1.25-1.30x |
| One row a thread, new weight order in 32-byte pieces, 1 to 5 tokens | 0.99-1.00x |

The new weight order is described in `studio/dense_q5k_prefill/README.md`.

`lane-branches` was the shipped kernel until 2026-12-24. The shipped one jumps for the whole thread and has short final sums, as in
`studio/dense_q5k_gdn_verify/README.md`. Same bits; `eh_proj` in the draft 1.00x, in the draft cache 0.99-1.00x at 4 tokens and 1.00-1.01x at 8.

The jump out for a row that does not exist stays `goto`/`join`: threads run in pairs and a `jmpi` takes one way for both. The first version had `jmpi`
there and wrote to `z[0]` when the row count was odd; `tests/odd-rows.yaml` shows it.

## Missing wait, fixed 2026-12-24

The weight unpacking read `r26` and `r27` eight instructions after they were written, without a wait. The kernel had this since 2026-12-18.
Stress test at 8 tokens beside two `dense_proj_q8_m8` dispatches without a barrier (`.claude/skills/tune-kernel/stress_beside.cpp`):

| Version | Wrong dispatches |
|---|---:|
| Before | 6 of 104,970 |
| Six waits (shipped) | 0 of 149,970 |

Time with the six waits: 0.999-1.000x at 1, 2, 4 and 8 tokens. Older variants in this folder may still have the gap.

## `bank-free` (2026-12-31): shipped, level

The 41 bank collisions of `asm-check` are gone, same bits. They cost 27 clocks a pass on paper.

- The row value the eight `mad`s on `x` add moved from `r114` to `r4`.
- The 32 `mad`s that add the minima read them from a second copy in `r7`, another bank than the scales. Where the sum lies in
  `r7`'s bank they keep `r25`, and where it lies in the scales' bank they read a copy of the scales in `r8`. Two `mov`s a pass.
- One source of the end reduction moved to another bank.

Exact at every count from 1 to 8 tokens. Level in eight cases (4,096x2,048 at 1, 2, 4, 8 tokens and 2,048x12,288: 0.99-1.01x),
so the collisions were not what sets the pace. Left: `shared`, one `latency` line (a load waited for 9 instructions on), report lines.

## Integer bank collisions (2026-12-31): shipped

`variants/bank-free-int`: the `0x0F0F0F0F` mask is in `r114.0` instead of `r95`, and the block increment in `r114.2` instead of `r122.2`, which shared a bank with `r123`. `asm-check --renamed`: no value differs; every case exact; 0.997-0.998x on `1g`, two rounds (the unchanged copy 0.998-1.003x). Shipped as a bank-free version that is nowhere slower.
