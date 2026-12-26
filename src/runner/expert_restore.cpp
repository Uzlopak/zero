#include "runner/expert_cache.hpp"
#include "runner/expert_resident.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>

namespace zero {
// A list that cannot be written costs only reads after the next start, so it is reported and no more.
void ExpertCache::list() {
  unlisted_=false;
  if (auto written=remember(); !written)
    std::fprintf(stderr,"Expert list not written: %s\n",written.error().message.c_str());
}

// Lists every owner with its score. Runs between submissions, on the monitor's thread too.
Status ExpertCache::remember() {
  const auto stores=uint32_t(stores_.size());
  std::vector<ResidentExpert> held;
  for (uint32_t i=0;i<stores;++i) {
    auto& store=stores_[i];
    // Owners by slot, then each member's scores by expert.
    std::vector<uint32_t> state(size_t(store.members)*512);
    ZERO_CHECK(ctx_.copy_beside(state.data(),store.state.mapped(),state.size()*sizeof(uint32_t)));
    std::vector<float> scores(size_t(store.members)*256);
    std::memcpy(scores.data(),state.data()+scores.size(),scores.size()*sizeof(float));
    for (uint32_t slot=0;slot<std::min(store.valid,store.loaded);++slot) {
      const uint32_t code=state[slot];
      if (!code || code==UINT32_MAX) continue;
      const uint32_t member=(code-1)/256,expert=(code-1)%256;
      held.push_back({member*stores+i,expert,scores[member*256+expert]});
    }
  }
  if (held.empty()) return {};  // an earlier list says more
  return write_residents(policy_.resident_path,layers_,n_,held);
}

// Reads `ids`, experts of one layer, into those slots of its store.
Status ExpertCache::load(Store& store,uint32_t layer,std::span<const uint32_t> ids,std::span<const uint32_t> slots) {
  if (place_) {
    ZeDmaWrites writes;
    const auto placed=[&]()->Status {
      for (size_t j=0;j<ids.size();++j) {
        targets_[j].clear();
        for (size_t p=0;p<3;++p) {
          const size_t bytes=p==2?dn_:gu_;
          ZERO_CHECK(writes.append(*store.backing[p],slots[j]*bytes,bytes,targets_[j]));
        }
      }
      return place_(layer,ids,std::span(targets_).first(ids.size()));
    }();
    // End all CPU access before the GPU may read, also on a read error.
    ZERO_CHECK(writes.finish());
    return placed;
  }
  ZERO_CHECK(fill_(layer,ids,{staging_.data<uint8_t>(),staging_.size()}));
  for (size_t j=0;j<ids.size();++j) {
    const uint8_t* record=staging_.data<uint8_t>()+j*(2*size_t(gu_)+dn_);
    ZERO_CHECK(ctx_.copy(store.gate.data<uint8_t>()+slots[j]*size_t(gu_),record,gu_));
    ZERO_CHECK(ctx_.copy(store.up.data<uint8_t>()+slots[j]*size_t(gu_),record+gu_,gu_));
    ZERO_CHECK(ctx_.copy(store.down.data<uint8_t>()+slots[j]*size_t(dn_),record+2*size_t(gu_),dn_));
  }
  return {};
}

// Loads the listed experts with the best scores into the empty cache, before the first batch.
Status ExpertCache::restore() {
  if (policy_.resident_path.empty()) return {};
  auto listed=read_residents(policy_.resident_path,layers_,n_);
  if (!listed) return {};  // none yet, or of no use
  std::stable_sort(listed->begin(),listed->end(),[](const auto& a,const auto& b){return a.score>b.score;});
  const auto stores=uint32_t(stores_.size());
  ZERO_ASSIGN(free,policy_.available());
  // The reserve stays free; what else fits is shared between the stores.
  const uint64_t reserve=uint64_t(policy_.memory_reserve_mib)<<20;
  const uint64_t fits=free>reserve?(free-reserve)/(2*uint64_t(gu_)+dn_)/stores:0;
  for (uint32_t i=0;i<stores;++i) {
    auto& store=stores_[i];
    const auto room=size_t(std::min<uint64_t>(slots_in(store,capacity_),fits));
    std::vector<ResidentExpert> kept;
    for (const auto& e:*listed) if (e.layer%stores==i && kept.size()<room) kept.push_back(e);
    if (kept.empty()) continue;
    for (size_t p=0;p<3;++p) ZERO_CHECK(store.backing[p]->commit_unfilled(kept.size()*size_t(p==2?dn_:gu_)));
    std::vector<uint32_t> state(size_t(store.members)*512);
    std::vector<float> scores(size_t(store.members)*256);
    // The reader takes one layer's experts at a time.
    for (uint32_t member=0;member<store.members;++member) {
      std::vector<uint32_t> ids,slots;
      for (uint32_t slot=0;slot<kept.size();++slot) {
        const auto& e=kept[slot];
        if (e.layer!=member*stores+i) continue;
        ids.push_back(e.expert);
        slots.push_back(slot);
        state[slot]=member*256+e.expert+1;
        scores[member*256+e.expert]=e.score;
      }
      if (!ids.empty()) ZERO_CHECK(load(store,member*stores+i,ids,slots));
    }
    std::memcpy(state.data()+scores.size(),scores.data(),scores.size()*sizeof(float));
    // Owners are published only once their weights are in place.
    ZERO_CHECK(ctx_.copy(store.state.mapped(),state.data(),state.size()*sizeof(uint32_t)));
    store.loaded=uint32_t(kept.size());
    loads_->loaded.fetch_add(kept.size(),std::memory_order_relaxed);
  }
  // What was loaded counts as used now, so that memory pressure releases it like anything else.
  if (loads_->loaded.load()) {
    std::lock_guard lock(mutex_);
    last_use_=policy_.now();
  }
  return {};
}
}
