#pragma once
#include "runner/growth_guard.hpp"
#include "runner/checkpoint_budget.hpp"

namespace zero {
// The sequence scheduler serializes writers. Admission may inspect an idle
// store while a busy sibling removes one of its entries.
class CheckpointPool {
 public:
  // A spill can run on a sibling while the victim slot is idle. Synchronize
  // lease changes with these readers, and charge the group ledger once.
  void bind_growth(size_t slot,GrowthGuard* claim) {
    std::lock_guard lock(mutex_);
    slots_[slot].claim=claim;
  }
  size_t protected_bytes() const {
    std::lock_guard lock(mutex_);
    for (const auto& slot:slots_) if (slot.claim) return slot.claim->protected_bytes();
    return 0;
  }
  using Entry=CheckpointBudget::Entry;
  using Spill=std::function<void(const Checkpoint&)>;
  explicit CheckpointPool(size_t limit):limit_(limit),budget_(limit) {}
  [[nodiscard]] size_t attach(CheckpointStore& store,Spill spill={});
  void detach(size_t slot);
  [[nodiscard]] bool add(size_t slot,Entry entry);
  [[nodiscard]] Entry find(size_t slot,std::span<const uint32_t> input,size_t beyond);
  [[nodiscard]] bool evict(bool optional_only=false);
  // Removes the slot's checkpoints the predicate picks, without writing them anywhere.
  void forget(size_t slot,const std::function<bool(const Checkpoint&)>& picked);
  [[nodiscard]] auto usage() const { return budget_.usage(); }
  void measure_peak() { peak_=usage().realized; budget_.measure_eviction(); }
  void rank(serve::EvictionPolicy policy,double ms_per_token) { budget_.rank(policy,ms_per_token); }
  void restored(const Checkpoint& entry,double ms) { budget_.restored(entry,ms); }
  auto eviction_stats() const { return budget_.eviction_stats(); }
  size_t peak_bytes() const { return peak_.value_or(0); }
  [[nodiscard]] auto reserve_visual(size_t bytes) { return budget_.reserve(bytes); }
  [[nodiscard]] auto guard() const { return std::unique_lock(mutex_); }

 private:
  struct Binding { CheckpointStore* store=nullptr; Spill spill; GrowthGuard* claim=nullptr; };
  void remove(size_t slot,const Checkpoint* victim,bool eviction,bool spill=true);
  size_t limit_;
  CheckpointBudget budget_;
  std::optional<size_t> peak_;
  std::vector<Binding> slots_;
  mutable std::mutex mutex_;
};
}
