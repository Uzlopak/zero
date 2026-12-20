#pragma once
#include "qwen-asr/features.hpp"

namespace zero::asr {
struct StreamFeatureInputs {
  const ZeBuffer &wave, &hann, &filters, &twiddles, &ranges, &taps;
};

class StreamFeatures {
public:
  // Completes the caller's PCM batch, then normalizes using the current
  // recording-wide peak. Only raw log-mel values survive a change of peak.
  [[nodiscard]] Status update(ZeContext& ctx, ZeBatch& batch, const FeatureKernels& k,
                              const StreamFeatureInputs& in, uint32_t samples, uint32_t first_frame);
  const ZeBuffer& mel() const { return mel_; }
  const ZeBuffer& maximum() const { return maximum_; }
  uint32_t computed_frames() const { return computed_frames_; }
  size_t retained_bytes() const;

private:
  ZeBuffer power_, flags_, tail_, raw_, mel_, maximum_;
  uint32_t frames_ = 0, computed_frames_ = 0;
};
} // namespace zero::asr
