# attn_g8_nvfp4

Full attention of a prompt slice: up to 256 tokens, 16 query heads on 2 key heads, NVFP4 keys and values. It writes one partial
result (256 sums, peak, total: 1,032 bytes) per token, head and run of 64 keys; `attn_merge_q16_compact` joins them.
In a 2,048-token prompt it takes 310.7 ms of 2,696 ms GPU time and the merge another 100.2 ms (profile of 2026-12-24).

Cases: `bench/first`, `chunk1`, `chunk2` are the engine's slices at positions 256-511, 768-1,023 and 1,792-2,047.
`tests/uneven` has key counts inside, at and just past a chunk, and empty runs. Keys and values need `fill: nvfp4`: `noise` gives scale
bytes above 127, which the encoder never writes and which the variants decode differently.

## Variants (2026-12-24, median ms, three runs)

| Variant | first | chunk1 | chunk2 | Bits |
|---|---:|---:|---:|---|
| shipped | 1.37 | 3.20-3.64 | 6.67-6.79 | |
| `tokens8-slm` | 1.12-1.14 (1.21x) | 2.49-3.10 (1.23-1.27x) | 5.18-5.21 (1.29-1.31x) | same |

`tokens8-slm`: eight tokens share a group, which unpacks each chunk of 64 keys, then of values, once into 32 KB of SLM as FP16. 256
registers; two threads a token, four heads each. The dispatch must hold a multiple of eight tokens. Not shipped: the engine would need
the old kernel for other counts.

## What sets the pace: the partial results

`chunk2` writes 134 MB and reads 174 MB in 5.2 ms, about 60 GB/s of the 69.5 the memory gives. Throwaway copies of `tokens8-slm`:

| Left out | chunk2 ms |
|---|---:|
| nothing | 5.2 |
| arithmetic of the value sums | 5.2 |
| arithmetic of the scores | 5.0 |
| half or all SLM loads of the unpacked rows | 5.2 |
| three quarters of the unpacking | 5.2 |
| loads of the query | 4.3 |
| stores of the partial sums | 3.2 |

- Faster arithmetic or unpacking cannot help before the stores shrink. Stores past L1 (setting 6): same bits, 5.0-7.3 ms, no gain.
- Open: join the runs in the kernel, so that neither the partial sums nor the merge's reads of them reach memory. The merge weighs a run by its
  distance from the highest peak, so all scores must be known before the first value is summed.

## Pitfall

A float instruction that writes to `.0` read a source at `.4` or `.2` from `.0` (scores came out as 4 times lanes 0 + 1). Move the upper half down with
an integer `mov` first, as the compiler does.

## Short pieces (2026-12-25): `tokens8-slm` not shipped

It is 1.83x at 8 tokens, 2.0x at 16 and 1.66x at 24. In the engine `attn_qsa_prefill_nvfp4` takes pieces of 8 and 16 tokens
and `attn_full_prefill_nvfp4` those from 32 on, so only a piece of 24 tokens early in a prompt would reach it.
