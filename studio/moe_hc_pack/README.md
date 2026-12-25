# moe_hc_pack

Runs in the prompt path. Its two jumps never differ within a pair of threads, so it does not need `require_disable_eufusion: true`.

## EU fusion on (2026-12-23): no difference, nothing shipped

`fused` is the shipped kernel without that setting. Same bits in 20 check runs. 1,024 tokens, three runs of 40 rounds:

| variant | time | speed |
|---|---|---|
| shipped | 2.54-2.56 ms | 1.00 |
| fused | 2.55-2.57 ms | 0.995-0.997 |
| grf256 | 2.62-2.64 ms | 0.96-0.97 |
| grf256-stateless | 2.59-2.63 ms | 0.98 |

The studio marks every version WRONG against the CPU reference, the shipped one included (error 5.6e-06 in the test, 1.5e-05 at 1,024 tokens).

## At the memory limit (2026-12-25): store cache settings, nothing shipped

At 1,024 tokens (`bench/m1024.yaml`) a call reads 109.5 MB and writes 67.2 MB in 2.51 ms: 70 GB/s, the limit. Only moving less data can help. It reads
the eight expert outputs, the shared expert's output and the residual once, and writes the residual and the packed copy once.

| variant | speed |
|---|---|
| `fused` | 0.994 |
| `grf256`, `grf256-stateless` | 0.969, 0.977 |
| `stores-l1-streaming` (residual and packed stores L1 streaming, L3 write-back) | 0.999 |
| `stores-l3-uncached` (the same stores past both caches) | 0.779: the bytes written double, to 134 MB |

The same bits as the shipped kernel in all of them. The store settings were not tried on `hc_pack`, which has the same stores and is at the same limit.

## Packed rows only below 128 tokens (2026-12-25): shipped

A copy without the two packed stores, the ceiling: 2.56-2.60 to 2.03-2.08 ms per 1,024 tokens (1.25-1.27x, three runs of 20), with the same bits in
the residual and the norms. The shipped kernel does that from 128 tokens, decided by the group count; its own time is not measured. From there
`hc_down_prefill_long` reads the residual: `studio/hc_down_prefill_long`. `pack-always` is the kernel that wrote the copy at every size.
Check: `hc_pack/below-128/check.cpp`.
