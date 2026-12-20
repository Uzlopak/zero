#include "qwen-asr/stem_conv1.hpp"
#include <limits>

namespace zero::asr {
Status record_stem_conv1(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                         const ZeBuffer& weight, const ZeBuffer& bias, const ZeBuffer& output,
                         uint32_t width, uint32_t chunks) {
  if (!width || width > 100 || !chunks)
    return failure("invalid ASR convolution dimensions", ErrorCode::validation);
  const uint64_t in = uint64_t(chunks) * 128 * width;
  const uint64_t out = uint64_t(chunks) * 480 * 64 * ((width + 1) / 2);
  if (out > std::numeric_limits<uint32_t>::max() || input.size() / 2 < in ||
      weight.size() / 2 < 480 * 9 || bias.size() / 2 < 480 || output.size() / 2 < out)
    return failure("ASR convolution buffers or dimensions are invalid", ErrorCode::validation);
  constexpr uint32_t group = 64;
  const uint32_t count = static_cast<uint32_t>(out);
  return batch.add("asr_stem_conv1", kernel, {1 + (count - 1) / group,1,1}, {group,1,1},
                   {input,weight,bias,output,ZeArg::u32(width),ZeArg::u32(chunks)});
}
}
