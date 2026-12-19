#include "runner/kv_write_plan.hpp"

#include <algorithm>
#include <limits>

namespace zero {
namespace {
[[nodiscard]] Result<KvBufferWritePlan> plan_buffer(const KvWriteRequest& request) {
  const auto [valid, shared, capacity, begin, end, row, page, overwrite, reserved] = request;
  if (!row || !page) return failure("invalid KV row or page size");
  if (shared > valid || shared % row || valid % row)
    return failure("invalid KV shared or valid extent");
  if (valid - shared > capacity) return failure("KV private tail exceeds current capacity");
  if (reserved && capacity>reserved) return failure("KV capacity exceeds the reservation");
  if (begin > end || begin > valid) return failure("invalid KV write interval");

  if (begin == end) return KvBufferWritePlan{shared, capacity, 0, {}};
  const size_t retained = std::min(shared, begin - begin % row);
  const size_t needed = std::max(valid, end) - retained;
  if (retained == shared && needed <= capacity)
    return KvBufferWritePlan{shared, capacity, 0, {}};

  const size_t remainder = needed % page;
  const size_t padding = remainder ? page - remainder : 0;
  if (reserved && retained==shared) {
    if (needed>reserved) return failure("KV growth exceeds the reservation");
    const auto target=needed+std::min(padding,reserved-needed);
    return KvBufferWritePlan{shared,target,target-capacity,{}};
  }
  if (padding > std::numeric_limits<size_t>::max() - needed)
    return failure("KV private capacity overflows when rounded to pages");
  const size_t replacement = needed + padding;
  KvBufferWritePlan plan{retained, replacement, replacement, {}};

  // Each preserved interval needs at most one contiguous copy per backing.
  // Source offsets use the old split and destinations use the retained split.
  const auto preserve = [&](size_t first, size_t last) {
    const size_t shared_end = std::min(last, shared);
    if (first < shared_end)
      plan.copies.push_back({KvWriteSource::shared_prefix, first, first - retained, shared_end - first});
    const size_t private_begin = std::max(first, shared);
    if (private_begin < last)
      plan.copies.push_back({KvWriteSource::prior_private, private_begin - shared,
                             private_begin - retained, last - private_begin});
  };

  if (overwrite) {
    preserve(retained, begin);
    if (end < valid) preserve(end, valid);
  } else {
    preserve(retained, valid);
  }
  return plan;
}
}

Result<KvWritePlan> plan_kv_writes(std::span<const KvWriteRequest> requests, size_t available_bytes) {
  KvWritePlan plan{0, {}};
  plan.buffers.reserve(requests.size());
  for (const auto& request : requests) {
    ZERO_ASSIGN(buffer, plan_buffer(request));
    if (buffer.allocation_bytes > available_bytes - plan.allocation_bytes)
      return failure("insufficient KV capacity for the entire write set");
    plan.allocation_bytes += buffer.allocation_bytes;
    plan.buffers.push_back(std::move(buffer));
  }
  return plan;
}
}
