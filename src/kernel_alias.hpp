#pragma once

#include <cstdint>
#include <span>
#include <unordered_map>
#include <vector>

namespace zero {
struct AliasUse {
  uint32_t buffer;
  bool writes;
};

// A transient must be written on first use. Shared lifetimes are disjoint in
// registration order and dependency depth, so reuse preserves parallelism.
// Compact planning also considers larger owners registered later. Each entry
// maps the logical buffer to the owner whose storage backs its descriptors.
std::unordered_map<uint32_t, uint32_t> plan_aliases(
    std::span<const std::vector<AliasUse>> dispatches,
    const std::unordered_map<uint32_t, uint64_t>& candidates, bool compact = false);

bool run_kernel_alias_tests();
}
