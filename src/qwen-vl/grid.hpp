#pragma once
#include "model/vision.hpp"

namespace zero::vl {
// Merged grid dimensions. Each cell expands to one image pad token.
[[nodiscard]] Result<VisionGrid> image_grid(uint32_t width, uint32_t height, uint32_t context);
}
