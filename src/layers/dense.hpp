#pragma once
// y = W x over the K-quant weight formats of Qwen4 (shaders/qwen4/dense/dense_<format>).
#include "format/gguf.hpp"
#include "ze/batch.hpp"

#include <cstdint>
#include <span>

namespace zero {
// dense_q5k_m8 only. Bit 31 of the row count shares the first k/2 inputs across
// streams. Both halves must consist of whole 256-element blocks.
inline constexpr uint32_t qwen4_shared_embedding=1u<<31;
// Groups of q16_pack and f16_pack_tiled. Each covers 16 blocks of 32 channels by two rows, so that every store
// fills whole cache lines. The tile stride stays padded to eight rows even when only one row needs packing.
constexpr uint32_t qwen4_pack_groups(uint32_t rows,uint32_t k) {
  return ((rows+1)/2*k+511)/512;
}
// moe_top selects each expert at most once per token. The second X group
// of moe_q4k_f16 starts at entry 32 and alternates chunks with the first.
constexpr uint32_t qwen4_q4k_f16_groups(uint32_t live) {
  return live<=32?1u:2u;
}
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
// Q5_K rows of the delta net's projection (dense_q5k_gdn, _gdn_verify, _row, _verify and _prefill): eight rows share
// each 256-value block of 1408 bytes, so a thread reads one row in whole 32-byte pieces and dense_q5k_prefill eight rows
// in one contiguous read. Row l of the group has its 16-byte header at 16*l, its fifth bits at 128 + 32*l and piece p
// of its nibbles at 384 + 256*p + 32*l. The size is unchanged; rows is a multiple of 8.
[[nodiscard]] Status qwen4_ze_interleave_q5k(std::span<const uint8_t> raw, size_t rows, size_t width,
                                             std::span<uint8_t> out);
// Expert IQ4_XS uses 32-row strips. Each 256-channel block stores four SIMD8 headers
// (u16 d[8], u16 high scales[8], u32 low scales[8] each), then [4 panels][4 groups]
// [8 words][8 lanes]. Each GGUF byte pair becomes a byte of adjacent low nibbles and
// a byte of adjacent high nibbles, earlier channel in the low bits. No padding is added
// to a short final strip of whole groups. Expert kernels consume full strips.
[[nodiscard]] Status qwen4_ze_interleave_iq4xs(std::span<const uint8_t> raw, size_t rows, size_t width,
                                               std::span<uint8_t> out);
// A staging slot may split a strip at any multiple of 1088 bytes.
[[nodiscard]] Status qwen4_ze_iq4xs_slice(std::span<const uint8_t> raw, size_t rows, size_t width,
                                          size_t offset, std::span<uint8_t> out);
// The kernel name of the format.
[[nodiscard]] Result<const char*> qwen4_ze_kernel(GgufType);
// Records y[n] = W x[k]; `weights` starts at the first of the n rows.
[[nodiscard]] Status qwen4_ze_dense(ZeBatch&, const ZeKernel&, const ZeArg& x, const ZeArg& weights,
                                    const ZeArg& y, uint32_t k, uint32_t n);
}
