// Drafting: the GPU proposes, checks, decides and commits in one submission;
// the host reads the resulting tokens.
#include "qwen35_gpu.hpp"
#include "qwen35_step.hpp"

#include <algorithm>

namespace zero {
Result<std::span<const float>> Qwen35Gpu::probe_draft(uint32_t token) {
  if (failed_ || !options_.draft || token>=c_.vocab || position_>=positions_)
    return failure("Qwen3.5: draft probe unavailable");
  uint32_t* ids=probe_.ids->data<uint32_t>();
  ids[1]=1; ids[4]=token;
  *probe_.step->data<Qwen35Step>()={position_,1,c_.epsilon,c_.rope_base};
  ZERO_CHECK(submit(probe_,1,position_));
  return std::span<const float>{probe_.logits->data<float>(),c_.vocab};
}

Result<std::vector<uint32_t>> Qwen35Gpu::speculate(uint32_t pending) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the runner");
  if (!options_.draft) return failure("Qwen3.5: drafting is disabled");
  if (!position_) return failure("Qwen3.5: speculate follows a prefill");
  if (pending>=c_.vocab || position_>=positions_) return failure("Qwen3.5: token or position out of range");
  // Near the context end there is no room to check drafts: take one plain step.
  if (positions_-position_-1<options_.draft) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  const uint32_t start=position_, limit=options_.draft;
  uint32_t* ids=verify_.ids->data<uint32_t>();
  ids[1]=limit+1; ids[4]=pending;
  *verify_.step->data<Qwen35Step>()={start,limit+1,c_.epsilon,c_.rope_base};
  for (uint32_t i=0;i<limit;++i) *chain_[i].step->data<Qwen35Step>()={start+i,1,c_.epsilon,c_.rope_base};
  const bool greedy=temperature_==0;
  for (uint32_t row=0;row<=limit;++row) {
    const double uniform=double(rng_()>>11)*0x1.0p-53;
    ZERO_ASSIGN(draw,sample_params(greedy?1.0:temperature_,greedy?kGreedyTopP:top_p_,uniform));
    check_draws_->data<SampleParams>()[row]=draw;
  }
  selection_=nullptr;
  ZERO_CHECK(submit(verify_,limit+1,start));
  // The accepted drafts, then the check's own token after the last of them.
  const uint32_t count=commit_step_->data<Qwen35Step>()->tokens;
  const int32_t* checked=checked_->data<int32_t>();
  const bool valid=count && count<=limit+1 &&
      std::all_of(checked,checked+count,[&](int32_t id) { return id>=0 && uint32_t(id)<c_.vocab; });
  if (!valid) {
    failed_=true;
    return failure("Qwen3.5: invalid logits while drafting",ErrorCode::validation);
  }
  position_=start+count;
  // Stopping early, the GPU rewrites the checked row count.
  drafted_+=verify_.step->data<Qwen35Step>()->tokens-1; accepted_+=count-1;
  return std::vector<uint32_t>(checked,checked+count);
}
}
