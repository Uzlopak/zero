#pragma once
#include "core/status.hpp"

namespace zero {
inline constexpr uint64_t minimum_sequence_free_bytes=uint64_t(1)<<30;
struct MemoryBudget {
  uint64_t host=0;
  std::optional<uint64_t> cgroup;
  uint64_t available() const { return cgroup && *cgroup<host ? *cgroup : host; }
};
[[nodiscard]] Result<MemoryBudget> memory_budget(const std::string& meminfo="/proc/meminfo",
    const std::string& membership="/proc/self/cgroup",const std::string& mounts="/proc/self/mountinfo");
// Bytes of memory that can still be taken. The integrated GPU's memory is the system's: this is MemAvailable plus
// GPUReclaim, freed GPU pages the driver keeps pooled and gives back under pressure.
[[nodiscard]] Result<uint64_t> available_memory();
}
