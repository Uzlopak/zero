#include "runner/expert_cache.hpp"
#include <bitset>

namespace zero {
Status ExpertCache::allocate_planes(Store& store,uint32_t capacity,bool scratch) {
  size_t index=0;
  for (auto* plane:{&store.gate,&store.up,&store.down}) {
    const size_t bytes=size_t(capacity)*(plane==&store.down?dn_:gu_);
    if (scratch && !direct()) {
      ZERO_ASSIGN(buffer,ZeBuffer::create(ctx_,bytes,ZeMemory::device_unfilled));
      *plane=std::move(buffer);
    } else {
      ZERO_ASSIGN(memory,ZePagedMemory::create(ctx_,bytes,direct()));
      // One binding page keeps each recorded base address visible to the
      // driver. Overflow scratch may use any logical row on the first miss.
      ZERO_CHECK(memory->commit_unfilled(scratch?bytes:1));
      ZERO_ASSIGN(view,ZeBuffer::view(memory->buffer(),0,bytes));
      *plane=std::move(view);
      store.backing[index++]=std::move(memory);
    }
    plane->mark_weights();
  }
  return {};
}

Status ExpertCache::place(uint32_t layer,std::span<const uint32_t> ids) {
  const auto* mail=mail_.data<uint32_t>();
  std::array<bool,256> seen{};
  std::bitset<size_t(expert_pool_members)*256> owned;
  auto& own=store(layer);
  ZeDmaWrites writes;
  auto prepare=[&]()->Status {
    for (size_t j=0;j<ids.size();++j) {
      const auto slot=mail[2+j]>>16;
      const auto id=ids[j];
      if (id>=n_ || seen[id] || slot>slots_in(own,limit_) || (slot && owned[slot-1]))
        return failure("invalid direct expert destination",ErrorCode::validation);
      seen[id]=true;
      if (slot) owned[slot-1]=true;
      auto& target=targets_[j];
      target.clear();
      // One-based slots are persistent. Overflow has no slot and goes
      // straight to its logical expert row in the shared layer workspace.
      auto& planes=slot?own.backing:scratch_.backing;
      const size_t row=slot?slot-1:id;
      for (size_t p=0;p<3;++p) {
        const size_t bytes=p==2?dn_:gu_;
        ZERO_CHECK(writes.append(*planes[p],row*bytes,bytes,target));
      }
    }
    return {};
  };
  auto status=prepare();
  if (status) status=place_(layer,ids,std::span(targets_).first(ids.size()));
  // End all CPU access before the host signals the GPU, also on read error.
  ZERO_CHECK(writes.finish());
  return status;
}
}
