# hc_down_verify

The kernel in `shaders/` since 2026-12-26 was studied in `../hc_down_verify_xmx/README.md`. The one before it, with its cases, reference and
variants, is in `../_archive/hc_down_verify_old/`.

`check.cpp`: bits and time of a new kernel against an older one (usage at its top).

## `gate-row-groups` (2026-12-29, shipped)

The gate rows' group was the 17th of 16-thread groups, so one Xe core read more than the others, as in `hc_down_decode` (see its
README). Groups 16..19 now take one gate row each on all eight lanes; the host sends 20 groups. Same bits (192 runs, 1 to 8
tokens, 256 and 260 rows). Lists of 64 dispatches, two runs of 100:

| 260 rows, tokens | 1 | 2 | 4 | 8 |
|---|---:|---:|---:|---:|
| one gate group | 41.6 us | 44.0 | 51.9 | 65.9 |
| a group a gate row | 40.2 us | 42.7 | 50.1 | 64.0 |

1.03-1.04x; 256 rows unchanged (1.00x). Full `ctest` 596/596. Not measured in the model.

## `no-findings` (2026-12-29, shipped)

The remaining `asm-check --report` findings, one step a variant. Same bits (192 runs, 1 to 8 tokens, 256 and 260 rows).

| Variant | What it changes | Time against its parent |
|---|---|---|
| `bank-free` | registers renamed so that no float read collides | 0.98-1.00x |
| `norm-loads-ahead` | the norm pass asks for all four chunks of a token, then computes | 1.03x at 1 token, 1.15-1.19x at 8 |
| `norm-next-token-ahead` | also asks for the next token's x, two buffers | 0.99-1.02x |
| `no-findings` (from `norm-loads-ahead`) | two chunks' dots take turns; the unpack goes level by level, its seventh block through r22, r23 | 0.99-1.01x |

`no-findings` against the kernel before it, lists of dispatches, 100 rounds:

| Tokens | 1 | 2 | 4 | 8 |
|---|---:|---:|---:|---:|
| 260 rows, before | 45.7 us | 45.8 | 52.6 | 68.5 |
| 260 rows, after | 43.6 us | 43.1 | 47.8 | 58.7 |
| 256 rows | 1.03x | 1.06x | 1.10x | 1.19x |

Left as reports:

- Both threads of a pair load the same w lines. Each converts its own tokens, so both need all of them; sharing would take local memory
  and a barrier. `probes/no-w-reloads` (wrong results) bounds it at 1.03-1.08x.
- The first chunk's loads are waited for at once: nothing else is there to do. `norm-next-token-ahead` closed that and gave nothing.
- The set-up chain runs once a thread. The 14 copies into dpas operands need another weight order, which other kernels share.

`probes/no-norm-pass` (wrong results) put what the norm pass still cost after `norm-loads-ahead` at 1.01-1.09x, noisy.
Not measured in the model.

`variants/no-findings-weights-l1uc` (built, not shipped): the weight loads uncached in L1, as `hc_down_decode` has them. Same bits,
0.995-1.014x from memory in two runs. Not timed with the weights in cache, where `hc_down_decode` got its 1.02-1.03x.

Rerun on a quiet machine (2026-12-29, two runs; earlier timings of the day overlapped another benchmark), the committed kernel
against the one before the day's two changes (`1b7a1be7`): 260 rows 1.08x, 1.10x, 1.15x, 1.20x at 1, 2, 4, 8 tokens; 256 rows
1.03x, 1.06x, 1.11x, 1.18x. The variant-by-variant figures above were not rerun.
