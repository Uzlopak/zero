#include "runner/model_sampler.hpp"

#include <algorithm>
#include <cmath>
#include <format>

namespace zero {
Result<SampleParams> sample_params(double temperature, double top_p, double uniform) {
  if (!std::isfinite(temperature) || !(temperature > 0))
    return failure(std::format("GPU sampling needs a positive finite temperature: {}", temperature));
  if (!(top_p > 0 && top_p <= 1)) return failure(std::format("top-p must be in (0, 1]: {}", top_p));
  if (!(uniform >= 0 && uniform < 1)) return failure(std::format("sampling draw must be in [0, 1): {}", uniform));
  // Keep the reciprocal normalized even when a finite double temperature is
  // outside the FP32 range of the shader.
  int exponent;
  const auto fraction = std::frexp(temperature, &exponent);
  return SampleParams{float(0.5 / fraction), float(top_p),
                      std::min(float(uniform), 0x1.fffffep-1f), 1-exponent};
}
}
