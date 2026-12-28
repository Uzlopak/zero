# vl_attention_packed_out

Vision attention, the largest vision kernel: 93 of 255 ms at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 4.03 ms at 1,200 patches, 35.57 ms at 4,096. Speed is shipped time over variant time.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `resident-queries-dpasw` | 256 registers; each thread keeps its 8 query rows of the QK products in registers, loaded once a head; `dpasw` | 1.08 | **1.36** |
| `resident-queries-dpasw-ahead` | the same; two value loops ask for the next block right after the `dpasw` before | 1.10 | 1.35 |
| `resident-queries-fused` | resident queries, EU fusion on, `dpas` | 1.08 | 1.27 |
| `fused-dpasw` | EU fusion on, `dpasw` | 1.10 | 1.22 |
| `fused`, `fused-slm32k`, `fused-grf256` | EU fusion on | 0.92-1.05 | 1.12 |
| `slm32k` | `slm_size` 32 KB | 1.00 | 1.00 |
| `resident-queries` | 256 registers without fusion | 0.78 | 0.76 |
| `grf256`, `slm64k` | | 0.66-0.71 | 0.65 |

Sizes (shipped: 0.049, 0.302 and 3.53 ms at 32, 256 and 1,024 patches):

| Variant | 32 | 256 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|
| `resident-queries-dpasw-ahead` | 1.08 | 1.18 | 1.13 | 1.10 | 1.35 |
| `resident-queries-dpasw` | 0.94 | 1.15 | 1.12 | 1.08 | 1.36 |
| `resident-queries-fused` | 0.99 | 1.15 | 1.12 | 1.08 | 1.27 |
| `fused-dpasw` | 1.02 | 1.06 | 0.98 | 1.10 | 1.22 |

`resident-queries-dpasw-ahead` ships (2026-12-26): no size loses. Without loading ahead it loses 6 % at 32 patches. `dpasw` needed no rewrite: the two
threads of a fused pair already work on the same query rows.

The counters of the shipped kernel show it waiting, not computing: stalls 39-61 %, matrix unit 4-7 % busy, about 1 GB/s of memory traffic at
4,096 patches. Absolute times vary between sessions (55.8 ms at 4,096 patches in a first run with a spread of 40-61 ms); compare within one run.

## In the engine (2026-12-26)

The kernel that "shipped" means above is now `variants/shipped-gathered-queries`. In the encoder (`vl::Pipeline`, profiled medians, three alternating
processes each): 6.67 → 5.65, 87.7 → 81.0 and 964 → 710 ms at 256, 1,024 and 4,096 patches. At 1,024 patches it would be 76.0 ms with `vl_qkv_packed64_slm`
still writing in its old order (see that README).

With the other five vision kernels of the same day, the whole encode (unprofiled wall time) went from 50 to 38 ms at 256 patches, 294 to 221 ms at
1,024 and 1,632 to 1,144 ms at 4,096; 2-4 % at 32-68 patches, where the fixed costs dominate. The outputs have the old build's bits: 100 rounds of 11 picture
sizes and groups.

## Scores in registers (2026-12-27, ships as `sums-after-signal`; `resident-queries-dpasw-ahead` is the kernel before)

Hand-written kernel, same arguments, grid and group; every variant below gives the shipped bytes on `tests/` (32 to 516 rows). Speed is shipped
time over variant time, in one run per size. Shipped now means `resident-queries-dpasw-ahead`: about 0.046, 0.091, 0.25, 3.12, 3.67 and 26.3 ms at
32, 128, 256, 1,024, 1,200 and 4,096 patches.

Each thread keeps the FP32 scores of its 32 keys of a 128-key pass in registers (no FP32 scores through SLM: 81M/47M SLM reads/writes become
2.6M/1.6M messages at 4,096), sends only FP16 weights through SLM, and has two barriers a pass, at the row maxima and at the weights.

