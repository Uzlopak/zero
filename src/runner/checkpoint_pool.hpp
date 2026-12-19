#pragma once
#include "runner/checkpoint_budget.hpp"

namespace zero {
// The sequence scheduler serializes writers. Admission may inspect an idle
// store while a busy sibling removes one of its entries.
class CheckpointPool {
 public:
  using Entry=CheckpointBudget::Entry;
  using Spill=std::function<void(const Checkpoint&)>;
  explicit CheckpointPool(size_t limit):limit_(limit),budget_(limit) {}
  [[nodiscard]] size_t attach(CheckpointStore& store,Spill spill={});
  void detach(size_t slot);
  [[nodiscard]] bool add(size_t slot,Entry entry);
  [[nodiscard]] Entry find(size_t slot,std::span<const uint32_t> input,size_t beyond);
  [[nodiscard]] bool evict();
  [[nodiscard]] auto usage() const { return budget_.usage(); }
  [[nodiscard]] auto reserve_visual(size_t bytes) { return budget_.reserve(bytes); }
  [[nodiscard]] auto guard() const { return std::unique_lock(mutex_); }

 private:
  struct Binding { CheckpointStore* store=nullptr; Spill spill; };
  void remove(size_t slot,const Checkpoint* victim,bool eviction,bool spill=true);
  size_t limit_;
  CheckpointBudget budget_;
  std::vector<Binding> slots_;
  mutable std::mutex mutex_;
};
}
