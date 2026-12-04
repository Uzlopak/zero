#pragma once
#include "status.hpp"
#include <cstddef>
#include <optional>
#include <span>

namespace zero {
inline constexpr double kXmxDecodeMaxAbsError=2e-5;
struct XmxDecodeComparison {
  size_t values=0, differing_values=0, nonfinite_values=0;
  std::optional<size_t> first_difference;
  double max_abs_error=0, max_relative_error=0;
  bool exact() const { return values && !differing_values && !nonfinite_values; }
  bool acceptable() const;
};
[[nodiscard]] Result<XmxDecodeComparison> compare_xmx_decode(
    std::span<const float> reference,std::span<const float> candidate);
}
