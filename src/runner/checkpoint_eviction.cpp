#include "runner/checkpoint_budget.hpp"
#include "serve/eviction_policy.hpp"

#include <algorithm>
#include <chrono>

namespace zero {
uint64_t CheckpointBudget::now_ms() {
  using namespace std::chrono;
  return uint64_t(duration_cast<milliseconds>(steady_clock::now().time_since_epoch()).count());
}

void CheckpointBudget::restored(const Checkpoint& entry,double ms) {
  if (policy_==serve::EvictionPolicy::global_lru) return;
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
  using enum serve::EvictionPolicy;
  struct Group {
    Entry entry;
    std::vector<Slot> slots;
    serve::EvictionCandidate score;
    uint64_t last_eviction=0;
  };
  std::vector<Group> groups;
  const auto* kept=kept_anchor();
  for(const auto& ref:references_) {
    auto entry=ref.entry.lock();
    if (!entry) continue;
    auto it=std::ranges::find_if(groups,[&](const Group& group){return group.entry==entry;});
    if (it==groups.end()) {
      groups.push_back({std::move(entry),{},{}});
      groups.back().score.anchor=groups.back().entry.get()==kept;
      it=std::prev(groups.end());
    }
    it->slots.push_back(ref.slot);
    if (policy_==recurrent_rebuild) {
      it->score.last_used_ms=std::max(it->score.last_used_ms,ref.last_ms);
    } else if (ref.hits>it->score.hits) {
      it->score.hits=ref.hits;
      it->score.last_used_ms=ref.last_ms;
      it->score.restore_ms=ref.restore_ms;
      it->last_eviction=ref.last_eviction;
    }
  }

  const auto now=now_ms();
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
      if (policy_==recent_session) {
        if (score.hits) score.session_preference_until_ms=score.last_used_ms+30000;
        // Within each preference class retain the store's recency order.
        score.last_used_ms=0;
        candidates.push_back(score);
        continue;
      }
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
      if (policy_==recurrent_rebuild && !entry.whole.empty()) score.rebuild_ms=score.replay_ms;
    }
    candidates.push_back(score);
  }
  if (optional) for(size_t i=0;i<groups.size();++i)
    if (!groups[i].entry->retention.optional) candidates[i].hard_pinned=true;
  const auto choice=serve::select_eviction(candidates,{policy_,now,30000,true});
  if (!choice) return false;
  const auto remove=[&](Group& victim) {
    ++evictions_;
    const auto* address=victim.entry.get();
    victim.entry.reset();
    std::erase_if(references_,[&](const auto& ref){return ref.address==address;});
    for (const auto slot:victim.slots) evict(slot,address);
  };
  if (*choice) remove(groups[**choice]);
  else {
    std::vector<const Checkpoint*> eligible;
    for (const auto& group:groups)
      eligible.push_back(group.score.hard_pinned?nullptr:group.entry.get());
    const auto victims=collective(eligible,kept);
    if (victims.empty()) return false;
    for (auto i:victims) remove(groups[i]);
  }
  reconcile();
  return true;
}
}
