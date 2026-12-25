#pragma once
// FP32 CPU reference of the text encoder.
#include "core/status.hpp"
#include "qwen-image/text_config.hpp"
#include "qwen-image/text_image.hpp"

namespace zero::qwen_image {
// The residual stream after the last block, [tokens][hidden], without the first `drop` rows (the system turn).
[[nodiscard]] Result<std::vector<float>> encode_text(const TextWeights&, std::span<const uint32_t> tokens,
                                                     uint32_t drop, std::span<const TextImage> images={}, float rope_base=5e6f);
}
