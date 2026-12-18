#pragma once
#include "runner/disk_cache.hpp"
#include <ctime>

namespace zero {
struct DiskEntry {
  uint64_t identity, bytes;
  std::vector<uint32_t> tokens;
  std::string path;
  timespec used;
};

// The caller serializes access to the index. The writer alone uses the staging file.
struct DiskFiles {
  ~DiskFiles();
  [[nodiscard]] Status open(const std::string& path, uint64_t limit);
  [[nodiscard]] Status publish(uint64_t identity, const Checkpoint& entry);
  [[nodiscard]] Result<DiskCache::Entry> load(size_t index, const HostAlloc& memory);
  [[nodiscard]] Status trim(uint64_t incoming);
  int directory=-1;
  std::string root, staging;
  uint64_t max_bytes=0, bytes=0;
  std::vector<DiskEntry> entries;
  std::shared_ptr<CheckpointMetrics> metrics;
};
}
