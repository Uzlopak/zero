#include "qwen-vl/projection_cache.hpp"
#include <algorithm>
#include <cmath>
#include <list>
#include <mutex>
namespace zero::vl {
struct ProjectionMemory::State { explicit State(size_t cap):limit(cap) {} mutable std::mutex mutex; size_t limit,live=0,peak=0; };
ProjectionMemory::ProjectionMemory(size_t limit):state_(std::make_unique<State>(limit)) {}
size_t ProjectionMemory::live_bytes() const { std::lock_guard lock(state_->mutex); return state_->live; }
size_t ProjectionMemory::peak_bytes() const { std::lock_guard lock(state_->mutex); return state_->peak; }
bool ProjectionMemory::reserve(size_t bytes) { std::lock_guard lock(state_->mutex); if(bytes>state_->limit-state_->live) return false; state_->live+=bytes; state_->peak=std::max(state_->peak,state_->live); return true; }
void ProjectionMemory::release(size_t bytes) { std::lock_guard lock(state_->mutex); state_->live-=bytes; }
class ProjectionCharge {
 public:
  std::shared_ptr<ProjectionMemory> memory; size_t bytes=0;
  ~ProjectionCharge() { if(memory) memory->release(bytes); }
};
struct ProjectionEntry {
  // Declared first so storage is destroyed before the live charge is released.
  ProjectionCharge charge;
  ProjectionKey key; VisionGrid grid{}; std::vector<float> host; std::unique_ptr<float[]> host_write; size_t host_count=0; ZeBuffer device;
};
struct ProjectionCacheState {
  std::mutex mutex; std::list<ProjectionLease> lru; size_t limit=0,max_entries=0,used=0;
};
namespace {
[[nodiscard]] Result<size_t> row_bytes(const ProjectionKey& key,VisionGrid grid) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if(!key || key->empty() || !rows || rows>1024) return failure("invalid projected image",ErrorCode::validation);
  const uint64_t bytes=rows*2048*4;
  if(key->size()>SIZE_MAX-bytes) return failure("projection size overflow",ErrorCode::validation);
  return size_t(bytes);
}
bool same(std::span<const uint8_t> a,const ImageBytes& b) { return std::ranges::equal(a,b); }
}
VisionGrid ProjectionLease::grid() const { return entry_?entry_->grid:VisionGrid{}; }
ProjectionKey ProjectionLease::key() const { return entry_?entry_->key:ProjectionKey{}; }
std::span<const float> ProjectionLease::host_rows() const { if(!entry_) return {}; return entry_->host_write?std::span<const float>(entry_->host_write.get(),entry_->host_count):std::span<const float>(entry_->host); }
const ZeBuffer* ProjectionLease::device_rows() const { return entry_ && entry_->device.mapped()?&entry_->device:nullptr; }
size_t ProjectionLease::bytes() const { return entry_?entry_->charge.bytes:0; }
Status ProjectionLease::retain(ZeContext& ctx,ZeBatch& batch) const {
  if(!entry_ || !entry_->device.mapped() || entry_->device.allocation_context()!=ctx.context())
    return failure("invalid device projection lease",ErrorCode::validation);
  return batch.retain(ctx,entry_);
}
const ZeBuffer* ProjectionDeviceWrite::buffer() const noexcept { return entry_?&entry_->device:nullptr; }
std::span<float> ProjectionHostWrite::rows() const noexcept { return entry_?std::span<float>(entry_->host_write.get(),entry_->host_count):std::span<float>{}; }
Result<ProjectionLease> ProjectionHostWrite::seal() && {
  if(!entry_ || !std::ranges::all_of(rows(),[](float x){return std::isfinite(x);})) {
    entry_.reset(); return failure("nonfinite projection",ErrorCode::validation);
  }
  return ProjectionLease(std::move(entry_));
}
Result<ProjectionLease> ProjectionHostWrite::seal_after_gpu(uint32_t flag) && {
  if(!entry_ || flag!=1) { entry_.reset(); return failure("nonfinite projection",ErrorCode::validation); }
  return ProjectionLease(std::move(entry_));
}
Status ProjectionDeviceWrite::retain(ZeContext& ctx,ZeBatch& batch) const {
  if(!entry_ || entry_->device.allocation_context()!=ctx.context()) return failure("invalid pending projection",ErrorCode::validation);
  return batch.retain(ctx,entry_);
}
Result<ProjectionLease> ProjectionDeviceWrite::seal(uint32_t flag) && {
  if(!entry_ || flag!=1) { entry_.reset(); return failure("nonfinite projection",ErrorCode::validation); }
  return ProjectionLease(std::move(entry_));
}
Result<ProjectionCache> ProjectionCache::create(ZeContext* ctx,size_t limit,size_t live,size_t entries) {
  if(!limit || !live || !entries || entries>16 || live<limit) return failure("invalid projection cache limits");
  auto state=std::make_shared<ProjectionCacheState>(); state->limit=limit; state->max_entries=entries;
  return ProjectionCache(ctx,std::move(state),std::shared_ptr<ProjectionMemory>(new ProjectionMemory(live)));
}
Result<ProjectionLease> ProjectionCache::make_host(ProjectionKey key,VisionGrid grid,std::vector<float> rows) {
  ZERO_ASSIGN(bytes,row_bytes(key,grid));
  if(rows.size()!=bytes/4 || !std::ranges::all_of(rows,[](float x){return std::isfinite(x);})) return failure("invalid projection rows",ErrorCode::validation);
  if(rows.capacity()>SIZE_MAX/4 || key->capacity()>SIZE_MAX-rows.capacity()*4) return failure("projection size overflow",ErrorCode::validation);
  const size_t total=key->capacity()+rows.capacity()*4;
  if(!memory_->reserve(total)) return failure("projection live memory limit exceeded",ErrorCode::validation);
  auto entry=std::make_shared<ProjectionEntry>(); entry->key=std::move(key); entry->grid=grid; entry->host=std::move(rows); entry->charge.memory=memory_; entry->charge.bytes=total;
  return ProjectionLease(std::move(entry));
}
Result<ProjectionHostWrite> ProjectionCache::make_host_write(ProjectionKey key,VisionGrid grid) {
  ZERO_ASSIGN(bytes,row_bytes(key,grid));
  if(key->capacity()>SIZE_MAX-bytes) return failure("projection size overflow",ErrorCode::validation);
  const size_t total=key->capacity()+bytes;
  if(!memory_->reserve(total)) return failure("projection live memory limit exceeded",ErrorCode::validation);
  auto entry=std::make_shared<ProjectionEntry>(); entry->key=std::move(key); entry->grid=grid; entry->charge.memory=memory_; entry->charge.bytes=total;
  entry->host_count=bytes/4; entry->host_write=std::make_unique<float[]>(entry->host_count);
  return ProjectionHostWrite(std::move(entry));
}
Result<ProjectionDeviceWrite> ProjectionCache::make_device(ProjectionKey key,VisionGrid grid) {
  if(!context_) return failure("device projection needs a context");
  ZERO_ASSIGN(bytes,row_bytes(key,grid));
  if(key->capacity()>SIZE_MAX-bytes) return failure("projection size overflow",ErrorCode::validation);
  const size_t total=key->capacity()+bytes;
  if(!memory_->reserve(total)) return failure("projection live memory limit exceeded",ErrorCode::validation);
  auto entry=std::make_shared<ProjectionEntry>(); entry->key=std::move(key); entry->grid=grid; entry->charge.memory=memory_; entry->charge.bytes=total;
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context_,bytes,ZeMemory::device_unfilled)); entry->device=std::move(buffer);
  return ProjectionDeviceWrite(std::move(entry));
}
ProjectionLease ProjectionCache::lookup(std::span<const uint8_t> key) const {
  std::lock_guard lock(state_->mutex);
  for(const auto& item:state_->lru) if(same(key,*item.entry_->key)) return item;
  return {};
}
Status ProjectionCache::publish(std::span<const ProjectionLease> entries) {
  std::lock_guard lock(state_->mutex);
  for(const auto& entry:entries) {
    if(!entry || entry.entry_->charge.memory!=memory_) return failure("projection belongs to another cache",ErrorCode::validation);
    for(const auto& existing:state_->lru) if(same(*entry.entry_->key,*existing.entry_->key) && entry.entry_!=existing.entry_)
      return failure("conflicting projection key",ErrorCode::validation);
  }
  for(size_t i=0;i<entries.size();++i) for(size_t j=i+1;j<entries.size();++j)
    if(entries[i].entry_!=entries[j].entry_ && same(*entries[i].entry_->key,*entries[j].entry_->key))
      return failure("conflicting projection key",ErrorCode::validation);
  for(const auto& entry:entries) {
    auto found=std::find_if(state_->lru.begin(),state_->lru.end(),[&](const auto& e){return e.entry_==entry.entry_;});
    if(found!=state_->lru.end()) { state_->lru.splice(state_->lru.begin(),state_->lru,found); continue; }
    if(entry.bytes()>state_->limit) continue;
    while(state_->lru.size()>=state_->max_entries || state_->used>state_->limit-entry.bytes()) {
      state_->used-=state_->lru.back().bytes(); state_->lru.pop_back();
    }
    state_->lru.push_front(entry); state_->used+=entry.bytes();
  }
  return {};
}
void ProjectionCache::clear() { std::lock_guard lock(state_->mutex); state_->lru.clear(); state_->used=0; }
ProjectionCacheStats ProjectionCache::stats() const { std::lock_guard lock(state_->mutex); return {state_->lru.size(),state_->used}; }
}
