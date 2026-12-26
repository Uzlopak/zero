#pragma once
#include <atomic>
#include <cstdint>

namespace zero {
// The scheduler, disk writer and monitoring requests can run concurrently.
struct CheckpointMetrics {
  struct Restores {
    std::atomic<uint64_t> count{},bytes{},nanoseconds{};
    void record(uint64_t copied,uint64_t elapsed) {
      bytes+=copied;
      nanoseconds+=elapsed;
      ++count;
    }
  };
  Restores local,shared,pending,disk,start;  // start: --start-cache-dir
  std::atomic<uint64_t> ram_evictions{},disk_evictions{},disk_read_bytes{},disk_written_bytes{};
  // After a reply: queued, skipped because a write was busy, and the time on the slot.
  std::atomic<uint64_t> write_throughs{},write_throughs_skipped{},write_through_nanoseconds{};
};
}
