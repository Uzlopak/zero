#pragma once
// Which attention path the prompt's dispatches take: tokens per dispatch and the bounds of the fused kernels.
#include "layers/attn.hpp"

namespace zero {
// Tokens a prefill attention dispatch takes at most: its partial sums are the largest per-token buffer.
inline constexpr uint32_t qwen4_attn_slice=256;
// attn_full_prefill_nvfp4 (dense prompt attention and its merge in one kernel) keeps one 64-key chunk a run, so it takes prompts up to
// this many visible keys, and whole groups of eight tokens. Below 32 tokens attn_g8 with attn_merge is faster.
inline constexpr uint32_t qwen4_attn_full_keys=qwen4_attn_segments*64;
inline constexpr bool qwen4_attn_full_width(uint32_t tokens) { return tokens>=32 && tokens%8==0; }
inline constexpr bool qwen4_attn_full_at(uint32_t last, uint32_t blocks) {
  return last<qwen4_attn_full_keys && !qwen4_qsa_selects_at(last,blocks);
}
// attn_qsa_prefill_nvfp4 (sparse prompt attention and its merge in one kernel) takes lists of up to this many blocks and the tail.
// One token alone is faster in attn_qsa, whose groups share its keys.
inline constexpr uint32_t qwen4_attn_qsa_blocks=512;
inline constexpr bool qwen4_attn_qsa_width(uint32_t tokens) { return tokens>=8; }
// Short pieces take it before their tokens select, over lists of every position: with a token a group they keep the GPU busy, where
// attn_full_prefill_nvfp4 has a group for eight. The bounds are measured (studio/attn_qsa_prefill_nvfp4/early.cpp).
inline constexpr bool qwen4_attn_qsa_early(uint32_t tokens, uint32_t last) {
  return qwen4_attn_qsa_width(tokens) && (tokens<=16 || (tokens<=48 && last+1>=13*tokens));
}
}
