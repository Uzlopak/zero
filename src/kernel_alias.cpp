#include "kernel_alias.hpp"

#include <algorithm>

namespace zero {
namespace {
struct Lifetime {
  uint32_t buffer;
  uint64_t bytes;
  size_t first = 0, last = 0;
  uint32_t first_depth = 0, last_depth = 0;
  bool written_first = false, used = false;
};

// The depth schedule of KernelBatch::record: a read follows earlier writes, a
// write follows earlier reads and writes.
std::vector<uint32_t> schedule(std::span<const std::vector<AliasUse>> dispatches) {
  struct Access { uint32_t read_after = 0, write_after = 0; };
  std::unordered_map<uint32_t, Access> after;
  std::vector<uint32_t> depths(dispatches.size());
  for (size_t i = 0; i < dispatches.size(); ++i) {
    for (const auto& use : dispatches[i]) {
      const auto& last = after[use.buffer];
      depths[i] = std::max(depths[i], use.writes ? std::max(last.write_after, last.read_after)
                                                 : last.write_after);
    }
    for (const auto& use : dispatches[i]) {
      auto& next = use.writes ? after[use.buffer].write_after : after[use.buffer].read_after;
      next = std::max(next, depths[i] + 1);
    }
  }
  return depths;
}

using Owners = std::unordered_map<uint32_t,uint32_t>;

// A later, larger buffer can back an earlier lifetime. Check both neighbors
// in registration order and dependency depth before inserting into a slot.
Owners pack_by_size(std::vector<const Lifetime*> order, uint64_t& capacity) {
  std::stable_sort(order.begin(),order.end(),[](auto* a,auto* b){ return a->bytes>b->bytes; });
  struct Slot { const Lifetime* owner; std::vector<const Lifetime*> uses; };
  std::vector<Slot> slots;
  Owners owners;
  for (const auto* life : order) {
    // Slots were opened in decreasing size. Prefer the smallest possible fit.
    auto slot=slots.rbegin();
    for (; slot!=slots.rend(); ++slot) {
      auto& used=slot->uses;
      auto next=std::ranges::lower_bound(used,life->first,{},&Lifetime::first);
      if (next!=used.end() && (life->last>=(*next)->first || life->last_depth>=(*next)->first_depth)) continue;
      if (next!=used.begin()) {
        const auto* prev=*std::prev(next);
        if (prev->last>=life->first || prev->last_depth>=life->first_depth) continue;
      }
      used.insert(next,life);
      owners.emplace(life->buffer,slot->owner->buffer);
      break;
    }
    if (slot==slots.rend()) {
      slots.push_back({life,{life}});
      owners.emplace(life->buffer,life->buffer);
      capacity+=life->bytes;
    }
  }
  return owners;
}
}

std::unordered_map<uint32_t, uint32_t> plan_aliases(
    std::span<const std::vector<AliasUse>> dispatches,
    const std::unordered_map<uint32_t, uint64_t>& candidates, bool compact) {
  const auto depths = schedule(dispatches);
  std::unordered_map<uint32_t, Lifetime> lifetimes;
  std::vector<const Lifetime*> order;
  for (size_t i = 0; i < dispatches.size(); ++i)
    for (const auto& use : dispatches[i]) {
      auto candidate=candidates.find(use.buffer);
      if (candidate==candidates.end()) continue;
      auto& life = lifetimes.try_emplace(use.buffer, Lifetime{use.buffer,candidate->second}).first->second;
      if (!life.used) {
        life.used = true;
        life.first = i;
        life.first_depth = depths[i];
        order.push_back(&life);
      }
      if (life.first == i) life.written_first |= use.writes;
      life.last = i;
      life.last_depth = std::max(life.last_depth, depths[i]);
    }
  struct Slot { uint32_t owner; uint64_t bytes; size_t last; uint32_t last_depth; };
  std::vector<Slot> slots;
  std::unordered_map<uint32_t, uint32_t> result;
  std::erase_if(order,[](auto* life){ return !life->written_first; });
  uint64_t capacity=0;
  for (const auto* interval : order) {
    const auto& life=*interval;
    const auto id=life.buffer;
    const uint64_t bytes=life.bytes;
    // The tightest fit, then the most recently freed: its lines are warmest.
    Slot* best = nullptr;
    for (auto& slot : slots) {
      if (slot.bytes < bytes || slot.last >= life.first || slot.last_depth >= life.first_depth) continue;
      if (!best || slot.bytes < best->bytes || (slot.bytes == best->bytes && slot.last > best->last))
        best = &slot;
    }
    if (best) {
      result[id] = best->owner;
      best->last = life.last;
      best->last_depth = life.last_depth;
    } else {
      capacity+=bytes;
      result[id] = id;
      slots.push_back({id, bytes, life.last, life.last_depth});
    }
  }
  if (compact) {
    uint64_t packed_capacity=0;
    auto packed=pack_by_size(std::move(order),packed_capacity);
    if (packed_capacity<capacity) return packed;
  }
  return result;
}
}
