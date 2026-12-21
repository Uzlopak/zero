#include "runner/checkpoint_budget.hpp"

#include <algorithm>
#include <tuple>

namespace zero {
// Slices can have distinct addresses but one backing allocation. Count it
// only if the entire owner disappears when the last membership is removed.
size_t CheckpointBudget::yield_bytes(const Checkpoint& entry) {
  struct Block { size_t bytes=0; long refs=0; };
  std::map<std::weak_ptr<const void>,Block,std::owner_less<>> blocks;
  const auto count=[&](std::span<const HostBytes> buffers) {
    for(const auto& buffer:buffers) {
      auto& block=blocks[buffer.backing_owner()];
      block.bytes=buffer.backing_size();
      ++block.refs;
    }
  };
  count(entry.whole);
  for(const auto& segment:entry.segments) if(segment.use_count()==1) {
    count(segment->rows);
    if(segment->device) {
      auto& block=blocks[segment->device];
      block.bytes=segment->device_bytes;
      ++block.refs;
    }
  }
  size_t freed=0;
  for(const auto& [owner,block]:blocks) if(owner.use_count()==block.refs) freed+=block.bytes;
  return freed;
}

// Called only when no individual checkpoint frees storage. Null entries
// exclude pinned or ineligible owners without taking another strong reference.
std::vector<size_t> CheckpointBudget::collective(std::span<const Checkpoint* const> entries,const Checkpoint* kept_anchor) {
  struct Owners {
    long refs=0;
    std::set<size_t> checkpoints;
    void add(size_t i) { ++refs; checkpoints.insert(i); }
  };
  std::map<std::weak_ptr<const void>,Owners,std::owner_less<>> blocks;
  std::map<std::weak_ptr<Segment>,Owners,std::owner_less<>> segments;
  for (size_t i=0;i<entries.size();++i) if (const auto* entry=entries[i]) {
    for (const auto& buffer:entry->whole)
      if (buffer.backing_size()) blocks[buffer.backing_owner()].add(i);
    for (const auto& segment:entry->segments) segments[segment].add(i);
  }
  for (const auto& [weak,owners]:segments) {
    // Each segment holds its slices once, even when many checkpoints
    // share that segment. A live sequence also counts as an outside owner.
    if (weak.use_count()!=owners.refs) continue;
    const auto segment=weak.lock();
    if (!segment) continue;
    const auto record=[&](Owners& block) {
      ++block.refs;
      block.checkpoints.insert_range(owners.checkpoints);
    };
    for (const auto& buffer:segment->rows)
      if (buffer.backing_size()) record(blocks[buffer.backing_owner()]);
    if (segment->device && segment->device_bytes) record(blocks[segment->device]);
  }

  // Keep the protected anchor longest, then minimize required snapshots lost, then total
  // removals. With equal costs prefer the group whose newest member is oldest in the LRU.
  std::vector<size_t> best;
  std::tuple<size_t,size_t,size_t,size_t> priority;
  for (const auto& [weak,owners]:blocks) {
    if (weak.use_count()!=owners.refs) continue;
    const auto& ids=owners.checkpoints;
    size_t anchors=0,required=0;
    for (auto i:ids) {
      anchors+=entries[i]==kept_anchor;
      required+=!entries[i]->retention.optional;
    }
    const auto rank=std::tuple{anchors,required,ids.size(),*ids.rbegin()};
    if (best.empty() || rank<priority) {
      best.assign(ids.begin(),ids.end());
      priority=rank;
    }
  }
  return best;
}
}
