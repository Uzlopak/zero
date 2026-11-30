#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"

namespace zero {
namespace {
using namespace mtp_test;
constexpr float kEpsilon = 1e-6f;

struct Norm {
  std::vector<float> weight;
  Buffer buffer;
  Norm(VkDeviceContext& ctx, uint32_t width, uint32_t seed) : weight(normal_values(width, 1.0f, seed)) {
    auto stored = weight;
    stored.push_back(kEpsilon);
    buffer = upload(ctx, stored);
  }
};

std::vector<float> row_of(const std::vector<float>& values, uint32_t row, uint32_t width) {
  const auto first = values.begin() + ptrdiff_t(size_t(row) * width);
  return {first, first + width};
}

void check_mix(VkDeviceContext& ctx, uint32_t rows, uint32_t width) {
  std::array<std::vector<float>, 4> source;
  std::array<Buffer, 4> buffers;
  std::vector<const Buffer*> taps;
  for (uint32_t t = 0; t < 4; ++t) {
    source[t] = normal_values(size_t(rows) * width, float(1 + t), 10 + t);
    buffers[t] = upload(ctx, source[t]);
    taps.push_back(&buffers[t]);
  }
  const std::vector<float> alpha{0.1f, 0.2f, 0.3f, 0.4f};
  const auto weights = upload(ctx, alpha);
  const Norm norm(ctx, width, 20);
  const auto out = filled(ctx, size_t(rows) * width);
  auto batch = make_batch(ctx);
  test_ok(mtp_mix(batch, taps, weights, norm.buffer, out, rows, width));
  run(batch);
  std::vector<float> expected;
  for (uint32_t row = 0; row < rows; ++row) {
    std::vector<float> mixed(width, 0.0f);
    for (uint32_t t = 0; t < 4; ++t)
      for (uint32_t i = 0; i < width; ++i) mixed[i] += alpha[t] * source[t][size_t(row) * width + i];
    const auto normed = rms_norm(mixed, norm.weight, kEpsilon);
    expected.insert(expected.end(), normed.begin(), normed.end());
  }
  require_near("mix", join_rows(out, rows, width), expected);
  taps.pop_back();
  auto rejected = make_batch(ctx);
  test_require(!mtp_mix(rejected, taps, weights, norm.buffer, out, rows, width) &&
               !mtp_mix(rejected, std::vector<const Buffer*>(4, &buffers[0]), weights, norm.buffer, out,
                        rows + 1, width), "invalid mix accepted");
}

// The block input followed by one residual update: the second dispatch must see
// the first one's residual.
void check_input_and_residual(VkDeviceContext& ctx, uint32_t width) {
  constexpr uint32_t rows = 8;
  const auto embedding = normal_values(size_t(rows) * width, 1.0f, 30), mask = normal_values(width, 1.0f, 31);
  const auto addend = normal_values(size_t(rows) * width, 2.0f, 32);
  const auto e = upload(ctx, embedding), m = upload(ctx, mask), a = upload(ctx, addend);
  const Norm first(ctx, width, 33), second(ctx, width, 34);
  const auto residual = filled(ctx, size_t(rows) * width), x0 = filled(ctx, size_t(rows) * width),
             x1 = filled(ctx, size_t(rows) * width);
  auto batch = make_batch(ctx);
  test_ok(mtp_block_input(batch, e, m, first.buffer, residual, x0, rows, width));
  test_ok(mtp_add_norm(batch, a, second.buffer, residual, x1, rows, width));
  run(batch);
  std::vector<float> expected0, expected1, sums;
  for (uint32_t row = 0; row < rows; ++row) {
    // Row 0 is the anchor embedding; every other row is the mask embedding.
    auto value = row ? mask : row_of(embedding, 0, width);
    const auto one = rms_norm(value, first.weight, kEpsilon);
    for (uint32_t i = 0; i < width; ++i) value[i] += addend[size_t(row) * width + i];
    const auto two = rms_norm(value, second.weight, kEpsilon);
    expected0.insert(expected0.end(), one.begin(), one.end());
    expected1.insert(expected1.end(), two.begin(), two.end());
    sums.insert(sums.end(), value.begin(), value.end());
  }
  require_near("block input", join_rows(x0, rows, width), expected0);
  require_near("residual norm", join_rows(x1, rows, width), expected1);
  require_near("residual", read(residual, sums.size()), sums);
}

void check_final_norm(VkDeviceContext& ctx, uint32_t width) {
  constexpr uint32_t rows = 8, f_row = 2;
  const auto start = normal_values(size_t(rows) * width, 1.0f, 40);
  const auto addend = normal_values(size_t(rows) * width, 1.0f, 41), bias = normal_values(width, 1.0f, 42);
  const auto context = normal_values(size_t(4) * width, 3.0f, 43);
  const auto a = upload(ctx, addend), b = upload(ctx, bias), residual = upload(ctx, start);
  const auto f_rows = upload(ctx, split_rows(context, width));
  const auto params = upload(ctx, std::vector<uint32_t>{0, rows, f_row, 0});
  const Norm norm(ctx, width, 44);
  const auto concat = filled(ctx, size_t(rows) * 2 * width), hidden = filled(ctx, size_t(rows) * width),
             head = filled(ctx, size_t(rows) * width);
  auto batch = make_batch(ctx);
  test_ok(mtp_final_norm(batch, {a, b, norm.buffer, residual, f_rows, params, concat, hidden, head},
                         rows, width));
  run(batch);
  std::vector<float> expected_hidden, expected_head, expected_concat;
  for (uint32_t row = 0; row < rows; ++row) {
    auto value = row_of(start, row, width);
    for (uint32_t i = 0; i < width; ++i) value[i] += addend[size_t(row) * width + i];
    const auto out = rms_norm(value, norm.weight, kEpsilon);
    expected_hidden.insert(expected_hidden.end(), out.begin(), out.end());
    for (uint32_t i = 0; i < width; ++i) expected_head.push_back(out[i] + bias[i]);
    // Each concat row is [hidden, f_rnn of the selected target row].
    expected_concat.insert(expected_concat.end(), out.begin(), out.end());
    const auto f = row_of(context, f_row, width);
    expected_concat.insert(expected_concat.end(), f.begin(), f.end());
  }
  require_near("final hidden", read(hidden, expected_hidden.size()), expected_hidden);
  require_near("head input", read(head, expected_head.size()), expected_head);
  require_near("markov concat", join_rows(concat, rows, size_t(2) * width), expected_concat);
}

void check_activations(VkDeviceContext& ctx, uint32_t rows, uint32_t width) {
  auto values = normal_values(size_t(rows) * 2 * width, 3.0f, 50);
  // Extremes: a closed gate, an overflowing product and the FP16 range edge.
  values[0] = -200.0f; values[1] = 400.0f; values[width + 1] = 400.0f; values[2] = 70000.0f;
  const auto gate_up = upload(ctx, values);
  const auto activated = filled(ctx, size_t(rows) * width);
  const auto flat = upload(ctx, values);
  const auto halves = filled(ctx, size_t(rows) * 2 * width);
  auto batch = make_batch(ctx);
  test_ok(mtp_swiglu(batch, gate_up, activated, rows, width));
  test_ok(mtp_split(batch, flat, halves, rows, 2 * width));
  run(batch);
  const auto bounded = [](double v) { return float(std::clamp(v, -65504.0, 65504.0)); };
  std::vector<float> expected, copied;
  for (uint32_t row = 0; row < rows; ++row)
    for (uint32_t i = 0; i < width; ++i) {
      const double gate = values[size_t(row) * 2 * width + i], up = values[size_t(row) * 2 * width + width + i];
      expected.push_back(bounded(gate / (1.0 + std::exp(-gate)) * up));
    }
  for (const float v : values) copied.push_back(bounded(v));
  require_near("swiglu", join_rows(activated, rows, width), expected, 1e-5f);
  require_near("split", join_rows(halves, rows, size_t(2) * width), copied, 1e-6f);
}

void check_fold(VkDeviceContext& ctx) {
  constexpr uint32_t vocab = 300, rank = 24, first = 8;
  const auto scores = normal_values(size_t(8) * vocab, 5.0f, 60);
  const auto s = upload(ctx, scores);
  const auto params = upload(ctx, std::vector<uint32_t>{first, 0, 0, 0});
  const auto folded = upload(ctx, std::vector<uint16_t>(size_t(vocab) * rank, half_bits(-7.0f)));
  auto batch = make_batch(ctx);
  test_ok(mtp_fold(batch, s, folded, params, vocab, rank));
  run(batch);
  for (uint32_t token = 0; token < vocab; ++token)
    for (uint32_t r = 0; r < rank; ++r) {
      const bool written = r >= first && r < first + 8;
      const float expected = written ? narrowed(scores[size_t(r - first) * vocab + token]) : -7.0f;
      test_require(half_value(folded.data<uint16_t>()[size_t(token) * rank + r]) == expected,
                   "fold transpose");
    }
  test_require(!mtp_fold(batch, s, folded, params, vocab, 20), "unaligned rank accepted");
}
}

bool run_mtp_ops_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_mix(ctx, 8, 64);       // fewer values than invocations
  check_mix(ctx, 3, 2304);
  check_input_and_residual(ctx, 2304);
  check_final_norm(ctx, 192);
  check_activations(ctx, 8, 9216);
  check_activations(ctx, 2, 200);
  check_fold(ctx);
  std::cout << "PASS mtp_ops\n";
  return true;
}
}
