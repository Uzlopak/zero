# q8_xmx_verify

Q8_0 weights times INT16 activations for the MTP check, 2 to 8 tokens. A thread computes eight rows. Cases: `studio/q8_xmx/tests/q8_xmx_verify*.yaml`
and `q8_xmx_drafts.yaml`. Not compared with `dense_proj_q8_m8`, which takes FP32 activations.

## Loads ahead (2026-12-24): `loads-in-step` replaced

The kernel loaded 64 channels and waited for them in the same step. Now two sets of registers take turns: the next 64 channels load while the current ones are
multiplied. That needs 256 registers. An activation tile comes with one message of 512 bytes instead of two of 256. Same bits.

Two runs of 24 rounds at 2, 5 and 8 tokens each, fresh weights every dispatch, the order of the versions changed between the runs. An unchanged copy varies
0.994-1.007x (one outlier of 0.880x at 2,048 x 128 with 2 tokens; the first run of that case is left out below):

| Channels x rows | `loads-in-step` | **shipped** | `weights-ahead` | `group-of-sixteen-threads` |
|---|---:|---:|---:|---:|
| 4,096 x 2,048 | 159 us, 56 GB/s | 1.160-1.168x | 1.009-1.020x | 1.013-1.024x |
| 2,048 x 512 | 20.6 us, 54 GB/s | 1.109-1.114x | 1.104-1.108x | 0.937-0.941x |
| 2,048 x 128 | 19-22 us | 1.485-1.512x | 1.440-1.444x | 0.902-0.914x |
| 512 x 2,048 | 18.4-19.5 us, 57-61 GB/s | 0.989-0.998x | 0.992-1.001x | 0.993-1.001x |
| 2,048 x 8,192 | 261-271 us, 66-68 GB/s | 0.986-0.994x | 0.991-1.006x | 0.997-1.002x |

- `weights-ahead`: only the weights and their scales have a second set, in the registers that were free with 128.
- `group-of-sixteen-threads`: 16 threads a group instead of 4.
- The last two shapes were already near the memory limit.
- Guards: nothing is written for 0 tokens, one row for 1 token (`loads-in-step` always writes two; `q8_xmx_verify_one.yaml` shows it as `WRONG`), and `k` = 0
  returns at once. The engine sends 2 to 8 tokens. 0 tokens and `k` = 0 were not run.
- Not measured in the model yet. An earlier trial that loaded ahead with 128 registers, on the old weight order, saved 0.7 % of this kernel's time there and no
  measurable throughput (`docs/SyclKittens-new.md`).

### Why 1.5x on small shapes and nothing on large ones

2,048 channels, 8 tokens, fresh weights, one run of 16 rounds. `old` is `loads-in-step`; "256" is the same code with 256 registers:

| Rows | Threads | `old` | `old` 256 | `weights-ahead` | shipped |
|---:|---:|---:|---:|---:|---:|
| 8 | 1 | 21.8 us, 1 GB/s | 0.995x | 1.581x | 1.696x |
| 128 | 16 | 18.8 us, 15 GB/s | 0.996x | 1.412x | 1.486x |
| 512 | 64 | 20.8 us, 54 GB/s | 0.999x | 1.110x | 1.113x |
| 1,024 | 128 | 34.9 us, 64 GB/s | 1.000x | 1.001x | 0.994x |
| 4,096 | 512 | 132 us, 68 GB/s | 0.982x | 0.994x | 0.974x |
| 8,192 | 1,024 | 268 us, 67 GB/s | 0.990x | 1.009x | 0.998x |

- Up to 512 rows the time does not depend on the rows: every thread makes 32 steps one after the other and waits for memory in each. Loading ahead hides
  part of that wait.
- From about 1,024 rows the memory is busy all the time. While one thread waits, others load, so there is no wait left to hide.
- With 256 registers only 512 threads fit instead of 1,024. That alone costs 0-2 % here, and 4-12 % at 4,096 channels with 4,096 or 8,192 rows, which the
  engine does not have. It is the loss seen at 2,048 x 8,192, not the loading ahead.
- With all weights in the cache 2,048 x 8,192 cannot be tested: 17 MB do not fit.
- Not explained: 4,096 x 2,048 gains 16 % although its neighbours with 1,024 and 4,096 rows gain nothing. `old` reaches only 56 GB/s there, the shipped kernel 65.

## Alternating loads (2026-12-24): `weights-first-loads` replaced

Each step sends six loads. The two for the weights came first, then the activations. Now they alternate: high-address half of the activations, first weights, low-address half,
token scales, second weights, weight scales (`a0.0` and `a0.1` in turn in the `.asm`). Only the order of the lines changed. Same bits at 2, 3, 5 and 8 tokens, 80 compares a case.
15 rounds each, layers with their own weights, an unchanged copy 0.994-1.002x:

| Channels x rows | old | shipped | speed |
|---|---:|---:|---:|
| 4,096 x 2,048 | 142.6 us | 137.3 us | 1.04 |
| 2,048 x 8,192 | 265.2 us | 261.5 us | 1.01-1.02 |
| 2,048 x 512 | 26.5 us | 21.2 us | 1.25 |
| 512 x 2,048 | 21.8 us | 21.0 us | 1.04 |

Ten orders were tried. Both activation loads first: 1.14x at 2,048 x 512; alternating ones 1.20-1.26x. In the model: `studio/moe_iq4xs_joint/README.md`.

## Threads in pairs (2026-12-24): `paired-threads` not shipped, and why it loses

Without `require_disable_eufusion: true`, and with a guard for an odd number of eight-row tiles, the bits are the same. Against the old load order:
0.86-0.88x (4,096 x 2,048), 1.02x (2,048 x 8,192), 0.88x (2,048 x 512), 1.00-1.02x (512 x 2,048). It wins up to 1.31x at 48 threads or fewer and loses
at 64, 128 and 256 threads, whatever the group size (2 to 16 threads). Copies with parts left out, 4,096 channels:

| Copy | 64 threads | 256 threads |
|---|---:|---:|
| whole kernel | 0.90 | 0.86 |
| arithmetic only | 1.04 | 1.39 |
| loads only | 0.90 | 0.86 |
| loads without the activations | 0.94 | 0.99 |

- So the arithmetic is faster in pairs, and the reads lose. All threads read the same activations. That costs about 7 us unpaired and 29 us in
  pairs at 256 threads.
- With the activation loads past the L1 cache (setting 3) the paired version needs 141 us instead of 166 at 256 threads. So the L1 cache is where it happens,
  probably because both threads of a pair ask for the same lines at once. That setting loses 4-10 % at 1,024 threads.
- 4,096 channels are also a bad stride: at 256 threads the loss is 14 % there and 4 % at 3,840 and 4,352.
- With alternating loads pairs still lose: 0.90x (4,096 x 2,048), 0.93-0.96x (2,048 x 512); they win 1.03x and 1.05-1.06x in the other two shapes.
