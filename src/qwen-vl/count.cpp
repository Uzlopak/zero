#include "qwen-vl/count.hpp"

namespace zero::vl {
Result<VisionGrid> count_image(std::span<const uint8_t> bytes, uint32_t context,
                               DecodeWorkspace& workspace, ImageLabels labels) {
  ZERO_ASSIGN(image, decode_image(bytes, workspace, labels));
  return image_grid(image.header.width, image.header.height, context);
}
}
