#pragma once
// FP32 CPU reference of the text encoder. With text only, every M-RoPE axis has the same position, so it is
// ordinary RoPE.
#include "core/status.hpp"
#include "qwen-image/text_config.hpp"

namespace zero::qwen_image {
// The residual stream after the last block, [tokens][hidden], without the first `drop` rows (the system turn).
[[nodiscard]] Result<std::vector<float>> encode_text(const TextWeights&, std::span<const uint32_t> tokens,
                                                     uint32_t drop, float rope_base=5e6f);
}
