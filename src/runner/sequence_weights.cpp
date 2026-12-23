#include "runner/weights.hpp"
#include "speculation/gdn_pending.hpp"
#include "runner/prefill_scratch.hpp"

namespace zero {
Result<const ZeBuffer*> Qwen4ZeWeights::prefill_buffer(const std::string& name,size_t bytes) {
  if (!paged_state() || experts() || !shared_prefill_owner(name)) return zeros(bytes);
  // inherited_ pins the original arena even if the lender's runner is destroyed.
  if (inherited_) {
    const auto& owners=inherited_->prefill_owners_;
    const auto it=owners.find(name);
    if (it!=owners.end() && it->second->size()>=bytes) {
      prefill_owners_[name]=it->second;
      return it->second;
    }
  }
  ZERO_ASSIGN(buffer,zeros(bytes));
  prefill_owners_[name]=buffer;
  return buffer;
}

Result<std::unique_ptr<Qwen4ZeWeights>> Qwen4ZeWeights::sequence(std::shared_ptr<const Qwen4ZeWeights> parent) {
  if (!parent) return failure("sequence needs a weight owner");
  ZERO_ASSIGN(out,create(parent->context_,parent->file_,parent->staging_));
  for (const auto& [name,buffer]:parent->named_)
    if (buffer->weights()) out->named_.emplace(name,buffer);
  out->page_state(parent->positions_,parent->blocks_,parent->pool_);
  out->inherited_=std::move(parent);
  return out;
}
Result<GdnPending*> Qwen4ZeWeights::pending_gdn(const std::string& directory,const Qwen4Config& config) {
  if (!pending_gdn_) {
    ZERO_ASSIGN(made,GdnPending::create(context_,directory,*this,config));
    pending_gdn_=std::move(made);
  }
  return pending_gdn_.get();
}
bool Qwen4ZeWeights::gdn_owed() const { return pending_gdn_ && pending_gdn_->owed(); }
size_t Qwen4ZeWeights::device_bytes() const noexcept {
  size_t bytes=total_+(experts_?experts_->device_bytes():0);
  for (const auto& item:paged_) bytes+=item.memory->committed();
  return bytes;
}
}
