#pragma once
#include "qwen-vl/decode.hpp"

namespace zero::vl {
struct ResizeWorkspace {
  DecodeBuffer horizontal, output, bounds, weights;
};

struct ResizeCoefficients {
  std::span<const int32_t> bounds, weights;
  uint32_t stride;
};

// Two bounds per coordinate, followed by its fixed-stride coefficient table.
[[nodiscard]] Result<size_t> resize_plan_bytes(uint32_t source, uint32_t target);

// Borrowed spans remain valid until the workspace is reused.
[[nodiscard]] Result<ResizeCoefficients> resize_coefficients(uint32_t source, uint32_t target,
                                                             ResizeWorkspace& workspace);

// The returned pixels borrow workspace storage until its next use.
[[nodiscard]] Result<PixelView> resize_cpu(PixelView input, uint32_t width, uint32_t height,
                                           ResizeWorkspace& workspace);
}
