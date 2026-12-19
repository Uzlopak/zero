#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <functional>
#include <memory>
#include <span>
#include <vector>

namespace zero {
struct Checkpoint;
class CheckpointRegistry;

// One prompt and one admission. Siblings with the same layout share a scan.
// Release readers after dropping the admission lock, before running the request.
class SharedCheckpointProbe {
 public:
  explicit SharedCheckpointProbe(std::span<const uint32_t> input):input_(input) {}
 private:
  friend class CheckpointRegistry;
  const std::span<const uint32_t> input_;
  const CheckpointRegistry* group_=nullptr;
  uint64_t identity_=0;
  size_t boundary_=0;
  std::vector<std::shared_ptr<const Checkpoint>> readers_;
};

// Called synchronously after revalidating the two in-memory checkpoints.
// Zero means absent on input and keep the current state on return.
using RestoreSelector=std::function<Result<size_t>(size_t local,size_t shared)>;
}
