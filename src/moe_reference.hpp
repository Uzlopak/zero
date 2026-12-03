#pragma once
#include "status.hpp"
#include <cstdint>
#include <span>
#include <vector>
namespace zero {
struct MoEFixture {
  uint32_t m=4, hidden=2048, intermediate=768, experts=128;
  std::vector<float> input, norm, router, gate_q4k, up_q4k, down_q4k, output;
  std::vector<uint32_t> routed_experts;
};
MoEFixture make_fixture(uint32_t m, uint32_t kind=0);
[[nodiscard]] Status copy_fixture_router(std::span<float> destination, const MoEFixture&);
void moe_reference(const MoEFixture& fixture, std::vector<float>& output);
float max_abs_error(const std::vector<float>& a, const std::vector<float>& b);
uint32_t distinct_experts(const MoEFixture& fixture);
}

