#include "nvfp4_gpu.hpp"
#include "nvfp4_moe_reference.hpp"

#include <algorithm>
#include <cmath>
#include <iostream>
namespace zero {
namespace {

bool check_fixture(uint32_t batch, bool zero_input, bool disjoint_experts = false) {
  const uint32_t experts = disjoint_experts ? 32u : 16u;
  auto fixture = make_nvfp4_moe_fixture(batch, {128, 64, experts, 8});
  if (zero_input) {
    std::ranges::fill(fixture.input, 0.0f);
    nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights);
  } else if (disjoint_experts) {
    // Four orthogonal tokens each route to their own eight-expert block.
    // This fills the compact expert directory to its last slot.
    std::ranges::fill(fixture.input, 0.0f);
    std::ranges::fill(fixture.router_weight, 0.0f);
    for (uint32_t token = 0; token < batch; ++token)
      fixture.input[token * 128u + token] = 1.0f;
    for (uint32_t expert = 0; expert < experts; ++expert)
      fixture.router_weight[expert * 128u + expert / 8u] = 0.5f + 0.01f * float(expert % 8u);
    nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights);
  }
  for (auto* weights : {&fixture.gate_up, &fixture.down}) {
    for (size_t i = 0; i < weights->size(); i += 36)
      for (size_t group = 0; group < 4; ++group) (*weights)[i + group] -= 2;
  }
  std::vector<float> expected;
  nvfp4_moe_reference(fixture, expected);
  const auto unique = nvfp4_distinct_experts(fixture);
  if (disjoint_experts && unique != batch * 8u) return false;
  if (batch == 4 && !zero_input && !disjoint_experts && (unique <= 8 || unique >= experts)) {
    std::cerr << "XMX fixture must cover shared, distinct and inactive experts\n";
    return false;
  }
  const std::vector<float> scale(experts, 1.0f);
  const Nvfp4GpuInputs inputs{fixture.input, fixture.norm_weight, fixture.router_weight,
                             scale, scale, fixture.gate_up, fixture.down};
  Nvfp4Gpu gpu({batch, 128, 64, experts, 1}, inputs, true);
  const auto diagnostics = gpu.diagnostics();
  require_xmx_diagnostics(diagnostics);
  if (diagnostics.slm_bytes > 4096) {
    std::cerr << "XMX compact workspace exceeds 4 KiB: " << diagnostics.slm_bytes << '\n';
    return false;
  }
  for (uint32_t grid : {2u, kXmxMaxGrid, 2u}) {
    gpu.dispatch(grid);
    float error = 0.0f, peak = 0.0f;
    for (size_t i = 0; i < expected.size(); ++i) {
      const float actual = gpu.output()[i];
      if (!std::isfinite(actual)) return false;
      error = std::max(error, std::abs(actual - expected[i]));
      peak = std::max(peak, std::abs(actual));
    }
    const bool routes_match = std::ranges::equal(gpu.routed_experts(), fixture.routed_experts);
    std::cout << "xmx_moe synthetic M=" << batch << " grid=" << grid
              << " U=" << unique << " zero_input=" << zero_input
              << " max_abs_err=" << error << " peak=" << peak << " routes_match=" << routes_match << '\n';
    if (!routes_match || error >= 1e-2f || (zero_input ? peak != 0.0f : peak <= 0.01f))
      return false;
  }
  return true;
}

} // namespace

bool nvfp4_xmx_megakernel_test() {
  if (xmx_grid_limit(16384) != kXmxMaxGrid || xmx_grid_limit(16385) != 16u) {
    std::cerr << "XMX grid limit must use rounded SLM allocations\n";
    return false;
  }
  return check_fixture(1, false) && check_fixture(4, true) &&
         check_fixture(4, false) && check_fixture(4, false, true);
}

} // namespace zero
