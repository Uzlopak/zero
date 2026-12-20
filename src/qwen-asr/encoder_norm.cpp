#include "qwen-asr/encoder_ops.hpp"
#include "qwen-asr/encoder.hpp"
#include <functional>
namespace zero::asr {
namespace {
bool overlap(const ZeBuffer& a, const ZeBuffer& b) {
  const auto* ap = a.data<uint8_t>();
  const auto* bp = b.data<uint8_t>();
  const std::less<const uint8_t*> less;
  return less(ap, bp + b.size()) && less(bp, ap + a.size());
}
} // namespace
Status record_encoder_norm(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input, const ZeBuffer& weight,
                           const ZeBuffer& bias, const ZeBuffer& output, uint32_t first, uint32_t rows) {
  if (!rows || rows > Encoder::max_group_rows || kernel.info().name != "asr_encoder_norm")
    return failure("invalid encoder norm dispatch");
  if (uint64_t(first) + rows > uint64_t(UINT32_MAX) / 896) return failure("encoder norm row offset is too large");
  const uint64_t inbytes = (uint64_t(first) + rows) * 1792, outbytes = uint64_t(rows) * 1792;
  for (const ZeBuffer* b : {&input, &weight, &bias, &output})
    if (!b->mapped() || uintptr_t(b->mapped()) % 2 || b->allocation_context() != input.allocation_context())
      return failure("invalid encoder norm buffer");
  if (input.size() < inbytes || output.size() < outbytes || weight.size() < 1792 || bias.size() < 1792 ||
      overlap(input, output) || overlap(weight, output) || overlap(bias, output))
    return failure("invalid encoder norm buffer extent");
  return batch.add(kernel.info().name, kernel, {rows, 1, 1}, {64, 1, 1},
                   {input, weight, bias, output, ZeArg::u32(first)});
}
} // namespace zero::asr
