#pragma once
#include "runner/disk_cache.hpp"
#include <condition_variable>
#include <ctime>
#include <mutex>
#include <pthread.h>

namespace zero {
struct DiskEntry {
  uint64_t identity, bytes;
  std::vector<uint32_t> tokens;
  std::string path;
  timespec used;
};

// The mutex protects the index and pending job. File I/O is outside it.
// Only the writer, or a running store(), touches the staging file after startup.
struct DiskFiles {
  std::mutex mutex;
  ~DiskFiles();
  [[nodiscard]] Status open(const std::string& path, uint64_t limit);
  [[nodiscard]] Status publish(uint64_t identity, std::span<const uint32_t> tokens);
  [[nodiscard]] Result<DiskCache::Entry> load(const DiskEntry&, const HostAlloc& memory);
  [[nodiscard]] Status discard(const std::string& path,bool remove_file,bool eviction);
  [[nodiscard]] Status trim(uint64_t incoming);
  int directory=-1;
  std::string given;  // The directory as the user named it; root addresses it through its descriptor.
  std::string root, staging;
  void report_damaged(const std::string& file) const;
  uint64_t max_bytes=0, bytes=0;
  std::vector<DiskEntry> entries;
  std::shared_ptr<CheckpointMetrics> metrics;
};

// At most one write at a time: the pending spill (written by the worker) or a store() on its caller's thread.
struct DiskCache::State {
  std::condition_variable changed;
  pthread_t worker{};
  bool running=false, closing=false, storing=false;
  Entry pending;
  uint64_t model=0;
  DiskFiles files;
  Status last;
  void run();
  [[nodiscard]] bool held(uint64_t identity, std::span<const uint32_t> tokens) const;  // under files.mutex
};
}
