#pragma once
#include "non_moe_gpu.hpp"

namespace zero {
[[nodiscard]] Status mtp_direct_input(KernelBatch&,const Buffer& hidden_bias,
    const Buffer& correction,const Buffer& out,uint32_t step,uint32_t width);
[[nodiscard]] Status mtp_direct_pick(KernelBatch&,const Buffer& partials,const Buffer& drafts,
    uint32_t step,uint32_t partial_count);
// Returned scratch must outlive the recorded batch.
[[nodiscard]] Result<Buffer> mtp_head_confidence(VkDeviceContext&,KernelBatch&,const Buffer& logits,
    const Buffer& drafts,const Buffer& confidence,uint32_t step,uint32_t visible);
}
