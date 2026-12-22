// Streamed writes: the caller's buffers go to the files 16 MiB at a time and are published exactly as a spilled
// checkpoint is. No heap snapshot of the entry is made.
#include "runner/disk_cache_files.hpp"

#include <algorithm>
#include <unistd.h>

namespace zero {
Status DiskCache::store(uint64_t identity, const StreamCheckpoint& entry) {
  constexpr size_t staging_bytes=16u<<20;
  auto& state=*state_;
  WriteJob job{identity,{entry.tokens,entry.draft_position,entry.end,{},entry.whole},{},{}};
  {
    std::lock_guard lock(state.files.mutex);
    // One write at a time across all slots: a capture while another is pending or running is not written.
    if (state.storing || state.pending || entry.tokens.size()<state.files.policy.min_tokens ||
        entry.bytes()>state.files.max_bytes || state.held(identity,entry.tokens))
      return {};
    for (const auto& segment:entry.segments) {
      const SegmentKey origin=segment.origin;
      if (state.files.removed.contains(origin) && !origin.expired()) return {};
      job.segments.push_back({state.files.stored(origin,segment.from,segment.to),segment,origin});
    }
    state.storing=true;
  }
  auto staging=HostBytes::create(staging_bytes);
  Status saved=staging?state.files.write(job,staging->span()):Status(std::unexpected(staging.error()));
  unlink(state.files.staging.c_str());
  std::lock_guard lock(state.files.mutex);
  state.storing=false;
  state.changed.notify_all();
  return saved;
}
}
