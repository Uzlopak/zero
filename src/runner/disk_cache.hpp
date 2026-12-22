#pragma once
#include "runner/checkpoints.hpp"
#include "runner/checkpoint_stream.hpp"

namespace zero {
// One conversation in the directory: states whose tokens extend one another. `tokens` are the longest's.
struct DiskRow {
  uint64_t identity=0, bytes=0;  // bytes: what removing the row frees
  std::vector<uint32_t> tokens;
  int64_t used=0;  // seconds since the epoch
};
struct DiskRemoved {
  uint64_t identity=0;
  std::vector<uint32_t> tokens;
};

// What bounds the directory besides its size. The functions are the clock and the filesystem, for tests.
struct DiskPolicy {
  int64_t max_age=0;              // seconds since last use after which a state goes; 0: never
  uint64_t keep_free=1ull<<30;    // bytes a write must leave free on the filesystem, or it is skipped
  std::function<uint64_t()> free_bytes{};
  std::function<int64_t()> now{};  // seconds since the epoch
  size_t min_tokens=0;            // shorter checkpoints are not written: reading them again is cheap
};

// One directory and index shared by all sequences of a loaded model. Only immutable, fully materialized host state
// is visible to sibling sequences. The writer owns heap copies and never releases a GPU allocation. A state file
// names the segment files holding its KV rows, so a segment already stored is not written again.
class DiskCache {
 public:
  using Entry=std::shared_ptr<const Checkpoint>;
  [[nodiscard]] static Result<std::shared_ptr<DiskCache>> create(const std::string& path, uint64_t max_bytes,
                                                               std::shared_ptr<CheckpointMetrics> metrics={},
                                                               DiskPolicy policy={});
  ~DiskCache();
  DiskCache(const DiskCache&)=delete;
  DiskCache& operator=(const DiskCache&)=delete;
  // Queues the entry, waiting for a write of another one to finish first.
  [[nodiscard]] Status spill(uint64_t identity, const Checkpoint& entry, uint64_t headroom=UINT64_MAX);
  // The same, but skips it while another write is pending or running. Once written, the state holding exactly
  // `replaces`, a proper prefix of the entry's tokens, is removed.
  // True when the entry was queued or is already held.
  [[nodiscard]] Result<bool> offer(uint64_t identity, const Checkpoint& entry, uint64_t headroom=UINT64_MAX,
                             std::span<const uint32_t> replaces={});
  // Writes on the calling thread, copying at most 16 MiB at a time, then publishes like spill(). Skipped without an
  // error when the tokens are held, another write is pending or running, or the entry exceeds the limit.
  [[nodiscard]] Status store(uint64_t identity, const StreamCheckpoint& entry);
  // True when a file or the pending write already holds exactly these tokens for this layout.
  [[nodiscard]] bool holds(uint64_t identity, std::span<const uint32_t> tokens) const;
  [[nodiscard]] Status flush();
  // The copy in memory was used: the stored state of these tokens counts as used now.
  void touch(uint64_t identity, std::span<const uint32_t> tokens);
  [[nodiscard]] Result<Entry> find(uint64_t identity, std::span<const uint32_t> input, size_t beyond,
                                   const HostAlloc& memory={}, uint64_t headroom=UINT64_MAX,bool* pending=nullptr);
  [[nodiscard]] std::vector<DiskRow> rows();
  // Deletes the row's files. Checkpoints in memory holding its rows are not written again.
  [[nodiscard]] Status remove(const DiskRow& row);
  // What remove() took since the caller's last look, for the owners of copies in memory.
  [[nodiscard]] std::vector<DiskRemoved> removed_since(uint64_t& seen) const;
  [[nodiscard]] uint64_t used() const;
  [[nodiscard]] uint64_t limit() const;
  [[nodiscard]] size_t min_tokens() const;
 private:
  DiskCache();
  struct State;
  std::unique_ptr<State> state_;
};
}
