#pragma once
#include "ze/batch.hpp"

namespace zero::asr {
// One noncausal window, 1..104 live rows. All tensors are BF16. Only the
// recording-wide input, residual and output use a nonzero row offset.
[[nodiscard]] Status record_encoder_norm(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                                         const ZeBuffer& weight, const ZeBuffer& bias, const ZeBuffer& output,
                                         uint32_t first, uint32_t rows);
// Weights [projection,448,896,2]. A null residual selects three projections
// into [3,rows,896]. Otherwise add the residual after rounding the projection.
[[nodiscard]] Status record_encoder_linear(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                                           const ZeBuffer& weight, const ZeBuffer& bias, const ZeBuffer* residual,
                                           const ZeBuffer& output, uint32_t first, uint32_t rows);
// With a GELU table, project to 896 activated channels. Otherwise write 1024 decoder channels.
[[nodiscard]] Status record_encoder_projection(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                                               const ZeBuffer& weight, const ZeBuffer& bias, const ZeBuffer* gelu,
                                               const ZeBuffer& output, uint32_t rows);
[[nodiscard]] Status record_encoder_attention(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& qkv,
                                              const ZeBuffer& output, uint32_t rows);
} // namespace zero::asr
