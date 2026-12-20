#pragma once
#include "model/vision.hpp"
#include <bit>
#include <vector>

namespace zero::vl::test_fixture {
// Walk the source image in raster order, independent of the kernel's patch traversal.
inline std::vector<uint16_t> patch_reference(VisionGrid grid, std::span<const uint8_t> rgb) {
  std::vector<uint16_t> packed(rgb.size());
  for (uint32_t y=0; y<grid.height*32; ++y) {
    for (uint32_t x=0; x<grid.width*32; ++x) {
      const auto cell = (y/32)*grid.width + x/32;
      const auto patch = cell*4 + (y/16%2)*2 + x/16%2;
      for (uint32_t c=0; c<3; ++c) {
        const auto sample = rgb[(y*grid.width*32+x)*3+c];
        const float value = (float(sample)/255.0f - 0.5f)/0.5f;
        const auto index = patch*768 + c*256 + (y%16)*16 + x%16;
        packed[index] = std::bit_cast<uint16_t>(_Float16(value));
      }
    }
  }
  return packed;
}
}
