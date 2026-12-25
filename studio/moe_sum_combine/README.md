# moe_sum_combine: moe_sum and hc_combine in one launch

One-token decode (the width 1 graph does not load `moe_hc_pack`) launches `moe_sum` {16,1} and then `hc_combine` {16,4} in every
expert layer. `variants/fused` does both in one {16, tokens} launch of group 128: a SIMD8 thread block-loads its 8 channels of the
shared output, the 8 experts and the 4 residual streams, keeps both kernels' exact sigmoid, division and mad instructions, and
block-stores `block` and the residual. Fixed to width 2048, 8 experts, 4 streams.

`check.cpp` (old pair from build/ze against the variant): `block` and the residual are bit-identical for 1 and 3 tokens with ordinary
values, sigmoid clamp edges, and NaN, inf, denormals.

## Time (2026-12-25, 40 layers a batch, 3 runs of 40 rounds, alone)

| | us a layer |
|---|---|
| moe_sum + hc_combine (span, with the barrier) | 9.16-9.83 |
| fused (span) | 4.70-4.93 |

0.18-0.20 ms a token. Not checked with `zero bench`.

## To ship

- Load `moe_sum_combine` in the `width==1` kernel list of `src/runner/prefill.cpp` (model: hidden 2048, 4 streams, 8 experts used).
- `Qwen4ZeHc::finish_experts` (`src/runner/hc_prefill.hpp`): when the kernel is loaded, instead of `moe_sum` followed by `combine(weights,"")`, add one
  dispatch `{16, live, 1}`, group `{128,1,1}`, args `{shared, gate_sum, outputs, routes, block, ZeArg(low, rank*4), residual, u32(rows)}`
  (rows = the inject stride, 260). `speculation/verify_record.cpp` could use it the same way; not needed for decode.

## Shipped (2026-12-25)

Shipped as `shaders/qwen4/moe/moe_combine_decode`. Wired into the width 1 graph; the model gives the old logits bit for bit (80 rounds of 64 one-token steps with NVFP4, prompts of
1,048 and 2,040 tokens, f32 too; `build/decode-tune/ab/soak.cpp`). `ctest` covers it: `src/layers/moe_combine_decode_test.cpp`.
