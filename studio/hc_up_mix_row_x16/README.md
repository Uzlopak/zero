# hc_up_mix_row_x16: hc_up_mix_row that also writes f16_pack_tiled's row 0

`variants/x16` adds two 8-byte stores to hc_up_mix_row: row 0 of `x16` / `x16lo`, at byte 256 * group + 16 * subgroup. `check.cpp`: `mixed` and
row 0 of both bit-identical to hc_up_mix_row + f16_pack_tiled in 16 cases (ordinary, large, specials, tiny); no other byte written.

Time (2026-12-25, 40 layers, 3 runs of 40 rounds, alone): old pair span 34.56 / 35.11 / 35.86 us a layer, fused 30.72 / 30.98 / 31.51.
3.9-4.3 us a delta-net layer, about 0.12 ms a token over 30 of them. Not checked with `zero bench`.

## To ship

- Load it in the `width==1` list of `src/runner/prefill.cpp`.
- `src/runner/prefill_record.cpp`: in delta-net layers at `live==1`, dispatch it in place of `hc_up_mix_row` with `x16`, `x16lo` appended to its args
  (same grid {1, hidden/16, 1}, group 64), and drop the `f16_pack_tiled` add.
- Rows 1..7 of `x16` then keep old data. At one token `dense_q5k_row` reads row 0 only and `gdn_rates` reads 8 rows but only row 0's result
  is used: from reading the code, not yet run in the model.

## Shipped (2026-12-25)

Shipped as `shaders/qwen4/hc/hc_up_mix_gdn_decode`. Wired into the width 1 graph; the model gives the old logits bit for bit (80 rounds of 64 one-token steps with NVFP4, prompts of
1,048 and 2,040 tokens, f32 too; `build/decode-tune/ab/soak.cpp`). `ctest` covers it: `src/layers/hc_up_mix_gdn_decode_test.cpp`.
