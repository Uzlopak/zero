#include "runner/disk_cache_files.hpp"
#include "core/cache_trace.hpp"

#include <algorithm>
#include <condition_variable>
#include <cstring>
#include <mutex>
#include <pthread.h>
#include <unistd.h>

namespace zero {
namespace {
[[nodiscard]] Status detach(std::vector<HostBytes>& blocks) {
  for (auto& block:blocks) {
    ZERO_ASSIGN(copy,HostBytes::create(block.size()));
    if (block.size()) std::memcpy(copy.data(),block.data(),block.size());
    block=std::move(copy);
  }
  return {};
}
[[nodiscard]] Result<DiskCache::Entry> snapshot(const Checkpoint& entry) {
  auto copy=std::make_shared<Checkpoint>(entry);
  ZERO_CHECK(detach(copy->whole));
  for (auto& segment:copy->segments) {
    segment=std::make_shared<Segment>(*segment);
    ZERO_CHECK(detach(segment->rows));
  }
  return DiskCache::Entry(std::move(copy));
}
}

struct DiskCache::State {
  std::condition_variable changed;
  pthread_t worker{};
  bool running=false, closing=false;
  Entry pending;
  uint64_t model=0;
  DiskFiles files;
  Status last;

  void run() {
    std::unique_lock lock(files.mutex);
    for (;;) {
      changed.wait(lock,[&] { return pending || closing; });
      if (!pending) return;
      lock.unlock();
      auto saved=write_checkpoints(files.staging,model,{&pending,1});
      if (saved) saved=files.publish(model,*pending);
      unlink(files.staging.c_str());
      lock.lock();
      if (!saved) last=std::move(saved);
      pending.reset();
      changed.notify_all();
    }
  }
};

DiskCache::DiskCache():state_(std::make_unique<State>()) {}
Result<std::shared_ptr<DiskCache>> DiskCache::create(const std::string& path, uint64_t max_bytes,
                                                   std::shared_ptr<CheckpointMetrics> metrics) {
  auto cache=std::shared_ptr<DiskCache>(new DiskCache());
  auto& state=*cache->state_;
  state.files.metrics=std::move(metrics);
  ZERO_CHECK(state.files.open(path,max_bytes));
  const int error=pthread_create(&state.worker,nullptr,[](void* data)->void* {
    static_cast<State*>(data)->run();
    return nullptr;
  },&state);
  if (error) return failure("cannot start disk cache writer",ErrorCode::internal,error);
  state.running=true;
  return cache;
}
DiskCache::~DiskCache() {
  auto& state=*state_;
  if (!state.running) return;
  {
    std::lock_guard lock(state.files.mutex);
    state.closing=true;
    state.changed.notify_all();
  }
  pthread_join(state.worker,nullptr);
}

Status DiskCache::spill(uint64_t identity, const Checkpoint& entry, uint64_t headroom) {
  if (!entry.materialized()) return failure("disk cache needs complete host rows",ErrorCode::internal);
  for (const auto& segment:entry.segments)
    if (segment->device) return failure("disk cache cannot stage a device prefix",ErrorCode::internal);
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  if (entry.bytes()>std::min(headroom,state.files.max_bytes)) return {};
  // Backpressure keeps at most one heap snapshot across the entire server, including the in-flight write.
  for (;;) {
    if (!state.last) return std::exchange(state.last,Status{});
    if (state.pending && state.model==identity && state.pending->tokens==entry.tokens) return {};
    if (std::ranges::any_of(state.files.entries,[&](const auto& item) {
          return item.identity==identity && item.tokens==entry.tokens;
        })) return {};
    if (!state.pending) break;
    auto* trace=CacheTrace::current;
    const auto start=trace?CacheTrace::Clock::now():CacheTrace::Clock::time_point{};
    state.changed.wait(lock);
    if (trace) trace->disk_wait_ms+=CacheTrace::elapsed(start);
  }
  ZERO_ASSIGN(copy,snapshot(entry));
  // There is one pending detached payload across all slots, even while the writer runs.
  if(auto* trace=CacheTrace::current)
    trace->disk_staging_bytes=std::max(trace->disk_staging_bytes,entry.bytes());
  state.model=identity;
  state.pending=std::move(copy);
  state.changed.notify_all();
  return {};
}

bool DiskCache::holds(uint64_t identity, std::span<const uint32_t> tokens) const {
  auto& state=*state_;
  std::lock_guard lock(state.files.mutex);
  const auto same=[&](const std::vector<uint32_t>& other) { return std::ranges::equal(other,tokens); };
  if (state.pending && state.model==identity && same(state.pending->tokens)) return true;
  return std::ranges::any_of(state.files.entries,[&](const auto& item) {
    return item.identity==identity && same(item.tokens);
  });
}

Status DiskCache::flush() {
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  state.changed.wait(lock,[&] { return !state.pending; });
  return std::exchange(state.last,Status{});
}

Result<DiskCache::Entry> DiskCache::find(uint64_t identity, std::span<const uint32_t> input, size_t beyond,
                                         const HostAlloc& memory, uint64_t headroom,bool* pending) {
  if (pending) *pending=false;
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  Entry best;
  const auto matches=[&](uint64_t model,const std::vector<uint32_t>& tokens) {
    return model==identity && tokens.size()>beyond && tokens.size()<input.size() &&
           std::ranges::equal(tokens,input.first(tokens.size()));
  };
  const auto consider=[&](uint64_t model,Entry entry) {
    if (entry && matches(model,entry->tokens)) {
      beyond=entry->tokens.size();
      best=std::move(entry);
    }
  };
  consider(state.model,state.pending);
  for (;;) {
    auto& entries=state.files.entries;
    size_t index=entries.size(), longest=beyond;
    for (size_t i=0;i<entries.size();++i) {
      const auto& item=entries[i];
      if (item.tokens.size()<=longest || !matches(item.identity,item.tokens) || item.bytes>headroom) continue;
      // Use a conservative prior of 1 GiB/s storage and 256 prompt tokens/s. Only incremental saved work counts.
      if ((item.tokens.size()-beyond)*(4ull<<20)<item.bytes) continue;
      index=i;
      longest=item.tokens.size();
    }
    if (index==entries.size()) {
      if (pending) *pending=bool(best);
      return best;
    }
    // Publication and eviction may reorder the index while the reader
    // allocates or reads. Hold a stable description of this file only.
    const auto selected=entries[index];
    lock.unlock();
    ZERO_ASSIGN(loaded,state.files.load(selected,memory));
    if (loaded) return loaded;
    lock.lock();
    // The broken file was removed. A shorter prefix can still be valid.
  }
}
}
