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
