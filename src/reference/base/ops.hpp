#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <span>

// Independent FP32 CPU arithmetic of the hybrid layers, for the reference and the kernel tests.
namespace zero {
// x *= weight / sqrt(mean(x^2) + epsilon)
[[nodiscard]] Status ref_rms_norm(std::span<float> x, std::span<const float> weight, float epsilon);
// x /= sqrt(sum(x^2) + epsilon)
void ref_l2_norm(std::span<float> x, float epsilon);
// Depthwise causal convolution then SiLU. history is [channel][taps-1], oldest
// first; weight is [channel][taps] with the newest tap last.
[[nodiscard]] Status ref_conv_step(std::span<float> history, std::span<const float> weight,
    std::span<const float> input, std::span<float> output);
// One gated delta-rule token for one value head. state is [value][key];
// log_decay is softplus(alpha+dt)*a. output is scaled by 1/sqrt(width).
[[nodiscard]] Status ref_delta_step(std::span<float> state, std::span<const float> q,
    std::span<const float> k, std::span<const float> v, float log_decay, float beta, std::span<float> output);
// Rotates pairs (i, i+dims/2) of one head; dimensions past dims are unchanged.
[[nodiscard]] Status ref_rope(std::span<float> head, uint32_t position, uint32_t dims, float base);
// q is [heads][width]; keys and values are [positions][kv_heads][width].
[[nodiscard]] Status ref_attend(std::span<const float> q, std::span<const float> keys,
    std::span<const float> values, uint32_t heads, uint32_t kv_heads, uint32_t width, std::span<float> output);
// raw is output.size() Q8_0 rows of x.size() values.
[[nodiscard]] Status ref_q8_matvec(std::span<const uint8_t> raw, std::span<const float> x, std::span<float> output);
}
