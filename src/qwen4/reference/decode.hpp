#pragma once
// CPU reference decoders of the tensor formats in the Qwen4 GGUF. No GPU code.
#include "format/gguf.hpp"
#include "core/status.hpp"
#include <cstdint>
#include <span>

namespace zero {
// Bytes of a row of `values` values; fails for unknown formats and partial blocks.
[[nodiscard]] Result<size_t> qwen4_row_bytes(GgufType, size_t values);
// `raw` is exactly one row of out.size() values.
[[nodiscard]] Status qwen4_decode_row(GgufType, std::span<const uint8_t> raw, std::span<float> out);
}
