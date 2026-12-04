#pragma once
#include "non_moe_gpu.hpp"
namespace zero {
struct Q2HeadGpuView {
  const Buffer& payload;
  const Buffer& scales;
  uint32_t k,n;
};
// The producer supplies finite inputs and immutable scales from make_q2_head_proxy.
[[nodiscard]] Status record_q2_head_scores(KernelBatch&,Q2HeadGpuView,const Buffer& input,
    const Buffer& cap,const Buffer& output,uint32_t visible);
}
