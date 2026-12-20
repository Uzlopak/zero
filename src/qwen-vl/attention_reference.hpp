#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <span>

namespace zero::vl {
// Mathematical test oracle; this does not reproduce mtmd's flash rounding.
// QKV is FP32 [rows,3,16,72], output is FP32 [rows,1152].
[[nodiscard]] Status attention_reference(std::span<const float> qkv, size_t rows,
                                         std::span<float> output);
}
