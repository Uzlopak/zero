#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"
#include "specialization_ids.hpp"

namespace zero {
namespace {
using namespace mtp_test;

std::vector<uint16_t> bf16_values(size_t count, uint32_t seed) {
  std::vector<uint16_t> out;
  for (const float v : normal_values(count, 0.5f, seed))
    out.push_back(uint16_t(std::bit_cast<uint32_t>(v) >> 16));
  return out;
}
float from_bf16(uint16_t bits) { return std::bit_cast<float>(uint32_t(bits) << 16); }

// W is stored as [n / 8][k][8]; element (k, i) of tile t is W[8t + i][k].
void check_packing(VkDeviceContext& ctx) {
  constexpr uint32_t k = 48, n = 24;
  const auto source = bf16_values(size_t(n) * (k + 5), 3);
  // Three stacked parts, one reading a column window with a wider row stride.
  const std::array parts{MtpRows{source.data(), 5, k + 5},
                         MtpRows{source.data() + 5 * (k + 5) + 2, 11, k + 5},
                         MtpRows{source.data() + 16 * (k + 5), 8, k + 5}};
  const auto packed = test_value(mtp_pack_weights(ctx, parts, k));
  for (uint32_t row = 0; row < n; ++row) {
    const uint32_t offset = row >= 5 && row < 16 ? 2 : 0;
    for (uint32_t i = 0; i < k; ++i)
      test_require(packed.data<uint16_t>()[(size_t(row / 8) * k + i) * 8 + row % 8] ==
                   half_bits(from_bf16(source[size_t(row) * (k + 5) + offset + i]) *
                             INKLING_MTP_WEIGHT_SCALE), "packed weight");
  }
  const std::array short_part{MtpRows{source.data(), 7, k}};
  test_require(!mtp_pack_weights(ctx, short_part, k) && !mtp_pack_weights(ctx, parts, 40),
               "invalid weight shapes accepted");
  const std::vector<uint16_t> large(8 * 16, uint16_t(std::bit_cast<uint32_t>(512.0f) >> 16));
  const std::array large_part{MtpRows{large.data(), 8, 16}};
  test_require(!mtp_pack_weights(ctx, large_part, 16) && !mtp_scaled_half(large[0]),
               "weight beyond the scaled range accepted");
  // 1e-6 is far below FP16's normal range; scaled it is a normal value.
  const auto tiny = uint16_t(std::bit_cast<uint32_t>(1e-6f) >> 16);
  const float stored = half_value(test_value(mtp_scaled_half(tiny)));
  test_require(stored >= 6.103515625e-5f &&
               std::abs(stored / INKLING_MTP_WEIGHT_SCALE - from_bf16(tiny)) < 1e-9f, "tiny weight flushed");
}

void check_product(VkDeviceContext& ctx, uint32_t rows, uint32_t k, uint32_t n) {
  const uint32_t tiled = (rows + 7) / 8 * 8;
  auto weights = bf16_values(size_t(n) * k, rows + k + n);
  // Every fifth weight lies in FP16's subnormal range unless it is scaled.
  for (size_t i = 0; i < weights.size(); i += 5)
    weights[i] = uint16_t(std::bit_cast<uint32_t>((i % 2 ? 3e-5f : -2e-5f)) >> 16);
  const auto x = normal_values(size_t(tiled) * k, 4.0f, k);
  const std::array parts{MtpRows{weights.data(), n, k}};
  const auto packed = test_value(mtp_pack_weights(ctx, parts, k));
  const auto input = upload(ctx, split_rows(x, k));
  const auto y = filled(ctx, size_t(tiled) * n);
  auto batch = make_batch(ctx);
  test_ok(mtp_dense(batch, input, packed, y, rows, k, n));
  run(batch);
  const auto actual = read(y, size_t(rows) * n);
  // A matrix product's rounding error grows with the sum of |x w|, so the bound
  // is relative to that. Flushed subnormal low halves would miss it, and FP16
  // activations alone would miss it a hundredfold.
  double worst = 0;
  for (uint32_t row = 0; row < rows; ++row)
    for (uint32_t out = 0; out < n; ++out) {
      double sum = 0, magnitude = 0;
      for (uint32_t i = 0; i < k; ++i) {
        const double term = double(x[size_t(row) * k + i]) *
                            double(from_bf16(weights[size_t(out) * k + i]));
        sum += term;
        magnitude += std::abs(term);
      }
      worst = std::max(worst, std::abs(actual[size_t(row) * n + out] - sum) / magnitude);
    }
  test_require(worst < 6e-7, "dense " + std::to_string(rows) + "x" + std::to_string(k) + "x" +
               std::to_string(n) + " relative error=" + std::to_string(worst));
}

void check_rejections(VkDeviceContext& ctx) {
  const auto small = filled(ctx, 64), large = filled(ctx, 8 * 64 * 2);
  auto batch = make_batch(ctx);
  test_require(!mtp_dense(batch, large, large, large, 0, 32, 8) &&
               !mtp_dense(batch, large, large, large, 8, 24, 8) &&
               !mtp_dense(batch, large, large, large, 8, 32, 12) &&
               !mtp_dense(batch, small, large, large, 8, 32, 8) &&
               !mtp_dense(batch, large, small, large, 8, 32, 64) &&
               !mtp_dense(batch, large, large, small, 8, 32, 16), "invalid dense shapes accepted");
  test_require(batch.measurements().empty(), "a rejected dispatch was recorded");
}
}

bool run_mtp_dense_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_packing(ctx);
  check_product(ctx, 8, 48, 24);      // fewer output tiles than subgroups
  check_product(ctx, 3, 96, 200);     // partial row tile and a partial workgroup
  check_product(ctx, 16, 2304, 768);  // two row tiles
  check_product(ctx, 1, 4608, 72);
  check_rejections(ctx);
  std::cout << "PASS mtp_dense\n";
  return true;
}
}
