#pragma once
#include "core/status.hpp"

#include <span>
#include <vector>

namespace zero {

// Logical bytes [0, shared_prefix_bytes) reside in immutable shared backing.
// Prior private backing starts at shared_prefix_bytes and covers the remaining
// valid bytes. Both logical boundaries are whole rows. A write starts within
// the valid extent or at its end, and may touch only part of a row.
struct KvWriteRequest {
  size_t valid_bytes, shared_prefix_bytes, private_capacity;
  size_t write_begin, write_end;
  size_t row_bytes, page_size;
  bool complete_overwrite;  // Each byte of [write_begin, write_end) is overwritten before being read.
  size_t reserved_bytes=0;  // Nonzero for private pages that can grow at a fixed virtual address.
};

enum class KvWriteSource { shared_prefix, prior_private };

struct KvWriteCopy {
  KvWriteSource source;
  size_t source_offset, destination_offset, bytes;  // Relative to the respective backing bases.
};

struct KvBufferWritePlan {
  size_t retained_prefix_bytes, private_capacity;
  size_t allocation_bytes;  // New capacity to reserve while the prior allocation is still live.
  std::vector<KvWriteCopy> copies;
};

struct KvWritePlan {
  size_t allocation_bytes;
  std::vector<KvBufferWritePlan> buffers;  // In the same order as the requests.
};

// Pass each destination once. Available bytes are incremental headroom with
// current allocations already charged. The caller revalidates ownership and
// keeps both sources live through the last copy. The caller initializes new
// bytes and any padding that kernels read, then publishes the new backing.
[[nodiscard]] Result<KvWritePlan> plan_kv_writes(std::span<const KvWriteRequest> requests,
                                                size_t available_bytes);
}
