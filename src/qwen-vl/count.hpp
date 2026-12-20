#pragma once
#include "qwen-vl/decode.hpp"
#include "qwen-vl/grid.hpp"

namespace zero::vl {
// Validates the full image, including extra-frame rejection, before returning its grid.
[[nodiscard]] Result<VisionGrid> count_image(std::span<const uint8_t> bytes, uint32_t context,
                                             DecodeWorkspace& workspace, ImageLabels labels = {});
}
