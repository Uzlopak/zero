#include "cli/model_sampler.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
Result<SampleParams> sample_params(double temperature, double top_p, double uniform) {
  if (!std::isfinite(temperature) || !(temperature > 0))
    return failure("GPU sampling needs a positive finite temperature");
  if (!(top_p > 0 && top_p <= 1)) return failure("top-p must be in (0, 1]");
  if (!(uniform >= 0 && uniform < 1)) return failure("sampling draw must be in [0, 1)");
  // Keep the reciprocal normalized even when a finite double temperature is
  // outside the FP32 range of the shader.
  int exponent;
  const auto fraction = std::frexp(temperature, &exponent);
  return SampleParams{float(0.5 / fraction), float(top_p),
                      std::min(float(uniform), 0x1.fffffep-1f), 1-exponent};
}
}
