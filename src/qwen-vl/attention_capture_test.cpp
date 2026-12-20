#include "core/test_support.hpp"
#include <bit>
#include <cstdint>
#include <fstream>
#include <string>
#include <vector>

namespace {
std::vector<float> read(const std::string& path, size_t count) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  zero::test_require(bool(in) && in.tellg() == std::streamoff(count * sizeof(float)), "capture size");
  std::vector<float> values(count);
  zero::test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(values.data()),
                                          std::streamsize(count * sizeof(float)))), "capture read");
  return values;
}
}

int main(int argc, char** argv) {
  zero::test_require(argc == 4, "usage: attention_capture_test PREFIX GRID_W GRID_H");
  const auto w = zero::test_value(zero::parse_number<uint32_t>(argv[2], "width"));
  const auto h = zero::test_value(zero::parse_number<uint32_t>(argv[3], "height"));
  zero::test_require(w && h && uint64_t(w) * h <= 1024, "grid");
  const size_t count = size_t(w) * h * 4 * 1152;
  const std::string prefix(argv[1]);
  std::ifstream weight(prefix + ".projection_weight.f16", std::ios::binary | std::ios::ate);
  zero::test_require(bool(weight) && weight.tellg() == std::streamoff(1152 * 1152 * 2), "projection weight size");
  const auto input = read(prefix + ".input.f32", count);
  const auto attention = read(prefix + ".attn_out.f32", count);
  const auto output = read(prefix + ".ffn_inp.f32", count);
  const auto projection = read(prefix + ".projection.f32", count);
  const auto bias = read(prefix + ".projection_bias.f32", 1152);
  (void) read(prefix + ".kqv_out.f32", count);
  for (size_t i = 0; i < count; ++i) {
    zero::test_require(std::bit_cast<uint32_t>(projection[i] + bias[i % 1152]) ==
                       std::bit_cast<uint32_t>(attention[i]), "projection bias mismatch");
    zero::test_require(std::bit_cast<uint32_t>(input[i] + attention[i]) ==
                       std::bit_cast<uint32_t>(output[i]), "residual mismatch");
  }
}
