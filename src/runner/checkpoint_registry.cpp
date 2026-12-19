#include "runner/prefix_index.hpp"
#include <algorithm>

namespace zero {
void CheckpointRegistry::index_layout(uint64_t identity) {
  const std::lock_guard lock(mutex_);
  index_=std::make_shared<CheckpointPrefixIndex>();
  indexed_layout_=identity;
  for (const auto& item:entries_) if (item.identity==identity) {
    auto entry=item.checkpoint.lock();
    if (entry && !index_->add(entry)) {
      index_.reset();
      break;
    }
  }
}

void CheckpointRegistry::remember(uint64_t identity,const Entry& entry) {
  if (!entry || !entry->materialized()) return;
  const std::lock_guard lock(mutex_);
  const auto expired=std::erase_if(entries_,[](const auto& item) { return item.checkpoint.expired(); });
  if (expired && index_) index_->prune();
  const auto token=entry->tokens.front();
  for (const auto& [model,first,weak]:entries_)
    if (model==identity && first==token && weak.lock()==entry) return;
  entries_.push_back({identity,token,entry});
  if (index_ && identity==indexed_layout_ && !index_->add(entry)) index_.reset();
}

CheckpointRegistry::Entry CheckpointRegistry::find(uint64_t identity,std::span<const uint32_t> input,size_t beyond) const {
  return lookup(identity,input,beyond,nullptr);
}

size_t CheckpointRegistry::probe(uint64_t identity,SharedCheckpointProbe& view) const {
  if (view.group_!=this || view.identity_!=identity) {
    const auto best=lookup(identity,view.input_,0,&view);
    view.group_=this;
    view.identity_=identity;
    view.boundary_=best?best->tokens.size():0;
  }
  return view.boundary_;
}

CheckpointRegistry::Entry CheckpointRegistry::lookup(uint64_t identity,std::span<const uint32_t> input,
                                                     size_t beyond,SharedCheckpointProbe* view) const {
  if (input.empty()) return {};
  const std::lock_guard lock(mutex_);
  if (!view && index_ && indexed_layout_==identity) {
    auto match=index_->find(input);
    return match && match->tokens.size()>beyond?match:Entry{};
  }
  Entry best;
  for (const auto& [model,first,weak]:entries_) {
    if (model!=identity || first!=input.front()) continue;
    if (view && view->readers_.empty()) view->readers_.reserve(entries_.size());
    auto entry=weak.lock();
    // Concurrent eviction can leave this reader as the last owner of a
    // Level Zero host allocation, even for an unrelated prefix.
    if (entry && view) view->readers_.push_back(entry);
    if (!entry || entry->tokens.size()<=beyond || entry->tokens.size()>=input.size()) continue;
    if (!std::ranges::equal(entry->tokens,input.first(entry->tokens.size()))) continue;
    beyond=entry->tokens.size();
    best=std::move(entry);
  }
  return best;
}
}
