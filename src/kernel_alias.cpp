#include "kernel_alias.hpp"

#include <algorithm>

namespace zero {
namespace {
struct Lifetime {
  uint32_t buffer;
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
}

std::unordered_map<uint32_t, uint32_t> plan_aliases(
    std::span<const std::vector<AliasUse>> dispatches,
    const std::unordered_map<uint32_t, uint64_t>& candidates) {
  const auto depths = schedule(dispatches);
  std::unordered_map<uint32_t, Lifetime> lifetimes;
  std::vector<uint32_t> order;
  for (size_t i = 0; i < dispatches.size(); ++i)
    for (const auto& use : dispatches[i]) {
      if (!candidates.contains(use.buffer)) continue;
      auto& life = lifetimes.try_emplace(use.buffer, Lifetime{use.buffer}).first->second;
      if (!life.used) {
        life.used = true;
        life.first = i;
        life.first_depth = depths[i];
        order.push_back(use.buffer);
      }
      if (life.first == i) life.written_first |= use.writes;
      life.last = i;
      life.last_depth = std::max(life.last_depth, depths[i]);
    }
  struct Slot { uint32_t owner; uint64_t bytes; size_t last; uint32_t last_depth; };
  std::vector<Slot> slots;
  std::unordered_map<uint32_t, uint32_t> result;
  for (const auto id : order) {
    const auto& life = lifetimes.at(id);
    if (!life.written_first) continue;
    const uint64_t bytes = candidates.at(id);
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
      result[id] = id;
      slots.push_back({id, bytes, life.last, life.last_depth});
    }
  }
  return result;
}
}
