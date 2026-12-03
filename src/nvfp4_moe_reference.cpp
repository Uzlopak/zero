#include "nvfp4_moe_reference.hpp"

#include "nvfp4_codec.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <numeric>

namespace zero {
namespace {
constexpr uint32_t kNvfp4Bytes = 36;
constexpr float kRmsEpsilon = 1.0e-6f;

Status check_shape(const Nvfp4MoeShape& s) {
  if (!s.hidden || !s.intermediate || !s.experts || !s.top_k ||
      s.top_k > s.experts || s.hidden % 64u || s.intermediate % 64u) {
    return failure("NVFP4 shape must use nonzero 64-value dimensions");
  }
  const uint64_t row_bytes = uint64_t(s.hidden / 64u) * kNvfp4Bytes;
  if (s.intermediate > UINT32_MAX / 2u ||
      uint64_t(s.experts) * 2u * s.intermediate > SIZE_MAX / row_bytes)
    return failure("NVFP4 shape byte size overflows");
  return {};
}

uint64_t gate_offset(const Nvfp4MoeShape& s, uint32_t expert, uint32_t row, uint32_t block) {
  return ((uint64_t(expert) * 2u * s.intermediate + row) * (s.hidden / 64u) + block) * kNvfp4Bytes;
}

uint64_t down_offset(const Nvfp4MoeShape& s, uint32_t expert, uint32_t row, uint32_t block) {
  return ((uint64_t(expert) * s.hidden + row) * (s.intermediate / 64u) + block) * kNvfp4Bytes;
}

Status check_fixture(const Nvfp4MoeFixture& f, bool weights) {
  ZERO_CHECK(check_shape(f.shape));
  const auto& s = f.shape;
  if (!f.batch || f.input.size() != uint64_t(f.batch) * s.hidden ||
      f.norm_weight.size() != s.hidden || f.router_weight.size() != uint64_t(s.experts) * s.hidden)
    return failure("NVFP4 fixture tensor size does not match shape");
  if (weights && (f.gate_up.size() != gate_offset(s, s.experts, 0, 0) ||
                  f.down.size() != down_offset(s, s.experts, 0, 0)))
    return failure("NVFP4 fixture weight size does not match shape");
  return {};
}

uint8_t fp4_nibble(uint32_t seed, uint32_t index) {
  // Include signed and positive values, but avoid the largest magnitude in
  // the small reference so the resulting SwiGLU values remain well-conditioned.
  static constexpr uint8_t pattern[] = {0, 1, 2, 3, 8, 9, 10, 4};
  return pattern[(seed + index * 5u) % (sizeof(pattern) / sizeof(pattern[0]))];
}

void write_block(std::vector<uint8_t>& bytes, uint64_t offset, uint32_t seed) {
  BlockNVFP4 block{};
  block.scales[0] = 0x20;
  block.scales[1] = 0x20;
  block.scales[2] = 0x28;
  block.scales[3] = 0x20;
  for (uint32_t group=0;group<4;++group) for(uint32_t byte=0;byte<8;++byte) {
    const uint8_t lo=fp4_nibble(seed,group*16+byte),hi=fp4_nibble(seed,group*16+byte+8);
    block.qs[group*8+byte]=static_cast<uint8_t>(lo|(hi<<4));
  }
  std::memcpy(bytes.data() + offset, &block, sizeof(block));
}

const BlockNVFP4& block_at(const std::vector<uint8_t>& bytes, uint64_t offset) {
  return *reinterpret_cast<const BlockNVFP4*>(bytes.data() + offset);
}

float input_at(const Nvfp4MoeFixture& f, uint32_t token, uint32_t k) {
  return f.input[static_cast<size_t>(token) * f.shape.hidden + k];
}

void normalized(const Nvfp4MoeFixture& f, uint32_t token,
                std::vector<float>& x_norm) {
  const auto& s = f.shape;
  float sum = 0.0f;
  for (uint32_t k = 0; k < s.hidden; ++k) {
    const float x = input_at(f, token, k);
    sum = std::fma(x, x, sum);
  }
  const float inv_rms = 1.0f / std::sqrt(sum / static_cast<float>(s.hidden) + kRmsEpsilon);
  x_norm.resize(s.hidden);
  for (uint32_t k = 0; k < s.hidden; ++k) {
    x_norm[k] = input_at(f, token, k) * inv_rms * f.norm_weight[k];
  }
}

void route_one(const Nvfp4MoeFixture& f, uint32_t token,
               std::vector<uint32_t>& experts, std::vector<float>& weights) {
  const auto& s = f.shape;
  std::vector<float> x_norm;
  normalized(f, token, x_norm);
  std::vector<float> logits(s.experts, 0.0f);
  for (uint32_t e = 0; e < s.experts; ++e) {
    for (uint32_t k = 0; k < s.hidden; ++k) {
      logits[e] = std::fma(x_norm[k], f.router_weight[
          static_cast<size_t>(e) * s.hidden + k], logits[e]);
    }
  }
  std::vector<uint32_t> order(s.experts);
  std::iota(order.begin(), order.end(), 0u);
  std::stable_sort(order.begin(), order.end(), [&](uint32_t a, uint32_t b) {
    return logits[a] > logits[b] || (logits[a] == logits[b] && a < b);
  });
  const float max_logit = *std::max_element(logits.begin(), logits.end());
  float denominator = 0.0f;
  for (float logit : logits) denominator += std::exp(logit - max_logit);
  for (uint32_t r = 0; r < s.top_k; ++r) {
    experts.push_back(order[r]);
    weights.push_back(std::exp(logits[order[r]] - max_logit) / denominator);
  }
}

float gate_or_up(const Nvfp4MoeFixture& f, uint32_t expert, uint32_t row,
                 bool up, const std::vector<float>& x_norm) {
  const auto& s = f.shape;
  const uint32_t fused_row = up ? s.intermediate + row : row;
  float sum = 0.0f;
  for (uint32_t k = 0; k < s.hidden; ++k) {
    const auto offset = gate_offset(s, expert, fused_row, k / 64u);
    sum = std::fma(nvfp4_value(block_at(f.gate_up, offset), k % 64u),
                   x_norm[k], sum);
  }
  return sum;
}

float down_value(const Nvfp4MoeFixture& f, uint32_t expert, uint32_t row,
                 uint32_t column) {
  const auto offset = down_offset(f.shape, expert, row, column / 64u);
  return nvfp4_value(block_at(f.down, offset), column % 64u);
}
}  // namespace

uint32_t nvfp4_block_count(uint32_t values) { return values / 64u + (values % 64u != 0); }

Result<uint64_t> nvfp4_gate_up_byte_offset(const Nvfp4MoeShape& s, uint32_t expert,
                                   uint32_t row, uint32_t block) {
  ZERO_CHECK(check_shape(s));
  if (expert >= s.experts || uint64_t(row) >= 2ull * s.intermediate || block >= s.hidden / 64u)
    return failure("NVFP4 Gate/Up index outside shape");
  const uint32_t blocks = nvfp4_block_count(s.hidden);
  return (static_cast<uint64_t>(expert) * 2u * s.intermediate * blocks +
          static_cast<uint64_t>(row) * blocks + block) * kNvfp4Bytes;
}

Result<uint64_t> nvfp4_down_byte_offset(const Nvfp4MoeShape& s, uint32_t expert,
                                uint32_t row, uint32_t block) {
  ZERO_CHECK(check_shape(s));
  if (expert >= s.experts || row >= s.hidden || block >= s.intermediate / 64u)
    return failure("NVFP4 Down index outside shape");
  const uint32_t blocks = nvfp4_block_count(s.intermediate);
  return (static_cast<uint64_t>(expert) * s.hidden * blocks +
          static_cast<uint64_t>(row) * blocks + block) * kNvfp4Bytes;
}

Result<Nvfp4MoeFixture> make_nvfp4_moe_fixture(uint32_t batch, Nvfp4MoeShape shape) {
  ZERO_CHECK(check_shape(shape));
  if (batch != 1u && batch != 4u) {
    return failure("NVFP4 fixture supports M=1 and M=4");
  }
  Nvfp4MoeFixture f;
  f.shape = shape;
  f.batch = batch;
  f.input.resize(static_cast<size_t>(batch) * shape.hidden);
  f.norm_weight.resize(shape.hidden);
  f.router_weight.resize(static_cast<size_t>(shape.experts) * shape.hidden);
  for (uint32_t k = 0; k < shape.hidden; ++k) {
    f.norm_weight[k] = 1.0f + 0.01f * static_cast<float>(k % 7u);
  }
  for (uint32_t t = 0; t < batch; ++t) {
    for (uint32_t k = 0; k < shape.hidden; ++k) {
      f.input[static_cast<size_t>(t) * shape.hidden + k] =
          0.05f * static_cast<float>((t + 1u) * ((k % 5u) + 1u));
    }
    f.input[static_cast<size_t>(t) * shape.hidden +
            ((t * 11u) % shape.hidden)] += 1.0f;
  }
  for (uint32_t e = 0; e < shape.experts; ++e) {
    for (uint32_t k = 0; k < shape.hidden; ++k) {
      float value = 0.002f * static_cast<float>((e * 13u + k * 3u) % 11u);
      if (k == (e * 11u) % shape.hidden) value += 3.0f;
      f.router_weight[static_cast<size_t>(e) * shape.hidden + k] = value;
    }
  }
  const uint32_t gate_blocks = nvfp4_block_count(shape.hidden);
  const uint32_t down_blocks = nvfp4_block_count(shape.intermediate);
  f.gate_up.resize(static_cast<size_t>(shape.experts) * 2u * shape.intermediate *
                   gate_blocks * kNvfp4Bytes);
  f.down.resize(static_cast<size_t>(shape.experts) * shape.hidden * down_blocks *
                kNvfp4Bytes);
  for (uint32_t e = 0; e < shape.experts; ++e) {
    for (uint32_t row = 0; row < 2u * shape.intermediate; ++row) {
      for (uint32_t block = 0; block < gate_blocks; ++block) {
        write_block(f.gate_up, gate_offset(shape, e, row, block),
                    17u + e * 19u + row * 7u + block);
      }
    }
    for (uint32_t row = 0; row < shape.hidden; ++row) {
      for (uint32_t block = 0; block < down_blocks; ++block) {
        write_block(f.down, down_offset(shape, e, row, block),
                    101u + e * 23u + row * 5u + block);
      }
    }
  }
  ZERO_CHECK(nvfp4_route_reference(f, f.routed_experts, f.route_weights));
  return f;
}

Status nvfp4_route_reference(const Nvfp4MoeFixture& f,
                           std::vector<uint32_t>& experts,
                           std::vector<float>& weights) {
  ZERO_CHECK(check_fixture(f, false));
  experts.clear();
  weights.clear();
  for (uint32_t t = 0; t < f.batch; ++t) route_one(f, t, experts, weights);
  return {};
}

Status nvfp4_moe_reference(const Nvfp4MoeFixture& f, std::vector<float>& output) {
  ZERO_CHECK(check_fixture(f, true));
  const auto& s = f.shape;
  output.assign(static_cast<size_t>(f.batch) * s.hidden, 0.0f);
  std::vector<uint32_t> experts;
  std::vector<float> weights;
  ZERO_CHECK(nvfp4_route_reference(f, experts, weights));
  std::vector<float> x_norm;
  std::vector<float> activation(s.intermediate);
  for (uint32_t t = 0; t < f.batch; ++t) {
    normalized(f, t, x_norm);
    for (uint32_t r = 0; r < s.top_k; ++r) {
      const uint32_t route = t * s.top_k + r;
      const uint32_t expert = experts[route];
      for (uint32_t j = 0; j < s.intermediate; ++j) {
        const float gate = gate_or_up(f, expert, j, false, x_norm);
        const float up = gate_or_up(f, expert, j, true, x_norm);
        activation[j] = gate / (1.0f + std::exp(-gate)) * up;
      }
      for (uint32_t k = 0; k < s.hidden; ++k) {
        float sum = 0.0f;
        for (uint32_t j = 0; j < s.intermediate; ++j) {
          sum = std::fma(down_value(f, expert, k, j), activation[j], sum);
        }
        output[static_cast<size_t>(t) * s.hidden + k] += weights[route] * sum;
      }
    }
  }
  return {};
}

float nvfp4_max_abs_error(const std::vector<float>& actual,
                          const std::vector<float>& expected) {
  if (actual.size() != expected.size()) return std::numeric_limits<float>::infinity();
  float error = 0.0f;
  for (size_t i = 0; i < actual.size(); ++i) {
    if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
      return std::numeric_limits<float>::infinity();
    error = std::max(error, std::abs(actual[i] - expected[i]));
  }
  return error;
}

uint32_t nvfp4_distinct_experts(const Nvfp4MoeFixture& f) {
  std::vector<bool> seen(f.shape.experts, false);
  uint32_t count = 0;
  for (uint32_t expert : f.routed_experts) {
    if (expert < seen.size() && !seen[expert]) {
      seen[expert] = true;
      ++count;
    }
  }
  return count;
}

}  // namespace zero
