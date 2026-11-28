#include "moe_reference.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
MoEFixture make_fixture(uint32_t m, uint32_t kind) {
  MoEFixture fixture;
  fixture.m = m;
  fixture.input.resize(static_cast<size_t>(m) * fixture.hidden, 0.0f);
  for (uint32_t token = 0; token < m; ++token) {
    for (uint32_t k = 0; k < fixture.hidden; ++k) {
      if (kind == 1) fixture.input[token * fixture.hidden + k] = (k == 3) ? 2.0f : 0.0f;
      else if (kind == 2) fixture.input[token * fixture.hidden + k] =
          std::sin(0.013f * static_cast<float>((token + 1) * (k + 3)));
    }
  }
  fixture.output.resize(fixture.input.size(), 0.0f);
  return fixture;
}

void moe_reference(const MoEFixture& fixture, std::vector<float>& output) {
  output.assign(static_cast<size_t>(fixture.m) * fixture.hidden, 0.0f);
  for (uint32_t token = 0; token < fixture.m; ++token) {
    const float* x = fixture.input.data() + static_cast<size_t>(token) * fixture.hidden;
    float sum = 0.0f;
    for (uint32_t k = 0; k < fixture.hidden; ++k) sum += x[k] * x[k];
    const float inv_rms = 1.0f / std::sqrt(sum / fixture.hidden + 1e-5f);
    for (uint32_t k = 0; k < fixture.hidden; ++k)
      output[static_cast<size_t>(token) * fixture.hidden + k] = x[k] * inv_rms;
  }
}

float max_abs_error(const std::vector<float>& a, const std::vector<float>& b) {
  if (a.size() != b.size()) return INFINITY;
  float error = 0.0f;
  for (size_t i = 0; i < a.size(); ++i) error = std::max(error, std::fabs(a[i] - b[i]));
  return error;
}
} // namespace zero
