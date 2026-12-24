# dense_q5k_row

Q, K, V and gate projection of a DeltaNet layer for one token on the matrix units: 12,288 rows of 2,048, one row a lane. The activations come as an FP16 value and
its rounding error. The engine takes it where a pass has one live token and packs the activations first (`src/runner/prefill_record.cpp`).

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`. Same bits.
Medians of two runs of 25 rounds:

| Rows | GB/s before | **shipped** | `group-of-eight-threads` |
|---:|---:|---:|---:|
| 4,096 | 56-57 | 1.01x | 1.00x |
| 8,192 | 63 | 1.01x | 1.00x |
| 12,288 | 65 | 1.00-1.01x | 1.00x |
| 49,152 | 69 | 1.00x | 1.00x |

Memory sets the pace: 49,152 rows reach the limit of about 69.5 GB/s, and the smaller calls lose only their start. So a projection gains at most 1 %.

`group-of-eight-threads`: 64 rows a group instead of 32, so that eight threads could share the activations in the cache. No difference, also not with
one-row products. It would need row counts that are multiples of 64.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 1 | 260 | 250 | 1.04 |

Pairs are safe: the only jump is the loop. A new jump on something that differs between the two threads of a pair would need the setting back.
