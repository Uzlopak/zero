# hc_pack

Called `hc_pack_f32` until 2026-12-23.

Runs in the prompt path, before every `hc_down_prefill` that `moe_hc_pack` does not already serve: once a layer after attention, and at the start of layers 0 and 1. It adds the attention
output to the residual (`combine`), writes residual x norm weight in a rearranged copy (`packed`), and writes one norm per stream.

## At the memory limit (2026-12-23): nothing shipped

Times in a loop with warm caches, three runs each, 128 threads a stream as in the engine:

| tokens | combine | time | bytes moved | rate |
|---|---|---|---|---|
| 1,024 | yes | 1.58-1.61 ms | 109 MB | 69 GB/s |
| 1,024 | no | 0.94-0.95 ms | 67 MB | 71 GB/s |
| 256 | yes | 0.39-0.40 ms | 27 MB | 69 GB/s |
| 8 | yes | 19 us | 0.9 MB | 45 GB/s |

The limit is about 69.5 GB/s, so faster instructions give nothing. That is why `grf256`, `grf256-stateful` and the three `sq-*` orders were all level or slower.
Only moving less data can help. Without the packed copy, or without the residual's store, it takes 1.06 ms.

## Together with hc_down_prefill (1,024 tokens, combine)

| what | pack | down | pair | bits |
|---|---|---|---|---|
| shipped | 1.59 ms | 1.65-1.67 ms | 3.24-3.26 ms | |
| `no-packed-store` + `residual-input` | 1.08 ms | 2.14-2.16 ms | 3.22-3.25 ms | same (8, 32, 104, 256, 1,024 tokens) |
| the same with the residual stored in the packed order | 1.08 ms | 1.85-1.86 ms | 2.94-2.95 ms | timing only |

- `residual-input` reads the residual and multiplies by the norm weight itself. It reads every token 33 times, once per 8 output rows. Its
  loads must rearrange the data (+0.27 ms), the multiplications cost 0.04 ms, and the weights take the registers of the fourth token
  buffer (the rest). At 256 tokens the pair is 1-6 % slower.
- With the residual stored in the packed order the loads are plain block loads again. That needs a new layout in every kernel that
  touches the residual. Not built.
- Full fusion was not built. All 33 groups would repeat the addition and the norms, and the residual still has to be read and written once.
- Slices of 32 to 512 tokens that reuse a small packed buffer, so that it stays in the cache, were slower: 5.3 ms at 128 tokens and 4.9-5.1 at
  512, against 4.8 whole (with `hc_up_mix_batch16` behind them). Two buffers that let pack and down overlap did not help either.
- Timing such versions in turn in one process made the whole version look 1 ms slower. Alone, it was the fastest.

The studio marks every version WRONG against the CPU reference, the shipped one included (error 3.0e-08 without combine, 2.4e-07 with it); all are the same as the shipped kernel.