| Variant | What it adds to the one above | 32 | 128 | 256 | 1,024 | 1,200 | 4,096 |
|---|---|---:|---:|---:|---:|---:|---:|
| `scores-in-registers` | the rewrite | 1.15 | - | 1.59 | 2.30 | 2.55 | 2.69 |
| `lines-ahead` | the next pass's keys and values pulled into L1 by one-lane-a-line gathers | 1.12 | 1.25 | 1.85 | 3.55 | 3.49 | 3.05 |
| `lines-ahead-first` | the same pull for the first pass, skipped at 32 rows | 1.04 | 1.30 | 2.02 | 3.90 | 3.73 | 3.07 |
| `lines-ahead-values` | `lines-ahead-first` without the value pulls | - | 1.34 | 1.88 | 3.03 | - | 3.14 |
| `values-far-ahead` | `lines-ahead-first` with 9 value buffers, all key lines pulled | 1.11 | 1.38 | 2.12 | 4.07 | 3.76 | 3.01 |
| `far-values-transposed-sums` | `values-far-ahead`, weight sums with lane = row | 1.13 | 1.41 | 2.12 | 4.24 | 3.73 | 3.06 |
| `lines-first-transposed-sums` | `lines-ahead-first`, the same sums, the old ones deleted | 1.11-1.14 | 1.36-1.38 | 2.16 | 4.12 | 3.72-3.79 | 3.10-3.13 |

`sums-after-signal` (below) ships: its `.asm` and `.ze_info` (`slm_size` 23808 to 10240), no host change. The other transposed
variant is level with `lines-first-transposed-sums` (2-4 % better at 128 and 1,024 patches, 2 % worse at 4,096) and still carries the skipped old sum code.
Last run, shipped and `lines-first-transposed-sums` (ms, 20 repeats): 32 patches 0.050 / 0.043, 128 0.093 / 0.067, 256 0.253 / 0.122,
1,024 3.128 / 0.759, 1,200 3.675 / 0.970, 4,096 26.30 / 8.48.

Measurements behind the choices (throwaway copies with wrong results, not kept):

| Copy of | Without | 1,024 | 4,096 |
|---|---|---|---|
| `scores-in-registers` | L1 misses (every address into one L1-sized region) | 1.36 to 0.63 ms | 9.68 to 6.59 ms |
| `scores-in-registers` | barriers | 1.37 to 1.04 ms | 9.64 to 8.55 ms |
| `lines-ahead-first` | L1 misses | 0.78 to 0.60 ms | 8.44 to 6.74 ms |
| `lines-ahead-first` | the weight sums | 0.784 to 0.718 ms | 8.54 to 7.90 ms |
| `lines-ahead-first` | the ninth channel group | 0.792 to 0.738 ms | 8.55 to 8.29 ms |

- The gathers with cache bits 4 (`0x22180500`, as other kernels use) changed nothing.
- Counters at 4,096 patches: shipped 26 % XVE active, 73 % stall, matrix unit 4 %; `lines-ahead-first` 42 / 57 / 13 %, FPU 20 %. The transposed
  sums halve the FPU time (11 %) and leave the wall time at 4,096 patches where it was: there the kernel waits on loads and barriers.
- `pair_jumps.py --jmpi` lists 10 of 15 jumps as thread-dependent. All are on `sub < 2` (`sub` = thread & 3), which is the same in threads 2n and
  2n + 1. There is no `goto` region.

Follow-ups to the reviewed `lines-first-transposed-sums`, each on top of the one above it, same bytes on `tests/`. Speed is shipped time over
variant time, two runs:

| Variant | Change | 32 | 128 | 256 | 1,024 | 1,200 | 4,096 |
|---|---|---:|---:|---:|---:|---:|---:|
| `lines-first-transposed-sums` | reviewed | 1.09-1.13 | 1.39 | 2.15-2.18 | 4.28-4.29 | 3.85-3.91 | 3.11-3.28 |
| `sums-after-signal` | FP16 weights stored and barrier signalled before the sums; wait for `$15.src` before r253 is rewritten | 1.10-1.11 | 1.39-1.40 | 2.19-2.21 | 4.31-4.32 | 3.87-3.99 | 3.32-3.40 |
| `ninth-own-token` | ninth `dpas` chain under `$10`, not `$4` | 1.10-1.13 | 1.39-1.44 | 2.18-2.21 | 4.32-4.33 | 3.84-3.98 | 3.18-3.39 |
| `ninth-spread` | two rows of the ninth channel group on each of the four threads | 1.18-1.19 | 1.42 | 2.14-2.15 | 4.33 | 3.78-3.88 | 3.11-3.29 |

`sums-after-signal` also gives the same bytes across a 4 GiB boundary (260 and 516 rows). Its own token for the ninth chain measures nothing,
and spreading the ninth group gains at 32 patches only and loses 1-4 % at 256, 1,200 and 4,096 against `ninth-own-token`.

Not tried: a shorter row-maximum reduction.
