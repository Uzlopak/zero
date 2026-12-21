// Streamed writes: the caller's buffers go to the staging file 16 MiB at a time, then the file is published
// exactly as a spilled checkpoint is. No heap snapshot of the entry is made.
#include "runner/disk_cache_files.hpp"

#include <unistd.h>

namespace zero {
Status DiskCache::store(uint64_t identity, const StreamCheckpoint& entry) {
  constexpr size_t staging_bytes=16u<<20;
  auto& state=*state_;
  {
    std::lock_guard lock(state.files.mutex);
    // One write at a time across all slots: a capture while another is pending or running is not written.
    if (state.storing || state.pending || entry.bytes()>state.files.max_bytes || state.held(identity,entry.tokens))
      return {};
    state.storing=true;
  }
  auto staging=HostBytes::create(staging_bytes);
  Status saved=staging?write_checkpoint_stream(state.files.staging,identity,entry,staging->span())
                      :Status(std::unexpected(staging.error()));
  if (saved) saved=state.files.publish(identity,entry.tokens);
  unlink(state.files.staging.c_str());
  std::lock_guard lock(state.files.mutex);
  state.storing=false;
  state.changed.notify_all();
  return saved;
}
}
