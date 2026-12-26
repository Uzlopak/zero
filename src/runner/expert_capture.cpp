#include "runner/ze.hpp"
#include <cstring>

namespace zero {
// A sequence completes one trunk pass before reusing its slices. The adjacent
// prompt graph needs a second histogram for layer zero's right half.
Status Qwen4Ze::prepare_experts() {
  const size_t bytes=expert_stride*sizeof(uint32_t);
  // A streamed planner keeps the first 256 words (expert to slot). Its
  // temporary miss lists are dead before the next layer uses that space.
  const bool streamed=options_.max_expert_cache!=0;
  const size_t slices=layers_+1;
  const size_t view_bytes=streamed?ExpertCache::plan_bytes:bytes;
  // A streamed planner's miss lists spill over the next layers' slices, so the second histogram, which lives
  // through the whole trunk, goes past the last layer's spill.
  const size_t second=layers_-1+(view_bytes+bytes-1)/bytes;
  ZERO_ASSIGN(device,ZeBuffer::create(*context_,second*bytes+view_bytes,ZeMemory::device));
  ZERO_ASSIGN(host,ZeBuffer::create(*context_,slices*bytes*(streamed?5:1),ZeMemory::host));
  weights_->expert_device_=std::move(device);
  expert_host_=std::move(host);
  for (size_t layer=0;layer<slices;++layer) {
    ZERO_ASSIGN(view,ZeBuffer::view(weights_->expert_device_,(layer<layers_?layer:second)*bytes,view_bytes));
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
    // A paired prompt planned layer zero once per chunk. The second chunk's is one more slice.
    const size_t slices=layers_+size_t(graph.width==adjacent_width);
    // The graph holds four arrays of counts a layer and the readback takes the first two, the others repeating them.
    const size_t plans=slices*expert_stride,lists=slices*c_.experts*2,held=lists*2;
    if (!histograms || held*4>histograms->size() || (plans+held)*4>expert_host_.size())
      return failure("undersized streamed expert histogram",ErrorCode::internal);
    auto* words=expert_host_.data<uint32_t>();
    ZERO_CHECK(context_->copy(words,weights_->expert_device_.mapped(),layers_*expert_stride*4));
    if (slices>layers_)
      ZERO_CHECK(context_->copy(words+layers_*expert_stride,weights_->expert_layers_[layers_].mapped(),expert_stride*4));
    ZERO_CHECK(context_->copy(words+plans,histograms->mapped(),held*4));
    for (size_t s=1;s<slices;++s)
      std::memmove(words+plans+s*c_.experts*2,words+plans+s*c_.experts*4,c_.experts*2*sizeof(uint32_t));
    return activity_->streamed({words,plans},expert_stride,{words+plans,lists},graph.width,
                               weights_->experts()->pooled());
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
