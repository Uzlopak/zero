# vision_attn_g8_rows8_nvfp4

Dense NVFP4 attention for prompts with images, FP32 dot-product order kept: `prefill.cpp` loads it in place of `attn_g8_nvfp4`.
Gates: `qwen4_ze_kv_attn_test` (all 256 scale bytes x 16 codes against the CPU, and the partials against `attn_g8`) and
`vision_kv_bench BASE_DIR NEW_DIR` (fails on a differing partial, times both in turn; EXCLUDE_FROM_ALL).

## `one-scale-multiply` (2026-12-31): shipped

The merge of the other NVFP4 attention kernels (`studio/attn_qsa_prefill_nvfp4/README.md`): the scales carry 2^100, the
stored query and weight 2^26, and the 26 multiplies by 2^126 are gone.

- The two multiplies sat 10 to 60 lines apart here, so 12 `bfn` results moved into the register the deleted multiply had
  written, or into free r54 and r55. That step alone passed `asm-check --renamed`. Two of the moves then had to be undone:
  the register was still a load's address (the `tokens` rule found it). `--renamed` does not look at that.
- Same bits: both gates pass.
- `vision_kv_bench`, two runs: dense shapes -1.6 % to +1.4 %, the unchanged sparse kernel beside them -0.7 % to +0.3 %.
  Level.

Not run: `zero bench`, which has no image.
