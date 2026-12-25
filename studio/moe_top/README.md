# moe_top

The top 8 of the 256 router logits of a row, with their weights. 40 calls a decode token (about 9 us each in the
2026-12-24 profile). The `moe_router` + `moe_top` fusion belongs to another study (`studio/moe_router_top`); this
folder holds the standalone kernel.

## Variants

| variant | what |
|---|---|
| simd8 | the shipped kernel built at SIMD8 |
| block-load-maxima | hand-written: one thread block-loads the 256 logits, keeps per-register maxima, searches them each round, then the compiler's exp and divide and SIMD16 stores; launch and metadata as shipped |

Cases: `tests/moe_top.yaml`, `tests/moe_top_ties.yaml`; bench: `bench/decode.yaml` (one row, 256 experts, top 8).

## Results

block-load-maxima assembles and passes the static checks; it has not run on the GPU (moe_top is fused into a router
kernel by another study).
