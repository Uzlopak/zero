#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"

namespace zero {
namespace {
using namespace mtp_test;
constexpr uint32_t kDim = 128, kBlock = 8;
constexpr MtpHeads kHeads{24, 8, kDim};

// Reference softmax over positions [first, past + block) in double precision.
std::vector<float> reference(const std::vector<float>& q, const std::vector<float>& keys,
    const std::vector<float>& values, uint32_t capacity, uint32_t past, uint32_t window) {
  const uint32_t first = window && past > window ? past - window : 0, end = past + kBlock;
  const size_t kv = size_t(kHeads.kv) * kDim, heads = kHeads.query;
  std::vector<float> out(size_t(kBlock) * heads * kDim);
  std::vector<double> score(end - first);
  for (size_t query = 0; query < size_t(kBlock) * heads; ++query) {
    const size_t offset = (query % heads) / 3 * kDim;
    double peak = -INFINITY, total = 0;
    for (uint32_t p = first; p < end; ++p) {
      const float* key = keys.data() + size_t(p % capacity) * kv + offset;
      double dot = 0;
      for (uint32_t i = 0; i < kDim; ++i) dot += double(q[query * kDim + i]) * key[i];
      peak = std::max(peak, score[p - first] = dot / std::sqrt(double(kDim)));
    }
    for (double& s : score) total += s = std::exp(s - peak);
    std::vector<double> sum(kDim, 0.0);
    for (uint32_t p = first; p < end; ++p) {
      const float* value = values.data() + size_t(p % capacity) * kv + offset;
      for (uint32_t i = 0; i < kDim; ++i) sum[i] += score[p - first] / total * value[i];
    }
    for (uint32_t i = 0; i < kDim; ++i) out[query * kDim + i] = float(sum[i]);
  }
  return out;
}

// Slots outside the visible range hold large keys, so reading one of them, or a
// wrong wrap, changes the result.
void check_attention(VkDeviceContext& ctx, uint32_t capacity, uint32_t past, uint32_t window,
                     float scale) {
  const size_t kv = size_t(kHeads.kv) * kDim, queries = size_t(kBlock) * kHeads.query * kDim;
  const auto q = normal_values(queries, scale, 80 + past);
  auto keys = normal_values(capacity * kv, 1.0f, 81), values = normal_values(capacity * kv, 2.0f, 82);
  const uint32_t first = window && past > window ? past - window : 0, end = past + kBlock;
  std::vector<bool> visible(capacity, false);
  for (uint32_t p = first; p < end; ++p) visible[p % capacity] = true;
  for (uint32_t slot = 0; slot < capacity; ++slot)
    if (!visible[slot])
      for (size_t i = 0; i < kv; ++i) keys[slot * kv + i] = values[slot * kv + i] = 40.0f;
  const auto qb = upload(ctx, q), kb = upload(ctx, keys), vb = upload(ctx, values);
  const auto out = filled(ctx, queries), params = upload(ctx, std::vector<uint32_t>{past, kBlock, 0, 0});
  auto batch = make_batch(ctx);
  test_ok(mtp_attention(batch, kHeads, qb, {kb, vb, capacity}, out, params, kBlock, window));
  run(batch);
  require_near("attention past=" + std::to_string(past) + " window=" + std::to_string(window),
               read(out, queries), reference(q, keys, values, capacity, past, window), 5e-5f);
}

void check_rejections(VkDeviceContext& ctx) {
  const auto big = filled(ctx, 1 << 16);
  auto batch = make_batch(ctx);
  test_require(!mtp_attention(batch, kHeads, big, {big, big, 4}, big, big, kBlock, 0) &&
               !mtp_attention(batch, kHeads, big, {big, big, 64}, big, big, kBlock, 60) &&
               !mtp_attention(batch, {16, 8, kDim}, big, {big, big, 64}, big, big, kBlock, 0) &&
               !mtp_attention(batch, kHeads, big, {big, big, 64}, big, big, 4, 0),
               "invalid attention shapes accepted");
}
}

bool run_mtp_attention_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_attention(ctx, 64, 1, 0, 1.0f);     // one context key plus the block
  check_attention(ctx, 64, 41, 0, 1.0f);    // several chunks and a partial last one
  check_attention(ctx, 24, 40, 16, 1.0f);   // local window behind a wrapped ring
  check_attention(ctx, 24, 3, 16, 1.0f);    // window larger than the context
  check_attention(ctx, 32, 40, 16, 1.0f);   // wrapped window beside unread slots
  check_attention(ctx, 40, 32, 32, 12.0f);  // sharply peaked scores
  check_rejections(ctx);
  std::cout << "PASS mtp_attention\n";
  return true;
}
}
