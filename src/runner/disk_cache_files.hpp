#pragma once
#include "runner/disk_cache.hpp"
#include <ctime>
#include <mutex>

namespace zero {
struct DiskEntry {
  uint64_t identity, bytes;
  std::vector<uint32_t> tokens;
  std::string path;
  timespec used;
};

// The mutex protects the index and pending job. File I/O is outside it.
// Only the writer touches the staging file after startup.
struct DiskFiles {
  std::mutex mutex;
  ~DiskFiles();
  [[nodiscard]] Status open(const std::string& path, uint64_t limit);
  [[nodiscard]] Status publish(uint64_t identity, const Checkpoint& entry);
  [[nodiscard]] Result<DiskCache::Entry> load(const DiskEntry&, const HostAlloc& memory);
  [[nodiscard]] Status discard(const std::string& path,bool remove_file,bool eviction);
  [[nodiscard]] Status trim(uint64_t incoming);
  int directory=-1;
  std::string root, staging;
  uint64_t max_bytes=0, bytes=0;
  std::vector<DiskEntry> entries;
  std::shared_ptr<CheckpointMetrics> metrics;
};
}
