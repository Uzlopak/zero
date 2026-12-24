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
