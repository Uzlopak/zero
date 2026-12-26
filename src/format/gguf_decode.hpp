#pragma once
// CPU decoders of the GGUF tensor formats, shared by weight loading and the CPU references (Qwen4 and Qwen-Image).
#include "format/gguf.hpp"
#include "core/status.hpp"
#include <cstdint>
#include <span>

namespace zero {
// Bytes of a row of `values` values; fails for formats not decoded here and for partial blocks.
[[nodiscard]] Result<size_t> gguf_row_bytes(GgufType, size_t values);
// `raw` is exactly one row of out.size() values.
[[nodiscard]] Status gguf_decode_row(GgufType, std::span<const uint8_t> raw, std::span<float> out);
}
