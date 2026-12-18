#include "runner/disk_cache_files.hpp"

#include <algorithm>
#include <condition_variable>
#include <cstring>
#include <mutex>
#include <pthread.h>
#include <unistd.h>

namespace zero {
namespace {
bool ready(const Checkpoint& entry) {
  return !entry.tokens.empty() && !entry.segments.empty() &&
         std::ranges::all_of(entry.segments,[](const auto& segment) { return segment && !segment->rows.empty(); });
}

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
  std::mutex mutex;
  std::condition_variable changed;
  pthread_t worker{};
  bool running=false, closing=false;
  std::vector<std::pair<uint64_t,std::weak_ptr<const Checkpoint>>> ram;
  Entry pending;
  uint64_t model=0;
  DiskFiles files;
  Status last;

  void run() {
    std::unique_lock lock(mutex);
    for (;;) {
      changed.wait(lock,[&] { return pending || closing; });
      if (!pending) return;
      lock.unlock();
      auto saved=write_checkpoints(files.staging,model,{&pending,1});
      lock.lock();
      if (saved) saved=files.publish(model,*pending);
      if (!saved) last=std::move(saved);
      unlink(files.staging.c_str());
      pending.reset();
      changed.notify_all();
    }
  }
};

DiskCache::DiskCache():state_(std::make_unique<State>()) {}
Result<std::shared_ptr<DiskCache>> DiskCache::create(const std::string& path, uint64_t max_bytes) {
  auto cache=std::shared_ptr<DiskCache>(new DiskCache());
  auto& state=*cache->state_;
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
    std::lock_guard lock(state.mutex);
    state.closing=true;
    state.changed.notify_all();
  }
  pthread_join(state.worker,nullptr);
}

void DiskCache::remember(uint64_t identity, const Entry& entry) {
  if (!entry || !ready(*entry)) return;
  auto& state=*state_;
  std::lock_guard lock(state.mutex);
  std::erase_if(state.ram,[](const auto& item) { return item.second.expired(); });
  if (std::ranges::any_of(state.ram,[&](const auto& item) {
        return item.first==identity && item.second.lock()==entry;
      })) return;
  state.ram.emplace_back(identity,entry);
}

Status DiskCache::spill(uint64_t identity, const Checkpoint& entry, uint64_t headroom) {
  if (!ready(entry)) return failure("disk cache needs complete host rows",ErrorCode::internal);
  auto& state=*state_;
  std::unique_lock lock(state.mutex);
  if (entry.bytes()>std::min(headroom,state.files.max_bytes)) return {};
  // Backpressure keeps at most one heap snapshot across the entire server, including the in-flight write.
  state.changed.wait(lock,[&] { return !state.pending; });
  if (!state.last) return std::exchange(state.last,Status{});
  if (std::ranges::any_of(state.files.entries,[&](const auto& item) {
        return item.identity==identity && item.tokens==entry.tokens;
      })) return {};
  ZERO_ASSIGN(copy,snapshot(entry));
  state.model=identity;
  state.pending=std::move(copy);
  state.changed.notify_all();
  return {};
}

Status DiskCache::flush() {
  auto& state=*state_;
  std::unique_lock lock(state.mutex);
  state.changed.wait(lock,[&] { return !state.pending; });
  return std::exchange(state.last,Status{});
}

Result<DiskCache::Entry> DiskCache::find(uint64_t identity, std::span<const uint32_t> input, size_t beyond,
                                         const HostAlloc& memory, uint64_t headroom) {
  auto& state=*state_;
  std::lock_guard lock(state.mutex);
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
  for (const auto& [model,weak]:state.ram) consider(model,weak.lock());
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
    if (index==entries.size()) return best;
    ZERO_ASSIGN(loaded,state.files.load(index,memory));
    if (loaded) return loaded;
    // The broken file was removed. A shorter prefix can still be valid.
  }
}
}
