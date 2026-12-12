#pragma once
// Qwen4's NVFP4 KV cache rows on the CPU, the reference for the GPU store. After vLLM's qwen4_exp
// `_store_qat_row` (models/qwen4_exp/nvidia/ops/qsa_nvfp4.py): a row of `width` values (whole groups of 16) is
// width / 2 bytes of E2M1 codes, byte b holding value 2b in its low nibble and 2b + 1 in its high one, then one
// E4M3 scale byte per group. A group's scale is its largest magnitude times 1/6 (an FP32 multiply), clamped to
// [2^-9, 448] and rounded to the nearest E4M3, ties to even. A value's code is its magnitude rounded to the
// nearest of 0, 0.5, 1, 1.5, 2, 3, 4, 6 times the scale, ties to even (comparisons with the exact midpoints),
// with its sign bit as bit 3. A group holding a NaN or an infinity stores the scale byte 0x7F (NaN); its codes
// are taken against 448. vLLM quantizes BF16 keys and values, so the cache rounds them to BF16 first.
#include "core/status.hpp"

#include <cstddef>
#include <cstdint>
#include <span>

namespace zero {
constexpr size_t qwen4_nvfp4_bytes(size_t width) { return width/2+width/16; }
// x rounded to the nearest BF16, ties to even; NaN stays NaN.
float qwen4_bf16(float x);
// The E4M3 value of a byte; 0x7F and 0xFF are NaN.
float qwen4_e4m3(uint8_t byte);
// The E4M3 byte nearest x, ties to even, saturating at 448 as a finite-saturating cast (infinity too); NaN is 0x7F.
uint8_t qwen4_e4m3_encode(float x);
// x rounded to E4M3: the QSA indexer's keys and queries are stored this way, unscaled (vLLM's fp8 indexer cache).
float qwen4_e4m3_round(float x);
// One row into qwen4_nvfp4_bytes(row.size()) bytes, as `_store_qat_row` writes it.
[[nodiscard]] Status qwen4_nvfp4_store(std::span<const float> row, std::span<uint8_t> out);
// A stored row's values: code value times scale, exact in FP32.
[[nodiscard]] Status qwen4_nvfp4_load(std::span<const uint8_t> in, std::span<float> row);
// The row in place as the cache keeps it: rounded to BF16, stored and loaded.
[[nodiscard]] Status qwen4_nvfp4_round(std::span<float> row);
}  // namespace zero
