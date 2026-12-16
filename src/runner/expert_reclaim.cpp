#include "runner/expert_cache.hpp"
#include <algorithm>

namespace zero {
using namespace std::chrono_literals;

Status ExpertCache::monitor(ExpertCachePolicy policy) {
  if (!policy.now || !policy.available) return failure("missing expert cache clock or memory source");
  policy_=std::move(policy);
  published_=valid_=limit_=capacity_;
  if (!policy_.eviction_idle_seconds && !policy_.memory_reserve_mib) return {};
  const int error=pthread_create(&worker_,nullptr,[](void* arg)->void* {
    auto& cache=*static_cast<ExpertCache*>(arg);
    std::unique_lock lock(cache.mutex_);
    while (!cache.wake_.wait_for(lock,1s,[&]{return cache.stop_;})) {
      if (cache.active_ || !cache.last_use_) continue;
      cache.maintenance_=cache.maintain();
      if (!cache.maintenance_) break;
    }
    return nullptr;
  },this);
  if (error) return failure("cannot start expert cache monitor",ErrorCode::io,error);
  monitoring_=true;
  return {};
}

ExpertCache::~ExpertCache() {
  if (!monitoring_) return;
  { std::lock_guard lock(mutex_); stop_=true; }
  wake_.notify_one();
  (void)pthread_join(worker_,nullptr);
}

void ExpertCache::invalidate_above(uint32_t keep) {
  // Remember invalidated owners even if the limit rises before the next batch.
  valid_=std::min(valid_,keep);
  uint64_t total=0;
  for (auto& layer:layers_) {
    layer.loaded=std::min(layer.loaded,keep);
    total+=layer.loaded;
  }
  loads_->loaded.store(total,std::memory_order_relaxed);
}

Status ExpertCache::trim(uint32_t keep) {
  invalidate_above(keep);
  // The driver needs the first binding page for every recorded base pointer.
  for (auto& layer:layers_) {
    for (size_t j=0;j<3;j++) {
      const auto bytes=size_t(keep)*(j==2?dn_:gu_);
      ZERO_CHECK(layer.backing[j]->trim(std::max<size_t>(1,bytes)));
    }
  }
  return {};
}

Status ExpertCache::maintain() {
  const auto now=policy_.now();
  if (policy_.eviction_idle_seconds && last_use_ &&
      now-*last_use_>=std::chrono::seconds(policy_.eviction_idle_seconds)) {
    ZERO_CHECK(trim(0));
    last_use_.reset();
    last_check_.reset();
  }
  if (!policy_.memory_reserve_mib || (last_check_ && now-*last_check_<1s)) return {};
  ZERO_ASSIGN(free,policy_.available());
  last_check_=now;
  const uint64_t low=uint64_t(policy_.memory_reserve_mib)<<20;
  const uint64_t high=low+(1ull<<30);
  // Budget against a fully populated cache. Leave extra headroom on recovery
  // so releasing a mapping cannot immediately cause the same slots to refill.
  const uint64_t budget=mapped_bytes()+free;
  const auto page=layers_.front().backing.front()->page_size();
  const auto rounded=[page](size_t bytes){return (bytes+page-1)/page*page;};
  const auto fit=[&](uint64_t reserve) {
    const uint64_t per_layer=(budget>reserve?budget-reserve:0)/layers_.size();
    uint32_t slots=capacity_;
    while (slots>used_ && 2*rounded(size_t(slots)*gu_)+rounded(size_t(slots)*dn_)>per_layer)
      --slots;
    return slots;
  };
  const uint32_t target=free<low?fit(high):std::clamp(limit_,fit(high),fit(low));
  if (target<limit_) ZERO_CHECK(trim(target));
  limit_=target;
  return {};
}

Status ExpertCache::acquire() {
  std::lock_guard lock(mutex_);
  if (active_) return failure("expert cache is already in use");
  ZERO_CHECK(maintenance_);
  ZERO_CHECK(maintain());
  // Only the submitting thread uses the context's synchronous copy list.
  // Clear the discarded owners before a recorded planner can observe them.
  if (valid_<published_ || limit_!=published_) {
    std::array<uint32_t,256> owners{};
    std::fill(owners.begin()+limit_,owners.end(),UINT32_MAX);
    for (auto& layer:layers_)
      ZERO_CHECK(ctx_.copy(layer.state.data<uint32_t>()+valid_,owners.data()+valid_,
                           (capacity_-valid_)*sizeof(uint32_t)));
    published_=valid_=limit_;
  }
  active_=true;
  return {};
}

void ExpertCache::release() {
  std::lock_guard lock(mutex_);
  last_use_=policy_.now();
  active_=false;
}
}
