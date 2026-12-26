#pragma once
#include "model/config.hpp"
#include "core/experts.hpp"
#include "runner/kernel.hpp"
#include "runner/expert_reader.hpp"
#include "ze/batch.hpp"
#include "ze/paged.hpp"
#include "core/memory.hpp"
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <mutex>
#include <pthread.h>

namespace zero {
struct ExpertPlanes { const ZeBuffer *gate,*up,*down; };

struct ExpertCachePolicy {
  using Clock=std::chrono::steady_clock;
  uint32_t eviction_idle_seconds=default_eviction_idle_seconds;
  uint32_t memory_reserve_mib=default_expert_cache_memory_reserve_mib;
  // At the idle timeout keep this many slots of each layer, the best-scored experts, until the cache has
  // been idle for core_idle_seconds. 0 releases everything at the idle timeout.
  uint32_t idle_core_slots=0;
  uint32_t core_idle_seconds=default_expert_cache_core_idle_seconds;
  // From this many slots per layer on, the even layers share one pool of slots and the odd layers another, so
  // that a layer that needs more experts than the others gets them.
  uint32_t pool_min_slots=default_expert_pool_min_slots;
  std::function<Clock::time_point()> now=Clock::now;
  std::function<Result<uint64_t>()> available=available_memory;
  // Called after each step of an idle drop, a copied expert or a released mapping, under the cache's lock. For tests.
  std::function<void()> dropping;
  // When set, the experts held are listed in this file while the cache rests and when it ends, and a new cache
  // loads them again.
  std::string resident_path;
};

// All serialized sibling graphs reuse the mailbox, route remap and overflow
// scratch. Only the staged reader allocates a host copy of a full layer.
class ExpertCache final : private ZeBatchResource {
 public:
  ~ExpertCache();
  static constexpr size_t plan_bytes=769*sizeof(uint32_t);
  // A one-row plan writes three slot lists, each this many words: every route, the cached ones and the ones
  // being loaded (expert_plan). A route a list does not hold is ~0 there, and the expert kernels skip it.
  static constexpr uint32_t route_words=16;
  using Place=std::function<Status(uint32_t,std::span<const uint32_t>,std::span<ExpertTarget>)>;
  using Fill=std::function<Status(uint32_t,std::span<const uint32_t>,std::span<uint8_t>)>;
  [[nodiscard]] static Result<uint64_t> startup_bytes(const Qwen4Config&,uint32_t layers,uint32_t capacity,bool direct=false);
  [[nodiscard]] static Result<std::unique_ptr<ExpertCache>> create(ZeContext&,const std::string& directory,
      const Qwen4Config&,uint32_t layers,uint32_t capacity,Fill,ExpertCachePolicy policy={},Place place={});
  bool direct() const { return bool(place_); }
  // With rows=0 each expert has a priority (normally its count), zero if idle.
  // Otherwise input contains rows of [ids, weights].
  // `during` records work that runs while missing experts are loaded, on the cached() routes among it, and
  // `after` the work that runs once they are, on the missed() routes; `after` is skipped without a miss.
  // The driver writes the register mode into a command list only where it changes between recorded dispatches. So
  // `after` must end in the mode of the dispatch before the jump (expert_fill, 128 registers), or the dispatches
  // behind it run in the wrong mode and compute garbage.
  [[nodiscard]] Status record(ZeBatch&,uint32_t layer,const ZeBuffer& input,uint32_t rows,
                              const ZeBuffer* saved_plan=nullptr,std::function<Status()> during={},
                              std::function<Status()> after={});
  // After tiling, put cached lists in the second half of starts, order and counts, in slot order, or with pooled
  // slots at their experts' numbers (expert_lists). Leave only overflow in the first half, in logical order. counts
  // has two more arrays of a word an expert: the cached lengths again, for the experts whose weights are in place
  // and for those being loaded.
  [[nodiscard]] Status split(ZeBatch&,const ZeBuffer& counts,const ZeBuffer& starts,
                             const ZeBuffer& order,uint32_t rows,const ZeBuffer* saved_plan=nullptr);
  ExpertPlanes planes(uint32_t layer,bool scalar) const;
  // Whether the layers share pools of slots.
  bool pooled() const { return pooled_; }
  // The lists of cached experts to dispatch after split().
  uint32_t list_bound() const { return pooled_?n_:capacity_; }
  // The slots in a layer's planes: its own, or its pool's.
  uint32_t plane_slots(uint32_t layer=0) const { return slots_in(store(layer),capacity_); }
  // The expert in each slot of a layer's planes, as layer*experts+expert, -1 for none. Read from the device.
  [[nodiscard]] Result<std::vector<int64_t>> owners(uint32_t layer);
  // Loads the experts the list at policy.resident_path names, best score first, as far as slots and memory
  // allow. Call before the first batch, once everything else the process keeps has been allocated.
  [[nodiscard]] Status restore();
  const ZeBuffer& slots() const { return slots_; }
  ZeArg cached() const { return ZeArg(slots_,route_words*sizeof(uint32_t)); }
  ZeArg missed() const { return ZeArg(slots_,2*route_words*sizeof(uint32_t)); }
  uint32_t capacity() const { return capacity_; }
  ExpertReads reads() const { return {requests_,loads_->cache_loads.load(std::memory_order_relaxed)}; }
  std::shared_ptr<const ExpertLoadMetrics> load_metrics() const { return loads_; }
  size_t committed_bytes() const;
  size_t device_bytes() const;
  // Whether a batch waits for the cache. An idle drop stops at its next step then.
  bool request_waiting() const { return waiting_.load(); }
 private:
  ExpertCache(ZeContext& ctx,Qwen4ZeKernel lookup,Qwen4ZeKernel copy,Qwen4ZeKernel lists)
      : lookup_(std::move(lookup)),copy_(std::move(copy)),lists_(std::move(lists)),ctx_(ctx) {}
  // The slots of one layer, or of the layers that share a pool.
  struct Store {
    std::array<std::unique_ptr<ZePagedMemory>,3> backing;
    // state: the owner of each slot, then each member's scores, 256 words a member for both.
    ZeBuffer gate,up,down,state;
    // members share the slots; loaded counts up to the highest slot filled. From slot `valid` on, the device's
    // owners are stale and the next acquire() clears them.
    uint32_t members=1,loaded=0,valid=0;
    size_t committed() const;
  };
  // Layer i is member i / stores of store i % stores.
  const Store& store(uint32_t layer) const { return stores_[layer%stores_.size()]; }
  Store& store(uint32_t layer) { return stores_[layer%stores_.size()]; }
  static uint32_t slots_in(const Store& s,uint32_t per_layer) { return s.members*per_layer; }
  uint32_t requested_slots() const;
  bool needs_growth(uint32_t layer) const;
  [[nodiscard]] Status service(uint32_t layer);
  // Writes the experts held to the list, and reads experts of one layer into slots of its store.
  [[nodiscard]] Status remember();
  void list();
  [[nodiscard]] Status load(Store&,uint32_t layer,std::span<const uint32_t> ids,std::span<const uint32_t> slots);
  [[nodiscard]] Status place(uint32_t layer,std::span<const uint32_t> ids);
  [[nodiscard]] Status allocate_planes(Store&,uint32_t capacity,bool scratch);
  std::vector<Store> stores_;
  Store scratch_;
  uint32_t layers_=0;
  bool pooled_=false;
  ZeBuffer staging_,mail_,plan_,slots_,hit_;
  Qwen4ZeKernel lookup_,copy_,lists_;
  Fill fill_;
  Place place_;
  std::vector<ExpertTarget> targets_;
  uint64_t requests_=0;
  std::shared_ptr<ExpertLoadMetrics> loads_=std::make_shared<ExpertLoadMetrics>();
  uint32_t capacity_{},n_{},used_{},gu_{},dn_{};
  [[nodiscard]] Status acquire() override;
  void release() override;
  [[nodiscard]] Status monitor(ExpertCachePolicy);
  // `idle`: the idle timeout applies. It does not to a batch that is about to run.
  [[nodiscard]] Status maintain(bool idle);
  // `keep` counts slots per layer. keep_best keeps each store's best-scored experts, or with `each` every
  // layer's. With `yield` both stop between two steps once a batch waits.
  [[nodiscard]] Status trim(uint32_t keep,bool yield);
  [[nodiscard]] Status keep_best(uint32_t keep,bool each,bool yield);
  // Forgets the experts from slot `slots` of a store on.
  void invalidate(Store&,uint32_t slots);
  void stepped() const { if (policy_.dropping) policy_.dropping(); }
  size_t mapped_bytes() const;
  ZeContext& ctx_;
  ExpertCachePolicy policy_;
  mutable std::mutex mutex_;
  std::condition_variable wake_;
  pthread_t worker_{};
  // unlisted_: used since the list was last written.
  bool monitoring_=false,stop_=false,active_=false,cored_=false,unlisted_=false;
  std::atomic<bool> waiting_=false;
  std::optional<ExpertCachePolicy::Clock::time_point> last_use_,last_check_;
  uint32_t limit_=0,published_=0;
  Status maintenance_;
};
}
