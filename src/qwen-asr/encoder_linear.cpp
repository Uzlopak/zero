#include "qwen-asr/encoder_ops.hpp"
#include "qwen-asr/encoder.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include <cstdint>
namespace zero::asr {
namespace {
uintptr_t addr(const ZeBuffer& b) {
  return reinterpret_cast<uintptr_t>(b.mapped());
}
bool overlaps(const ZeBuffer& a, const ZeBuffer& b) {
  const auto x = addr(a), y = addr(b);
  return x <= y ? y - x < a.size() : x - y < b.size();
}
} // namespace

Status record_encoder_linear(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input, const ZeBuffer& weight,
                             const ZeBuffer& bias, const ZeBuffer* residual, const ZeBuffer& output,
                             uint32_t first, uint32_t rows) {
  const uint64_t n = uint64_t(rows) * 896 * 2, end = (uint64_t(first) + rows) * 896 * 2;
  const uint32_t projections = residual ? 1 : 3;
  const auto context = input.allocation_context();
  if (kernel.info().name != "asr_encoder_project" || !context || weight.allocation_context() != context ||
      bias.allocation_context() != context || output.allocation_context() != context ||
      (residual && residual->allocation_context() != context) || addr(input) % 4 || addr(weight) % 4 ||
      addr(bias) % 2 || addr(output) % 2 || (residual && addr(*residual) % 2) || overlaps(input, output) ||
      overlaps(weight, output) || overlaps(bias, output) ||
      (residual && addr(*residual) != addr(output) && overlaps(*residual, output)) || !rows ||
      rows > (residual ? Encoder::max_group_rows : 104u) ||
      (!residual && first) || input.size() < n || weight.size() < uint64_t(projections) * 896 * 896 * 2 ||
      bias.size() < projections * 896 * 2 || output.size() < (residual ? end : n * 3) ||
      (residual && residual->size() < end) || input.size() > UINT32_MAX || weight.size() > UINT32_MAX ||
      bias.size() > UINT32_MAX || output.size() > UINT32_MAX || (residual && residual->size() > UINT32_MAX))
    return failure("invalid ASR linear dimensions or buffers", ErrorCode::validation);
  return batch.add("asr_encoder_linear", kernel, {rows == 1 ? 112u : 14u, projections, (rows + 7) / 8}, {8, 8, 1},
                   {input, weight, bias, residual ? *residual : input, output, ZeArg::u32(first), ZeArg::u32(rows),
                    ZeArg::u32(residual ? 1 : 0)});
}
Status record_encoder_projection(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                                 const ZeBuffer& weight, const ZeBuffer& bias, const ZeBuffer* gelu,
                                 const ZeBuffer& output, uint32_t rows) {
  const uint32_t channels = gelu ? 896 : 1024;
  if (!rows || rows > Encoder::max_group_rows || kernel.info().name != "asr_encoder_project" || addr(input) % 4 ||
      addr(weight) % 4 || addr(output) % 2 || input.size() < rows * 896 * 2 || weight.size() < 896 * channels * 2 ||
      bias.size() < channels * 2 || output.size() < rows * channels * 2 ||
      (gelu && gelu->size() < stem_gelu().size_bytes()) || !output.allocation_context() ||
      output.size() > UINT32_MAX)
    return failure("invalid encoder projection shape", ErrorCode::validation);
  for (const auto* b : {&input, &weight, &bias, gelu}) {
    if (b && (b->allocation_context() != output.allocation_context() || b->size() > UINT32_MAX || addr(*b) % 2 ||
              overlaps(*b, output)))
      return failure("invalid encoder projection buffer", ErrorCode::validation);
  }
  const uint32_t groups = channels / (rows == 1 ? 8u : 64u);
  return batch.add(gelu ? "asr_encoder_proj1" : "asr_encoder_proj2", kernel, {groups, 1, (rows + 7) / 8},
                   {8, 8, 1},
                   {input, weight, bias, gelu ? *gelu : input, output, ZeArg::u32(0), ZeArg::u32(rows),
                    ZeArg::u32(gelu ? 2 : 3)});
}
} // namespace zero::asr
