#include "runner/disk_cache_files.hpp"
#include "runner/cache_trace.hpp"

#include <algorithm>
#include <chrono>
#include <cstring>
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
std::vector<StreamBuffer> spans(const std::vector<HostBytes>& blocks) {
  std::vector<StreamBuffer> out;
  for (const auto& block:blocks) out.push_back({block.size(),block.span(),{}});
  return out;
}
}

void DiskCache::State::run() {
  std::unique_lock lock(files.mutex);
  for (;;) {
    // A streamed store() owns the staging file while it runs.
    // Woken now and then even when idle, so that old states go from a server nobody writes to.
    if (!changed.wait_for(lock,std::chrono::hours(1),[&] { return !storing && (pending || closing); })) {
      files.expire();
      continue;
    }
    if (!pending) return;
    lock.unlock();
    auto saved=files.write(*pending,{});
    unlink(files.staging.c_str());
    lock.lock();
    if (!saved) last=std::move(saved);
    pending.reset();
    readable.reset();
    changed.notify_all();
  }
}

DiskCache::DiskCache():state_(std::make_unique<State>()) {}
Result<std::shared_ptr<DiskCache>> DiskCache::create(const std::string& path, uint64_t max_bytes,
                                                   std::shared_ptr<CheckpointMetrics> metrics,DiskPolicy policy) {
  auto cache=std::shared_ptr<DiskCache>(new DiskCache());
  auto& state=*cache->state_;
  state.files.metrics=std::move(metrics);
  state.files.policy=std::move(policy);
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

Result<bool> DiskCache::State::queue(std::unique_lock<std::mutex>& lock, uint64_t identity, const Checkpoint& entry,
                               uint64_t headroom, std::span<const uint32_t> replaces, bool wait) {
  if (entry.tokens.size()<files.policy.min_tokens || entry.bytes()>std::min(headroom,files.max_bytes)) return false;
  // Backpressure keeps at most one heap snapshot across the entire server, including the in-flight write.
  for (;;) {
    if (!last) {
      auto failed=std::exchange(last,Status{});
      return std::unexpected(failed.error());
    }
    if (held(identity,entry.tokens)) return true;
    if (!pending && !storing) break;
    if (!wait) return false;
    auto* trace=CacheTrace::current;
    const auto start=trace?CacheTrace::Clock::now():CacheTrace::Clock::time_point{};
    changed.wait(lock);
    if (trace) trace->disk_wait_ms+=CacheTrace::elapsed(start);
  }
  for (const auto& segment:entry.segments)
    if (files.removed.contains(segment)) return false;
  WriteJob job{identity,{entry.tokens,entry.draft_position,entry.end,{},{}},{},{replaces.begin(),replaces.end()}};
  auto copy=std::make_shared<Checkpoint>(entry);
  ZERO_CHECK(detach(copy->whole));
  job.state.whole=spans(copy->whole);
  size_t staged=0;
  for (const auto& block:copy->whole) staged+=block.size();
  bool complete=true;
  for (auto& segment:copy->segments) {
    WriteSegment part{files.stored(segment,segment->from,segment->to),{segment->from,segment->to,{}},segment};
    if (part.file) {
      auto range=std::make_shared<Segment>();
      range->from=segment->from;
      range->to=segment->to;
      segment=std::move(range);
      complete=false;
    } else {
      auto own=std::make_shared<Segment>(*segment);
      ZERO_CHECK(detach(own->rows));
      part.rows.rows=spans(own->rows);
      for (const auto& block:own->rows) staged+=block.size();
      segment=std::move(own);
    }
    job.segments.push_back(std::move(part));
  }
  // There is one pending detached payload across all slots, even while the writer runs. It serves lookups only
  // when it holds every row: segments already on disk are not copied again.
  if (auto* trace=CacheTrace::current) trace->disk_staging_bytes=std::max(trace->disk_staging_bytes,staged);
  // The job's spans point into the copy, so it stays until the write is done.
  job.state.keep=copy;
  pending=std::move(job);
  if (complete) readable=std::move(copy);
  changed.notify_all();
  return true;
}

Status DiskCache::spill(uint64_t identity, const Checkpoint& entry, uint64_t headroom) {
  if (!entry.materialized()) return failure("disk cache needs complete host rows",ErrorCode::internal);
  for (const auto& segment:entry.segments)
    if (segment->device) return failure("disk cache cannot stage a device prefix",ErrorCode::internal);
  std::unique_lock lock(state_->files.mutex);
  ZERO_CHECK(state_->queue(lock,identity,entry,headroom,{},true));
  return {};
}

Result<bool> DiskCache::offer(uint64_t identity, const Checkpoint& entry, uint64_t headroom,
                        std::span<const uint32_t> replaces) {
  if (!entry.materialized()) return false;
  for (const auto& segment:entry.segments)
    if (segment->device) return false;
  std::unique_lock lock(state_->files.mutex);
  return state_->queue(lock,identity,entry,headroom,replaces,false);
}

bool DiskCache::State::held(uint64_t identity, std::span<const uint32_t> tokens) const {
  const auto same=[&](const std::vector<uint32_t>& other) { return std::ranges::equal(other,tokens); };
  if (pending && pending->identity==identity && same(pending->state.tokens)) return true;
  return std::ranges::any_of(files.entries,[&](const auto& item) { return item.identity==identity && same(item.tokens); });
}

bool DiskCache::holds(uint64_t identity, std::span<const uint32_t> tokens) const {
  std::lock_guard lock(state_->files.mutex);
  return state_->held(identity,tokens);
}

Status DiskCache::flush() {
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  state.changed.wait(lock,[&] { return !state.pending && !state.storing; });
  return std::exchange(state.last,Status{});
}

void DiskCache::touch(uint64_t identity, std::span<const uint32_t> tokens) {
  std::lock_guard lock(state_->files.mutex);
  auto& entries=state_->files.entries;
  for (size_t i=0;i<entries.size();++i)
    if (entries[i].identity==identity && std::ranges::equal(entries[i].tokens,tokens)) return state_->files.use(i);
}

Result<DiskCache::Entry> DiskCache::find(uint64_t identity, std::span<const uint32_t> input, size_t beyond,
                                         const HostAlloc& memory, uint64_t headroom,bool* pending) {
  if (pending) *pending=false;
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  state.files.expire();
  Entry best;
  const auto matches=[&](uint64_t model,const std::vector<uint32_t>& tokens) {
    return model==identity && tokens.size()>beyond && tokens.size()<input.size() &&
           std::ranges::equal(tokens,input.first(tokens.size()));
  };
  if (state.readable && matches(state.pending->identity,state.readable->tokens)) {
    best=state.readable;
    beyond=best->tokens.size();
  }
  for (;;) {
    const auto& files=state.files;
    size_t index=files.entries.size(), longest=beyond;
    for (size_t i=0;i<files.entries.size();++i) {
      const auto& item=files.entries[i];
      if (item.tokens.size()<=longest || !matches(item.identity,item.tokens)) continue;
      uint64_t size=item.bytes;
      for (const auto& ref:item.segments)
        if (const auto found=files.segments.find(ref.id);found!=files.segments.end()) size+=found->second.bytes;
      // Use a conservative prior of 1 GiB/s storage and 256 prompt tokens/s. Only incremental saved work counts.
      if (size>headroom || (item.tokens.size()-beyond)*(4ull<<20)<size) continue;
      index=i;
      longest=item.tokens.size();
    }
    if (index==files.entries.size()) {
      if (pending) *pending=bool(best);
      return best;
    }
    // The index may be reordered while the reader allocates or reads. Hold a stable description.
    const auto selected=files.entries[index];
    lock.unlock();
    ZERO_ASSIGN(loaded,state.files.load(selected,memory));
    if (loaded) return loaded;
    lock.lock();
    // The broken files were removed. A shorter prefix can still be valid.
  }
}
}
