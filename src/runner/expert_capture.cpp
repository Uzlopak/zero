#include "runner/ze.hpp"

namespace zero {
// A sequence completes one trunk pass before reusing its slices. The adjacent
// prompt graph needs a second histogram for layer zero's right half.
Status Qwen4Ze::prepare_experts() {
  const size_t bytes=expert_stride*sizeof(uint32_t);
  // A streamed planner keeps the first 256 words (expert to slot). Its
  // temporary miss lists are dead before the next layer uses that space.
  const bool streamed=options_.max_expert_cache!=0;
  const size_t slices=layers_+size_t(!streamed);
  const size_t view_bytes=streamed?ExpertCache::plan_bytes:bytes;
  ZERO_ASSIGN(device,ZeBuffer::create(*context_,(slices-1)*bytes+view_bytes,ZeMemory::device));
  ZERO_ASSIGN(host,ZeBuffer::create(*context_,slices*bytes*(streamed?3:1),ZeMemory::host));
  weights_->expert_device_=std::move(device);
  expert_host_=std::move(host);
  for (size_t layer=0;layer<slices;++layer) {
    ZERO_ASSIGN(view,ZeBuffer::view(weights_->expert_device_,layer*bytes,view_bytes));
    weights_->expert_layers_.push_back(std::move(view));
  }
  return {};
}

// One bulk read after the graph has completed, never a per-layer wait.
Status Qwen4Ze::collect_experts(uint32_t rows,uint32_t prompt_mask) {
  const size_t count=layers_*expert_stride;
  ZERO_CHECK(context_->copy(expert_host_.mapped(),weights_->expert_device_.mapped(),count*sizeof(uint32_t)));
  return activity_->routes({expert_host_.data<uint32_t>(),count},expert_stride,rows,prompt_mask);
}

Status Qwen4Ze::collect_prompt(const Qwen4ZePrefill& graph) {
  const auto* histograms=graph.layer_histograms();
  if (weights_->experts()) {
    const size_t plans=layers_*expert_stride,lists=size_t(layers_)*c_.experts*2;
    if (!histograms || lists*4>histograms->size() || (plans+lists)*4>expert_host_.size())
      return failure("undersized streamed expert histogram",ErrorCode::internal);
    auto* words=expert_host_.data<uint32_t>();
    ZERO_CHECK(context_->copy(words,weights_->expert_device_.mapped(),plans*4));
    ZERO_CHECK(context_->copy(words+plans,histograms->mapped(),lists*4));
    return activity_->streamed({words,plans},expert_stride,{words+plans,lists},graph.width);
  }
  const bool adjacent=graph.width==adjacent_width;
  const auto& source=histograms?*histograms:weights_->expert_device_;
  const size_t stride=histograms?c_.experts:expert_stride;
  const size_t count=(layers_+size_t(adjacent))*stride;
  if (count*sizeof(uint32_t)>source.size() || count*sizeof(uint32_t)>expert_host_.size())
    return failure("undersized expert histogram",ErrorCode::internal);
  ZERO_CHECK(context_->copy(expert_host_.mapped(),source.mapped(),count*sizeof(uint32_t)));
  auto* words=expert_host_.data<uint32_t>();
  if (adjacent) {
    for (size_t e=0;e<c_.experts;++e) words[e]+=words[layers_*stride+e];
  }
  return activity_->groups({words,layers_*stride},stride,graph.live());
}
}
