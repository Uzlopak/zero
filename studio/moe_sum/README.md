# moe_sum

Adds the eight routed experts' outputs, the shared expert's and their gates. The fused kernels `moe_hc_pack` and
`moe_combine_decode` do the same sum and the next step in one dispatch.

## Where it runs (2026-12-29)

The engine now runs a fused kernel wherever one fits, and `moe_sum` only for the other shapes:

| step after the experts | fused kernel | instead of |
|---|---|---|
| the next layer's attention norm (also below 128 tokens now) | `moe_hc_pack` | `moe_sum` + `hc_pack` |
| the residual add alone: prompts' last layer, one stream, the MTP check | `moe_combine_decode` | `moe_sum` + `hc_combine` |

Both need 2,048 channels, 4 streams and 8 experts.

`timing/pairs.cpp` (bits and a plain list of 40 layers, the pair against the fused kernel); all bits equal:

| tokens | 2 | 4 | 8 | 32 | 1,024 |
|---|---|---|---|---|---|
| `moe_combine_decode` | 2.34x | | 2.29x | 2.6x | 1.10x |
| `moe_hc_pack` | 1.02x | 1.17-1.20x | 1.61-1.65x | 1.73x | 1.13x |

`timing/boundary.cpp` moves a 4 GiB boundary through the buffers of both fused kernels: 0 wrong placements at 3 and 9
tokens. `ctest` 595/595. No `zero bench` run.
