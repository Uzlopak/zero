#include "staging_copy.hpp"
#include <algorithm>
#include <array>
#include <cstring>
#include <pthread.h>

namespace zero {
struct StagingCopy::Impl {
  struct Worker { Impl* owner=nullptr; uint32_t index=0; pthread_t thread{}; };
  std::array<Worker,8> workers;
  pthread_mutex_t mutex{};
  pthread_cond_t available{},completed{};
  bool mutex_ready=false,available_ready=false,completed_ready=false,stopping=false;
  uint32_t count=0,active=0,remaining=0;
  uint64_t generation=0;
  uint8_t* destination=nullptr;
  const uint8_t* source=nullptr;
  size_t bytes=0,stride=0;
  [[nodiscard]] Status initialize(uint32_t requested) {
    int error=pthread_mutex_init(&mutex,nullptr);
    if (error) return failure("staging mutex initialization failed: "+std::to_string(error),ErrorCode::internal);
    mutex_ready=true;
    error=pthread_cond_init(&available,nullptr);
    if (error) return failure("staging condition initialization failed: "+std::to_string(error),ErrorCode::internal);
    available_ready=true;
    error=pthread_cond_init(&completed,nullptr);
    if (error) return failure("staging completion initialization failed: "+std::to_string(error),ErrorCode::internal);
    completed_ready=true;
    for (uint32_t i=0;i<requested;++i) {
      workers[i].owner=this; workers[i].index=i;
      // Resource exhaustion degrades to fewer workers or synchronous copies.
      if (pthread_create(&workers[i].thread,nullptr,run,&workers[i])!=0) break;
      ++count;
    }
    return {};
  }
  static void* run(void* argument) {
    const auto& worker=*static_cast<Worker*>(argument);
    auto& owner=*worker.owner;
    uint64_t previous=0;
    pthread_mutex_lock(&owner.mutex);
    for (;;) {
      while (!owner.stopping && previous==owner.generation) pthread_cond_wait(&owner.available,&owner.mutex);
      if (owner.stopping) break;
      previous=owner.generation;
      if (worker.index>=owner.active) continue;
      const auto begin=std::min(size_t(worker.index)*owner.stride,owner.bytes);
      const auto size=std::min(owner.stride,owner.bytes-begin);
      auto* dst=owner.destination+begin;
      const auto* src=owner.source+begin;
      pthread_mutex_unlock(&owner.mutex);
      // No worker holds a lock while touching source or destination pages.
      // Slice boundaries are 4 KiB aligned relative to the staging chunk.
      std::memcpy(dst,src,size);
      pthread_mutex_lock(&owner.mutex);
      if (--owner.remaining==0) pthread_cond_signal(&owner.completed);
    }
    pthread_mutex_unlock(&owner.mutex);
    return nullptr;
  }
  void wait() {
    if (!mutex_ready || !completed_ready) return;
    pthread_mutex_lock(&mutex);
    while (remaining) pthread_cond_wait(&completed,&mutex);
    pthread_mutex_unlock(&mutex);
  }
  ~Impl() {
    wait();
    if (mutex_ready && available_ready) {
      pthread_mutex_lock(&mutex); stopping=true;
      pthread_cond_broadcast(&available); pthread_mutex_unlock(&mutex);
    }
    // Each successfully created thread stays joinable and has one owning join.
    for (uint32_t i=0;i<count;++i) pthread_join(workers[i].thread,nullptr);
    if (completed_ready) pthread_cond_destroy(&completed);
    if (available_ready) pthread_cond_destroy(&available);
    if (mutex_ready) pthread_mutex_destroy(&mutex);
  }
};
StagingCopy::StagingCopy(std::unique_ptr<Impl> impl):impl_(std::move(impl)) {}
StagingCopy::~StagingCopy()=default;
Result<std::unique_ptr<StagingCopy>> StagingCopy::create(uint32_t workers) {
  if (!workers || workers>8) return failure("staging copy requires one to eight workers");
  auto impl=std::make_unique<Impl>();
  ZERO_CHECK(impl->initialize(workers));
  return std::unique_ptr<StagingCopy>(new StagingCopy(std::move(impl)));
}
Status StagingCopy::start(std::span<uint8_t> destination,std::span<const uint8_t> source) {
  const auto dst=reinterpret_cast<uintptr_t>(destination.data()),src=reinterpret_cast<uintptr_t>(source.data());
  if (destination.size()!=source.size() || source.size()>UINTPTR_MAX-src || source.size()>UINTPTR_MAX-dst ||
      source.size()>SIZE_MAX-4095 || (!source.empty() && (!source.data() || !destination.data())) ||
      (!source.empty() && src<dst+source.size() && dst<src+source.size()))
    return failure("staging copy requires equally sized disjoint spans");
  auto& p=*impl_;
  pthread_mutex_lock(&p.mutex);
  if (p.remaining) { pthread_mutex_unlock(&p.mutex); return failure("staging copy already pending"); }
  if (source.empty()) { pthread_mutex_unlock(&p.mutex); return {}; }
  if (!p.count) {
    pthread_mutex_unlock(&p.mutex);
    std::memcpy(destination.data(),source.data(),source.size());
    return {};
  }
  p.destination=destination.data(); p.source=source.data(); p.bytes=source.size();
  p.active=source.size()>=(16ull<<20)?p.count:1u;
  p.stride=((source.size()+p.active-1)/p.active+4095)&~size_t(4095);
  p.remaining=p.active; ++p.generation;
  pthread_cond_broadcast(&p.available); pthread_mutex_unlock(&p.mutex);
  return {};
}
void StagingCopy::wait() { impl_->wait(); }
}
