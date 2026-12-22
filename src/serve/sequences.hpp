#pragma once
#include "serve/scheduler.hpp"
#include "serve/growth_reservations.hpp"
#include "serve/resume_cost.hpp"
#include "serve/overview.hpp"
#include "serve/slot_state.hpp"
#include <atomic>
#include <chrono>
#include <deque>
#include <memory>
#include <optional>
#include <utility>

namespace zero::serve {
// A leased slot has one request owner; inactive slots retain their conversation for prefix reuse.
class SequenceSlots {
 public:
  SequenceSlots() = default;
  SequenceSlots(ServeModel&,std::span<const std::unique_ptr<ServeModel>>,uint32_t,
      std::function<bool(int32_t)>,PromptCache,MessageStarts,uint32_t draft_rows=0,
      ResumePolicy routing=ResumePolicy::token_match,std::optional<ResumeTiming> timing={},
      GrowthReservations::Headroom headroom={});
  class Lease {
   public:
    Lease(SequenceSlots& owner,size_t i,double wait):queue_ms(wait),owner_(&owner),index_(i) {}
    Lease(Lease&& other) noexcept:queue_ms(other.queue_ms),owner_(std::exchange(other.owner_,nullptr)),index_(other.index_) {}
    Lease(const Lease&)=delete;
    Lease& operator=(const Lease&)=delete;
    ~Lease();
    const double queue_ms;
    void progress(const Generation&, uint32_t processed);
    void clear_progress();
    void decoded(uint32_t count, bool thinking) {
      auto& slot = *owner_->slots_[index_];
      slot.decode.store({count, thinking}, std::memory_order_relaxed);
    }
    Session& session() const { return *owner_->slots_[index_]->session; }
    ServeModel& model() const { return owner_->slots_[index_]->model; }
   private:
    SequenceSlots* owner_;
    size_t index_;
  };
  [[nodiscard]] Result<Lease> acquire(std::span<const uint32_t> prompt, const std::string& id,
                              const std::function<void(size_t)>& queued,const VisionIdentity* image=nullptr,
                              std::string_view session_id={});
  [[nodiscard]] Result<std::optional<Lease>> acquire_while(std::span<const uint32_t>,const std::string&,
      const std::function<void(size_t)>&,const VisionIdentity*,const std::function<bool()>& wanted,
      std::string_view session_id={});
  // Administrative operations never wait for a busy slot.
  [[nodiscard]] std::optional<Lease> control(size_t id);
  std::vector<SlotState> states();
  std::string slots_json();
  std::vector<QueueEntry> queue_states();
  std::string queue_json();
  [[nodiscard]] Status save();
  CheckpointUse checkpoint_use() const;
  size_t reserved_growth() const { return ledger_.usage().reserved; }
  size_t size() const { return slots_.size(); }
  [[nodiscard]] auto track_prompt(bool text) {
    return SequenceScheduler::PromptScope(text && slots_.size()>1?&scheduler_:nullptr);
  }
  SequenceScheduler::JointStats joint_stats() {return scheduler_.joint_stats();}
 private:
  struct Slot {
    ScheduledModel model;
    std::unique_ptr<Session> session;
    std::shared_ptr<PrefillFlight> flight;
    std::optional<GrowthReservations::Claim> claim;
    bool busy=false;
    std::string request;
    uint32_t total=0, cached=0, processed=0;
    std::optional<Start> start;
    // A snapshot must not acquire the admission lock on every generated token.
    struct Decode { uint32_t count; bool thinking; };
    std::atomic<Decode> decode{};
    uint64_t used=0;
    Slot(ServeModel& m,SequenceScheduler& s,std::optional<ResumeTiming> timing):model(m,s,timing) {}
  };
  SequenceScheduler scheduler_;
  ResumePolicy routing_=ResumePolicy::token_match;
  std::optional<ResumeTiming> timing_;
  std::vector<ResumeCandidate> candidates_;  // Scratch shared by admissions under mutex_.
  size_t growth_window_=0;
  GrowthReservations ledger_{GrowthReservations::Headroom{}};
  std::vector<std::unique_ptr<Slot>> slots_;
  std::mutex mutex_;
  std::condition_variable ready_;
  uint64_t uses_=0;
  using Clock=std::chrono::steady_clock;
  // Stack-owned by acquire_while. A queued span cannot survive admission or cancellation.
  struct Waiting {
    const std::string& id;
    Clock::time_point since;
    std::span<const uint32_t> tokens;
    std::shared_ptr<PrefillFlight> producer;
    Clock::time_point deadline{};
  };
  std::deque<Waiting*> waiting_;
  size_t wait_limit_ms_=0;
  void join_prefill(Waiting& request);
  [[nodiscard]] Result<bool> wait_for_slot(Waiting&,std::unique_lock<std::mutex>&,const std::function<void(size_t)>&,
                     const std::function<bool()>&,const std::function<Result<bool>()>&);
};
}
