#include "block_reference.hpp"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <string>
#include <vector>

namespace zero {
namespace {

Status require_rows(std::size_t size, std::size_t rows, std::size_t width,
                  const char* tensor) {
  if (width && rows > size / width)
    return failure(std::string(tensor) + " span is too small");
  return {};
}

double dot(std::span<const float> a, std::span<const float> b) {
  double sum = 0.0;
  for (std::size_t i = 0; i < a.size(); ++i)
    sum += static_cast<double>(a[i]) * b[i];
  return sum;
}

double softmax_weight(double logit, double peak) {
  return logit == peak ? 1.0 : std::exp(logit - peak);
}

}  // namespace

Status shortconv_reference(uint32_t m, uint32_t channels, uint32_t taps,
    std::span<const float> x, std::span<const float> weights,
    std::span<const float> state, std::span<float> out,
    std::span<float> next_state, uint32_t dynamic_heads,
    std::span<const float> dynamic_taps) {
  if (!channels || !taps || (dynamic_heads && channels % dynamic_heads))
    return failure("invalid ShortConv dimensions");
  const std::size_t history = taps - 1;
  ZERO_CHECK(require_rows(x.size(), m, channels, "ShortConv input"));
  ZERO_CHECK(require_rows(weights.size(), channels, taps, "ShortConv weights"));
  ZERO_CHECK(require_rows(state.size(), history, channels, "ShortConv state"));
  ZERO_CHECK(require_rows(out.size(), m, channels, "ShortConv output"));
  ZERO_CHECK(require_rows(next_state.size(), history, channels, "ShortConv next state"));
  ZERO_CHECK(require_rows(dynamic_taps.size(), std::size_t(m) * dynamic_heads, taps,
               "ShortConv dynamic taps"));

  const std::size_t history_size = history * channels;
  const std::size_t input_size = std::size_t(m) * channels;
  std::vector<float> sequence(history_size + input_size);
  std::copy_n(state.begin(), history_size, sequence.begin());
  std::copy_n(x.begin(), input_size, sequence.data() + history_size);
  const double scale = 1.0 / std::sqrt((dynamic_heads ? 2.0 : 1.0) * taps + 1.0);
  for (std::size_t t = 0; t < m; ++t) {
    for (std::size_t c = 0; c < channels; ++c) {
      double sum = 0.0;
      for (std::size_t tap = 0; tap < taps; ++tap)
        sum += double(sequence[(t + tap) * channels + c]) * weights[c * taps + tap];
      if (dynamic_heads) {
        const std::size_t head = c / (channels / dynamic_heads);
        const std::size_t base = (t * dynamic_heads + head) * taps;
        for (std::size_t lag = 0; lag < taps; ++lag)
          sum += double(sequence[(t + history - lag) * channels + c]) * dynamic_taps[base + lag];
      }
      const std::size_t i = t * channels + c;
      out[i] = static_cast<float>((x[i] + sum) * scale);
    }
  }
  std::copy_n(sequence.data() + input_size, history_size, next_state.begin());
  return {};
}

Status gqa_reference(uint32_t m, uint32_t d, uint32_t q_heads,
    uint32_t kv_heads, uint32_t past, uint32_t capacity, uint32_t window,
    uint32_t relative_width, uint32_t relative_extent,
    std::span<const float> q, std::span<const float> k,
    std::span<const float> v, std::span<float> out,
    std::span<const float> prior_k, std::span<const float> prior_v,
    std::span<const float> relative, std::span<const float> relative_bias,
    std::span<const float> sink) {
  if (!d || !q_heads || !kv_heads || q_heads % kv_heads)
    return failure("invalid GQA dimensions");
  const std::size_t query_rows = std::size_t(m) * q_heads;
  const std::size_t kv_width = std::size_t(kv_heads) * d;
  const uint32_t retained = std::min(past, capacity);
  ZERO_CHECK(require_rows(q.size(), query_rows, d, "GQA Q"));
  ZERO_CHECK(require_rows(out.size(), query_rows, d, "GQA output"));
  ZERO_CHECK(require_rows(k.size(), m, kv_width, "GQA current K"));
  ZERO_CHECK(require_rows(v.size(), m, kv_width, "GQA current V"));
  ZERO_CHECK(require_rows(prior_k.size(), retained ? capacity : 0, kv_width, "GQA prior K"));
  ZERO_CHECK(require_rows(prior_v.size(), retained ? capacity : 0, kv_width, "GQA prior V"));
  ZERO_CHECK(require_rows(relative.size(), query_rows, relative_extent ? relative_width : 0,
               "GQA relative features"));
  ZERO_CHECK(require_rows(relative_bias.size(), relative_extent, relative_width, "GQA relative bias"));
  ZERO_CHECK(require_rows(sink.size(), query_rows, 1, "GQA sink"));

  const double scale = 1.0 / std::sqrt(double(d));
  const uint32_t heads_per_group = q_heads / kv_heads;
  std::vector<double> logits, numerator(d);
  std::vector<std::span<const float>> values;
  for (uint32_t t = 0; t < m; ++t) {
    const uint64_t end = uint64_t(past) + t + 1;
    uint64_t begin = past - retained;
    if (window && end > window) begin = std::max(begin, end - window);
    const std::size_t count = end - begin;
    logits.resize(count);
    values.resize(count);
    for (uint32_t h = 0; h < q_heads; ++h) {
      const std::size_t query = std::size_t(t) * q_heads + h;
      const auto q_head = q.subspan(query * d, d);
      const std::size_t kv_head = std::size_t(h / heads_per_group) * d;
      double peak = sink[query];
      for (std::size_t i = 0; i < count; ++i) {
        const uint64_t pos = begin + i;
        const bool cached = pos < past;
        const std::size_t row = cached ? pos % capacity : pos - past;
        const std::size_t offset = row * kv_width + kv_head;
        values[i] = (cached ? prior_v : v).subspan(offset, d);
        double logit = scale * dot(q_head, (cached ? prior_k : k).subspan(offset, d));
        const std::size_t distance = end - 1 - pos;
        // The graph gathers an implicit zero row at relative_extent.
        if (relative_width && distance < relative_extent) {
          logit += dot(relative.subspan(query * relative_width, relative_width),
                       relative_bias.subspan(distance * relative_width, relative_width));
        }
        logits[i] = logit;
        peak = std::max(peak, logit);
      }

      double denominator = softmax_weight(sink[query], peak);
      std::fill(numerator.begin(), numerator.end(), 0.0);
      for (std::size_t i = 0; i < count; ++i) {
        const double weight = softmax_weight(logits[i], peak);
        denominator += weight;
        for (std::size_t j = 0; j < d; ++j) numerator[j] += weight * values[i][j];
      }
      for (std::size_t j = 0; j < d; ++j)
        out[query * d + j] = static_cast<float>(numerator[j] / denominator);
    }
  }
  return {};
}

Status kv_append_reference(uint32_t m, uint32_t d, uint32_t kv_heads,
    uint32_t past, uint32_t capacity, std::span<const float> k,
    std::span<const float> v, std::span<float> cache_k,
    std::span<float> cache_v) {
  if (!d || !kv_heads) return failure("invalid KV dimensions");
  if (!capacity) return {};
  const std::size_t width = std::size_t(d) * kv_heads;
  ZERO_CHECK(require_rows(k.size(), m, width, "KV current K"));
  ZERO_CHECK(require_rows(v.size(), m, width, "KV current V"));
  ZERO_CHECK(require_rows(cache_k.size(), capacity, width, "KV ring K"));
  ZERO_CHECK(require_rows(cache_v.size(), capacity, width, "KV ring V"));
  for (uint32_t t = 0; t < m; ++t) {
    const std::size_t src = std::size_t(t) * width;
    const std::size_t dst = ((uint64_t(past) + t) % capacity) * width;
    std::copy_n(k.subspan(src, width).begin(), width, cache_k.subspan(dst, width).begin());
    std::copy_n(v.subspan(src, width).begin(), width, cache_v.subspan(dst, width).begin());
  }
  return {};
}

}  // namespace zero
