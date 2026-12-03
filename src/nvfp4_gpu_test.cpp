#include "test_support.hpp"
#include "nvfp4_gpu.hpp"
#include "nvfp4_moe_reference.hpp"
#include "nvfp4_test_fixture.hpp"
#include "nvfp4_activation_layout.hpp"

#include <algorithm>
#include <cmath>
#include <iostream>
namespace zero {
namespace {

bool check_fixture(uint32_t batch, bool zero_input, bool disjoint_experts = false,
                   bool packed_int8 = false,uint32_t hidden=128u,bool analytical=false) {
  const uint32_t experts = disjoint_experts ? 32u : 16u;
  const uint32_t intermediate = packed_int8 ? 128u : 64u;
  auto fixture = test_value(make_nvfp4_moe_fixture(batch, {hidden, intermediate, experts, 8}));
  if (zero_input) {
    std::ranges::fill(fixture.input, 0.0f);
    test_ok(nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights));
  } else if (disjoint_experts) {
    // Four orthogonal tokens each route to their own eight-expert block.
    // This fills the compact expert directory to its last slot.
    std::ranges::fill(fixture.input, 0.0f);
    std::ranges::fill(fixture.router_weight, 0.0f);
    for (uint32_t token = 0; token < batch; ++token)
      fixture.input[token * hidden + token] = 1.0f;
    for (uint32_t expert = 0; expert < experts; ++expert)
      fixture.router_weight[expert * hidden + expert / 8u] = 0.5f + 0.01f * float(expert % 8u);
    test_ok(nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights));
  } else if(analytical) {
    std::ranges::fill(fixture.input,1.0f);
    std::ranges::fill(fixture.norm_weight,1.0f);
    for(auto* weights:{&fixture.gate_up,&fixture.down}) {
      for(size_t block=0;block<weights->size();block+=36) {
        std::fill_n(weights->data()+block,4,uint8_t(0x20));
        std::fill_n(weights->data()+block+4,32,uint8_t(0x22));
      }
    }
    // Constant activation/weight groups are exactly INT8 representable. This
    // widens K without introducing an unrelated quantization-error stress case.
    test_ok(nvfp4_route_reference(fixture,fixture.routed_experts,fixture.route_weights));
  }
  for (auto* weights : {&fixture.gate_up, &fixture.down}) {
    const uint8_t exponent_shift = packed_int8 && weights == &fixture.down ? 5 : 2;
    for (size_t i = 0; i < weights->size(); i += 36)
      for (size_t group = 0; group < 4; ++group)
        (*weights)[i+group]=test_nvfp4_scale_shift((*weights)[i+group],-int(exponent_shift));
  }
  std::vector<float> expected;
  test_ok(nvfp4_moe_reference(fixture, expected));
  const auto unique = nvfp4_distinct_experts(fixture);
  if (disjoint_experts && unique != batch * 8u) return false;
  if (batch == 4 && !zero_input && !disjoint_experts && !analytical && (unique <= 8 || unique >= experts)) {
    std::cerr << "XMX fixture must cover shared, distinct and inactive experts\n";
    return false;
  }
  const std::vector<float> scale(experts, 1.0f);
  const Nvfp4GpuInputs inputs{fixture.input, fixture.norm_weight, fixture.router_weight,
                             scale, scale, fixture.gate_up, fixture.down};
  auto gpu = test_value(Nvfp4Gpu::create({batch, hidden, intermediate, experts, 1}, inputs, true));
  if (packed_int8 != gpu.uses_xmx_int8()) return false;
  const auto diagnostics = test_value(gpu.diagnostics());
  test_ok(require_xmx_diagnostics(diagnostics, gpu.uses_xmx_int8()));
  if (diagnostics.slm_bytes > 16384) {
    std::cerr << "XMX workspace exceeds the 24-workgroup SLM budget: " << diagnostics.slm_bytes << '\n';
    return false;
  }
  for (uint32_t grid : {2u, kXmxMaxGrid, 2u}) {
    test_value(gpu.dispatch(grid));
    float error = 0.0f, peak = 0.0f;
    double error_norm = 0.0, expected_norm = 0.0;
    for (size_t i = 0; i < expected.size(); ++i) {
      const float actual = gpu.output()[i];
      if (!std::isfinite(actual)) return false;
      error = std::max(error, std::abs(actual - expected[i]));
      peak = std::max(peak, std::abs(actual));
      error_norm += double(actual - expected[i]) * (actual - expected[i]);
      expected_norm += double(expected[i]) * expected[i];
    }
    const double relative_l2 = expected_norm == 0.0 ? 0.0 : std::sqrt(error_norm / expected_norm);
    const bool routes_match = std::ranges::equal(gpu.routed_experts(), fixture.routed_experts);
    std::cout << "xmx_moe synthetic M=" << batch << " grid=" << grid
              << " U=" << unique << " zero_input=" << zero_input
              << " int8=" << packed_int8 << " max_abs_err=" << error << " relative_l2=" << relative_l2
              << " simd8=" << gpu.uses_xmx_int8() << " peak=" << peak << " routes_match=" << routes_match << '\n';
    if (!routes_match || error >= 1e-2f || relative_l2 >= 0.02 ||
        (zero_input ? peak != 0.0f : peak <= 0.01f))
      return false;
  }
  return true;
}

} // namespace

bool nvfp4_xmx_megakernel_test() {
  const auto exclusive_k16=[](uint32_t panels,uint32_t stride) {
    std::vector<uint32_t> owners(panels);
    for(uint32_t subgroup=0;subgroup<16;++subgroup)
      for(uint32_t panel=subgroup*2;panel<panels;panel+=stride)
        for(uint32_t half=0;half<2&&panel+half<panels;++half)++owners[panel+half];
    return std::ranges::all_of(owners,[](uint32_t count){return count==1;});
  };
  test_require(!exclusive_k16(20,16),"ownership fixture missed the historical SG0/SG8 overlap");
  for(uint32_t panels:{4u,8u,16u,20u,24u,32u,36u,144u})
    test_require(exclusive_k16(panels,NVFP4_PACKED_K16_STRIDE(16u)),"packed K16 panels have overlapping writers");
  if (xmx_grid_limit(16384) != kXmxMaxGrid || xmx_grid_limit(16385) != 16u) {
    std::cerr << "XMX grid limit must use rounded SLM allocations\n";
    return false;
  }
  bool passed = check_fixture(1, false);
  passed &= check_fixture(4, true);
  passed &= check_fixture(4, false);
  passed &= check_fixture(4, false, true);
  passed &= check_fixture(4, true, false, true);
  passed &= check_fixture(4, false, false, true);
  passed &= check_fixture(4, false, true, true);
  passed &= check_fixture(1, false, false, true);
  // K>=320 crosses the old overlapping SG0/SG8 packed-activation stride.
  passed &= check_fixture(4,false,false,true,384,true);
  return passed;
}

} // namespace zero
