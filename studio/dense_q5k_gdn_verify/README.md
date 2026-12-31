# dense_q5k_gdn_verify

`dense_q5k_m8` for weights with eight rows interleaved (`studio/dense_q5k_prefill/README.md`): the Q, K, V and gate projection of a delta-net layer,
12,288 rows of 2,048, in the MTP check with an `f32` cache (1 to 8 tokens), and for one token with other head counts.

## Branches and final sums (2026-12-24): `lane-branches` replaced

The start and the end were the compiler's: a branch per lane where all lanes go the same way, the sums cleared twice, 240 lines of final sums. Now one jump for
the thread, one clearing and 6 instructions a token. The address steps of the loop are 16 lanes wide, 28 instructions instead of 56. Written by hand,
same bits.

The jump out for a row that does not exist stays `goto`/`join`: threads run in pairs and a `jmpi` takes one way for both. The first version had `jmpi`
there and wrote to `z[0]` when the row count was odd; `tests/odd-rows.yaml` shows it.

Speed over two runs, 21 rounds each:

| Tokens | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GB/s before | 70 | 69 | 69 | 67 | 66 | 64 | 60 | 53 |
| **shipped** | 1.00-1.01x | 1.00x | 1.00x | 1.00x | 0.99-1.00x | 1.01x | 1.01x | 1.00-1.01x |
| `weights-ahead` | 1.00-1.01x | 0.99x | 0.98-0.99x | 0.98-0.99x | 0.98-0.99x | 0.99-1.00x | 1.00x | 1.00x |

`weights-ahead` loads the next block's weights while this one is multiplied. It does not help: up to 5 tokens memory sets the pace, and at 7 and 8 the
wait for the weights is not what holds it back.

With one token no block loads a second one: `r85.0` is set to all ones, so the skip for shared embeddings holds everywhere.

## Missing wait, fixed 2026-12-24

The weight unpacking read `r26` and `r27` eight instructions after they were written, without a wait. It gave a wrong state in the model about once in 150-200 passes of 8 tokens with the FP32 cache.
Stress test at 8 tokens beside two `dense_proj_q8_m8` dispatches without a barrier (`.claude/skills/tune-kernel/stress_beside.cpp`):

| Version | Wrong dispatches |
|---|---:|
| Before | 10 of 104,970 |
| Six waits (shipped) | 0 of 149,970 |

The wait before the `bfn` of the fifth bits is the one that counts: alone it gave 0 of 119,970, each of the five others alone 15 to 17.
Time with the six waits: 0.999-1.000x at 1, 2, 4 and 8 tokens. Older variants in this folder may still have the gap.

## `bank-free` (2026-12-31): shipped, level

The 50 bank findings of `asm-check` are gone, same bits:

- The values the loop's `mad`s on `x` add moved from `r114` and `r103` to `r5` and `r9`.
- The 32 `mad`s that add the minima read them from a second copy in `r7`; two of them keep `r25`, and those and three more read a
  copy of the scales in `r8`. Two `mov`s a pass, as in `dense_q5k_m8`.
- One source of each of the two end reductions moved to another bank.

Exact at every count from 1 to 8 tokens. Level at 2,048x12,288 and 1, 2, 3, 4, 5 and 8 tokens (1.00x). Left: `shared`, one
`latency` line, report lines.

## Integer bank collisions (2026-12-31): shipped

`variants/bank-free-int`: the `0x0F0F0F0F` mask is in `r114` instead of `r95`, which shared a bank with `r30` and `r31`. `asm-check --renamed`: no value differs; every case exact; 0.999-1.000x on `m4`, two rounds. Shipped as a bank-free version that is nowhere slower.
