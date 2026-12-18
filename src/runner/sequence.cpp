#include "runner/ze.hpp"
#include "core/memory.hpp"

namespace zero {
Result<std::unique_ptr<Qwen4Ze>> Qwen4Ze::new_sequence() const {
  if (options_.max_expert_cache) return failure("Qwen4: disk-backed experts require a single sequence",ErrorCode::unsupported);
  // State and prompt scratch still cost memory; weight sharing never justifies unchecked allocation.
  ZERO_ASSIGN(free,available_memory());
  const uint64_t screen=options_.draft&&options_.screen?Qwen4ZeScreen::device_bytes(c_.vocab,c_.hidden):0;
  if (free<(uint64_t(2)<<30)+screen) return failure("not enough memory for another sequence",ErrorCode::unsupported);
  auto options=options_;options.paged_state=true;
  auto child=std::unique_ptr<Qwen4Ze>(new Qwen4Ze(file_,engram_,c_,options));
  child->source_identity_=source_identity_;
  child->positions_=positions_;child->layers_=layers_;child->context_=context_;
  child->group_=group_;
  child->activity_=activity_;
  ZERO_ASSIGN(weights,Qwen4ZeWeights::sequence(weights_));child->weights_=std::move(weights);
  if(options.trace)child->residuals_.resize(layers_);
  ZERO_CHECK(child->initialize(kernel_directory_));
  ZERO_CHECK(child->state_identity());
  child->keep_checkpoints_in_host_memory();
  return child;
}
}
