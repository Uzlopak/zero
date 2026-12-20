#include "qwen-vl/attention_reference.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cmath>
#include <vector>

int main() {
  constexpr size_t rows = 4, channels = 1152, stride = 3 * channels;
  std::vector<float> qkv(rows * stride, 0), out(rows * channels);
  for (size_t r = 0; r < rows; ++r)
    for (size_t c = 0; c < channels; ++c) qkv[r * stride + 2 * channels + c] = float(r * 2 + c % 7);
  zero::test_ok(zero::vl::attention_reference(qkv, rows, out));
  for (size_t r = 0; r < rows; ++r)
    for (size_t c = 0; c < channels; ++c)
      zero::test_require(out[r * channels + c] == float(3 + c % 7), "noncausal uniform attention");
  std::fill(qkv.begin(), qkv.end(), 0.0f);
  qkv[0] = std::sqrt(72.0f);
  qkv[3 * stride + channels] = std::log(3.0f);
  qkv[3 * stride + 2 * channels] = 8.0f;
  zero::test_ok(zero::vl::attention_reference(qkv, rows, out));
  zero::test_require(std::abs(out[0] - 4.0f) < 0.00001f, "nonuniform score includes final key");
  zero::test_require(out[channels] == 2.0f, "other query remains uniform");
  zero::test_require(!zero::vl::attention_reference(qkv, 0, out), "zero rows");
  zero::test_require(!zero::vl::attention_reference(qkv, rows + 1, out), "short inputs");
}
