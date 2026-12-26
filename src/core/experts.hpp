#pragma once
#include "core/status.hpp"
#include <atomic>
#include <cstdint>

namespace zero {
// 0 keeps cached experts when idle: memory pressure already releases them when something else needs the room.
inline constexpr uint32_t default_eviction_idle_seconds=0;
inline constexpr uint32_t default_expert_cache_core_idle_seconds=3600;
inline constexpr uint32_t default_expert_cache_memory_reserve_mib=2048;
inline constexpr uint32_t default_expert_cache_read_threads=16;
// From this many slots per layer on, the layers share two pools of slots, the even and the odd ones,
// with at most this many layers to a pool.
inline constexpr uint32_t default_expert_pool_min_slots=64;
inline constexpr uint32_t expert_pool_members=20;

[[nodiscard]] inline Status check_expert_read_threads(uint32_t count) {
  // One job per projection for at most 256 experts in a layer.
  if (!count || count>3*256) return failure("--expert-cache-read-threads must be from 1 to 768");
  return {};
}

// Accumulated on the host from miss callbacks, with no extra GPU readback.
struct ExpertReads {
  uint64_t requests=0,experts=0;
};

// The server can scrape these while inference or idle eviction is running.
struct ExpertLoadMetrics {
  explicit ExpertLoadMetrics(uint64_t resident=0):loaded(resident) {}
  std::atomic<uint64_t> loaded,cache_loads{0};
};
}
