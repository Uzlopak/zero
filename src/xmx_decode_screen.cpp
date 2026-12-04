#include "xmx_decode_screen.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdint>

namespace zero {
bool XmxDecodeComparison::acceptable() const {
  return values && !nonfinite_values && std::isfinite(max_abs_error) &&
      max_abs_error>=0 && max_abs_error<=kXmxDecodeMaxAbsError;
}
Result<XmxDecodeComparison> compare_xmx_decode(std::span<const float> reference,
                                              std::span<const float> candidate) {
  if (reference.empty() || reference.size()!=candidate.size())
    return failure("decode screen requires equal nonempty handoff spans");
  XmxDecodeComparison result;
  result.values=reference.size();
  for (size_t i=0;i<reference.size();++i) {
    const double expected=reference[i], actual=candidate[i];
    const bool different=std::bit_cast<uint32_t>(reference[i])!=std::bit_cast<uint32_t>(candidate[i]);
    const bool nonfinite=!std::isfinite(expected) || !std::isfinite(actual);
    result.differing_values+=size_t(different);
    result.nonfinite_values+=size_t(nonfinite);
    if ((different || nonfinite) && !result.first_difference) result.first_difference=i;
    if (nonfinite) continue;
    const double error=std::abs(expected-actual);
    result.max_abs_error=std::max(result.max_abs_error,error);
    // At a zero reference report absolute error rather than an undefined ratio.
    result.max_relative_error=std::max(result.max_relative_error,expected==0?error:error/std::abs(expected));
  }
  return result;
}
}
