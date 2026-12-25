// The MTP block's caches after a verify pass: block position P + i takes accepted draft i + 1 with the trunk's residual after
// P + i, which replaces what the draft chain wrote there. The residual after the last accepted token stays for the next step.
#include "runner/shared.hpp"

#include <bit>
#include <cstring>

namespace zero {
Status Qwen4Ze::follow_accepted(std::span<const uint32_t> accepted, const Qwen4ZeVerify& verify, uint32_t first) {
  const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
  const uint32_t count=uint32_t(accepted.size());
  if (count>=Qwen4ZeVerify::max_width || !verify.residual(first+count)) return failure("Qwen4: too many accepted drafts to follow");
  if (count<2 || !draft_cache_) {
    for (uint32_t i=0;i<count;++i) {
      ZERO_CHECK(context_->copy(s_->residual->mapped(),verify.residual(first+i),bytes));
      ZERO_CHECK(run_block(*draft_block_,accepted[i]));
    }
    return context_->copy(s_->residual->mapped(),verify.residual(first+count),bytes);
  }
  if (!follow_) {
    Follow made;
    ZERO_ASSIGN(ids,ZeBuffer::create(*context_,Qwen4ZeVerify::max_width*4)); made.ids=std::move(ids);
    ZERO_ASSIGN(step,ZeBuffer::create(*context_,16)); made.step=std::move(step);
    ZERO_ASSIGN(residuals,ZeBuffer::create(*context_,Qwen4ZeVerify::max_width*bytes,ZeMemory::device)); made.residuals=std::move(residuals);
    follow_.emplace(std::move(made));
  }
  auto& batch=follow_->batches[count];
  if (!batch) {
    ZERO_ASSIGN(made,ZeBatch::create(*context_,80));
    made.set_section("mtp follow cache");
    ZERO_CHECK(draft_cache_->record(made,follow_->ids,follow_->step,follow_->residuals,count));
    ZERO_CHECK(made.prepare());
    batch.emplace(std::move(made));
  }
  ZERO_CHECK(weights_->prepare_write(draft_position_,std::min<size_t>(positions_,size_t(draft_position_)+count)));
  std::memcpy(follow_->ids.mapped(),accepted.data(),accepted.size_bytes());
  const uint32_t step[4]{draft_position_,count,std::bit_cast<uint32_t>(c_.epsilon),std::bit_cast<uint32_t>(c_.rope_base)};
  std::memcpy(follow_->step.mapped(),step,sizeof step);
  ZERO_CHECK(context_->copy(follow_->residuals.mapped(),verify.residual(first),count*bytes));
  ZERO_CHECK(batch->run(profiling_));
  ZERO_CHECK(collect(*batch,"draft "));
  draft_position_+=count;
  return context_->copy(s_->residual->mapped(),verify.residual(first+count),bytes);
}
}
