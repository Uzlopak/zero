#pragma once
#include <cstdint>
#include <vector>
namespace zero {
struct MoEFixture { uint32_t m=4, hidden=2048, intermediate=768, experts=128; std::vector<float> input, output; };
MoEFixture make_fixture(uint32_t m, uint32_t kind=0);
void moe_reference(const MoEFixture& fixture, std::vector<float>& output);
float max_abs_error(const std::vector<float>& a, const std::vector<float>& b);
}

