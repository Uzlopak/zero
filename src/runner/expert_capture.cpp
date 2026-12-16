#include "runner/ze.hpp"

namespace zero {
// All trunk graphs for a sequence run serially. Give each layer its own slice
// of one device allocation instead of overwriting one scratch buffer. The same
// slices hold moe_group counts for prefill or moe_top IDs/weights for <=8 rows.
Status Qwen4Ze::prepare_experts() {
  const size_t bytes=expert_stride*sizeof(uint32_t);
  ZERO_ASSIGN(device,ZeBuffer::create(*context_,layers_*bytes,ZeMemory::device));
  ZERO_ASSIGN(host,ZeBuffer::create(*context_,layers_*bytes,ZeMemory::host));
  weights_->expert_device_=std::move(device);
  expert_host_=std::move(host);
  for (size_t layer=0;layer<layers_;++layer) {
    ZERO_ASSIGN(view,ZeBuffer::view(weights_->expert_device_,layer*bytes,bytes));
    weights_->expert_layers_.push_back(std::move(view));
  }
  return {};
}

// One bulk read after the graph has completed, never a per-layer wait.
Status Qwen4Ze::collect_experts(uint32_t rows,uint32_t prompt_mask,bool grouped) {
  ZERO_CHECK(context_->copy(expert_host_.mapped(),weights_->expert_device_.mapped(),expert_host_.size()));
  const std::span<const uint32_t> words(expert_host_.data<uint32_t>(),expert_host_.size()/sizeof(uint32_t));
  return grouped ? activity_->groups(words,expert_stride,rows)
                 : activity_->routes(words,expert_stride,rows,prompt_mask);
}
}
