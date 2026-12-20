#include "qwen-vl/attention_reference.hpp"
#include <algorithm>
#include <cmath>
#include <limits>
#include <vector>

namespace zero::vl {
Status attention_reference(std::span<const float> qkv, size_t rows, std::span<float> output) {
  constexpr size_t heads = 16, dim = 72, channels = heads * dim, stride = 3 * channels;
  if (!rows || rows > 4096 || qkv.size() < rows * stride || output.size() < rows * channels)
    return failure("invalid attention reference buffers", ErrorCode::validation);
  std::vector<double> scores(rows);
  for (size_t query = 0; query < rows; ++query) {
    for (size_t head = 0; head < heads; ++head) {
      double maximum = -std::numeric_limits<double>::infinity();
      for (size_t key = 0; key < rows; ++key) {
        double dot = 0;
        for (size_t c = 0; c < dim; ++c)
          dot += double(qkv[query * stride + head * dim + c]) *
                 double(qkv[key * stride + channels + head * dim + c]);
        scores[key] = dot / std::sqrt(double(dim));
        maximum = std::max(maximum, scores[key]);
      }
      double sum = 0;
      for (double& score : scores) { score = std::exp(score - maximum); sum += score; }
      for (size_t c = 0; c < dim; ++c) {
        double value = 0;
        for (size_t key = 0; key < rows; ++key)
          value += scores[key] * double(qkv[key * stride + 2 * channels + head * dim + c]);
        output[query * channels + head * dim + c] = float(value / sum);
      }
    }
  }
  return {};
}
}
