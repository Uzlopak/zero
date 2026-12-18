#pragma once
#include "qwen-vl/image_format.hpp"
#include <vector>

namespace zero::vl {
struct PixelView {
  ImageHeader header;
  uint32_t channels;
  size_t stride;
  std::span<const uint8_t> pixels;
};

struct DecodeWorkspace {
  std::vector<uint8_t> pixels, scratch;
};

// The view borrows the workspace until its next use. Count-only misses
// must also validate the full input, including a possible second frame.
[[nodiscard]] Result<PixelView> decode_image(std::span<const uint8_t> bytes, DecodeWorkspace& workspace,
                                             ImageLabels labels = {});
}
