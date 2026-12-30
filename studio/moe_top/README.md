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

## Bank collisions (2026-12-30), shipped in `shaders/`

`asm-check --report` listed eleven lines. The running maximum and its index moved from `r72` to `r116`/`r117` (banks 10 and 11 hold no
compared block), the two round scalars are compared from a copy in `r108`, and each reduction takes its second side from another bank
(`variants/banks/`). Two `mov`s more in the reductions of a round. Same bits in the two test cases and the 1 GB case; 1.002x
(0.997-1.009) on the plain list. A first try read `acc0` in place of `r80` in a `(W) sel`: `--renamed` refused it, as `r80` holds `-inf`
for the lanes that are off and `acc0` does not.
