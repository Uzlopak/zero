#pragma once
#include "serve/scheduler.hpp"
#include <memory>
#include <utility>

namespace zero::serve {
// A leased slot has one request owner; inactive slots retain their conversation for prefix reuse.
class SequenceSlots {
 public:
  SequenceSlots(ServeModel&,std::span<const std::unique_ptr<ServeModel>>,uint32_t,
      std::function<bool(int32_t)>,PromptCache,MessageStarts,uint32_t draft_rows=0);
  class Lease {
   public:
    Lease(SequenceSlots& owner,size_t i):owner_(&owner),index_(i) {}
    Lease(Lease&& other) noexcept:owner_(std::exchange(other.owner_,nullptr)),index_(other.index_) {}
    Lease(const Lease&)=delete;
    Lease& operator=(const Lease&)=delete;
    ~Lease();
    Session& session() const { return *owner_->slots_[index_]->session; }
    ServeModel& model() const { return owner_->slots_[index_]->model; }
   private:
    SequenceSlots* owner_;
    size_t index_;
  };
  [[nodiscard]] Lease acquire(std::span<const uint32_t> prompt);
  [[nodiscard]] Status save();
  CheckpointUse checkpoint_use() const;
  size_t size() const { return slots_.size(); }
  SequenceScheduler::JointStats joint_stats() {return scheduler_.joint_stats();}
 private:
  struct Slot {
    ScheduledModel model;
    std::unique_ptr<Session> session;
    bool busy=false;
    uint64_t used=0;
    Slot(ServeModel& m,SequenceScheduler& s):model(m,s) {}
  };
  SequenceScheduler scheduler_;
  std::vector<std::unique_ptr<Slot>> slots_;
  std::mutex mutex_;
  std::condition_variable ready_;
  uint64_t uses_=0;
  uint64_t next_=0,serving_=0;
};
}
