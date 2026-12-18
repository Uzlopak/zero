#include "qwen-vl/grid.hpp"
#include <algorithm>
#include <cmath>

namespace zero::vl {
namespace {
constexpr uint32_t kCellPixels = 32;
constexpr uint32_t kCellArea = kCellPixels * kCellPixels;
constexpr uint32_t kMinRows = 8;
constexpr uint32_t kMaxRows = 1024;

uint32_t round_cells(uint32_t pixels) {
  const auto cells = pixels / kCellPixels;
  const auto remainder = pixels % kCellPixels;
  const bool round_up = remainder > kCellPixels / 2
      || (remainder == kCellPixels / 2 && (cells & 1u));
  return std::max(1u, cells + round_up);
}
}

Result<VisionGrid> image_grid(uint32_t width, uint32_t height, uint32_t context) {
  if (!width || !height || uint64_t(width) * height > 32'000'000 ||
      std::max(width, height) > 200 * uint64_t(std::min(width, height)))
    return failure("image dimensions exceed size or aspect ratio limits", ErrorCode::validation);
  if (!context) return failure("image grid needs a positive context size");

  VisionGrid grid{round_cells(width), round_cells(height)};
  const auto aligned_area = grid.width * grid.height;
  const auto max_rows = std::min(context, kMaxRows);
  // mtmd tests the aligned area, then rescales the original dimensions in
  // single precision. The input bounds also keep the rescaled axes in range.
  const float original_area = static_cast<float>(height) * static_cast<float>(width);
  if (aligned_area > max_rows) {
    const float beta = std::sqrt(original_area / static_cast<float>(max_rows * kCellArea));
    grid.width = std::max(1u, static_cast<uint32_t>(std::floor(static_cast<float>(width) / beta / kCellPixels)));
    grid.height = std::max(1u, static_cast<uint32_t>(std::floor(static_cast<float>(height) / beta / kCellPixels)));
  } else if (aligned_area < kMinRows) {
    const float beta = std::sqrt(static_cast<float>(kMinRows * kCellArea) / original_area);
    grid.width = static_cast<uint32_t>(std::ceil(static_cast<float>(width) * beta / kCellPixels));
    grid.height = static_cast<uint32_t>(std::ceil(static_cast<float>(height) * beta / kCellPixels));
  }
  if (uint64_t(grid.width) * grid.height > context)
    return failure("image grid exceeds the context");
  return grid;
}
}
