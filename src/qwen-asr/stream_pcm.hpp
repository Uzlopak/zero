#pragma once
#include "audio/wav.hpp"
#include "ze/batch.hpp"

namespace zero::asr {
// One append-only stream. The next append requires the prior batch to have
// completed. Discard the stream after any recording or execution failure.
class StreamPcm {
public:
  [[nodiscard]] Status append(ZeContext& ctx, ZeBatch& batch, const ZeKernel& convert,
                              const audio::Pcm16View& pcm);
  const ZeBuffer& wave() const { return wave_; }
  uint32_t samples() const { return samples_; }
  uint32_t first_frame() const { return first_frame_; }
  uint32_t uploaded_bytes() const { return uploaded_bytes_; }
  size_t retained_bytes() const { return input_.size() + wave_.size() + spare_.size(); }

private:
  ZeBuffer input_, wave_, spare_;
  uint32_t samples_ = 0, first_frame_ = 0, uploaded_bytes_ = 0, channels_ = 0;
};
} // namespace zero::asr
