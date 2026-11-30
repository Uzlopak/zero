#pragma once
#include "mtp_kernels.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <random>
#include <stdfloat>
#include <vector>

// Shared fixtures of the DSpark kernel tests. Expected values are computed in
// the tests from first principles, independently of the shaders.
namespace zero::mtp_test {
inline std::vector<float> normal_values(size_t count, float scale, uint32_t seed) {
  std::mt19937 rng(seed);
  std::normal_distribution<float> normal(0.0f, scale);
  std::vector<float> values(count);
  for (float& v : values) v = normal(rng);
  return values;
}

inline uint16_t half_bits(float value) {
  return std::bit_cast<uint16_t>(static_cast<std::float16_t>(value));
}
inline float half_value(uint16_t bits) { return float(std::bit_cast<std::float16_t>(bits)); }
// Nearest BF16 bits, ties to even.
inline uint16_t bf16_bits(float value) {
  const auto bits = std::bit_cast<uint32_t>(value);
  return uint16_t((bits + 0x7fffu + ((bits >> 16) & 1u)) >> 16);
}
inline float bf16_value(uint16_t bits) { return std::bit_cast<float>(uint32_t(bits) << 16); }

// Rows of `width` FP32 values as BF16 high values followed by BF16 low values.
inline std::vector<uint16_t> split_rows(std::span<const float> values, size_t width) {
  std::vector<uint16_t> out(values.size() * 2);
  for (size_t i = 0; i < values.size(); ++i) {
    const size_t at = i + i / width * width;
    out[at] = bf16_bits(values[i]);
    out[at + width] = bf16_bits(values[i] - bf16_value(out[at]));
  }
  return out;
}

inline std::vector<float> join_rows(const Buffer& buffer, size_t rows, size_t width) {
  std::vector<float> out(rows * width);
  const auto* data = buffer.data<uint16_t>();
  for (size_t row = 0; row < rows; ++row)
    for (size_t i = 0; i < width; ++i)
      out[row * width + i] = bf16_value(data[row * 2 * width + i]) +
                             bf16_value(data[row * 2 * width + width + i]);
  return out;
}

template<class T> Buffer upload(VkDeviceContext& ctx, const std::vector<T>& values) {
  return test_value(kernel_upload<T>(ctx, std::span<const T>(values)));
}

// A buffer filled with a recognizable value that no kernel produces.
inline Buffer filled(VkDeviceContext& ctx, size_t floats, float value = 1234.5f) {
  return upload(ctx, std::vector<float>(floats, value));
}

inline std::vector<float> read(const Buffer& buffer, size_t count) {
  test_require(buffer.size() >= count * sizeof(float), "readback beyond buffer");
  std::vector<float> out(count);
  std::memcpy(out.data(), buffer.mapped(), count * sizeof(float));
  return out;
}

inline KernelBatch make_batch(VkDeviceContext& ctx, uint32_t capacity = 16) {
  return test_value(KernelBatch::create(ctx, capacity));
}

inline void run(KernelBatch& batch) {
  test_ok(batch.prepare());
  test_ok(batch.run());
}

// Largest |actual - expected| / max(1, |expected|).
inline void require_near(std::string_view name, std::span<const float> actual,
                         std::span<const float> expected, float limit = 1e-4f) {
  test_require(actual.size() == expected.size(), std::string(name) + " shape");
  float worst = 0;
  for (size_t i = 0; i < actual.size(); ++i) {
    const float error = std::abs(actual[i] - expected[i]) / std::max(1.0f, std::abs(expected[i]));
    if (!(error <= worst)) worst = std::isfinite(error) ? error : INFINITY;
  }
  test_require(worst < limit, std::string(name) + " error=" + std::to_string(worst));
}

// RMSNorm of x with weights and epsilon, as every normalizing kernel defines it.
inline std::vector<float> rms_norm(std::span<const float> x, std::span<const float> weight,
                                   float epsilon) {
  double squares = 0;
  for (const float v : x) squares += double(v) * v;
  const double inverse = 1.0 / std::sqrt(squares / double(x.size()) + epsilon);
  std::vector<float> out(x.size());
  for (size_t i = 0; i < x.size(); ++i) out[i] = float(x[i] * inverse * weight[i]);
  return out;
}
}
