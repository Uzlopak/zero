# vision_attn_qsa_rows8_nvfp4

Sparse NVFP4 attention for prompts with images, FP32 dot-product order kept: `prefill.cpp` loads it in place of
`attn_qsa_nvfp4`.
Gates: `qwen4_ze_kv_attn_test` and `vision_kv_bench BASE_DIR NEW_DIR` (fails on a differing partial, times both in turn;
EXCLUDE_FROM_ALL).

## `one-scale-multiply` (2026-12-31): shipped

The merge of the other NVFP4 attention kernels (`studio/attn_qsa_prefill_nvfp4/README.md`): the scales carry 2^100, the
stored query and weight 2^26, and the 26 multiplies by 2^126 are gone.

- Where the `bfn` result was still in its register, the reader takes it from there (12), and the 8 pairs on an
  accumulator take the scale at the first multiply. Six `bfn` results moved to free registers (r54, r55, r61, r87, r106).
  That step alone passed `asm-check --renamed`.
- Same bits: both gates pass.
- `vision_kv_bench`, two runs: sparse shapes -1.1 % and -1.1 % (7,936 rows), +1.3 % and 0 % (8,191 rows). The dense kernel
  beside them (its own merge, against the old one) -2.0 % to +0.5 %. Level.

Not run: `zero bench`, which has no image.
