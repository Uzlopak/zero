#include "runner/checkpoint_pool.hpp"
#include <algorithm>

namespace zero {
size_t CheckpointPool::attach(CheckpointStore& store,Spill spill) {
  size_t slot=0;
  while (slot<slots_.size() && slots_[slot].store) ++slot;
  if (slot==slots_.size()) slots_.emplace_back();
  slots_[slot]={&store,std::move(spill)};
  auto existing=std::exchange(store.entries_,{});
  for (auto& entry:existing) (void)add(slot,std::move(entry));
  return slot;
}

void CheckpointPool::detach(size_t slot) {
  if (slot>=slots_.size() || !slots_[slot].store) return;
  auto& entries=slots_[slot].store->entries_;
  for (const auto& entry:entries) budget_.erase(slot,entry.get());
  entries.clear();
  slots_[slot]={};
  budget_.reconcile();
}

void CheckpointPool::remove(size_t slot,const Checkpoint* victim,bool eviction,bool spill) {
  auto& binding=slots_[slot];
  auto& store=*binding.store;
  Entry old;
  {
    auto lock=guard();
    auto it=std::ranges::find(store.entries_,victim,&Entry::get);
    if (it==store.entries_.end()) return;
    old=std::move(*it);
    store.entries_.erase(it);
  }
  budget_.erase(slot,victim);
  if (eviction && store.metrics_) ++store.metrics_->ram_evictions;
  // A spill can allocate or wait for I/O. Release the admission lock first.
  if (spill && binding.spill) binding.spill(*old);
}

void CheckpointPool::forget(size_t slot,const std::function<bool(const Checkpoint&)>& picked) {
  if (slot>=slots_.size() || !slots_[slot].store) return;
  std::vector<const Checkpoint*> victims;
  for (const auto& entry:slots_[slot].store->entries_)
    if (picked(*entry)) victims.push_back(entry.get());
  for (const auto* victim:victims) remove(slot,victim,false,false);
  budget_.reconcile();
}

bool CheckpointPool::evict(bool optional_only) {
  return budget_.evict_one([this,optional_only](size_t slot,const Checkpoint* victim){
    remove(slot,victim,true,!optional_only);
  },optional_only);
}

bool CheckpointPool::add(size_t slot,Entry entry) {
  if (slot>=slots_.size() || !slots_[slot].store || !entry || !entry->materialized()) return false;
  auto& store=*slots_[slot].store;
  if (!store.limits_.count || !limit_) return false;
  const auto extra=budget_.additional(*entry);
  if (!extra) return false;
  auto& entries=store.entries_;
  if (entry->retention.optional && !store.accepts_tail(entry->tokens)) return false;
  for (const auto* old:store.redundant(*entry)) remove(slot,old,false,false);
  for (size_t i=0;i<entries.size();) {
    const auto& old=*entries[i];
    if (old.tokens==entry->tokens) remove(slot,&old,false,false);
    else if (old.end && entry->end && old.tokens.size()<entry->tokens.size() &&
             std::ranges::equal(old.tokens,std::span(entry->tokens).first(old.tokens.size())))
      remove(slot,&old,false);
    else ++i;
  }
  while (entries.size()>=store.limits_.count) remove(slot,store.victim(),true);
  auto reservation=entry->retention.optional?budget_.reserve(*extra):budget_.reserve(*extra,[this](size_t owner,const Checkpoint* victim){remove(owner,victim,true);});
  if (!reservation || !reservation->publish(slot,entry)) return false;
  if (peak_) *peak_=std::max(*peak_,budget_.usage().realized);
  auto lock=guard();
  entries.push_back(std::move(entry));
  return true;
}

CheckpointPool::Entry CheckpointPool::find(size_t slot,std::span<const uint32_t> input,size_t beyond) {
  if (slot>=slots_.size() || !slots_[slot].store) return {};
  auto& store=*slots_[slot].store;
  auto lock=guard();
  size_t touched=0;
  auto found=store.find(input,beyond,&touched);
  for (const auto& entry:std::span(store.entries_).last(touched)) budget_.touch(slot,entry);
  return found;
}
}
