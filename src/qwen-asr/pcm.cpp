#include "qwen-asr/pcm.hpp"
#include <algorithm>
#include <cstring>

namespace zero::asr {
Status upload_pcm16(ZeContext& ctx, const ZeBuffer& input, std::span<const uint8_t> bytes) {
  if (bytes.size() > input.size() || input.allocation_context() != ctx.context())
    return failure("invalid ASR PCM upload buffer", ErrorCode::validation);
  if (bytes.empty()) return {};
  const size_t prefix = std::min(bytes.size(), size_t(-reinterpret_cast<uintptr_t>(bytes.data()) & 3u));
  if (prefix) {
    alignas(4) uint8_t leading[4]{};
    std::memcpy(leading, bytes.data(), prefix);
    ZERO_CHECK(ctx.copy(input.mapped(), leading, prefix));
  }
  if (prefix == bytes.size()) return {};
  return ctx.copy(input.data<uint8_t>() + prefix, bytes.data() + prefix, bytes.size() - prefix);
}

Status record_pcm16(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                    const ZeBuffer& output, uint32_t frames, uint32_t channels) {
  if (!frames || (channels != 1 && channels != 2))
    return failure("ASR PCM conversion requires live mono or stereo frames");
  const size_t input_stride = size_t(channels) * sizeof(int16_t);
  if (size_t(frames) > input.size() / input_stride || size_t(frames) > output.size() / sizeof(float))
    return failure("ASR PCM conversion buffers are too small");
  if (reinterpret_cast<uintptr_t>(input.mapped()) % alignof(int16_t) ||
      reinterpret_cast<uintptr_t>(output.mapped()) % alignof(float))
    return failure("ASR PCM conversion buffer is misaligned");
  constexpr uint32_t group = 64;
  return batch.add("asr_pcm16_to_f32", kernel, {1 + (frames - 1) / group, 1, 1}, {group, 1, 1},
                   {input, output, ZeArg::u32(frames), ZeArg::u32(channels)});
}
}
