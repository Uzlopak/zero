#include "test_support.hpp"
#include "nvfp4_moe_reference.hpp"

#include "nvfp4_codec.hpp"

#include <cmath>
#include <iostream>
#include <vector>

namespace zero {
namespace {
bool expect(bool condition, const char* message) {
  if (!condition) std::cerr << "nvfp4_moe_reference: " << message << '\n';
  return condition;
}
}

bool nvfp4_moe_reference_tests() {
  const Nvfp4MoeShape shape{};
  const auto m1 = test_value(make_nvfp4_moe_fixture(1, shape));
  const auto m4 = test_value(make_nvfp4_moe_fixture(4, shape));
  bool ok = true;
  ok &= expect(m1.gate_up.size() ==
                   static_cast<size_t>(shape.experts) * 2u * shape.intermediate *
                       nvfp4_block_count(shape.hidden) * 36u,
               "fused gate_up byte size");
  ok &= expect(m1.down.size() ==
                   static_cast<size_t>(shape.experts) * shape.hidden *
                       nvfp4_block_count(shape.intermediate) * 36u,
               "down byte size");

  const uint64_t gate0 = test_value(nvfp4_gate_up_byte_offset(shape, 0, 0, 0));
  const uint64_t up0 = test_value(nvfp4_gate_up_byte_offset(shape, 0, shape.intermediate, 0));
  const uint64_t gate_next_expert = test_value(nvfp4_gate_up_byte_offset(shape, 1, 0, 0));
  const uint64_t down0 = test_value(nvfp4_down_byte_offset(shape, 0, 0, 0));
  const uint64_t down_next_row = test_value(nvfp4_down_byte_offset(shape, 0, 1, 0));
  ok &= expect(gate0 == 0 && up0 == static_cast<uint64_t>(shape.intermediate) *
                                      nvfp4_block_count(shape.hidden) * 36u,
               "fused gate/up row offset");
  ok &= expect(gate_next_expert == static_cast<uint64_t>(2u) * shape.intermediate *
                                            nvfp4_block_count(shape.hidden) * 36u,
               "fused expert stride");
  ok &= expect(down0 == 0 && down_next_row ==
                              static_cast<uint64_t>(nvfp4_block_count(shape.intermediate)) * 36u,
               "down row offset");

  const auto* gate_block = reinterpret_cast<const BlockNVFP4*>(m1.gate_up.data() + gate0);
  const auto* up_block = reinterpret_cast<const BlockNVFP4*>(m1.gate_up.data() + up0);
  const auto* down_block = reinterpret_cast<const BlockNVFP4*>(m1.down.data() + down0);
  ok &= expect(std::isfinite(nvfp4_value(*gate_block, 0)) &&
                   std::isfinite(nvfp4_value(*up_block, 63)),
               "fused gate and up rows decode");
  ok &= expect(std::isfinite(nvfp4_value(*down_block, 63)),
               "down block decodes through its last value");

  std::vector<uint32_t> routed;
  std::vector<float> weights;
  test_ok(nvfp4_route_reference(m4, routed, weights));
  ok &= expect(routed == m4.routed_experts && weights == m4.route_weights,
               "stored routing metadata matches recomputed routing");
  ok &= expect(routed.size() == 4u * shape.top_k &&
                   nvfp4_distinct_experts(m4) >= 4u,
               "M=4 routes and expert coverage");

  std::vector<float> output1, output4, repeat;
  test_ok(nvfp4_moe_reference(m1, output1));
  test_ok(nvfp4_moe_reference(m4, output4));
  test_ok(nvfp4_moe_reference(m4, repeat));
  ok &= expect(output1.size() == shape.hidden &&
                   output4.size() == 4u * shape.hidden,
               "reference output shapes");
  ok &= expect(nvfp4_max_abs_error(output4, repeat) == 0.0f,
               "reference is deterministic");
  ok &= expect(nvfp4_max_abs_error(output4, std::vector<float>(output4.size(), 0.0f)) >
                   0.0f,
               "reference produces nonzero output");
  std::vector<float> perturbed = output4;
  test_require(!perturbed.empty(),"reference output must contain a perturbation target");
  perturbed[0] += 0.125f;
  ok &= expect(std::abs(nvfp4_max_abs_error(perturbed, output4) - 0.125f) < 1e-7f,
               "max_abs_error reports the exact perturbation");
  for (float value : output4) ok &= expect(std::isfinite(value), "finite M=4 output");
  return ok;
}

}  // namespace zero
