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
Status Qwen4ZeWeights::commit_state(size_t positions) {
  if (!positions_) return {};
  if (positions>positions_) return failure("sequence backing exceeds context");
  for (auto& item:paged_) {
    const size_t start=item.attention && prefix_?prefix_->boundary():0;
    if (positions<start) return failure("cannot append inside a shared KV prefix");
    const auto range=qwen4_state_range(item.rows,0,positions-start,item.memory->buffer().size());
    ZERO_CHECK(item.memory->commit(range.bytes));
  }
  return {};
}
size_t Qwen4ZeWeights::device_bytes() const noexcept {
  size_t bytes=total_+(experts_?experts_->device_bytes():0);
  for (const auto& item:paged_) bytes+=item.memory->committed();
  return bytes;
}
}
