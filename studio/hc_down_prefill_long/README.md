# hc_down_prefill_long

The down projection of prompts from 128 tokens (`dpasw`). It reads the packed rows that `hc_pack` or `moe_hc_pack` wrote. Its earlier variants
(`dpasw*`) are in `studio/hc_down_prefill/`, from before it had its own name.

## Without the packed copy (2026-12-25): bits proven, not shipped

Both pack kernels sit at the memory limit (`studio/hc_pack`, `studio/moe_hc_pack`), and from 128 tokens only this kernel reads their packed copy.
With `residual-input` here it reads the residual and the norm weights itself, and `hc_pack/variants/pack-below-128` and
`moe_hc_pack/variants/pack-below-128` leave the copy out. `hc_down_verify` and `hc_down_decode` already read the residual.

| variant | what | 1,024 tokens, this kernel |
|---|---|---:|
| shipped | | 0.84-0.92 ms |
| `residual-input` | 24 gathers for the 24 block loads; each quarter of the norm weights loaded just before its multiplications | 1.03-1.23 ms |
| `residual-input-x-cached` | the residual's gathers L1 cached | 1.04-1.07 ms |
| `residual-input-x-default` | the same with the default cache setting | 1.09 ms |
| `residual-input-no-weights` | timing only: no weights, no multiplications | not measured, other programs used the GPU |

`hc_pack` + this kernel, 30-run medians, three runs each. `hc_pack` here is `no-packed-store`, which never writes the copy:

| tokens | shipped pair | new pair | shipped pack / down | new pack / down |
|---:|---|---|---|---|
| 1,024 | 2.45-2.55 ms | 2.11-2.38 ms | 1.59-1.61 / 0.84-0.92 | 1.08-1.14 / 1.03-1.23 |
| 256 | 0.80-0.90 ms | 0.79-0.93 ms | | |
| 128 | 0.63-0.78 ms | 0.65-0.68 ms | | |

The timings are rough: other sessions' programs used the GPU that day. A later single run at 128 tokens had 0.59 ms for the shipped pair and
0.65-0.68 ms for the new ones, so 128 tokens may lose and the switch may belong higher.

The pack kernel gains about 0.5 ms per 1,024 tokens and this kernel loses 0.2 to 0.4 ms. Each layer packs twice (`hc_pack` and `moe_hc_pack`, its
ceiling in `studio/moe_hc_pack`) and runs this kernel twice. From a profile of a 5,609-token prompt that estimates to 1-2 % of its GPU time. Not
measured in the model.

Bits: `check.cpp bits`, 15 token counts from 1 to 1,024, with and without combine and tiled output, are all equal. With wrong norm weights every
configuration differed, so the check sees them. The wait, carry and pointer checks pass.

Not done: the engine change, `shaders/`, a model soak, `zero bench`, a timing on an idle GPU. Untried: loading the next quarter's norm weights
ahead.
