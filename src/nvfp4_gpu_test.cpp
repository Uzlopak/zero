#include "nvfp4_gpu.hpp"
#include "nvfp4_moe_reference.hpp"

#include <algorithm>
#include <cmath>
#include <iostream>
namespace zero {
namespace {

bool check_fixture(uint32_t batch, bool zero_input) {
  auto fixture = make_nvfp4_moe_fixture(batch, {128, 64, 16, 8});
  if (zero_input) {
    std::ranges::fill(fixture.input, 0.0f);
    nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights);
  }
  for (auto* weights : {&fixture.gate_up, &fixture.down}) {
    for (size_t i = 0; i < weights->size(); i += 36)
      for (size_t group = 0; group < 4; ++group) (*weights)[i + group] -= 2;
  }
  std::vector<float> expected;
  nvfp4_moe_reference(fixture, expected);
  const auto unique = nvfp4_distinct_experts(fixture);
  if (batch == 4 && !zero_input && (unique <= 8 || unique >= 16)) {
    std::cerr << "XMX fixture must cover shared, distinct and inactive experts\n";
    return false;
  }
  const std::vector<float> scale(16, 1.0f);
  const Nvfp4GpuInputs inputs{fixture.input, fixture.norm_weight, fixture.router_weight,
                             scale, scale, fixture.gate_up, fixture.down};
  Nvfp4Gpu gpu({batch, 128, 64, 16, 1}, inputs, true);
  require_xmx_diagnostics(gpu.diagnostics());
  for (uint32_t iteration = 0; iteration < 2; ++iteration) {
    gpu.dispatch(2);
    float error = 0.0f, peak = 0.0f;
    for (size_t i = 0; i < expected.size(); ++i) {
      const float actual = gpu.output()[i];
      if (!std::isfinite(actual)) return false;
      error = std::max(error, std::abs(actual - expected[i]));
      peak = std::max(peak, std::abs(actual));
    }
    const bool routes_match = std::ranges::equal(gpu.routed_experts(), fixture.routed_experts);
    std::cout << "xmx_moe synthetic M=" << batch << " U=" << unique << " zero_input=" << zero_input
              << " max_abs_err=" << error << " peak=" << peak << " routes_match=" << routes_match << '\n';
    if (!routes_match || error >= 1e-2f || (zero_input ? peak != 0.0f : peak <= 0.01f))
      return false;
  }
  return true;
}

} // namespace

bool nvfp4_xmx_megakernel_test() {
  return check_fixture(1, false) && check_fixture(4, true) && check_fixture(4, false);
}

} // namespace zero
