#pragma once
#include "model/config.hpp"
#include "core/experts.hpp"
#include "runner/kernel.hpp"
#include "runner/expert_reader.hpp"
#include "ze/batch.hpp"
#include "ze/paged.hpp"
#include "core/memory.hpp"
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
  std::function<Clock::time_point()> now=Clock::now;
  std::function<Result<uint64_t>()> available=available_memory;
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
  [[nodiscard]] Status record(ZeBatch&,uint32_t layer,const ZeBuffer& input,uint32_t rows,
                              const ZeBuffer* saved_plan=nullptr,std::function<Status()> during={},
                              std::function<Status()> after={});
  // After tiling, put cached lists in the second half of these buffers, in
  // slot order. Leave only overflow in the first half, in logical order.
  [[nodiscard]] Status split(ZeBatch&,const ZeBuffer& counts,const ZeBuffer& starts,
                             const ZeBuffer& order,uint32_t rows,const ZeBuffer* saved_plan=nullptr);
  ExpertPlanes planes(uint32_t layer,bool scalar) const;
  const ZeBuffer& slots() const { return slots_; }
  ZeArg cached() const { return ZeArg(slots_,route_words*sizeof(uint32_t)); }
  ZeArg missed() const { return ZeArg(slots_,2*route_words*sizeof(uint32_t)); }
  uint32_t capacity() const { return capacity_; }
  ExpertReads reads() const { return {requests_,loads_->cache_loads.load(std::memory_order_relaxed)}; }
  std::shared_ptr<const ExpertLoadMetrics> load_metrics() const { return loads_; }
  size_t committed_bytes() const;
  size_t device_bytes() const;
 private:
  ExpertCache(ZeContext& ctx,Qwen4ZeKernel lookup,Qwen4ZeKernel copy,Qwen4ZeKernel lists)
      : lookup_(std::move(lookup)),copy_(std::move(copy)),lists_(std::move(lists)),ctx_(ctx) {}
  struct Layer {
    std::array<std::unique_ptr<ZePagedMemory>,3> backing;
    ZeBuffer gate,up,down,state;
    uint32_t loaded=0;
    size_t committed() const;
  };
  uint32_t requested_slots() const;
  bool needs_growth(uint32_t layer) const;
  [[nodiscard]] Status service(uint32_t layer);
  [[nodiscard]] Status place(uint32_t layer,std::span<const uint32_t> ids);
  [[nodiscard]] Status allocate_planes(Layer&,uint32_t capacity,bool scratch);
  std::vector<Layer> layers_;
  Layer scratch_;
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
  [[nodiscard]] Status maintain();
  [[nodiscard]] Status trim(uint32_t keep);
  [[nodiscard]] Status keep_best(uint32_t keep);
  void invalidate_above(uint32_t keep);
  size_t mapped_bytes() const;
  ZeContext& ctx_;
  ExpertCachePolicy policy_;
  mutable std::mutex mutex_;
  std::condition_variable wake_;
  pthread_t worker_{};
  bool monitoring_=false,stop_=false,active_=false,cored_=false;
  std::optional<ExpertCachePolicy::Clock::time_point> last_use_,last_check_;
  uint32_t limit_=0,valid_=0,published_=0;
  Status maintenance_;
};
}
