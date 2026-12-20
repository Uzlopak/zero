#include "qwen-asr/encoder_ops.hpp"
#include <cstdint>
namespace zero::asr {
Status record_encoder_linear(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input, const ZeBuffer& weight,
                             const ZeBuffer& bias, const ZeBuffer* residual, const ZeBuffer& output,
                             uint32_t first, uint32_t rows) {
  const uint64_t n = uint64_t(rows) * 896 * 2, end = (uint64_t(first) + rows) * 896 * 2;
  const uint32_t projections = residual ? 1 : 3;
  const auto addr = [](const ZeBuffer& b) { return reinterpret_cast<uintptr_t>(b.mapped()); };
  const auto overlaps = [&](const ZeBuffer& a, const ZeBuffer& b) {
    const auto x = addr(a), y = addr(b);
    return x <= y ? y - x < a.size() : x - y < b.size();
  };
  const auto context = input.allocation_context();
  if (kernel.info().name != "asr_encoder_linear" || !context || weight.allocation_context() != context ||
      bias.allocation_context() != context || output.allocation_context() != context ||
      (residual && residual->allocation_context() != context) || addr(input) % 4 || addr(weight) % 4 ||
      addr(bias) % 2 || addr(output) % 2 || (residual && addr(*residual) % 2) || overlaps(input, output) ||
      overlaps(weight, output) || overlaps(bias, output) ||
      (residual && addr(*residual) != addr(output) && overlaps(*residual, output)) || !rows || rows > 104 ||
      (!residual && first) || input.size() < n || weight.size() < uint64_t(projections) * 896 * 896 * 2 ||
      bias.size() < projections * 896 * 2 || output.size() < (residual ? end : n * 3) ||
      (residual && residual->size() < end) || input.size() > UINT32_MAX || weight.size() > UINT32_MAX ||
      bias.size() > UINT32_MAX || output.size() > UINT32_MAX || (residual && residual->size() > UINT32_MAX))
    return failure("invalid ASR linear dimensions or buffers", ErrorCode::validation);
  return batch.add("asr_encoder_linear", kernel, {rows == 1 ? 112u : 14u, projections, (rows + 7) / 8}, {8, 8, 1},
                   {input, weight, bias, residual ? *residual : input, output, ZeArg::u32(first), ZeArg::u32(rows),
                    ZeArg::u32(residual ? 1 : 0)});
}
} // namespace zero::asr
