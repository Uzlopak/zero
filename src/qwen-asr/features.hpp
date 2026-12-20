#pragma once
#include "ze/batch.hpp"

namespace zero::asr {
struct FeatureKernels { const ZeKernel &power, &validate, &mel, &maximum, &scale; };
struct FeatureBuffers {
  const ZeBuffer &wave, &hann, &filters, &twiddles, &power, &mel, &maximum, &ranges, &taps, &flags;
};
// Cosine/sine table [400][201][2], generated once when constructing the engine.
[[nodiscard]] std::vector<float> feature_twiddles();
// Single 16 kHz FP32 recording. Power is [frames][201] and mel is [128][frames].
// All buffers and kernels must outlive the recorded batch and all of its replays.
[[nodiscard]] Status record_features(ZeBatch&, const FeatureKernels&, const FeatureBuffers&, uint32_t samples);
}
