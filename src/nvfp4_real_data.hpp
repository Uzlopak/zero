#pragma once
#include "nvfp4_codec.hpp"
#include "status.hpp"
#include <span>
#include <vector>

namespace zero {
float real_nvfp4_block_dot(const BlockNVFP4&, std::span<const float, 64>, float sum = 0);
[[nodiscard]] Result<std::vector<float>> real_nvfp4_router(std::span<const float> gguf_tensor,
                                                          uint32_t hidden, uint32_t experts);
}
