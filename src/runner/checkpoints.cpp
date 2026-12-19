#include "runner/checkpoints.hpp"

#include <algorithm>
#include <new>
#include <unordered_set>

namespace zero {
Result<HostBytes> HostBytes::create(size_t size, const HostAlloc& alloc) {
  HostBytes out;
  if (size && alloc) {
    ZERO_ASSIGN(made,alloc(size));
    out.data_=std::move(made);
  } else {
    out.data_=std::shared_ptr<uint8_t>(new (std::nothrow) uint8_t[size],std::default_delete<uint8_t[]>());
    if (!out.data_) return failure("no host memory for "+std::to_string(size)+" bytes",ErrorCode::internal);
  }
  out.size_=out.backing_size_=size;
  return out;
}

Result<HostBytes> HostBytes::slice(size_t offset, size_t size) const {
  if (offset>size_ || size>size_-offset) return failure("slice outside its bytes",ErrorCode::internal);
  HostBytes out;
  out.data_=std::shared_ptr<uint8_t>(data_,data_.get()+offset);
  out.size_=size;
  out.backing_size_=backing_size_;
  return out;
}

Result<std::vector<HostBytes>> host_block(std::span<const size_t> sizes, const HostAlloc& alloc) {
  size_t total=0;
  for (const size_t size:sizes) total+=size;
  ZERO_ASSIGN(block,HostBytes::create(total,alloc));
  std::vector<HostBytes> out;
  size_t at=0;
  for (const size_t size:sizes) {
    ZERO_ASSIGN(one,block.slice(at,size));
    out.push_back(std::move(one));
    at+=size;
  }
  return out;
}

size_t Segment::bytes() const {
  if (rows.empty()) return pending;
  size_t total=0;
  for (const auto& buffer:rows) total+=buffer.size();
  return total;
}

size_t Checkpoint::bytes() const {
  size_t total=0;
  for (const auto& buffer:whole) total+=buffer.size();
  for (const auto& segment:segments) total+=segment->bytes();
  return total;
}

bool Checkpoint::materialized() const {
  return !tokens.empty() && !segments.empty() &&
         std::ranges::all_of(segments,[](const auto& segment) { return segment && !segment->rows.empty(); });
}

void CheckpointRegistry::remember(uint64_t identity,const Entry& entry) {
  if (!entry || !entry->materialized()) return;
  const std::lock_guard lock(mutex_);
  std::erase_if(entries_,[](const auto& item) { return item.checkpoint.expired(); });
  const auto token=entry->tokens.front();
  for (const auto& [model,first,weak]:entries_)
    if (model==identity && first==token && weak.lock()==entry) return;
  entries_.push_back({identity,token,entry});
}

CheckpointRegistry::Entry CheckpointRegistry::find(uint64_t identity,std::span<const uint32_t> input,size_t beyond) const {
  return lookup(identity,input,beyond,nullptr);
}

size_t CheckpointRegistry::probe(uint64_t identity,SharedCheckpointProbe& view) const {
  if (view.group_!=this || view.identity_!=identity) {
    const auto best=lookup(identity,view.input_,0,&view);
    view.group_=this;
    view.identity_=identity;
    view.boundary_=best?best->tokens.size():0;
  }
  return view.boundary_;
}

CheckpointRegistry::Entry CheckpointRegistry::lookup(uint64_t identity,std::span<const uint32_t> input,
                                                     size_t beyond,SharedCheckpointProbe* view) const {
  if (input.empty()) return {};
  const std::lock_guard lock(mutex_);
  Entry best;
  for (const auto& [model,first,weak]:entries_) {
    if (model!=identity || first!=input.front()) continue;
    if (view && view->readers_.empty()) view->readers_.reserve(entries_.size());
    auto entry=weak.lock();
    // Concurrent eviction can leave this reader as the last owner of a
    // Level Zero host allocation, even for an unrelated prefix.
    if (entry && view) view->readers_.push_back(entry);
    if (!entry || entry->tokens.size()<=beyond || entry->tokens.size()>=input.size()) continue;
    if (!std::ranges::equal(entry->tokens,input.first(entry->tokens.size()))) continue;
    beyond=entry->tokens.size();
    best=std::move(entry);
  }
  return best;
}

size_t CheckpointStore::bytes() const {
  size_t total=0;
  std::unordered_set<const Segment*> seen;
  for (const auto& entry:entries_) {
    for (const auto& buffer:entry->whole) total+=buffer.size();
    for (const auto& segment:entry->segments)
      if (seen.insert(segment.get()).second) total+=segment->bytes();
  }
  return total;
}

bool CheckpointStore::accepts_tail(std::span<const uint32_t> tokens) const {
  if (entries_.size()>=limits_.count) return false;
  for (const auto& entry:entries_) {
    const auto n=std::min(tokens.size(),entry->tokens.size());
    if ((entry->retention.optional || entry->tokens.size()==tokens.size()) &&
        std::ranges::equal(tokens.first(n),std::span(entry->tokens).first(n))) return false;
  }
  return true;
}

const Checkpoint* CheckpointStore::victim() const {
  const auto tail=std::ranges::find_if(entries_,[](const auto& e){return e->retention.optional;});
  return tail!=entries_.end()?tail->get():entries_.empty()?nullptr:entries_.front().get();
}

// Prune only memberships on the exact incoming path. The earliest ancestor,
// turn ends, proven forks and snapshots with other readers are protected.
std::vector<const Checkpoint*> CheckpointStore::redundant(const Checkpoint& incoming) const {
  const auto policy=incoming.retention;
  if (policy.optional || (!policy.interval && !policy.cap)) return {};
  struct Point { const Checkpoint* entry; bool held; };
  std::vector<Point> path;
  for (const auto& entry:entries_) {
    const auto n=entry->tokens.size();
    if (n<incoming.tokens.size() && std::ranges::equal(entry->tokens,std::span(incoming.tokens).first(n)))
      path.push_back({entry.get(),entry.use_count()>1 || entry->retention.fork || entry->end});
  }
  std::ranges::sort(path,{},[](const Point& p){return p.entry->tokens.size();});
  std::vector<const Checkpoint*> remove;
  size_t remaining=path.size()+1;
  for (size_t i=1;i<path.size();++i) {
    if (path[i].held) continue;
    const auto& next=i+1<path.size()?*path[i+1].entry:incoming;
    if (policy.interval && path[i].entry->tokens.size()/policy.interval==next.tokens.size()/policy.interval) {
      remove.push_back(path[i].entry);
      path[i].held=true;
      --remaining;
    }
  }
  for (size_t i=1;i<path.size() && policy.cap && remaining>policy.cap;++i) {
    if (path[i].held) continue;
    remove.push_back(path[i].entry);
    --remaining;
  }
  return remove;
}

bool CheckpointStore::evict() {
  if (entries_.empty()) return false;
  const auto* oldest=victim();
  std::erase_if(entries_,[&](const auto& item){return item.get()==oldest;});
  if (metrics_) ++metrics_->ram_evictions;
  return true;
}

void CheckpointStore::drop(const Segment* lost) {
  std::erase_if(entries_,[&](const auto& entry) {
    return std::ranges::any_of(entry->segments,[&](const auto& segment) { return segment.get()==lost; });
  });
}

void CheckpointStore::add(std::shared_ptr<const Checkpoint> added) {
  if (!limits_.bytes || !limits_.count || added->bytes()>limits_.bytes) return;
  if (added->retention.optional && (!accepts_tail(added->tokens) || bytes()>limits_.bytes-added->bytes())) return;
  const auto remove=redundant(*added);
  std::erase_if(entries_,[&](const auto& entry) {
    if (std::ranges::contains(remove,entry.get())) return true;
    const auto& old=entry->tokens;
    if (old==added->tokens) return true;
    return added->end && entry->end && old.size()<added->tokens.size() &&
           std::ranges::equal(old,std::span(added->tokens).first(old.size()));
  });
  entries_.push_back(std::move(added));
  while (entries_.size()>limits_.count || bytes()>limits_.bytes) evict();
}

std::shared_ptr<const Checkpoint> CheckpointStore::find(std::span<const uint32_t> input, size_t beyond, size_t* touched) {
  std::vector<std::shared_ptr<const Checkpoint>> path;
  std::erase_if(entries_,[&](const auto& entry) {
    const auto& tokens=entry->tokens;
    if (tokens.empty() || tokens.size()>=input.size() || !std::ranges::equal(tokens,input.first(tokens.size())))
      return false;
    path.push_back(entry);
    return true;
  });
  std::ranges::sort(path,{},[](const auto& entry) { return entry->tokens.size(); });
  entries_.insert(entries_.end(),path.begin(),path.end());
  if (touched) *touched=path.size();
  if (path.empty() || path.back()->tokens.size()<=beyond) return {};
  return path.back();
}
}
