#include "runner/kv_write_transaction.hpp"

namespace zero {
namespace {
[[nodiscard]] Status stage_copies(const KvWritePlan& plan, KvWriteBackend& backend,
                                  bool& copies_attempted) {
  ZERO_CHECK(backend.reserve(plan));
  for (size_t i = 0; i < plan.buffers.size(); ++i) {
    const auto& buffer = plan.buffers[i];
    if (!buffer.allocation_bytes) continue;
    ZERO_CHECK(backend.check_current());
    ZERO_CHECK(backend.allocate(i, buffer.allocation_bytes));
  }
  for (size_t i = 0; i < plan.buffers.size(); ++i) {
    for (const auto& copy : plan.buffers[i].copies) {
      ZERO_CHECK(backend.check_current());
      copies_attempted = true;
      ZERO_CHECK(backend.copy(i, copy));
    }
  }
  return {};
}

[[nodiscard]] Status stage_bindings(const KvWritePlan& plan, KvWriteBackend& backend) {
  for (size_t i = 0; i < plan.buffers.size(); ++i) {
    const auto& buffer = plan.buffers[i];
    if (!buffer.allocation_bytes) continue;
    ZERO_CHECK(backend.check_current());
    ZERO_CHECK(backend.stage_binding(i, buffer));
  }
  return backend.publish();
}
}

Status prepare_kv_write_transaction(std::span<const KvWriteRequest> requests, size_t available_bytes,
                                    KvWriteBackend& backend) {
  ZERO_ASSIGN(plan, plan_kv_writes(requests, available_bytes));
  ZERO_CHECK(backend.check_current());
  if (!plan.allocation_bytes) return {};

  bool copies_attempted = false;
  auto status = stage_copies(plan, backend, copies_attempted);
  bool copies_drained = true;
  if (copies_attempted) {
    // Even a failed copy can leave GPU work referencing staged and old backing.
    auto drained = backend.drain();
    copies_drained = bool(drained);
    if (status && !drained) status = std::move(drained);
  }
  if (status) status = stage_bindings(plan, backend);
  if (!status) ZERO_CHECK(backend.rollback(copies_drained));
  return status;
}
}
