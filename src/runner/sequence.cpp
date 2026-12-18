#include "runner/ze.hpp"
#include "core/memory.hpp"

namespace zero {
Result<std::unique_ptr<Qwen4Ze>> Qwen4Ze::new_sequence() const {
  // State and prompt scratch still cost memory; weight sharing never justifies unchecked allocation.
  ZERO_ASSIGN(free,available_memory());
  const uint64_t screen=options_.draft&&options_.screen?Qwen4ZeScreen::device_bytes(c_.vocab,c_.hidden):0;
  const auto required=(uint64_t(2)<<30)+screen;
  if (free<required) return failure("not enough memory for another sequence: short by "+
      std::to_string(required-free)+" bytes",ErrorCode::unsupported);
  auto options=options_;options.paged_state=true;
  auto child=std::unique_ptr<Qwen4Ze>(new Qwen4Ze(file_,engram_,c_,options));
  child->source_identity_=source_identity_;
  child->positions_=positions_;child->layers_=layers_;child->context_=context_;
  child->group_=group_;
  child->expert_file_=expert_file_;
  child->activity_=activity_;
  ZERO_ASSIGN(weights,Qwen4ZeWeights::sequence(weights_));child->weights_=std::move(weights);
  if(options.trace)child->residuals_.resize(layers_);
  ZERO_CHECK(child->initialize(kernel_directory_));
  ZERO_ASSIGN(identity,child->state_identity());
  // A sibling may be attached after a solo run left lazy checkpoints.
  if (registry_.use_count()==1) {
    for (const auto& entry:checkpoints_.entries()) {
      ZERO_CHECK(materialize(*entry));
      registry_->remember(identity,entry);
    }
  }
  child->registry_=registry_;
  child->keep_checkpoints_in_host_memory();
  return child;
}
}
