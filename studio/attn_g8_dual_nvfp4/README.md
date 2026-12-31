# attn_g8_dual_nvfp4

Attention over a shared prefix and a private tail, without QSA cells, for sequences that read a shared KV prefix:
`kv_prefix.cpp` loads it and `split_kv.cpp` records it. Gates: `qwen4_ze_kv_attn_test` (all 256 scale bytes x 16 codes against the CPU) and
`qwen4_split_kv_bench CANDIDATE_DIR dense-PREFIX-QUERIES[-HISTORY]` (fails on a differing byte, times both in turn).

## `one-scale-multiply` (2026-12-31): shipped

The same merge as in the other NVFP4 attention kernels (`studio/attn_qsa_prefill_nvfp4/README.md`): a key or value was
`x * 2^126` times its scale times the query or weight. The scales now carry 2^100, the stored query and weight 2^26, so
each pair of multiplies is one. 68 pairs: 32 in the key loop, 32 in the value loops, 4 in the tails.

- Same bits as the kernel before: `qwen4_ze_kv_attn_test` passes, `ze_studio` on random and on NVFP4 key and value bytes
  (8 tokens with 1 to 192 keys) says `same`, and `qwen4_split_kv_bench` passes at all shapes below.
- `qwen4_split_kv_bench`, median microseconds before and after, every verdict `INDISTINGUISHABLE`:

| Case | Before | After |
|---|---|---|
| dense-1023-1 | 44.4 | 44.2 |
| dense-1025-8 | 122.2 | 119.4 |
| dense-4096-1 | 58.7 | 57.2 |
| dense-4096-8 | 427 | 420 |
| dense-4099-64-5 | 2609 | 2556 |
| dense-2049-256-300 | 6232 | 6126 |
| dense-32768-1 | 528 | 519 |
| dense-32768-8 | 2829 | 2763 |

Not run: `zero bench`, which does not reach this kernel.
