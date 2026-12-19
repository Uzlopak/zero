#pragma once
#include "runner/kv_write_plan.hpp"

namespace zero {

// Callbacks operate on one transaction's staging area. Only publish changes
// live bindings. Allocation and binding callbacks must leave GPU work unqueued.
class KvWriteBackend {
 public:
  virtual ~KvWriteBackend() = default;
  // Verify the expected branch generation and cancellation state.
  [[nodiscard]] virtual Status check_current() = 0;
  // Check real headroom, reserve the entire plan and pin the expected sources.
  [[nodiscard]] virtual Status reserve(const KvWritePlan& plan) = 0;
  [[nodiscard]] virtual Status allocate(size_t buffer, size_t bytes) = 0;
  // A failed copy can leave GPU work outstanding.
  [[nodiscard]] virtual Status copy(size_t buffer, const KvWriteCopy& span) = 0;
  [[nodiscard]] virtual Status drain() = 0;
  [[nodiscard]] virtual Status stage_binding(size_t buffer, const KvBufferWritePlan& plan) = 0;
  // Atomically recheck ownership and cancellation, and publish all bindings.
  // On failure leave the live bindings unchanged.
  [[nodiscard]] virtual Status publish() = 0;
  // When work may still be in flight, quarantine staged allocations,
  // reservations and source pins until the backend can safely release them.
  [[nodiscard]] virtual Status rollback(bool copies_drained) noexcept = 0;
};

// Prepare writable backing for dispatch while the caller owns the branch.
// Readers must wait for the caller's writes to initialize any omitted spans.
[[nodiscard]] Status prepare_kv_write_transaction(std::span<const KvWriteRequest> requests,
                                                   size_t available_bytes,
                                                   KvWriteBackend& backend);
}
