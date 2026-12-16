#pragma once
// y = W x over the K-quant weight formats of Qwen4 (shaders/qwen4/dense/dense_<format>).
#include "format/gguf.hpp"
#include "ze/batch.hpp"

#include <span>

namespace zero {
// dense_q5k_m only. Bit 31 of the row count shares the first k/2 inputs across
// streams. Both halves must consist of whole 256-element blocks.
inline constexpr uint32_t qwen4_shared_embedding=1u<<31;
// Bytes of a 256-value block as the kernels read it: Q6_K is padded from 210 to
// 212 so every block starts on a dword.
[[nodiscard]] Result<size_t> qwen4_ze_block_bytes(GgufType);
// Copies GGUF blocks into that layout. Done once per tensor at load.
[[nodiscard]] Status qwen4_ze_pack(GgufType, std::span<const uint8_t> raw, std::span<uint8_t> packed);
// Q4_K rows for the expert down kernels (moe_q4k, moe_q4k_f16): each group of eight rows keeps each
// 256-value block together field by field, so a subgroup of 8 block-reads one field of its eight rows.
// Per group and block, 1152 bytes: u16 d[8], u16 dmin[8], u32 scale words [3][8], u32 nibble words [32][8].
// The size is unchanged; rows is a multiple of 8.
[[nodiscard]] Status qwen4_ze_interleave_q4k(std::span<const uint8_t> raw, size_t rows, size_t width,
                                             std::span<uint8_t> out);
// IQ4_XS rows for the expert gate and up kernels (moe_iq4xs, moe_iq4xs_m, moe_iq4xs_f16), grouped the
// same way. Per group and block, 1088 bytes: u16 d[8], u16 high scale bits[8], u32 low scale nibbles[8],
// u32 nibble words [32][8] (word w of row l at 64 + 32w + 4l, so one block read gives each lane its row's
// word). The size is unchanged; rows is a multiple of 8.
[[nodiscard]] Status qwen4_ze_interleave_iq4xs(std::span<const uint8_t> raw, size_t rows, size_t width,
                                               std::span<uint8_t> out);
// The kernel name of the format.
[[nodiscard]] Result<const char*> qwen4_ze_kernel(GgufType);
// Records y[n] = W x[k]; `weights` starts at the first of the n rows.
[[nodiscard]] Status qwen4_ze_dense(ZeBatch&, const ZeKernel&, const ZeArg& x, const ZeArg& weights,
                                    const ZeArg& y, uint32_t k, uint32_t n);
}
