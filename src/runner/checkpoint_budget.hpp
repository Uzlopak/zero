#pragma once
#include "runner/checkpoints.hpp"
#include "serve/eviction_policy.hpp"

#include <map>
#include <set>

namespace zero {

// Weak accounting for serialized slot stores. Each store owns its published entries
// and removes its strong reference in the eviction callback.
class CheckpointBudget {
 public:
  using Slot = size_t;
  using Entry = std::shared_ptr<const Checkpoint>;
  using Evict = std::function<void(Slot, const Checkpoint*)>;

  struct Usage {
    size_t realized = 0, pending = 0, reserved = 0;
  };

  class Reservation {
   public:
    Reservation(const Reservation&) = delete;
    Reservation& operator=(const Reservation&) = delete;
    Reservation(Reservation&& other) noexcept;
    Reservation& operator=(Reservation&&) = delete;
    ~Reservation();
    [[nodiscard]] Status publish(Slot slot, const Entry& entry);
    [[nodiscard]] Status materialize(std::vector<HostBytes> rows);
    void cancel();

   private:
    friend class CheckpointBudget;
    Reservation(CheckpointBudget& budget, size_t bytes, std::shared_ptr<Segment> pending = {});
    CheckpointBudget* budget_;
    size_t bytes_;
    std::shared_ptr<Segment> pending_;
  };

  class Pin {
   public:
    Pin(const Pin&) = delete;
    Pin& operator=(const Pin&) = delete;
    Pin(Pin&& other) noexcept;
    Pin& operator=(Pin&&) = delete;
    ~Pin();

   private:
    friend class CheckpointBudget;
    Pin(CheckpointBudget& budget, Entry entry);
    CheckpointBudget* budget_;
    Entry entry_;
  };

  explicit CheckpointBudget(size_t limit) : limit_(limit) {}
  CheckpointBudget(const CheckpointBudget&) = delete;
  CheckpointBudget& operator=(const CheckpointBudget&) = delete;
  // The budget must outlive its reservations and pins.
  [[nodiscard]] Result<Reservation> reserve(size_t bytes, const Evict& evict = {});
  [[nodiscard]] Result<Reservation> reserve_pending(const std::shared_ptr<Segment>& segment,
                                                    size_t bytes, const Evict& evict = {});
  [[nodiscard]] Pin pin(Entry entry);
  void touch(Slot slot, const Entry& entry);
  void rank(serve::EvictionPolicy policy,double ms_per_token) {
    policy_=policy;
    replay_ms_=ms_per_token;
  }
  void restored(const Checkpoint&,double ms);
  struct EvictionStats { size_t decisions=0,freed=0; double elapsed_ms=0; };
  void measure_eviction() { stats_.emplace(); }
  EvictionStats eviction_stats() const { return stats_.value_or(EvictionStats{}); }
  void erase(Slot slot, const Checkpoint* entry);
  void reconcile();
  [[nodiscard]] bool evict_one(const Evict& evict,bool optional_only=false);
  [[nodiscard]] Result<size_t> additional(const Checkpoint& entry) const;
  [[nodiscard]] Usage usage() const;
  [[nodiscard]] std::vector<Entry> entries(Slot slot) const;

 private:
  using Blocks = std::map<std::weak_ptr<const void>, size_t, std::owner_less<>>;
  using Pending = std::map<const Segment*, size_t>;
  struct Reference {
    Slot slot;
    const Checkpoint* address;
    std::weak_ptr<const Checkpoint> entry;
    uint64_t hits=0, last_ms=0, last_eviction=0;
    double restore_ms=0;
  };

  static Blocks blocks(std::span<const HostBytes> buffers);
  static uint64_t now_ms();
  static size_t yield_bytes(const Checkpoint&);
  static std::vector<size_t> collective(std::span<const Checkpoint* const>,const Checkpoint* kept_anchor);
  // The one anchor kept longest: the most recently kept or used. Older anchors are ordinary entries.
  [[nodiscard]] const Checkpoint* kept_anchor() const;
  [[nodiscard]] Pending pending() const;
  [[nodiscard]] size_t new_bytes(const Blocks& candidate) const;
  [[nodiscard]] bool fits(size_t requested, size_t releasing = 0) const;
  [[nodiscard]] Status make_room(size_t bytes, const Evict& evict);
  [[nodiscard]] bool protected_entry(const Checkpoint& entry) const;
  [[nodiscard]] bool evict_ranked(const Evict&,bool optional_only);
  [[nodiscard]] bool evict_lru(const Evict&,bool optional_only);
  [[nodiscard]] Status publish(Slot slot, const Entry& entry, size_t releasing);
  [[nodiscard]] Status materialize(Segment& segment, std::vector<HostBytes> rows, size_t releasing);

  size_t limit_, reserved_ = 0;
  double replay_ms_=0;
  serve::EvictionPolicy policy_=serve::EvictionPolicy::global_lru;
  uint64_t evictions_=0;
  std::optional<EvictionStats> stats_;
  std::vector<Reference> references_;  // oldest first
  Blocks blocks_;
  std::map<const Checkpoint*, size_t> pins_;
  std::set<const Segment*> copying_;
};
}
