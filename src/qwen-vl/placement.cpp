#include "qwen-vl/placement.hpp"

namespace zero::vl {
Result<ResizePlacement> select_resize(ResizeShape s, std::optional<ResizeShape> recorded,
                                      std::optional<ResizeShape> previous) {
  const uint64_t input_pixels = uint64_t(s.source_width)*s.source_height;
  const uint64_t output_pixels = uint64_t(s.target_width)*s.target_height;
  if (!s.source_width || !s.source_height || !s.target_width || !s.target_height ||
      s.target_width > 65536 || s.target_height > 65536 || input_pixels > 32'000'000 ||
      output_pixels > 32'000'000 || uint64_t(s.target_width)*s.source_height > 32'000'000 ||
      (s.channels != 3 && s.channels != 4) ||
      s.stride < uint64_t(s.source_width)*s.channels)
    return failure("invalid resize placement shape", ErrorCode::validation);
  if (s.source_width == s.target_width && s.source_height == s.target_height &&
      s.channels == 3 && s.stride == uint64_t(s.source_width)*3)
    return ResizePlacement::direct;
  if (recorded && *recorded == s) return ResizePlacement::replay;
  // On Arc 140T a repeated shape amortizes recording earlier than a one-off image.
  const uint32_t side = previous == s ? 192 : 384;
  return output_pixels < side*side ? ResizePlacement::cpu : ResizePlacement::record;
}
}
