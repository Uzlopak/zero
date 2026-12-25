#pragma once
#include "core/status.hpp"
#include "qwen-image/config.hpp"
#include <cstdint>
#include <span>
#include <vector>

// FP32 matrix primitives of the Qwen-Image references. Activations are [tokens][width].
namespace zero::qwen_image {
// output[t][r] = sum_c weight[r][c] * input[t][c]
[[nodiscard]] Result<std::vector<float>> linear(const Matrix&, std::span<const float> input);
[[nodiscard]] Result<std::vector<float>> decode_vector(const Matrix&);
// x *= scale / sqrt(mean(x^2) + epsilon) over each run of scale.size() values.
void rms_norm_rows(std::span<float> x, std::span<const float> scale, float epsilon);
// Subtracts the mean and divides by sqrt(variance + epsilon) over each run of `width` values.
void layer_norm_rows(std::span<float> x, uint32_t width, float epsilon);
// softmax(q k / sqrt(head_dim)) v. Keys and values hold `positions` rows of q's width; a causal query i sees
// keys [0,i], or [0,visible[i]) in the second form.
[[nodiscard]] Result<std::vector<float>> attention(std::span<const float> q, std::span<const float> keys,
    std::span<const float> values, uint32_t width, uint32_t head_dim, bool causal);
[[nodiscard]] Result<std::vector<float>> attention(std::span<const float> q, std::span<const float> keys,
    std::span<const float> values, uint32_t width, uint32_t head_dim, std::span<const uint32_t> visible);
}
