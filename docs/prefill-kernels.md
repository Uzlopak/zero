# Prefill kernels in call order

The order for one full 1,024-token piece of a text prompt with resident
experts, no drafting and one sequence, as recorded by
[prefill_record.cpp](../src/runner/prefill_record.cpp),
[hc_prefill.hpp](../src/runner/hc_prefill.hpp) and
[prefill.cpp](../src/runner/prefill.cpp) (state of 2026-12-23).

- `×2` means called that many times in a row.
- With the NVFP4 cache, kernels marked * run in their `_nvfp4` version.
- Kernels without a dependency between them, such as Q, K and V, can overlap
  on the GPU.
- Other widths, single tokens, MTP verification, vision and streamed experts
  use some different kernels.

## Start, once

| Kernel | Purpose |
|---|---|
| `embed_q5k` | Token embeddings into the four residual streams |

## Layer 1 only, before its attention block: engram

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `ple_decode_bf16` | Decode the engram rows (`ple_decode` for a Q8_0 table) |
| 2 | `dense_bf16_prefill` ×2 | Key projection, 512 tokens each |
| 3 | `dense_bf16_prefill` ×2 | Value projection, 512 tokens each |
| 4 | `ple_gate` | Normalize key and query, gate the value, normalize the convolution input |
| 5 | `ple_conv_batch` | Causal convolution, added to the residual |
| 6 | `ple_accept` | Save the convolution history |

## Each of the 40 layers, part 1: attention block

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `hc_pack` | RMS norms of the residual; below 128 tokens also x·w, packed for `hc_down_prefill`. Only layers 0 and 1: later layers get this from the end of the previous layer |
| 2 | `hc_down_prefill`, from 128 tokens `hc_down_prefill_long` | Hyper-connection down projection. The long one reads the residual and the norm weights itself |

### DeltaNet, 30 layers (all except 3, 7, 11 … 39)

| # | Kernel | Purpose |
|---:|---|---|
| 3 | `hc_up_mix_gdn` | Up projection and stream mix, packed as FP16 value and error |
| 4 | `dense_q5k_prefill` ×2 | QKV projection, 512 tokens each |
| 5 | `dense_q5k_prefill` ×2 | Gate projection, 512 tokens each |
| 6 | `gdn_rates` | Alpha and beta |
| 7 | `conv` | Causal convolution over QKV |
| 8 | `gdn_prefill` | Recurrence over the tokens |
| 9 | `gdn_out_q16` | Normalize, gate and pack as INT16 |
| 10 | `q8_xmx_a16` | Output projection |

### Attention, 10 layers (3, 7, 11 … 39)

| # | Kernel | Purpose |
|---:|---|---|
| 3 | `hc_up_mix_batch16` | Up projection and stream mix |
| 4 | `q16_pack` | Pack the input as INT16 |
| 5 | `q8_xmx_a16` ×3 | Q (with the output gate), K and V projections |
| 6 | `dense_bf16_prefill` ×2 | Index keys, 512 tokens each |
| 7 | `dense_bf16_prefill` ×2 | Index queries, 512 tokens each. Sparse only |
| 8 | `attn_prep`* | Norms, rotary positions, write the KV cache |
| 9 | `qsa_keys`* | Write and pool the index keys |
| 10 | `qsa_score`* | Score the blocks. Sparse only; `qsa_score_e4m3_pair` with NVFP4 |
| 11 | `qsa_select` | Pick the blocks. Sparse only |
| 12 | `attn_full_prefill_nvfp4` or `attn_qsa_prefill_nvfp4`; otherwise `attn_g8`* or `attn_qsa`*, then `attn_merge_q16_compact` | Four times, 256 tokens each. The first two do attention, merge, gate and pack at once with NVFP4: full attention up to 2,048 visible keys from 32 tokens on, sparse attention from 8 tokens on. The others: dense or sparse attention, then merge, gate and pack |
| 13 | `q8_xmx_a16` | Output projection |

A piece uses sparse or dense attention for all its tokens, chosen by its last
token.

## Each layer, part 2: experts

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `hc_pack` | Add the attention output to the residual, RMS norms; packed below 128 tokens only |
| 2 | `hc_down_prefill`, from 128 tokens `hc_down_prefill_long` | Hyper-connection down projection. The long one reads the residual and the norm weights itself |
| 3 | `hc_up_mix_batch16` | Up projection and stream mix |
| 4 | `moe_router_batch` ×2 | Router logits, then the shared expert's gate |
| 5 | `moe_top` | Pick 8 of 256 experts per token |
| 6 | `moe_group` | List the tokens of each expert |
| 7 | `q16_pack` | Pack the shared expert's input |
| 8 | `moe_tile_f16` | Gather each expert's tokens. Layer 0: `moe_tile_a16` |
| 9 | `moe_iq4xs_joint` | Expert gate and up projections. Layer 0: `moe_iq4xs_a16` |
| 10 | `moe_q4k_f16` | Expert down projection |
| 11 | `q8_xmx_a16` ×2 | Shared expert: gate and up |
| 12 | `q16_pack` | SiLU(gate) × up, packed as INT16 |
| 13 | `q8_xmx_a16` | Shared expert: down |
| 14 | `moe_hc_pack` | Sum the experts, add to the residual, norms for the next layer, packed below 128 tokens only. Layers 0 and 39: `moe_sum`, then `hc_combine` |

## End, once after the last piece

| # | Kernel | Purpose |
|---:|---|---|
| 1 | `hc_norm` | Normalize the last token's residual |
| 2 | `hc_down_decode` | Down projection |
| 3 | `dense_proj_q8` | Up projection |
| 4 | `hc_mix` | Mix the four streams |
| 5 | `dense_q6k_head` | Logits |
| 6 | `head_choice` | Token of the highest logit, which the head kept; also clears it ahead of step 1 |

With a temperature above 0, the sampling kernels follow.

## Two pieces sharing expert reads

With 2,048 tokens in one call, [record_adjacent](../src/runner/prefill_adjacent.cpp)
changes layers 1 to 39:

1. The first piece runs part 1 and part 2 steps 1-5, 7 and 11-13.
2. The second piece runs the same.
3. `moe_group`, `moe_tile_f16`, `moe_iq4xs_joint` and `moe_q4k_f16` run once
   for both.
4. Step 14 runs once for each piece.

Embedding, the engram and layer 0 run separately for each piece.
