# moe_router_top: moe_router_decode and moe_top in one launch

Each of the 256 router rows' threads stores its logit with an atomic and counts itself (atomic add); the 256th arrival reloads the logits
(L1 uncached) and runs moe_top's top-k, exp and division with its instructions. `check.cpp`: logits, gate sums and routes bit-identical to the
old pair in all 15 cases (random, ties, NaN and inf rows, three finite rows, no number; 1 and 3 tokens).

**EU fusion must be off** (`require_disable_eufusion: true`). With it on, the thread that was last followed its fused partner's `jmpi` and
skipped the epilogue: routes stayed unwritten, whatever the branch's polarity.

Time (2026-12-25, 40 layers, 3 runs of 40 rounds, alone): old pair span 25.50 / 25.50 / 28.17 us a layer (router 17.5, top 6.3), fused
22.44 / 22.45 / 25.16. 0.12 ms a token. The fused dispatch (21.6) is slower than the router alone (17.5); how much of that is fusion off was not measured.
Not checked with `zero bench`.

## To ship

- Load `moe_router_top` in the `width==1` kernel list of `src/runner/prefill.cpp` (hidden 2048, 256 experts).
- New device buffer `router_count`, 4 bytes a token, zero-filled when created (and again after an aborted submission): each dispatch adds 256.
- `src/runner/prefill_record.cpp`, `live==1`: replace the `moe_router_decode` and `moe_top` adds with one `{17,1,1}`, group `{128,1,1}`, args
  `{mixed, router, shared_row, logits, gate_sum, router_count, routes, u32(experts_used)}`, with `moe_top`'s barrier rule (`!direct || cache`).

## Shipped (2026-12-25)

Shipped as `shaders/qwen4/moe/moe_route_decode`. Wired into the width 1 graph; the model gives the old logits bit for bit (80 rounds of 64 one-token steps with NVFP4, prompts of
1,048 and 2,040 tokens, f32 too; `build/decode-tune/ab/soak.cpp`). `ctest` covers it: `src/layers/moe_route_decode_test.cpp`.
