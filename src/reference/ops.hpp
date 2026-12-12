#pragma once
// CPU arithmetic new in Qwen4. Hyper-connection tensors are [streams][width].
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero {
// RMS norm of each stream by itself, with its own weights.
[[nodiscard]] Status qwen4_stream_norm(std::span<float> x, std::span<const float> weight, uint32_t streams,
                                       float epsilon);
// mixed = mean over streams of normed * sigmoid(gate).
[[nodiscard]] Status qwen4_hc_mix(std::span<const float> normed, std::span<const float> gate, std::span<float> mixed);
// residual[s] += block * 2 sigmoid(inject[s]).
[[nodiscard]] Status qwen4_hc_combine(std::span<float> residual, std::span<const float> block,
                                      std::span<const float> inject);
struct Qwen4Route { uint32_t expert; float weight; };
// The `used` most probable experts, their softmax probabilities renormalized.
[[nodiscard]] Result<std::vector<Qwen4Route>> qwen4_route(std::span<const float> logits, uint32_t used);
// gated[s] = value * sigmoid(r(key[s].query[s]/sqrt(width))), r the signed square root.
[[nodiscard]] Status qwen4_ple_gate(std::span<const float> key, std::span<const float> query,
                                    std::span<const float> value, std::span<float> gated);
// One token of the depthwise causal convolution then SiLU. `history` holds the
// previous (taps-1)*dilation inputs, oldest first; weight is [channel][taps].
[[nodiscard]] Status qwen4_dilated_conv(std::span<float> history, std::span<const float> weight,
    std::span<const float> input, uint32_t dilation, std::span<float> output);
}
