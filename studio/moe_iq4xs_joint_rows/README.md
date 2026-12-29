# moe_iq4xs_joint_rows

`moe_iq4xs_joint` reading each entry's activation from the token's own FP16 row, found through the route list. A prompt
then needs one FP16 copy of its rows (`f16_pack`) where it needed a token/slot tile copy (`moe_tile_f16`, about 2.6 % of
prompt GPU time). Shipped in `shaders/qwen4/moe/moe_iq4xs_joint_rows` (2026-12-29); `kernel/` here is the same source.

Arguments: those of `moe_iq4xs_joint`, with the rows in place of the tiles and the list (`order`) as argument 9. It
assumes eight routes a token. The output is the same token/slot tiles.

## Probes before building it

In `studio/moe_iq4xs_joint/probes/`, both with wrong output, timed with that kernel's `m1024` case on the plain list:

| Probe | Asked | ms | Against shipped (4.74 ms) |
|---|---|---:|---|
| `one-tile` (tile strides zeroed) | what does reading the activations cost at most? | 4.35 | 1.09x |
| `row-gather` (d64 gathers of scattered rows in 4 MB) | is reading rows in list order slower than tiles? | 4.55 | 1.04x |

Scattered rows were no slower, so the tile copy could go.

## Where the engine uses it

Prompt layers 1 and up, single and adjacent chunks, resident and cached experts. Not used:

- layer 0, which reads A16 rows (`moe_iq4xs_a16`);
- the MTP check with resident experts, where `moe_iq4xs_verify` reads tiles;
- one token at a time (`moe_iq4xs_row`).

## Bits

`ctest` `qwen4_ze_moe_joint` compares it with `moe_tile_f16` + `moe_iq4xs_joint` at token counts from 0 to 1,025, with
resident lists and with cached-style lists (weights one slot past the expert's number, `order` in the second half of its
buffer). The first run failed at 2 tokens: the row size was read from `r247.3:uw` instead of `r247.6:uw`. `asm-check`
had passed that version.

In the model (`--nvfp4`), `qwen4_ze_check --batched` gave the same KL as without the kernel at 1,183 and 2,413 tokens,
and `paired_prefill_bench` passed plain and with `--edges`.

## `zero bench` (all experts resident, NVFP4 KV, 100 W, builds taken in turn)

"Before" is commit 3b22f750; "conv" adds `gdn_conv_prefill`; "both" adds this kernel to that. Means of the runs' t/s.

| | before | conv | both | this kernel's share |
|---|---:|---:|---:|---:|
| pp1024, 3 runs each | 1,006.2 | 1,014.3 | 1,031.9 | +1.7 % |
| pp2048, 2 runs each | 1,016.0 | 1,024.8 | 1,042.6 | +1.7 % |
| tg128, 3 runs each | 23.96 | 23.92 | 23.93 | level |
