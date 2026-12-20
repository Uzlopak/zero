#pragma once
#include "core/status.hpp"

namespace zero::vl {
struct ResizeShape {
  uint32_t source_width, source_height, target_width, target_height, stride, channels;
  bool operator==(const ResizeShape&) const = default;
};
enum class ResizePlacement { direct, cpu, record, replay };

// A recorded shape is eligible only while its buffers and serialized context remain live.
[[nodiscard]] Result<ResizePlacement> select_resize(ResizeShape shape,
                                                    std::optional<ResizeShape> recorded = {},
                                                    std::optional<ResizeShape> previous = {});
}
