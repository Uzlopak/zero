#pragma once
#include "runner/disk_cache.hpp"
#include "runner/disk_cache_format.hpp"
#include <condition_variable>
#include <ctime>
#include <map>
#include <mutex>
#include <optional>
#include <set>
#include <pthread.h>

namespace zero {
struct DiskEntry {
  uint64_t identity, bytes;  // of the state file alone
  std::vector<uint32_t> tokens;
  std::string path;
  timespec used;
  std::vector<SegmentRef> segments;
};
struct DiskSegment {
  uint64_t bytes=0;
  uint32_t users=0;  // states naming it
};
using SegmentKey=std::weak_ptr<const Segment>;
// A segment of a write: the file that already holds it, or its rows.
struct WriteSegment {
  std::optional<SegmentRef> file;
  StreamSegment rows;
  SegmentKey origin;
};
struct WriteJob {
  uint64_t identity=0;
  StreamCheckpoint state;  // its segments are unused
  std::vector<WriteSegment> segments;
  std::vector<uint32_t> replaces;
};

// The mutex protects the index, the pending job and what is known about segments. File I/O is outside it.
// Only the writer, or a running store(), writes files after startup.
struct DiskFiles {
  mutable std::mutex mutex;
  ~DiskFiles();
  [[nodiscard]] Status open(const std::string& path, uint64_t limit);  // disk_cache_scan.cpp
  // Writes the segments with no file, then the state; disk_cache_write.cpp.
  [[nodiscard]] Status write(const WriteJob&, std::span<uint8_t> staging);
  [[nodiscard]] Result<DiskCache::Entry> load(const DiskEntry&, const HostAlloc& memory);  // disk_cache_load.cpp
  // Under the mutex:
  void erase(size_t index, bool eviction);  // the state and the segments only it named
  void trim(const std::string& keep);
  void expire();  // drops what was last used longer ago than the policy allows
  void use(size_t index);  // marks it used now and newest
  [[nodiscard]] bool room_for(uint64_t bytes);  // without the lock; says so once when there is none
  [[nodiscard]] std::optional<SegmentRef> stored(const SegmentKey&, uint32_t from, uint32_t to) const;
  std::string segment_path(uint64_t id) const;
  void report_damaged(const std::string& file) const;
  int directory=-1;
  std::string given;  // The directory as the user named it; root addresses it through its descriptor.
  std::string root, staging;
  uint64_t max_bytes=0, bytes=0;
  std::vector<DiskEntry> entries;  // least recently used first
  std::map<uint64_t,DiskSegment> segments;
  std::map<SegmentKey,SegmentRef,std::owner_less<SegmentKey>> known;
  std::set<SegmentKey,std::owner_less<SegmentKey>> removed;  // rows of a removed conversation: never written again
  std::shared_ptr<CheckpointMetrics> metrics;
  DiskPolicy policy;
  bool full=false;  // the last write was refused for space; only the writer touches it
};

// At most one write at a time: the pending spill (written by the worker) or a store() on its caller's thread.
struct DiskCache::State {
  std::condition_variable changed;
  pthread_t worker{};
  bool running=false, closing=false, storing=false;
  std::optional<WriteJob> pending;
  Entry readable;  // the pending entry, when the job holds all its rows
  std::vector<DiskRemoved> gone;
  DiskFiles files;
  Status last;
  void run();
  // Under files.mutex:
  [[nodiscard]] bool held(uint64_t identity, std::span<const uint32_t> tokens) const;
  [[nodiscard]] Result<bool> queue(std::unique_lock<std::mutex>&, uint64_t identity, const Checkpoint&, uint64_t headroom,
                             std::span<const uint32_t> replaces, bool wait);
};
}
