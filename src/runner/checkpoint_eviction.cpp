#include "runner/checkpoint_budget.hpp"
#include "serve/eviction_policy.hpp"

#include <algorithm>
#include <chrono>

namespace zero {
namespace {
uint64_t now_ms() {
  using namespace std::chrono;
  return uint64_t(duration_cast<milliseconds>(steady_clock::now().time_since_epoch()).count());
}

// Slices can have distinct addresses but one backing allocation. Count it
// only if the entire owner disappears when the last membership is removed.
size_t yield_bytes(const Checkpoint& entry) {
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
}

void CheckpointBudget::restored(const Checkpoint& entry,double ms) {
  if (!replay_ms_) return;
  // A probe is not a hit. Count only successful applications and keep
  // sibling memberships synchronized if the oldest one leaves its slot.
  uint64_t hits=0;
  double average=0;
  for (const auto& ref:references_) if (ref.address==&entry && ref.hits>hits) {
    hits=ref.hits;
    average=ref.restore_ms;
  }
  const auto now=now_ms();
  for(auto& ref:references_) if(ref.address==&entry) {
    ref.hits=hits+1;
    ref.last_ms=now;
    ref.last_eviction=evictions_;
    ref.restore_ms=average+(ms-average)/double(ref.hits);
  }
}

bool CheckpointBudget::evict_ranked(const Evict& evict,bool optional_only) {
  struct Group {
    Entry entry;
    std::vector<Slot> slots;
    serve::EvictionCandidate score;
    uint64_t last_eviction=0;
  };
  std::vector<Group> groups;
  for(const auto& ref:references_) {
    auto entry=ref.entry.lock();
    if (!entry) continue;
    auto it=std::ranges::find_if(groups,[&](const Group& group){return group.entry==entry;});
    if (it==groups.end()) {
      groups.push_back({std::move(entry),{},{}});
      it=std::prev(groups.end());
    }
    it->slots.push_back(ref.slot);
    if (ref.hits>it->score.hits) {
      it->score.hits=ref.hits;
      it->score.last_used_ms=ref.last_ms;
      it->score.restore_ms=ref.restore_ms;
      it->last_eviction=ref.last_eviction;
    }
  }

  std::vector<serve::EvictionCandidate> candidates;
  bool optional=false;
  for(auto& group:groups) {
    auto& score=group.score;
    const auto& entry=*group.entry;
    // The local group has one temporary reference in addition to the
    // slot stores. An admission reader or in-flight restore owns more.
    if (group.entry.use_count()!=long(group.slots.size()+1) || protected_entry(entry) ||
        (optional_only && !entry.retention.optional)) {
      score.hard_pinned=true;
    } else {
      score.reclaimable_bytes=yield_bytes(entry);
      if (score.reclaimable_bytes && entry.retention.optional) optional=true;
      // Time decay alone leaves every old hit ahead of every new entry.
      // Drop the bonus after two pool turnovers without another restore.
      if (score.hits && evictions_-group.last_eviction>=2*groups.size()) {
        score.hits=score.last_used_ms=0;
        for (auto& ref:references_) if (ref.address==&entry) ref.hits=0;
      }
      size_t ancestor=0;
      for(const auto& peer:groups) {
        const auto n=peer.entry->tokens.size();
        // A single restore followed by a longer turn is ordinary forward
        // progress. Leave this ancestor in LRU order until it is reused.
        if (score.hits==1 && n>entry.tokens.size() &&
            std::ranges::equal(entry.tokens,std::span(peer.entry->tokens).first(entry.tokens.size())))
          score.hits=score.last_used_ms=0;
        if (peer.entry!=group.entry && n>ancestor && n<=entry.tokens.size() &&
            std::ranges::equal(peer.entry->tokens,std::span(entry.tokens).first(n))) ancestor=n;
      }
      score.replay_ms=double(entry.tokens.size()-ancestor)*replay_ms_;
    }
    candidates.push_back(score);
  }
  if (optional) for(size_t i=0;i<groups.size();++i)
    if (!groups[i].entry->retention.optional) candidates[i].hard_pinned=true;
  const auto choice=serve::select_eviction(candidates,{serve::EvictionPolicy::saved_time_per_mib,now_ms(),30000,true});
  if (!choice || !*choice) return false;
  auto& victim=groups[**choice];
  ++evictions_;
  const auto* address=victim.entry.get();
  auto slots=std::move(victim.slots);
  groups.clear();
  std::erase_if(references_,[&](const auto& ref){return ref.address==address;});
  for (const auto slot:slots) evict(slot,address);
  reconcile();
  return true;
}
}
