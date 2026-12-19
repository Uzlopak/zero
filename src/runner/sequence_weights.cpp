#include "runner/weights.hpp"

namespace zero {
Result<std::unique_ptr<Qwen4ZeWeights>> Qwen4ZeWeights::sequence(std::shared_ptr<const Qwen4ZeWeights> parent) {
  if (!parent) return failure("sequence needs a weight owner");
  ZERO_ASSIGN(out,create(parent->context_,parent->file_,parent->staging_));
  for (const auto& [name,buffer]:parent->named_)
    if (buffer->weights()) out->named_.emplace(name,buffer);
  out->page_state(parent->positions_,parent->blocks_,parent->pool_);
  out->inherited_=std::move(parent);
  return out;
}
size_t Qwen4ZeWeights::device_bytes() const noexcept {
  size_t bytes=total_+(experts_?experts_->device_bytes():0);
  for (const auto& item:paged_) bytes+=item.memory->committed();
  return bytes;
}
}
