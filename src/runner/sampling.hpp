#pragma once
#include "ze/batch.hpp"

namespace zero {
struct Qwen4SampleBuffers {
  const ZeBuffer &logits,&state,&partial,&params,&token;
};
// Full top-p uses six radix rounds; unrestricted sampling needs only mass, choose and pick after init.
[[nodiscard]] Status qwen4_record_sample(ZeBatch&,const ZeKernel&,const Qwen4SampleBuffers&,uint32_t vocab,
                                         bool nucleus,const ZeKernel* mass=nullptr,const ZeKernel* pick=nullptr,
                                         uint32_t rows=1);
}
