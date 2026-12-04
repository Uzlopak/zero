#pragma once
#include "model_weights.hpp"
#include "non_moe_gpu.hpp"
namespace zero {
// Sorted (token ID, float score bits) pairs. Owners returned here must outlive
// the batch; selected has 64 pairs, with UINT32_MAX for unavailable candidates.
[[nodiscard]] Result<std::vector<Buffer>> record_q2_head_shortlist(VkDeviceContext&,
    KernelBatch&,const Buffer& coarse,uint32_t visible,const Buffer& selected);
[[nodiscard]] Status record_q8_head_rescore(KernelBatch&,ModelMatrix,const Buffer& input,
    const Buffer& selected,const Buffer& cap,const Buffer& logits,const Buffer& partials,
    uint32_t visible);
}
