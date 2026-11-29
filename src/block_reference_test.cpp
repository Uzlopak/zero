#include "test_support.hpp"
#include "block_reference.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <initializer_list>
#include <iostream>
#include <limits>
#include <numbers>
#include <string_view>

namespace zero {
namespace {

bool expect_values(std::string_view test, std::span<const float> actual,
                   std::initializer_list<float> expected, float tolerance = 0.0f) {
  if (actual.size() != expected.size()) {
    std::cerr << "block_reference " << test << " size " << actual.size()
              << " expected " << expected.size() << '\n';
    return false;
  }
  std::size_t index = 0;
  for (float value : expected) {
    const float limit = tolerance * std::max(1.0f, std::abs(value));
    if (!(std::abs(actual[index] - value) <= limit)) {
      std::cerr << "block_reference " << test << '[' << index << "] got "
                << actual[index] << " expected " << value << '\n';
      return false;
    }
    ++index;
  }
  return true;
}

bool shortconv_rolling() {
  const std::array<float, 12> weights{1, 2, 0, 0, -1, 1, 2, 0, -1, 0, 1, 2};
  const std::array<float, 8> state{1, 2, 3, 4, 5, 6, 7, 8};
  const std::array<float, 4> first{9, 10, 11, 12};
  std::array<float, 4> first_output{};
  std::array<float, 8> rolled{};
  test_ok(shortconv_reference(1, 4, 3, first, weights, state, first_output, rolled));
  bool ok = expect_values("ShortConv static output", first_output, {10, 7, 3, 22});
  ok &= expect_values("ShortConv static state", rolled, {5, 6, 7, 8, 9, 10, 11, 12});

  // Each dynamic head covers two channels. The first head of token 0 uses
  // the current sample minus the oldest, while the second uses the middle tap.
  const std::array<float, 8> second{13, 14, 15, 16, 17, 18, 19, 20};
  const std::array<float, 12> dynamic{1, 0, -1, 0, 2, 0, 0, -1, 0, 2, 0, 1};
  std::array<float, 8> second_output{}, next{};
  test_ok(shortconv_reference(2, 4, 3, second, weights, rolled, second_output, next, 2, dynamic));
  const float scale = 1.0f / std::sqrt(7.0f);
  ok &= expect_values("ShortConv dynamic output", second_output,
                      {44 * scale, 26 * scale, 36 * scale, 84 * scale,
                       39 * scale, 8 * scale, 71 * scale, 128 * scale}, 1e-6f);
  ok &= expect_values("ShortConv dynamic state", next, {13, 14, 15, 16, 17, 18, 19, 20});
  return ok;
}

bool gqa_causal_window_wrap() {
  const float query_scale = std::sqrt(2.0f);
  const float log_two = std::numbers::ln2_v<float>;
  const std::array<float, 16> q{query_scale, 0, 0, query_scale, query_scale, 0, 0, query_scale,
                                query_scale, 0, 0, query_scale, query_scale, 0, 0, query_scale};
  const std::array<float, 8> k{log_two, 0, 0, log_two, 0, 0, log_two, log_two};
  const std::array<float, 8> v{10, 20, 100, 200, 40, 80, 400, 800};
  // Ring slots 0, 1, 2 hold positions 3, 1, 2. Position 3 is the only cached
  // key visible to the first query. Large values in older slots expose window leaks.
  const std::array<float, 12> prior_k{0, log_two, log_two, 0, 0, 0, 0, 0, 0, 0, 0, 0};
  const std::array<float, 12> prior_v{4, 8, 40, 80, 1000, 1100, 1200, 1300,
                                     2000, 2100, 2200, 2300};
  std::array<float, 8> sink;
  sink.fill(-std::numeric_limits<float>::infinity());
  std::array<float, 16> out{};
  test_ok(gqa_reference(2, 2, 4, 2, 4, 3, 2, 0, 0, q, k, v, out, prior_k, prior_v, {}, {}, sink));
  // With sqrt(2) queries and d=2, the logits 0 and ln(2) give weights 1 and 2.
  return expect_values("GQA causal window and wrap", out,
                       {8, 16, 6, 12, 60, 120, 80, 160,
                        20, 40, 25, 50, 300, 600, 250, 500}, 1e-6f);
}

bool gqa_relative_sink() {
  const float log_two = std::numbers::ln2_v<float>;
  const std::array<float, 2> q{0, 0}, prior_k{0, 0}, prior_v{2, 8}, sink{0, log_two};
  const std::array<float, 1> k{0}, v{16};
  const std::array<float, 4> relative{log_two, 0, 0, log_two}, bias{1, 0, 0, 2};
  std::array<float, 2> out{};
  test_ok(gqa_reference(1, 1, 2, 1, 2, 2, 0, 2, 2, q, k, v, out, prior_k, prior_v,
                relative, bias, sink));
  // Key weights in chronological order are (1, 1, 2) and (1, 4, 1).
  // The oldest key uses the implicit zero bias. Sinks add 1 and 2 to the denominators.
  return expect_values("GQA relative bias and sink", out, {42.0f / 5.0f, 50.0f / 8.0f}, 1e-6f);
}

bool kv_append_rolling() {
  const std::array<float, 8> k{1, 2, 3, 4, 5, 6, 7, 8};
  const std::array<float, 8> v{-1, -2, -3, -4, -5, -6, -7, -8};
  std::array<float, 12> cache_k{100, 101, 102, 103, 110, 111, 112, 113, 120, 121, 122, 123};
  std::array<float, 12> cache_v{-100, -101, -102, -103, -110, -111, -112, -113,
                                -120, -121, -122, -123};
  test_ok(kv_append_reference(2, 2, 2, 5, 3, k, v, cache_k, cache_v));
  bool ok = expect_values("KV wrapped keys", cache_k, {5, 6, 7, 8, 110, 111, 112, 113, 1, 2, 3, 4});
  ok &= expect_values("KV wrapped values", cache_v,
                      {-5, -6, -7, -8, -110, -111, -112, -113, -1, -2, -3, -4});

  const std::array<float, 5> many_k{1, 2, 3, 4, 5}, many_v{11, 12, 13, 14, 15};
  std::array<float, 2> small_k{}, small_v{};
  test_ok(kv_append_reference(5, 1, 1, 7, 2, many_k, many_v, small_k, small_v));
  ok &= expect_values("KV oversized append keys", small_k, {4, 5});
  ok &= expect_values("KV oversized append values", small_v, {14, 15});
  return ok;
}

}  // namespace

bool run_block_reference_tests() {
  bool ok = shortconv_rolling();
  ok &= gqa_causal_window_wrap();
  ok &= gqa_relative_sink();
  ok &= kv_append_rolling();
  return ok;
}

}  // namespace zero
