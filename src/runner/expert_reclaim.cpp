#include "runner/expert_cache.hpp"
#include "runner/expert_compaction.hpp"
#include <algorithm>
#include <cstring>

namespace zero {
using namespace std::chrono_literals;
namespace {
// How long a cache rests before the list of its experts is written.
constexpr uint32_t list_rest_seconds=5;
}

Status ExpertCache::monitor(ExpertCachePolicy policy) {
  if (!policy.now || !policy.available) return failure("missing expert cache clock or memory source");
  policy_=std::move(policy);
  published_=limit_=capacity_;
  for (auto& store:stores_) store.valid=slots_in(store,capacity_);
  if (!policy_.eviction_idle_seconds && !policy_.memory_reserve_mib && policy_.resident_path.empty()) return {};
  const int error=pthread_create(&worker_,nullptr,[](void* arg)->void* {
    auto& cache=*static_cast<ExpertCache*>(arg);
    std::unique_lock lock(cache.mutex_);
    while (!cache.wake_.wait_for(lock,1s,[&]{return cache.stop_;})) {
      if (cache.active_ || !cache.last_use_) continue;
      cache.maintenance_=cache.maintain(true);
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
  if (unlisted_) list();
}

void ExpertCache::invalidate(Store& store,uint32_t slots) {
  // Remember invalidated owners even if the limit rises before the next batch.
  store.valid=std::min(store.valid,slots);
  store.loaded=std::min(store.loaded,slots);
  uint64_t total=0;
  for (const auto& other:stores_) total+=other.loaded;
  loads_->loaded.store(total,std::memory_order_relaxed);
}

// Releases what lies above the limit a mapping at a time, always from the projection that still backs the most
// slots, so that a batch arriving between two steps finds as many experts as the released memory allows.
Status ExpertCache::trim(uint32_t keep,bool yield) {
  const std::array<size_t,3> bytes{gu_,gu_,dn_};
  for (auto& store:stores_) {
    const uint32_t kept=slots_in(store,keep);
    const auto backed=[&](size_t j){ return store.backing[j]->committed()/bytes[j]; };
    for (;;) {
      if (yield && request_waiting()) return {};
      size_t pick=3;
      // The driver needs the first binding page for every recorded base pointer.
      for (size_t j=0;j<3;++j)
        if (store.backing[j]->last_mapping_offset()>=std::max<size_t>(1,size_t(kept)*bytes[j]) &&
            (pick==3 || backed(j)>backed(pick))) pick=j;
      if (pick==3) break;
      const size_t offset=store.backing[pick]->last_mapping_offset();
      invalidate(store,uint32_t(offset/bytes[pick]));
      ZERO_CHECK(store.backing[pick]->trim(offset));
      if (yield) stepped();
    }
    invalidate(store,kept);
  }
  return {};
}

// Trimming releases the slots above the limit, so first copy the best-scored experts down. This runs between
// submissions, on the monitor's thread too, so it copies beside the submitting thread's list.
Status ExpertCache::keep_best(uint32_t keep,bool each,bool yield) {
  for (auto& store:stores_) {
    if (yield && request_waiting()) return {};
    const uint32_t kept=slots_in(store,keep);
    if (store.loaded<=kept) continue;
    // The planner's state: owners by slot, then each member's scores by expert.
    std::vector<uint32_t> state(size_t(store.members)*512);
    ZERO_CHECK(ctx_.copy_beside(state.data(),store.state.mapped(),state.size()*sizeof(uint32_t)));
    std::vector<float> scores(size_t(store.members)*256);
    std::memcpy(scores.data(),state.data()+scores.size(),scores.size()*sizeof(float));
    const std::span owners(state.data(),std::min(store.valid,store.loaded));
    // The owners as the copies so far leave them, for a batch that ends the drop between two of them.
    std::vector<uint32_t> moved(owners.begin(),owners.end());
    if (each) keep_per_layer(owners,scores,keep);
    uint8_t* const planes[]{store.gate.data<uint8_t>(),store.up.data<uint8_t>(),store.down.data<uint8_t>()};
    const auto moves=compact_experts(owners,scores,kept);
    size_t done=0;
    for (;done<moves.size() && !(yield && request_waiting());++done) {
      const auto [from,to]=moves[done];
      for (size_t j=0;j<3;++j) {
        const size_t bytes=j==2?dn_:gu_;
        ZERO_CHECK(ctx_.copy_beside(planes[j]+to*bytes,planes[j]+from*bytes,bytes));
      }
      moved[to]=moved[from];
      moved[from]=0;
      if (yield) stepped();
    }
    const std::span<const uint32_t> now=done<moves.size()?std::span<const uint32_t>(moved):owners;
    ZERO_CHECK(ctx_.copy_beside(store.state.mapped(),now.data(),now.size_bytes()));
  }
  return trim(keep,yield);
}

Status ExpertCache::maintain(bool idle) {
  const auto now=policy_.now();
  // Before the idle drop releases any, also when its timeout is shorter than the rest.
  const uint32_t rest=policy_.eviction_idle_seconds?std::min(list_rest_seconds,policy_.eviction_idle_seconds)
                                                   :list_rest_seconds;
  if (idle && unlisted_ && last_use_ && now-*last_use_>=std::chrono::seconds(rest)) list();
  if (idle && policy_.eviction_idle_seconds && last_use_ &&
      now-*last_use_>=std::chrono::seconds(policy_.eviction_idle_seconds)) {
    if (!policy_.idle_core_slots || now-*last_use_>=std::chrono::seconds(policy_.core_idle_seconds)) {
      ZERO_CHECK(trim(0,true));
      if (request_waiting()) return {};
      last_use_.reset();
      last_check_.reset();
    } else if (!cored_) {
      ZERO_CHECK(keep_best(std::min(policy_.idle_core_slots,limit_),true,true));
      if (request_waiting()) return {};
      cored_=true;
    }
  }
  if (!policy_.memory_reserve_mib || (last_check_ && now-*last_check_<1s)) return {};
  ZERO_ASSIGN(free,policy_.available());
  last_check_=now;
  const uint64_t low=uint64_t(policy_.memory_reserve_mib)<<20;
  const uint64_t high=low+(1ull<<30);
  // Budget against a fully populated cache. Leave extra headroom on recovery
  // so releasing a mapping cannot immediately cause the same slots to refill.
  const uint64_t budget=mapped_bytes()+free;
  const auto page=stores_.front().backing.front()->page_size();
  const auto rounded=[page](size_t bytes){return (bytes+page-1)/page*page;};
  const auto need=[&](uint32_t per_layer) {
    uint64_t total=0;
    for (const auto& store:stores_) {
      const size_t slots=slots_in(store,per_layer);
      total+=2*rounded(slots*gu_)+rounded(slots*dn_);
    }
    return total;
  };
  const auto fit=[&](uint64_t reserve) {
    const uint64_t room=budget>reserve?budget-reserve:0;
    uint32_t slots=capacity_;
    while (slots>used_ && need(slots)>room) --slots;
    return slots;
  };
  const uint32_t target=free<low?fit(high):std::clamp(limit_,fit(high),fit(low));
  if (target<limit_) ZERO_CHECK(keep_best(target,false,false));
  limit_=target;
  return {};
}

Status ExpertCache::acquire() {
  // An idle drop under way holds the lock. It stops at its next step.
  waiting_=true;
  std::lock_guard lock(mutex_);
  waiting_=false;
  if (active_) return failure("expert cache is already in use");
  ZERO_CHECK(maintenance_);
  ZERO_CHECK(maintain(false));
  // Only the submitting thread uses the context's synchronous copy list.
  // Clear the discarded owners before a recorded planner can observe them.
  std::vector<uint32_t> owners;
  for (auto& store:stores_) {
    if (limit_==published_ && store.valid>=slots_in(store,published_)) continue;
    owners.assign(slots_in(store,capacity_),0);
    std::fill(owners.begin()+slots_in(store,limit_),owners.end(),UINT32_MAX);
    const size_t from=store.valid;
    ZERO_CHECK(ctx_.copy(store.state.data<uint32_t>()+from,owners.data()+from,
                         (owners.size()-from)*sizeof(uint32_t)));
    store.valid=slots_in(store,limit_);
  }
  published_=limit_;
  active_=true;
  return {};
}

void ExpertCache::release() {
  std::lock_guard lock(mutex_);
  last_use_=policy_.now();
  active_=false;
  cored_=false;
  unlisted_=!policy_.resident_path.empty();
}
}
