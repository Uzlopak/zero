#include "qwen-asr/encoder_ops.hpp"
#include <cstdint>
namespace zero::asr {
Status record_encoder_attention(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& qkv,
                                const ZeBuffer& output, uint32_t rows) {
  if (kernel.info().name != "asr_encoder_attention" || !rows || rows > 104 || !qkv.allocation_context() ||
      qkv.allocation_context() != output.allocation_context() || uintptr_t(qkv.mapped()) % 2 ||
      uintptr_t(output.mapped()) % 2 || qkv.size() > UINT32_MAX || output.size() > UINT32_MAX ||
      qkv.size() < size_t(rows) * 896 * 6 || output.size() < size_t(rows) * 896 * 2)
    return failure("invalid ASR attention dimensions or buffers", ErrorCode::validation);
  const auto in = reinterpret_cast<uintptr_t>(qkv.mapped());
  const auto out = reinterpret_cast<uintptr_t>(output.mapped());
  const auto in_bytes = size_t(rows) * 896 * 6, out_bytes = size_t(rows) * 896 * 2;
  if ((in <= out && out - in < in_bytes) || (out < in && in - out < out_bytes))
    return failure("ASR attention buffers overlap", ErrorCode::validation);
  return batch.add("asr_encoder_attention", kernel, {rows, 14, 1}, {64, 1, 1}, {qkv, output, ZeArg::u32(rows)});
}
} // namespace zero::asr
