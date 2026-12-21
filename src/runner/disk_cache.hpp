#pragma once
#include "runner/checkpoints.hpp"

namespace zero {
// One directory and index shared by all sequences of a loaded model. Only immutable, fully materialized host state
// is visible to sibling sequences. The writer owns heap copies and never releases a GPU allocation.
class DiskCache {
 public:
  using Entry=std::shared_ptr<const Checkpoint>;
  [[nodiscard]] static Result<std::shared_ptr<DiskCache>> create(const std::string& path, uint64_t max_bytes,
                                                               std::shared_ptr<CheckpointMetrics> metrics={});
  ~DiskCache();
  DiskCache(const DiskCache&)=delete;
  DiskCache& operator=(const DiskCache&)=delete;
  [[nodiscard]] Status spill(uint64_t identity, const Checkpoint& entry, uint64_t headroom=UINT64_MAX);
  // True when a file or the pending write already holds exactly these tokens for this layout.
  [[nodiscard]] bool holds(uint64_t identity, std::span<const uint32_t> tokens) const;
  [[nodiscard]] Status flush();
  [[nodiscard]] Result<Entry> find(uint64_t identity, std::span<const uint32_t> input, size_t beyond,
                                   const HostAlloc& memory={}, uint64_t headroom=UINT64_MAX,bool* pending=nullptr);
 private:
  DiskCache();
  struct State;
  std::unique_ptr<State> state_;
};
}
