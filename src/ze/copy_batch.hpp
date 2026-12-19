#pragma once
#include "core/status.hpp"
#include <memory>
#include <span>
#include <stop_token>

namespace zero {
class ZeContext;
struct ZeCopyRegion {
  std::span<uint8_t> destination;
  std::span<const uint8_t> source;
  size_t bytes=0;
  // Set at a dependency boundary, e.g. before the next segment overwrites a shared row.
  bool barrier_before=false;
};

// Single-owner, synchronous transfer. The context outlives the batch. All
// regions borrow allocations from that context through completion of run().
class ZeCopyBatch {
 public:
  ZeCopyBatch() noexcept;
  ~ZeCopyBatch();
  ZeCopyBatch(const ZeCopyBatch&)=delete;
  ZeCopyBatch& operator=(const ZeCopyBatch&)=delete;
  [[nodiscard]] Status run(ZeContext& context,std::span<const ZeCopyRegion> regions,
                           std::stop_token cancel={});

 private:
  struct State;
  std::unique_ptr<State> state_;
};
}
