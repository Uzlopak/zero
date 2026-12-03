#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"

namespace zero {
namespace {
using namespace mtp_test;
constexpr uint32_t kDim = 128, kHalf = 64, kRows = 8;
constexpr float kEpsilon = 1e-6f, kSentinel = 1234.5f;
constexpr MtpHeads kHeads{6, 2, kDim};

std::vector<float> rope_table(uint32_t positions) {
  std::vector<float> table(size_t(positions) * kDim);
  for (uint32_t p = 0; p < positions; ++p)
    for (uint32_t i = 0; i < kHalf; ++i) {
      const double angle = p * std::pow(10000.0, -2.0 * i / kDim);
      table[size_t(p) * kDim + i] = float(std::cos(angle));
      table[size_t(p) * kDim + kHalf + i] = float(std::sin(angle));
    }
  return table;
}

std::vector<float> norm_rope(std::span<const float> head, std::span<const float> weight,
                             const std::vector<float>& table, uint32_t position) {
  const auto x = rms_norm(head, weight.first(kDim), kEpsilon);
  std::vector<float> out(kDim);
  const float* row = table.data() + size_t(position) * kDim;
  for (uint32_t i = 0; i < kHalf; ++i) {
    out[i] = x[i] * row[i] - x[i + kHalf] * row[kHalf + i];
    out[i + kHalf] = x[i + kHalf] * row[i] + x[i] * row[kHalf + i];
  }
  return out;
}

// Positions past..past + count - 1 wrap inside a cache of `capacity` slots;
// rows at and beyond count must leave every output untouched.
void check_projection(VkDeviceContext& ctx, bool context, uint32_t past, uint32_t count) {
  constexpr uint32_t capacity = 16;
  const uint32_t queries = context ? 0 : kHeads.query, all = queries + 2 * kHeads.kv;
  const size_t kv = size_t(kHeads.kv) * kDim;
  const auto input = normal_values(size_t(kRows) * all * kDim, 2.0f, 70 + past);
  auto q_weight = normal_values(kDim, 1.0f, 71), k_weight = normal_values(kDim, 1.0f, 72);
  q_weight.push_back(kEpsilon);
  k_weight.push_back(kEpsilon);
  const auto table = rope_table(64);
  const auto x = upload(ctx, input), qn = upload(ctx, q_weight), kn = upload(ctx, k_weight),
             rope = upload(ctx, table);
  const auto out_q = filled(ctx, size_t(kRows) * kHeads.query * kDim, kSentinel);
  const auto keys = filled(ctx, capacity * kv, kSentinel), values = filled(ctx, capacity * kv, kSentinel);
  const auto params = upload(ctx, std::vector<uint32_t>{past, count, 0, 0});
  const MtpCache cache{keys, values, capacity};
  auto batch = make_batch(ctx);
  if (context) test_ok(mtp_context_qk(batch, kHeads, x, kn, rope, cache, params, kRows));
  else test_ok(mtp_block_qk(batch, kHeads, x, qn, kn, rope, out_q, cache, params, kRows));
  run(batch);
  test_require(test_value(batch.recorded_graph())->dispatches.front().subgroup == 8,
               "MTP Q/K must reduce on physical SIMD8");
  std::vector<float> expected_q(size_t(kRows) * kHeads.query * kDim, kSentinel);
  std::vector<float> expected_k(capacity * kv, kSentinel), expected_v = expected_k;
  for (uint32_t row = 0; row < count; ++row) {
    const uint32_t position = past + row;
    const size_t slot = size_t(position % capacity) * kv;
    for (uint32_t head = 0; head < all; ++head) {
      const std::span source{input.data() + (size_t(row) * all + head) * kDim, size_t(kDim)};
      if (head >= queries + kHeads.kv) {
        std::ranges::copy(source, expected_v.begin() +
                          ptrdiff_t(slot + size_t(head - queries - kHeads.kv) * kDim));
        continue;
      }
      const bool query = head < queries;
      const auto rotated = norm_rope(source, query ? q_weight : k_weight, table, position);
      auto target = query ? expected_q.begin() + ptrdiff_t((size_t(row) * queries + head) * kDim)
                          : expected_k.begin() + ptrdiff_t(slot + size_t(head - queries) * kDim);
      std::ranges::copy(rotated, target);
    }
  }
  const std::string label = context ? "context" : "block";
  require_near(label + " queries", read(out_q, expected_q.size()), expected_q, 1e-5f);
  require_near(label + " keys", read(keys, expected_k.size()), expected_k, 1e-5f);
  require_near(label + " values", read(values, expected_v.size()), expected_v, 1e-7f);
}

void check_rejections(VkDeviceContext& ctx) {
  const auto big = filled(ctx, 1 << 14), small = filled(ctx, 64);
  auto batch = make_batch(ctx);
  const MtpCache short_cache{small, small, 16};
  test_require(!mtp_context_qk(batch, kHeads, big, big, big, short_cache, big, 1) &&
               !mtp_context_qk(batch, {6, 4, kDim}, big, big, big, {big, big, 4}, big, 1) &&
               !mtp_block_qk(batch, {6, 2, 64}, big, big, big, big, big, {big, big, 4}, big, 1) &&
               !mtp_block_qk(batch, kHeads, small, big, big, big, big, {big, big, 4}, big, 8),
               "invalid Q/K/V shapes accepted");
}
}

bool run_mtp_qk_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_projection(ctx, false, 3, kRows);
  check_projection(ctx, false, 13, kRows);   // the ring wraps inside the block
  check_projection(ctx, true, 30, 5);        // a partial target batch
  check_projection(ctx, true, 0, 1);
  check_rejections(ctx);
  std::cout << "PASS mtp_qk\n";
  return true;
}
}
