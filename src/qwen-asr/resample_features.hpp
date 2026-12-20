#pragma once
#include "qwen-asr/features.hpp"
namespace zero::asr {
struct ResampleFeatureShape { uint32_t samples,blocks,advance,preload; };
[[nodiscard]] Result<ResampleFeatureShape> resample_feature_shape(uint32_t rate,uint32_t frames);
// Conservative measured long-input guard for the optional local-memory FFT.
[[nodiscard]] bool use_resample_radf4_three(uint32_t rate,uint32_t frames);
struct ResampleFeatureKernels {
  const ZeKernel &frame_radf4,&forward_radf4,&forward_radf2,&finalize,&multiply,&preprocess,
                 &inverse_radf2,&inverse_radf4,&gather_or_poly,&maximum,&normalize;
  const ZeKernel* forward_three=nullptr; // optional local-memory FFT
};
struct ResampleFeatureBuffers {
  const ZeBuffer &input,&a,&b,&twiddle,&finalization,&filter,&poly,&peak;
};
// All resources outlive the recorded batch. The resampler writes directly into
// feature.wave; the features follow in the same ordered batch without readback.
[[nodiscard]] Status record_resample_features(ZeBatch&,const ResampleFeatureKernels&,
                                               const ResampleFeatureBuffers&,const FeatureKernels&,
                                               const FeatureBuffers&,uint32_t rate,uint32_t frames,uint32_t channels);
// Existing 16 kHz conversion and features, with no resampler dependency.
[[nodiscard]] Status record_pcm_features(ZeBatch&,const ZeKernel&,const ZeBuffer& input,
                                         const FeatureKernels&,const FeatureBuffers&,uint32_t frames,uint32_t channels);
}
