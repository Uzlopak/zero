#pragma once
#include "status.hpp"

#include <cstdint>
#include <span>

namespace zero {

// x and out are [m][channels]. Weights are [channels][taps], oldest first.
// State is [taps-1][channels], oldest first, with separate input and output.
// Optional dynamic taps are [m][dynamic_heads][taps], current input first.
// Each head covers a contiguous group of channels.
[[nodiscard]] Status shortconv_reference(uint32_t m, uint32_t channels, uint32_t taps,
    std::span<const float> x, std::span<const float> weights,
    std::span<const float> state, std::span<float> out,
    std::span<float> next_state, uint32_t dynamic_heads = 0,
    std::span<const float> dynamic_taps = {});

// Q/out: [m][q_heads][d]. Current K/V: [m][kv_heads][d]. Ring K/V:
// [capacity][kv_heads][d], where absolute position p is in slot p % capacity.
// past counts all preceding tokens. window=0 permits all available causal keys.
// Relative features: [m][q_heads][relative_width]. Bias table:
// [relative_extent][relative_width], with an implicit zero row for older keys.
// Sink: [m][q_heads], a logit with zero value (-infinity disables it).
// Supply Q/K/V and relative features after the graph's clipping, RMSNorm,
// and log position scaling where applicable.
[[nodiscard]] Status gqa_reference(uint32_t m, uint32_t d, uint32_t q_heads,
    uint32_t kv_heads, uint32_t past, uint32_t capacity, uint32_t window,
    uint32_t relative_width, uint32_t relative_extent,
    std::span<const float> q, std::span<const float> k,
    std::span<const float> v, std::span<float> out,
    std::span<const float> prior_k, std::span<const float> prior_v,
    std::span<const float> relative, std::span<const float> relative_bias,
    std::span<const float> sink);

// Append current K/V after attention has read the prior ring. If m exceeds
// capacity, only the latest capacity rows survive. A zero-capacity ring is empty.
[[nodiscard]] Status kv_append_reference(uint32_t m, uint32_t d, uint32_t kv_heads,
    uint32_t past, uint32_t capacity, std::span<const float> k,
    std::span<const float> v, std::span<float> cache_k,
    std::span<float> cache_v);

}  // namespace zero
