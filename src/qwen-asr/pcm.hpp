#pragma once
#include "ze/batch.hpp"
#include <span>

namespace zero::asr {
// WAV chunks may begin between dwords in a read-only host mapping.
[[nodiscard]] Status upload_pcm16(ZeContext& ctx, const ZeBuffer& input, std::span<const uint8_t> bytes);

// Records conversion of interleaved 16 kHz PCM16 to device FP32 mono. Buffers
// and kernel must outlive the recorded batch and all of its replays.
[[nodiscard]] Status record_pcm16(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                                  const ZeBuffer& output, uint32_t frames, uint32_t channels);
}
