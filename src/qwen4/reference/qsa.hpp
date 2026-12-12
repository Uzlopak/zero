#pragma once
// Qwen4's sparse attention (QSA) selection on the CPU, the reference for the GPU path. After vLLM's qwen4_exp
// indexer (models/qwen4_exp/xpu/qsa_indexer.py) and llama.cpp's build_qsa_sel. An attention layer keeps each
// token's raw indexer key (k_proj, neither normed nor rotated); every complete block of `pool` positions gets one
// pooled key: the mean of its raw keys, RMS-normed and rotated to the block's first position. A token at position
// p sees (p + 1) / pool complete blocks. Once there are more than `blocks` of them it scores each with its indexer
// query (q_proj, each head RMS-normed and rotated to p) and attends to the cells of the `blocks` best blocks plus
// the unfinished tail. Up to blocks * pool + pool - 1 positions every cell is kept: causal attention.
#include "core/status.hpp"

#include <cstdint>
#include <span>
#include <vector>

namespace zero {
struct Qwen4QsaShape {
  uint32_t heads, width;    // indexer query heads, key width
  uint32_t pool, blocks;    // positions per block, blocks kept (indexer top-k / pool)
  uint32_t rope_dims;       // rotated leading dimensions, as in the attention heads
  float rope_base, epsilon;
};
// The pooled key of a block from its `pool` raw keys ([pool][width]), rotated to `first`. The norm's weights are
// stored with Gemma's + 1 applied.
[[nodiscard]] Status qwen4_qsa_pool(std::span<const float> raw, std::span<const float> norm, uint32_t first,
                                    const Qwen4QsaShape&, std::span<float> pooled);
// The indexer query in place ([heads][width]): each head RMS-normed and rotated to `position`.
[[nodiscard]] Status qwen4_qsa_query(std::span<float> q, std::span<const float> norm, uint32_t position,
                                     const Qwen4QsaShape&);
// score[b] = sum over heads h of max(q_h . pooled_b, 0), one per pooled key ([blocks][width]).
[[nodiscard]] Status qwen4_qsa_scores(std::span<const float> q, std::span<const float> pooled, const Qwen4QsaShape&,
                                      std::span<float> scores);
// Whether a token at `position` selects: it sees more complete blocks than are kept.
[[nodiscard]] bool qwen4_qsa_selects(uint32_t position, const Qwen4QsaShape&);
// The cells a token at `position` attends, ascending: every cell up to it, or once it selects, the cells of the
// `blocks` highest-scoring complete blocks (the lower block on equal scores; a NaN score counts as 0), then the
// tail. `scores` holds one per complete block when the token selects.
[[nodiscard]] Result<std::vector<uint32_t>> qwen4_qsa_cells(std::span<const float> scores, uint32_t position,
                                                            const Qwen4QsaShape&);
}
