#pragma once
// y = W x over the K-quant weight formats of Qwen4 (shaders/ze/dense_<format>).
#include "gguf.hpp"
#include "ze_batch.hpp"

#include <span>
#include <vector>

namespace zero {
// Bytes of a 256-value block as the kernels read it: Q6_K is padded from 210 to
// 212 so every block starts on a dword.
[[nodiscard]] Result<size_t> qwen4_ze_block_bytes(GgufType);
// Copies GGUF blocks into that layout. Done once per tensor at load.
[[nodiscard]] Status qwen4_ze_pack(GgufType, std::span<const uint8_t> raw, std::span<uint8_t> packed);
// The kernel name of the format.
[[nodiscard]] Result<const char*> qwen4_ze_kernel(GgufType);
// Records y[n] = W x[k]; `weights` starts at the first of the n rows.
[[nodiscard]] Status qwen4_ze_dense(ZeBatch&, const ZeKernel&, const ZeArg& x, const ZeArg& weights,
                                    const ZeArg& y, uint32_t k, uint32_t n);
}
