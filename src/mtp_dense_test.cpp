#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"

namespace zero {
namespace {
using namespace mtp_test;

std::vector<uint16_t> bf16_values(size_t count, uint32_t seed) {
  std::vector<uint16_t> out;
  for (const float v : normal_values(count, 0.5f, seed)) out.push_back(bf16_bits(v));
  return out;
}

// W is stored as [n / 8][k][8]; element (k, i) of tile t is W[8t + i][k], with
// the source's BF16 bits.
void check_packing(VkDeviceContext& ctx) {
  constexpr uint32_t k = 48, n = 24;
  const auto source = bf16_values(size_t(n) * (k + 5), 3);
  // Three stacked parts, one reading a column window with a wider row stride.
  const std::array parts{MtpRows{source, 5, k + 5},
                         MtpRows{std::span(source).subspan(5 * (k + 5) + 2), 11, k + 5},
                         MtpRows{std::span(source).subspan(16 * (k + 5)), 8, k + 5}};
  const auto packed = test_value(mtp_pack_weights(ctx, parts, k));
  for (uint32_t row = 0; row < n; ++row) {
    const uint32_t offset = row >= 5 && row < 16 ? 2 : 0;
    for (uint32_t i = 0; i < k; ++i)
      test_require(packed.data<uint16_t>()[(size_t(row / 8) * k + i) * 8 + row % 8] ==
                   source[size_t(row) * (k + 5) + offset + i], "packed weight");
  }
  const std::array short_part{MtpRows{source, 7, k}};
  test_require(!mtp_pack_weights(ctx, short_part, k) && !mtp_pack_weights(ctx, parts, 40),
               "invalid weight shapes accepted");
  // Deliberately over-backed: the old stride<k path can read all eight rows
  // safely, so its erroneous success fails an assertion rather than crashing.
  const std::array overlapping{MtpRows{source,8,k-1}};
  test_require(!mtp_pack_weights(ctx,overlapping,k),"weight row stride below K accepted");
  const std::array repeated{MtpRows{source,8,0}};
  test_require(!mtp_pack_weights(ctx,repeated,k),"zero weight row stride accepted");
  // Empty parts are explicitly valid and need no backing pointer.
  const std::array empty{MtpRows{{},0,k},MtpRows{source,8,k}};
  const auto with_empty=test_value(mtp_pack_weights(ctx,empty,k));
  test_require(with_empty.size()>=8*k*sizeof(uint16_t),"valid tile after empty part was lost");
  // This rejection is reached only after the safely backed invalid-stride
  // assertion above passed. The unprotected old code exits at that assertion;
  // it never dereferences this deliberately missing nonempty source.
  const std::array truncated{MtpRows{std::span(source).first(8*k-1),8,k}};
  test_require(!mtp_pack_weights(ctx,truncated,k),"truncated final weight row accepted");
  const std::array missing{MtpRows{{},8,k}};
  test_require(!mtp_pack_weights(ctx,missing,k),"missing nonempty weight source accepted");
}

std::vector<float> multiply(VkDeviceContext& ctx, const std::vector<uint16_t>& weights,
    const std::vector<float>& x, uint32_t rows, uint32_t k, uint32_t n) {
  const uint32_t tiled = (rows + 7) / 8 * 8;
  const std::array parts{MtpRows{weights, n, k}};
  const auto packed = test_value(mtp_pack_weights(ctx, parts, k));
  const auto input = upload(ctx, split_rows(x, k));
  const auto y = filled(ctx, size_t(tiled) * n);
  auto batch = make_batch(ctx);
  test_ok(mtp_dense(batch, input, packed, y, rows, k, n));
  run(batch);
  return read(y, size_t(rows) * n);
}

void check_product(VkDeviceContext& ctx, uint32_t rows, uint32_t k, uint32_t n) {
  auto weights = bf16_values(size_t(n) * k, rows + k + n);
  // Every fifth weight is far below FP16's normal range.
  for (size_t i = 0; i < weights.size(); i += 5) weights[i] = bf16_bits(i % 2 ? 3e-7f : -2e-9f);
  const auto x = normal_values(size_t((rows + 7) / 8 * 8) * k, 4.0f, k);
  const auto actual = multiply(ctx, weights, x, rows, k, n);
  // A matrix product's rounding error grows with the sum of |x w|, so the bound
  // is relative to that. One BF16 activation plane would miss it by far.
  double worst = 0;
  for (uint32_t row = 0; row < rows; ++row)
    for (uint32_t out = 0; out < n; ++out) {
      double sum = 0, magnitude = 0;
      for (uint32_t i = 0; i < k; ++i) {
        const double term = double(x[size_t(row) * k + i]) * double(bf16_value(weights[size_t(out) * k + i]));
        sum += term;
        magnitude += std::abs(term);
      }
      worst = std::max(worst, std::abs(actual[size_t(row) * n + out] - sum) / magnitude);
    }
  std::cout << "  dense " << rows << 'x' << k << 'x' << n << " relative error=" << worst << '\n';
  test_require(worst < 8e-6, "dense " + std::to_string(rows) + "x" + std::to_string(k) + "x" +
               std::to_string(n) + " relative error=" + std::to_string(worst));
}

// Weights near the bottom of the BF16 range meet activations near the top, so
// every product is about one. Any flushed weight would zero its output.
void check_no_flush(VkDeviceContext& ctx) {
  constexpr uint32_t rows = 8, k = 32, n = 8;
  for (const float tiny : {1e-8f, 4e-11f, 1e-30f, 2e-38f}) {
    const std::vector<uint16_t> weights(size_t(n) * k, bf16_bits(tiny));
    const std::vector<float> x(size_t(rows) * k, 1.0f / bf16_value(bf16_bits(tiny)));
    for (const float v : multiply(ctx, weights, x, rows, k, n))
      test_require(std::abs(v - float(k)) < 0.01f, "XMX flushed a BF16 weight of " + std::to_string(tiny) +
                   ": got " + std::to_string(v));
  }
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
  check_no_flush(ctx);
  check_rejections(ctx);
  std::cout << "PASS mtp_dense\n";
  return true;
}
}
